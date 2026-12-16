#!/bin/bash
# Smoke test for minimal-locust-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

echo "Testing locust version (expect $EXPECTED)..."
v=$(docker run --rm --network none "$IMAGE" --version 2>&1)
echo "$v" | grep -q "^locust $EXPECTED " || { echo "FAIL: unexpected version: $v"; exit 1; }

echo "Testing the web UI from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  printf "from locust import HttpUser, task\nclass U(HttpUser):\n    @task\n    def t(self): pass\n" > /tmp/lf.py
  locust -f /tmp/lf.py >/tmp/log 2>&1 &
  for i in $(seq 1 30); do curl -fsS http://127.0.0.1:8089/ 2>/dev/null && exit 0; sleep 1; done
  cat /tmp/log; exit 1' 2>&1) || { echo "FAIL: dev web UI: $out"; exit 1; }
echo "$out" | grep -qi "<title>Locust" || { echo "FAIL: dev web UI: $out"; exit 1; }

echo "Verifying bash, apk, pip and jq present (dev only)..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c \
  'apk --version && pip --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All locust-dev tests passed!"
