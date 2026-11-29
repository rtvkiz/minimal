#!/bin/bash
# Smoke test for minimal-helm-exporter (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing helm-exporter flags load..."
help=$(docker run --rm "$IMAGE" -h 2>&1 || true)
echo "$help" | grep -q -- '-latest-chart-version' || { echo "FAIL: -h output: $help"; exit 1; }

# With no cluster the exporter still starts its HTTP server (Helm release
# metrics just stay empty until it can list release secrets), so the offline
# check is the real serving path: /healthz and a Prometheus exposition.
echo "Testing helm-exporter serves /healthz and /metrics (offline)..."
cid=$(docker run -d -p 19571:9571 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:19571/healthz >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: helm-exporter did not answer http://127.0.0.1:19571/healthz"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
hz=$(curl -fsS --max-time 5 http://127.0.0.1:19571/healthz)
echo "$hz" | grep -q "healthy" || { echo "FAIL: /healthz returned: $hz"; exit 1; }
m=$(curl -fsS --max-time 10 http://127.0.0.1:19571/metrics)
echo "$m" | grep -qE '^go_info' || { echo "FAIL: /metrics is not a Prometheus exposition"; exit 1; }
echo "✓ /healthz and /metrics served"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All helm-exporter tests passed!"
