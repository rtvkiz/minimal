#!/bin/bash
# Smoke test for minimal-toxiproxy-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing server + cli round-trip inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  toxiproxy-server >/tmp/log 2>&1 &
  for i in $(seq 1 30); do curl -fsS http://127.0.0.1:8474/version >/dev/null 2>&1 && break; sleep 0.3; done
  toxiproxy-cli create -l 127.0.0.1:21000 -u 127.0.0.1:8474 dev >/dev/null && toxiproxy-cli list' 2>&1) || { echo "FAIL: $out"; exit 1; }
echo "$out" | grep -q 'dev' || { echo "FAIL: cli list: $out"; exit 1; }

echo "Testing bash, apk and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All toxiproxy-dev tests passed!"
