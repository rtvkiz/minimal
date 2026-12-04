#!/bin/bash
# Smoke test for minimal-socat-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing socat version (parity with prod)..."
v=$(docker run --rm "$IMAGE" -V 2>&1)
echo "$v" | grep -qE 'socat version 1\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected socat -V: $v"; exit 1; }

echo "Testing a SYSTEM: address through the shell..."
out=$(docker run --rm --network none "$IMAGE" -u SYSTEM:'echo dev-ok' - 2>&1)
[ "$out" = "dev-ok" ] || { echo "FAIL: SYSTEM: address: $out"; exit 1; }

echo "Testing bash, apk and dig present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && dig -v 2>&1 | head -1' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All socat-dev tests passed!"
