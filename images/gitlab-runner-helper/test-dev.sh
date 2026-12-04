#!/bin/bash
# Smoke test for minimal-gitlab-runner-helper-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing gitlab-runner-helper version (parity with prod)..."
v=$(docker run --rm "$IMAGE" gitlab-runner-helper --version 2>&1)
echo "$v" | grep -qE '^Version: +[0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected --version: $v"; exit 1; }

echo "Testing gitlab-runner-build still runs a job script..."
out=$(echo 'echo dev-ok; umask' | docker run -i --rm --network none "$IMAGE" gitlab-runner-build 2>&1)
echo "$out" | grep -qx 'dev-ok' || { echo "FAIL: job script: $out"; exit 1; }

echo "Testing apk, curl and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && curl --version | head -1 && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All gitlab-runner-helper-dev tests passed!"
