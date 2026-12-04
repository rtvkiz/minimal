#!/bin/bash
# Smoke test for minimal-yq (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing yq version..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE 'version v4\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected yq --version: $v"; exit 1; }
echo "✓ $v"

work=$(mktemp -d); chmod 0777 "$work"
cleanup() { docker run --rm -v "$work:/w" busybox:stable rm -rf /w/out.yaml >/dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT

echo "Testing a query on stdin..."
out=$(printf 'a:\n  b: [1, 2, 3]\n' | docker run --rm -i --network none "$IMAGE" '.a.b[1]' 2>&1)
[ "$out" = "2" ] || { echo "FAIL: stdin query: $out"; exit 1; }

echo "Testing YAML -> JSON conversion of a mounted file..."
printf 'name: minimal\ntags:\n  - hardened\n  - wolfi\n' > "$work/in.yaml"; chmod 0644 "$work/in.yaml"
out=$(docker run --rm --network none -v "$work:/workdir" "$IMAGE" -o=json -I=0 '.' in.yaml 2>&1)
[ "$out" = '{"name":"minimal","tags":["hardened","wolfi"]}' ] || { echo "FAIL: -o=json: $out"; exit 1; }

echo "Testing an in-place edit..."
cp "$work/in.yaml" "$work/out.yaml"; chmod 0666 "$work/out.yaml"
docker run --rm --network none -v "$work:/workdir" "$IMAGE" -i '.tags += ["smoke"] | .name = "edited"' out.yaml
out=$(docker run --rm --network none -v "$work:/workdir" "$IMAGE" '.name + "/" + (.tags | length | tostring)' out.yaml 2>&1)
[ "$out" = "edited/3" ] || { echo "FAIL: in-place edit: $out"; exit 1; }
echo "✓ query, conversion and in-place edit"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All yq tests passed!"
