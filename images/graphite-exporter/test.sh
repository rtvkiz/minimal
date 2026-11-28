#!/bin/bash
# Smoke test for minimal-graphite-exporter (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing graphite-exporter version..."
ver=$(docker run --rm --entrypoint /usr/bin/graphite_exporter "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'graphite_exporter, version [0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

echo "Testing graphite-exporter turns a Graphite line into a metric (offline)..."
cid=$(docker run -d -p 19108:9108 -p 19109:9109 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 45); do
  if curl -fsS --max-time 3 http://127.0.0.1:19108/metrics >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: graphite-exporter did not serve /metrics"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
got=0
for _ in $(seq 1 10); do
  printf 'minimal_smoke.load 42 %s\n' "$(date +%s)" > /dev/tcp/127.0.0.1/19109 || true
  body=$(curl -fsS --max-time 5 http://127.0.0.1:19108/metrics)
  if echo "$body" | grep -qE '^minimal_smoke_load 42'; then got=1; break; fi
  sleep 1
done
[ "$got" = 1 ] || { echo "FAIL: Graphite sample minimal_smoke.load never appeared"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ Graphite sample exported as minimal_smoke_load"
echo "$body" | grep -q 'graphite_exporter_build_info' \
  || { echo "FAIL: graphite_exporter_build_info metric missing"; exit 1; }
echo "✓ graphite_exporter_build_info metric"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All graphite-exporter tests passed!"
