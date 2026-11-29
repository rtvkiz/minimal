#!/bin/bash
# Smoke test for minimal-velero-plugin-for-aws (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing the plugin binary is a Velero plugin..."
pv=$(docker run --rm --entrypoint /plugins/velero-plugin-for-aws "$IMAGE" 2>&1 || true)
echo "$pv" | grep -qiE 'plugin' \
  || { echo "FAIL: plugin binary did not identify itself: $pv"; exit 1; }

echo "Testing the init-container copy into /target (offline)..."
work=$(mktemp -d); chmod 0777 "$work"
trap 'rm -rf "$work"' EXIT
docker run --rm -v "$work:/target" "$IMAGE"
[ -s "$work/velero-plugin-for-aws" ] || { echo "FAIL: plugin was not copied into /target"; exit 1; }
[ -x "$work/velero-plugin-for-aws" ] || { echo "FAIL: copied plugin is not executable"; exit 1; }
echo "✓ cp-plugin copied an executable plugin into /target"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All velero-plugin-for-aws tests passed!"
