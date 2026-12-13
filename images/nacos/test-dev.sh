#!/bin/bash
# Smoke test for minimal-nacos-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
token=$(openssl rand -base64 32)

echo "Testing Nacos boots under the default entrypoint and answers from inside the container..."
cid=$(docker run -d -e NACOS_AUTH_TOKEN="$token" -e NACOS_AUTH_IDENTITY_KEY=k -e NACOS_AUTH_IDENTITY_VALUE=v "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
out=""
for _ in $(seq 1 180); do
  out=$(docker exec "$cid" curl -fsS http://127.0.0.1:8848/nacos/v3/admin/core/state 2>/dev/null || true)
  echo "$out" | grep -q "\"version\":\"$EXPECTED\"" && break
  sleep 1
done
echo "$out" | grep -q "\"version\":\"$EXPECTED\"" || { echo "FAIL: dev Nacos never reported $EXPECTED"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ Nacos $EXPECTED"

echo "Testing bash, apk and jq present..."
tools=$(docker exec "$cid" bash -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All nacos-dev tests passed!"
