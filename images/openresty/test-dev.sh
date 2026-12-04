#!/bin/bash
# Smoke test for minimal-openresty-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing openresty version (parity with prod)..."
v=$(docker run --rm --entrypoint /usr/local/openresty/nginx/sbin/nginx "$IMAGE" -V 2>&1)
echo "$v" | grep -qE 'nginx version: openresty/1\.[0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected nginx -V: $v"; exit 1; }

echo "Testing the server answers from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  nginx >/dev/null 2>&1
  for i in $(seq 1 20); do curl -fsS http://127.0.0.1:8080/healthz 2>/dev/null && exit 0; sleep 0.5; done
  exit 1' 2>&1) || { echo "FAIL: dev serve: $out"; exit 1; }
[ "$out" = "ok" ] || { echo "FAIL: /healthz: $out"; exit 1; }

echo "Testing bash, apk and openssl present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && openssl version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All openresty-dev tests passed!"
