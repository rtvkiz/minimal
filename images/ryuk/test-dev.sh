#!/bin/bash
# Smoke test for minimal-ryuk-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing ryuk reaches the Docker API through the mounted socket..."
out=$(docker run --rm -v /var/run/docker.sock:/var/run/docker.sock --entrypoint /bin/bash "$IMAGE" -c '
  ryuk >/tmp/log 2>&1 &
  for i in $(seq 1 30); do grep -q "Started" /tmp/log 2>/dev/null && break; sleep 0.5; done
  cat /tmp/log; curl -fsS --unix-socket /var/run/docker.sock http://d/_ping' 2>&1) || { echo "FAIL: $out"; exit 1; }
echo "$out" | grep -q 'OK$' || { echo "FAIL: docker API not reachable: $out"; exit 1; }

echo "Testing bash, apk and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All ryuk-dev tests passed!"
