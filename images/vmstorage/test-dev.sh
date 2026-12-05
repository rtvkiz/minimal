#!/bin/bash
# Smoke test for minimal-vmstorage-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI

: "${IMAGE:?IMAGE env var required}"

echo "Testing vmstorage binary runs (parity with prod)..."
v=$(docker run --rm --entrypoint /usr/bin/vmstorage "$IMAGE" --version 2>&1)
echo "$v" | grep -q 'vmstorage-v[0-9]' || { echo "FAIL: unexpected version: $v"; exit 1; }

echo "Testing /bin/sh (busybox) and /bin/bash..."
out=$(docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo sh-ok")
[ "$out" = sh-ok ] || { echo "FAIL: sh"; exit 1; }
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c "echo bash-ok")
[ "$out" = bash-ok ] || { echo "FAIL: bash"; exit 1; }

echo "Testing apk-tools, curl/openssl/jq/dig, git present..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c \
  "apk --version >/dev/null && curl --version >/dev/null && openssl version >/dev/null && jq --version >/dev/null && dig -v >/dev/null 2>&1 && git --version >/dev/null"

echo "Testing runs as nonroot..."
uid=$(docker run --rm --entrypoint /bin/sh "$IMAGE" -c "id -u")
[ "$uid" = 65532 ] || { echo "FAIL: uid $uid"; exit 1; }

echo "✓ All vmstorage-dev smoke tests passed"
