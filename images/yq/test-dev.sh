#!/bin/bash
# Smoke test for minimal-yq-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing yq version (parity with prod)..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE 'version v4\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected yq --version: $v"; exit 1; }

echo "Testing a yq | jq pipeline through the shell..."
out=$(docker run --rm --network none --entrypoint /bin/sh "$IMAGE" -c 'printf "ok: pipe-ok\n" | yq -o=json | jq -r .ok' 2>&1)
[ "$out" = "pipe-ok" ] || { echo "FAIL: yq | jq: $out"; exit 1; }

echo "Testing bash, apk and curl present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && curl --version | head -1' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All yq-dev tests passed!"
