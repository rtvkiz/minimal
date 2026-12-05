#!/bin/bash
# Smoke test for minimal-vmalert (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

P="vmalert-test-$$"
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
echo "$v" | grep -qE '^vmalert-v[0-9]+\.[0-9]+\.[0-9]+' || die "unexpected version: $v"
echo "✓ $v"

echo "Verifying non-root..."
u=$(docker inspect -f '{{.Config.User}}' "$IMAGE")
[ "$u" = 65532 ] || die "runs as '$u', want 65532"

work=$(mktemp -d); chmod 0755 "$work"
cat > "$work/good.yml" <<'YAML'
groups:
  - name: smoke
    interval: 5s
    rules:
      - record: job:up:sum
        expr: sum(up) by (job)
      - alert: InstanceDown
        expr: up == 0
        for: 1m
        labels: { severity: page }
        annotations: { summary: "{{ $labels.instance }} down" }
YAML
cat > "$work/bad.yml" <<'YAML'
groups:
  - name: broken
    rules:
      - alert: Broken
        expr: sum(up by (job)
YAML
chmod 0644 "$work"/*.yml

echo "Testing rule validation (-dryRun, offline)..."
out=$(docker run --rm --network none -v "$work:/rules:ro" "$IMAGE" -dryRun -rule=/rules/good.yml 2>&1) \
  || die "valid rules rejected: $out"
if out=$(docker run --rm --network none -v "$work:/rules:ro" "$IMAGE" -dryRun -rule=/rules/bad.yml 2>&1); then
  die "invalid MetricsQL accepted: $out"
fi
echo "✓ valid rules accepted, broken expression rejected"

echo "Testing vmalert serves its rule groups..."
docker run -d --name "$P-alert" --network "$NET" -v "$work:/rules:ro" "$IMAGE" \
  -rule=/rules/good.yml -datasource.url=http://127.0.0.1:1 -remoteWrite.url=http://127.0.0.1:1 -notifier.blackhole >/dev/null
A=$(ip "$P-alert")
h=$(wait_ok "http://$A:8880/health") || die "vmalert not healthy"
[ "$h" = OK ] || die "health: $h"
r=$(wait_ok "http://$A:8880/api/v1/rules") || die "rules API"
echo "$r" | grep -q '"name":"smoke"' && echo "$r" | grep -q 'InstanceDown' && echo "$r" | grep -q 'job:up:sum' \
  || die "rule group not loaded: $r"
echo "✓ rule group loaded (1 alerting + 1 recording rule)"

echo "Verifying no shell..."
if docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1; then die "shell found"; fi
echo "✓ no shell"

echo "All vmalert tests passed!"
