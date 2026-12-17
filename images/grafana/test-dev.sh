#!/bin/bash
# Smoke test for minimal-grafana-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing grafana through the shell (parity with prod)..."
out=$(docker run --rm --network none --entrypoint /bin/bash "$IMAGE" -c 'grafana server --homepath=/usr/share/grafana -v && ls /usr/share/grafana/public/build/assets-manifest.json /etc/grafana/grafana.ini' 2>&1) || { echo "FAIL: $out"; exit 1; }
echo "$out" | grep -qE 'Version [0-9]+\.' || { echo "FAIL: unexpected output: $out"; exit 1; }
echo "$out" | grep -q 'grafana.ini' || { echo "FAIL: config missing: $out"; exit 1; }

echo "Testing bash, apk, curl and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && curl --version | head -1 && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All grafana-dev tests passed!"
