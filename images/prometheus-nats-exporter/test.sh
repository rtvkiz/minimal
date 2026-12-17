#!/bin/bash
# Smoke test for minimal-prometheus-nats-exporter (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
# The exporter needs something to scrape; our own nats image provides the
# monitoring endpoint. NATS_IMAGE overrides it for local runs.
NATS_IMAGE="${NATS_IMAGE:-ghcr.io/rtvkiz/minimal-nats:latest}"

net="pne-smoke-$$"
cleanup() {
  docker rm -f "$net-nats" "$net-exp" >/dev/null 2>&1 || true
  docker network rm "$net" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Testing prometheus-nats-exporter version (expect $EXPECTED)..."
v=$(docker run --rm --network none "$IMAGE" -version 2>&1 || true)
echo "$v" | grep -q "$EXPECTED" || { echo "FAIL: unexpected version output: $v"; exit 1; }

echo "Testing it exports a NATS server's varz and JetStream metrics..."
docker network create "$net" >/dev/null
docker run -d --name "$net-nats" --network "$net" "$NATS_IMAGE" -js -m 8222 >/dev/null
docker run -d --name "$net-exp" --network "$net" "$IMAGE" \
  -varz -jsz=all "http://$net-nats:8222" >/dev/null
ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$net-exp")
body=""
for _ in $(seq 1 30); do
  body=$(curl -fsS --max-time 3 "http://$ip:7777/metrics" 2>/dev/null || true)
  echo "$body" | grep -q '^gnatsd_varz_connections' && break
  [ -n "$(docker ps -q --filter name="^$net-exp$")" ] || break
  sleep 1
done
echo "$body" | grep -q '^gnatsd_varz_connections' \
  || { echo "FAIL: no gnatsd_varz_connections metric"; docker logs "$net-exp" 2>&1 | tail -20; exit 1; }
echo "✓ varz exported"
echo "$body" | grep -q '^jetstream_server_' \
  || { echo "FAIL: no jetstream_server_* metrics from -jsz"; docker logs "$net-exp" 2>&1 | tail -20; exit 1; }
echo "✓ JetStream (jsz) exported"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All prometheus-nats-exporter tests passed!"
