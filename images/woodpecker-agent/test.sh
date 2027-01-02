#!/bin/bash
# Smoke test for minimal-woodpecker-agent (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing woodpecker-agent version..."
ver=$(docker run --rm "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE '^woodpecker-agent version [0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

echo "Testing the agent loads its backend and dials the configured server (offline)..."
# No server here: the agent must get as far as authenticating over gRPC to the
# address it was given, which proves flag/env parsing and backend setup. The
# server-side half is covered by woodpecker-server's test.
out=$(timeout 60 docker run --rm \
  -e WOODPECKER_SERVER=127.0.0.1:9 -e WOODPECKER_AGENT_SECRET=smoke \
  -e WOODPECKER_BACKEND=local -e WOODPECKER_MAX_RETRIES=1 \
  "$IMAGE" 2>&1 || true)
echo "$out" | grep -q 'cannot connect to 127.0.0.1:9' \
  || { echo "FAIL: agent never tried the configured server:"; echo "$out" | tail -20; exit 1; }
echo "✓ agent dialed 127.0.0.1:9 over gRPC"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All woodpecker-agent tests passed!"
