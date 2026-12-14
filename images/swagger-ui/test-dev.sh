#!/bin/bash
# Smoke test for minimal-swagger-ui-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing nginx serves Swagger UI from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  nginx >/tmp/log 2>&1
  for i in $(seq 1 20); do curl -fsS http://127.0.0.1:8080/ 2>/dev/null && exit 0; sleep 1; done
  cat /tmp/log; exit 1' 2>&1) || { echo "FAIL: dev nginx: $out"; exit 1; }
echo "$out" | grep -q "<title>Swagger UI</title>" || { echo "FAIL: dev index: $out"; exit 1; }

echo "Testing bash, apk and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All swagger-ui-dev tests passed!"
