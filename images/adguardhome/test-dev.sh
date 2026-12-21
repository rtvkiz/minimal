#!/bin/bash
# Smoke test for minimal-adguardhome-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing AdGuardHome through the shell (parity with prod)..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'AdGuardHome --version' 2>&1) || { echo "FAIL: $out"; exit 1; }
echo "$out" | grep -qE 'AdGuard Home, version v[0-9]+\.' || { echo "FAIL: unexpected output: $out"; exit 1; }

echo "Testing bash, apk, curl, dig and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && curl --version | head -1 && dig -v 2>&1 && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All adguardhome-dev tests passed!"
