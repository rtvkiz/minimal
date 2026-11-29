#!/bin/bash
# Smoke test for minimal-local-path-provisioner (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing local-path-provisioner version..."
ver=$(docker run --rm "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'v[0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected version output: $ver"; exit 1; }

# start needs a cluster: out of cluster with no --kubeconfig it must stop at the
# client-config step with its own error (proves the CLI and flag parsing run).
echo "Testing local-path-provisioner start without a cluster (offline)..."
out=$(timeout 60 docker run --rm "$IMAGE" start --config /nonexistent.json 2>&1 || true)
echo "$out" | grep -q 'unable to get client config' \
  || { echo "FAIL: expected 'unable to get client config', got: $out"; exit 1; }
echo "✓ start reached the Kubernetes client-config step"
helpout=$(docker run --rm "$IMAGE" start --help 2>&1 || true)
echo "$helpout" | grep -q -- '--helper-image' \
  || { echo "FAIL: start --help does not list --helper-image"; exit 1; }
echo "✓ start --help lists --helper-image"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All local-path-provisioner tests passed!"
