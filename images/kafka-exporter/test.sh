#!/bin/bash
# Smoke test for minimal-kafka-exporter (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing kafka-exporter version..."
ver=$(docker run --rm --entrypoint /usr/bin/kafka_exporter "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'kafka_exporter, version [0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

# kafka_exporter connects to the brokers before it serves anything and exits if
# none answers. Pointed at a closed port, it must fail fast with the client's own
# error: that proves flag parsing and the Kafka client run, with no network.
echo "Testing kafka-exporter reaches the Kafka client (offline)..."
out=$(timeout 60 docker run --rm "$IMAGE" --kafka.server=127.0.0.1:1 2>&1 || true)
echo "$out" | grep -qiE 'run out of available brokers|connection refused' \
  || { echo "FAIL: expected a broker-connection error, got: $out"; exit 1; }
echo "✓ Kafka client ran and reported the unreachable broker"
helpout=$(docker run --rm "$IMAGE" --help 2>&1 || true)
echo "$helpout" | grep -q -- '--kafka.server' \
  || { echo "FAIL: --help does not list --kafka.server"; exit 1; }
echo "✓ --help lists --kafka.server"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All kafka-exporter tests passed!"
