#!/bin/bash
# Smoke test for minimal-sftpgo-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing sftpgo version (parity with prod)..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE '^SFTPGo [0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected sftpgo --version: $v"; exit 1; }

echo "Testing the server boots and answers /healthz from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  sftpgo serve >/tmp/log 2>&1 &
  for i in $(seq 1 30); do curl -fsS http://127.0.0.1:8080/healthz 2>/dev/null && exit 0; sleep 1; done
  cat /tmp/log; exit 1' 2>&1) || { echo "FAIL: dev serve: $out"; exit 1; }
echo "✓ healthz: $out"

echo "Testing bash, apk, ssh and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && ssh -V 2>&1 && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All sftpgo-dev tests passed!"
