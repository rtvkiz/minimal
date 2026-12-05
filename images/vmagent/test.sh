#!/bin/bash
# Smoke test for minimal-vmagent (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

P="vmagent-test-$$"
NET="$P-net"
cleanup() {
  docker ps -aq --filter "name=^$P-" | xargs -r docker rm -f >/dev/null 2>&1 || true
  docker network rm "$NET" >/dev/null 2>&1 || true
  [ -z "${work:-}" ] || rm -rf "$work"
}
trap cleanup EXIT
docker network create "$NET" >/dev/null
ip() { docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"; }
# wait_ok URL: retry until a 2xx, print the body.
wait_ok() {
  local i out
  for i in $(seq 1 30); do
    out=$(curl -sf --max-time 5 "$1" 2>/dev/null) && { printf '%s' "$out"; return 0; }
    sleep 1
  done
  return 1
}
die() { echo "FAIL: $*"; docker ps -aq --filter "name=^$P-" | while read -r c; do docker logs "$c" 2>&1 | tail -20; done; exit 1; }

echo "Testing version..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE '^vmagent-v[0-9]+\.[0-9]+\.[0-9]+' || die "unexpected version: $v"
echo "✓ $v"

echo "Verifying non-root..."
u=$(docker inspect -f '{{.Config.User}}' "$IMAGE")
[ "$u" = 65532 ] || die "runs as '$u', want 65532"

work=$(mktemp -d); chmod 0755 "$work"
cat > "$work/scrape.yml" <<'YAML'
global:
  scrape_interval: 2s
scrape_configs:
  - job_name: self
    static_configs:
      - targets: ["localhost:8429"]
YAML
chmod 0644 "$work/scrape.yml"

echo "Testing scrape + remote-write into a second vmagent..."
# The sink is another vmagent: it accepts Prometheus remote-write on
# /api/v1/write and counts what it received. Its own upstream is unreachable,
# so it only buffers; that also exercises the on-disk queue in the work-dir.
docker run -d --name "$P-sink" --network "$NET" "$IMAGE" -remoteWrite.url=http://127.0.0.1:1/api/v1/write >/dev/null
docker run -d --name "$P-agent" --network "$NET" -v "$work:/etc/vmagent:ro" "$IMAGE" \
  -promscrape.config=/etc/vmagent/scrape.yml \
  -remoteWrite.url="http://$P-sink:8429/api/v1/write" -remoteWrite.flushInterval=1s >/dev/null
A=$(ip "$P-agent"); S=$(ip "$P-sink")
h=$(wait_ok "http://$A:8429/health") || die "vmagent not healthy"
[ "$h" = OK ] || die "health: $h"
t=$(wait_ok "http://$A:8429/api/v1/targets") || die "targets API"
for i in $(seq 1 30); do
  t=$(curl -sf "http://$A:8429/api/v1/targets" || true)
  echo "$t" | grep -q '"health":"up"' && break; sleep 1
done
echo "$t" | grep -q '"health":"up"' || die "self target not up: $t"
echo "✓ scrape target up"
n=0
for i in $(seq 1 30); do
  m=$(curl -sf "http://$S:8429/metrics" || true)
  n=$(echo "$m" | awk '/^vmagent_rows_inserted_total\{type="promremotewrite"\}/ {print $2}')
  [ -n "$n" ] && [ "${n%.*}" -gt 0 ] 2>/dev/null && break; sleep 1
done
[ -n "$n" ] && [ "${n%.*}" -gt 0 ] 2>/dev/null || die "sink received no remote-write rows"
echo "✓ sink received $n remote-write rows"

echo "Verifying no shell..."
if docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1; then die "shell found"; fi
echo "✓ no shell"

echo "All vmagent tests passed!"
