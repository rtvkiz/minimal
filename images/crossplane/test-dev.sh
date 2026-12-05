#!/bin/bash
# Smoke test for minimal-crossplane-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing crossplane through the shell (parity with prod)..."
out=$(docker run --rm --network none --entrypoint /bin/bash "$IMAGE" -c 'crossplane --version' 2>&1) || { echo "FAIL: $out"; exit 1; }
echo "$out" | grep -qE '^v2' || { echo "FAIL: unexpected output: $out"; exit 1; }

echo "Testing bash, apk, curl and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && curl --version | head -1 && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All crossplane-dev tests passed!"
