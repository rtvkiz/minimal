#!/bin/bash
# Smoke test for minimal-statsd-exporter (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing statsd-exporter version..."
ver=$(docker run --rm --entrypoint /usr/bin/statsd_exporter "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'statsd_exporter, version [0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

echo "Testing statsd-exporter turns a StatsD packet into a metric (offline)..."
cid=$(docker run -d -p 19102:9102 -p 19125:9125 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 45); do
  if curl -fsS --max-time 3 http://127.0.0.1:19102/metrics >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: statsd-exporter did not serve /metrics"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
got=0
for _ in $(seq 1 10); do
  # TCP, not UDP: the same StatsD line parser, but no silent drops through
  # the runner's docker port mapping (a UDP-only run failed 10/10 sends in CI).
  printf 'minimal_smoke.hits:3|c\n' > /dev/tcp/127.0.0.1/19125 || true
  body=$(curl -fsS --max-time 5 http://127.0.0.1:19102/metrics)
  # Each retry sends another +3, so assert a positive count, not exactly 3.
  if echo "$body" | grep -qE '^minimal_smoke_hits ([369]|[1-9][0-9]+)$'; then got=1; break; fi
  sleep 1
done
[ "$got" = 1 ] || { echo "FAIL: StatsD counter minimal_smoke.hits never appeared"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ StatsD counter exported as minimal_smoke_hits"
echo "$body" | grep -q 'statsd_exporter_build_info' \
  || { echo "FAIL: statsd_exporter_build_info metric missing"; exit 1; }
echo "✓ statsd_exporter_build_info metric"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All statsd-exporter tests passed!"
