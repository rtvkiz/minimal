#!/bin/bash
# Smoke test for minimal-fake-gcs-server-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing fake-gcs-server through the shell (parity with prod)..."
out=$(docker run --rm --network none --entrypoint /bin/bash "$IMAGE" -c 'fake-gcs-server -h 2>&1 | head -3' 2>&1) || { echo "FAIL: $out"; exit 1; }
echo "$out" | grep -qE 'Usage' || { echo "FAIL: unexpected output: $out"; exit 1; }

echo "Testing bash, apk, curl and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && curl --version | head -1 && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All fake-gcs-server-dev tests passed!"
