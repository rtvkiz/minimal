#!/bin/bash
# Smoke test for minimal-crossplane (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing crossplane version..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE '^v2\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected --version: $v"; exit 1; }
echo "✓ $v"

echo "Testing the subcommands the Helm chart runs load..."
for sub in "core start" "core init" "rbac start"; do
  h=$(docker run --rm --network none "$IMAGE" $sub --help 2>&1) || { echo "FAIL: $sub --help: $h"; exit 1; }
  echo "$h" | grep -q 'Usage' || { echo "FAIL: $sub --help: $h"; exit 1; }
done
echo "✓ core start / core init / rbac start"

echo "Testing core start fails cleanly outside a cluster (no panic)..."
out=$(docker run --rm --network none "$IMAGE" core start 2>&1 || true)
echo "$out" | grep -qi 'panic' && { echo "FAIL: panicked: $out"; exit 1; }
echo "$out" | grep -qiE 'kubernetes|config|KUBERNETES_SERVICE' || { echo "FAIL: unexpected error: $out"; exit 1; }
echo "✓ needs a cluster, says so"

echo "Testing CRDs and webhook configurations are laid out as upstream's image..."
cid=$(docker create "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
crds=$(docker cp "$cid:/crds" - | tar -tf - | grep -c '\.yaml$' || true)
[ "$crds" -ge 15 ] || { echo "FAIL: /crds has only $crds YAML files"; exit 1; }
docker cp "$cid:/crds/apiextensions.crossplane.io_compositions.yaml" - | tar -xOf - | grep -q 'kind: CustomResourceDefinition' \
  || { echo "FAIL: compositions CRD missing or malformed"; exit 1; }
wh=$(docker cp "$cid:/webhookconfigurations" - | tar -tf - | grep -c '\.yaml$' || true)
[ "$wh" -ge 1 ] || { echo "FAIL: /webhookconfigurations empty"; exit 1; }
echo "✓ $crds CRDs in /crds, $wh webhook configuration(s)"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All crossplane tests passed!"
