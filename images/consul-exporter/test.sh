#!/bin/bash
# Smoke test for minimal-consul-exporter (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing consul-exporter version..."
ver=$(docker run --rm --entrypoint /usr/bin/consul_exporter "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'consul_exporter, version [0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

# Points at an unreachable Consul: the exporter still serves and reports consul_up 0.
echo "Testing consul-exporter serves /metrics (offline)..."
cid=$(docker run -d -p 19107:9107 "$IMAGE" --consul.server=127.0.0.1:1)
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 45); do
  if curl -fsS --max-time 3 http://127.0.0.1:19107/metrics >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: consul-exporter did not serve /metrics"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
body=$(curl -fsS --max-time 10 http://127.0.0.1:19107/metrics)
echo "$body" | grep -q 'consul_exporter_build_info' \
  || { echo "FAIL: consul_exporter_build_info metric missing"; exit 1; }
echo "✓ consul_exporter_build_info metric"
echo "$body" | grep -qE '^consul_up 0' \
  || { echo "FAIL: consul_up 0 for the unreachable Consul missing"; exit 1; }
echo "✓ consul_up 0 for the unreachable Consul"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All consul-exporter tests passed!"
