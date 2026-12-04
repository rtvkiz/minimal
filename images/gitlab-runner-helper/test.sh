#!/bin/bash
# Smoke test for minimal-gitlab-runner-helper (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing gitlab-runner-helper version..."
v=$(docker run --rm "$IMAGE" gitlab-runner-helper --version 2>&1)
echo "$v" | grep -qE '^Version: +[0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected --version: $v"; exit 1; }
echo "$v" | grep -qE '^Git revision|^Git branch: +v[0-9]' || { echo "FAIL: version metadata missing: $v"; exit 1; }
echo "✓ $(echo "$v" | grep '^Version:')"

vol="glrh-test-$$"
work=$(mktemp -d); chmod 0755 "$work"
cleanup() { docker volume rm -f "$vol" >/dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT

echo "Testing a job step through gitlab-runner-build (the Docker executor's helper command)..."
# The executor pipes its script into `gitlab-runner-build`; this one clones,
# then archives and restores a cache with the helper's own subcommands.
out=$(docker run -i --rm --network none "$IMAGE" gitlab-runner-build <<'SCRIPT' 2>&1
set -e
cd /builds
git init -q -b main src && cd src && echo hi > f && git add f
git -c user.name=ci -c user.email=ci@example.invalid commit -q -m first && cd ..
git clone -q src project && cd project
mkdir -p vendor && echo cached-content > vendor/data
gitlab-runner-helper cache-archiver --file /cache/job.zip --path vendor >/dev/null 2>&1
rm -rf vendor
gitlab-runner-helper cache-extractor --file /cache/job.zip >/dev/null 2>&1
echo "restored=$(cat vendor/data)"
echo "log=$(git log --format=%s)"
echo "umask=$(umask)"
SCRIPT
) || { echo "FAIL: job step: $out"; exit 1; }
echo "$out" | grep -qx 'restored=cached-content' || { echo "FAIL: cache round-trip: $out"; exit 1; }
echo "$out" | grep -qx 'log=first' || { echo "FAIL: clone: $out"; exit 1; }
echo "$out" | grep -qx 'umask=0000' || { echo "FAIL: gitlab-runner-build umask: $out"; exit 1; }
echo "✓ clone + cache archive/restore, umask 0000"

echo "Testing a fresh volume on /builds is writable as nonroot..."
docker volume create "$vol" >/dev/null
own=$(docker run --rm -v "$vol:/builds" "$IMAGE" sh -c 'touch /builds/probe && stat -c %u /builds' 2>&1)
[ "$own" = "65532" ] || { echo "FAIL: /builds volume not writable/owned by 65532: $own"; exit 1; }
echo "✓ named volume inherits 65532 ownership"

echo "Testing custom CA injection without root..."
openssl req -x509 -newkey rsa:2048 -nodes -keyout "$work/k.pem" -out "$work/ca.crt" \
  -subj "/CN=minimal-smoke-ca" -days 1 >/dev/null 2>&1
chmod 0644 "$work/ca.crt"
ca=$(docker run --rm -v "$work/ca.crt:/etc/gitlab-runner/certs/ca.crt:ro" "$IMAGE" \
  sh -c 'echo "$SSL_CERT_FILE"; grep -c "BEGIN CERTIFICATE" "$SSL_CERT_FILE"' 2>&1)
echo "$ca" | head -1 | grep -qx '/tmp/gitlab-runner-ca-bundle.crt' || { echo "FAIL: SSL_CERT_FILE not set: $ca"; exit 1; }
[ "$(echo "$ca" | tail -1)" -gt 50 ] || { echo "FAIL: combined bundle too small: $ca"; exit 1; }
echo "✓ SSL_CERT_FILE points at system bundle + custom CA"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying bash present (executor contract) but no apk-tools..."
docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'echo x' >/dev/null 2>&1 \
  || { echo "FAIL: bash missing — gitlab-runner-build cannot run"; exit 1; }
docker run --rm --entrypoint /sbin/apk "$IMAGE" --version >/dev/null 2>&1 \
  && { echo "FAIL: apk-tools found in prod"; exit 1; }
echo "✓ bash present, no apk"

echo "All gitlab-runner-helper tests passed!"
