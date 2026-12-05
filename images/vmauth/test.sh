#!/bin/bash
# Smoke test for minimal-vmauth (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

P="vmauth-test-$$"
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
echo "$v" | grep -qE '^vmauth-v[0-9]+\.[0-9]+\.[0-9]+' || die "unexpected version: $v"
echo "✓ $v"

echo "Verifying non-root..."
u=$(docker inspect -f '{{.Config.User}}' "$IMAGE")
[ "$u" = 65532 ] || die "runs as '$u', want 65532"

work=$(mktemp -d); chmod 0755 "$work"
PW=$(openssl rand -hex 12)
cat > "$work/backend.yml" <<'YAML'
unauthorized_user:
  url_prefix: "http://127.0.0.1:1"
YAML
cat > "$work/auth.yml" <<YAML
users:
  - username: smoke
    password: "$PW"
    url_map:
      - src_paths: ["/b/.*"]
        url_prefix: "http://$P-backend:8427/"
        drop_src_path_prefix_parts: 1
YAML
chmod 0644 "$work"/*.yml

echo "Testing auth + routing through vmauth..."
# The backend is a second vmauth; its own /metrics is served locally, so a
# routed request that comes back with vmauth metrics proved the proxy hop.
docker run -d --name "$P-backend" --network "$NET" -v "$work:/cfg:ro" "$IMAGE" -auth.config=/cfg/backend.yml >/dev/null
docker run -d --name "$P-front" --network "$NET" -v "$work:/cfg:ro" "$IMAGE" -auth.config=/cfg/auth.yml >/dev/null
F=$(ip "$P-front")
h=$(wait_ok "http://$F:8427/health") || die "vmauth not healthy"
[ "$h" = OK ] || die "health: $h"
wait_ok "http://$(ip "$P-backend"):8427/health" >/dev/null || die "backend not healthy"
c=$(curl -s -o /dev/null -w '%{http_code}' "http://$F:8427/b/metrics")
[ "$c" = 401 ] || die "no credentials: got $c, want 401"
c=$(curl -s -o /dev/null -w '%{http_code}' -u "smoke:wrong" "http://$F:8427/b/metrics")
[ "$c" = 401 ] || die "wrong password: got $c, want 401"
m=$(curl -sf -u "smoke:$PW" "http://$F:8427/b/metrics") || die "authorized request failed"
echo "$m" | grep -q '^vm_app_version' || die "routed response is not backend metrics"
echo "✓ 401 without/with wrong credentials; authorized request routed to backend"

echo "Verifying no shell..."
if docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1; then die "shell found"; fi
echo "✓ no shell"

echo "All vmauth tests passed!"
