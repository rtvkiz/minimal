#!/bin/bash
# Smoke test for minimal-metabase-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing Metabase's CLI runs from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'java -jar /usr/share/metabase/metabase.jar version 2>&1' 2>&1) \
  || { echo "FAIL: dev metabase version: $out"; exit 1; }
EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
echo "$out" | grep -q "v$EXPECTED" || { echo "FAIL: dev version output: $out"; exit 1; }
echo "✓ $(echo "$out" | grep -m1 "v$EXPECTED")"

echo "Testing bash, apk and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All metabase-dev tests passed!"
