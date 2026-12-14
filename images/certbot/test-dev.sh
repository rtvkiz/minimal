#!/bin/bash
# Smoke test for minimal-certbot-dev.
# Same certbot as prod, PLUS a shell so renewal hooks run.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

echo "Testing certbot version (expect $EXPECTED)..."
v=$(docker run --rm --network none "$IMAGE" --version 2>&1)
[ "$v" = "certbot $EXPECTED" ] || { echo "FAIL: unexpected version: $v"; exit 1; }

echo "Testing a hook runs through the shell (the reason the dev variant exists)..."
# Hooks only fire when a renewal is attempted, so call certbot's own hook
# runner (subprocess.run(shell=True)) directly instead of staging a renewal.
h=$(docker run --rm --network none --entrypoint /opt/certbot/bin/python "$IMAGE" -c \
  'from certbot.compat import misc; print(misc.execute_command_status("hook", "echo hook-ran"))' 2>&1)
echo "$h" | grep -q "hook-ran" || { echo "FAIL: hook did not run: $h"; exit 1; }

echo "Verifying bash, apk, curl, jq and openssl present (dev only)..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c \
  'apk --version && curl --version | head -1 && jq --version && openssl version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All certbot-dev tests passed!"
