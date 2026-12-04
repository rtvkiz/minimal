#!/bin/bash
# Smoke test for minimal-git-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing git version (parity with prod)..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE '^git version 2\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected git --version: $v"; exit 1; }

echo "Testing a scripted commit through the shell, with a hook..."
out=$(docker run --rm --network none --entrypoint /bin/bash "$IMAGE" -c '
  set -e
  cd /tmp && git init -q -b main r && cd r
  printf "#!/bin/sh\necho hook-ran > /tmp/hook\n" > .git/hooks/post-commit
  chmod +x .git/hooks/post-commit
  echo x > f && git add f
  git -c user.name=t -c user.email=t@example.invalid commit -q -m dev-ok
  git log --format=%s; cat /tmp/hook' 2>&1)
echo "$out" | grep -q '^dev-ok$' || { echo "FAIL: scripted commit: $out"; exit 1; }
echo "$out" | grep -q '^hook-ran$' || { echo "FAIL: post-commit hook did not run: $out"; exit 1; }

echo "Testing git-lfs, apk and openssl present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c \
  'git lfs version && apk --version && openssl version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All git-dev tests passed!"
