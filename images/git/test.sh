#!/bin/bash
# Smoke test for minimal-git (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing git version..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE '^git version 2\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected git --version: $v"; exit 1; }
echo "✓ $v"

work=$(mktemp -d); chmod 0777 "$work"
net="git-test-$$"
cleanup() {
  docker rm -f "$net-srv" >/dev/null 2>&1 || true
  docker network rm "$net" >/dev/null 2>&1 || true
  # The container writes as uid 65532; remove those files as root.
  docker run --rm -v "$work:/w" busybox:stable rm -rf /w/src /w/remote.git /w/clone >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

g() { docker run --rm --network none -v "$work:/git" "$IMAGE" -c safe.directory='*' "$@"; }

echo "Testing init, add, commit and log (no network)..."
mkdir "$work/src"; echo "hello from minimal git" > "$work/src/README"; chmod -R a+rwX "$work/src"
g -C /git/src init -q -b main
g -C /git/src add README
g -C /git/src -c user.name=smoke -c user.email=smoke@example.invalid commit -q -m "initial commit"
log=$(g -C /git/src log --format=%s 2>&1)
[ "$log" = "initial commit" ] || { echo "FAIL: git log: $log"; exit 1; }
echo "✓ commit recorded"

echo "Testing a local bare clone..."
g clone -q --bare /git/src /git/remote.git
g -C /git/remote.git update-server-info
echo "✓ bare clone created"

echo "Testing a clone over HTTP (git-remote-http via libcurl)..."
# A throwaway busybox httpd serves the bare repo as a dumb-HTTP remote on a
# private network: proves the remote helper and libcurl work, no internet.
docker network create --internal "$net" >/dev/null
docker run -d --name "$net-srv" --network "$net" -v "$work:/www:ro" \
  busybox:stable httpd -f -p 8080 -h /www >/dev/null
ok=0
for _ in $(seq 1 20); do
  if docker run --rm --network "$net" -v "$work:/git" "$IMAGE" \
       clone -q "http://$net-srv:8080/remote.git" /git/clone >/dev/null 2>&1; then ok=1; break; fi
  sleep 0.5
done
[ "$ok" = 1 ] || { echo "FAIL: clone over HTTP"; exit 1; }
log=$(g -C /git/clone log --format=%s 2>&1)
[ "$log" = "initial commit" ] || { echo "FAIL: cloned history: $log"; exit 1; }
readme=$(g -C /git/clone show HEAD:README 2>&1)
[ "$readme" = "hello from minimal git" ] || { echo "FAIL: cloned content: $readme"; exit 1; }
echo "✓ cloned over HTTP with history intact"

echo "Testing the ssh client for git@ remotes..."
sv=$(docker run --rm --entrypoint /usr/bin/ssh "$IMAGE" -V 2>&1)
echo "$sv" | grep -q 'OpenSSH' || { echo "FAIL: ssh -V: $sv"; exit 1; }
echo "✓ $sv"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying /bin/sh present (git's run-command needs it) but no bash or apk..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  || { echo "FAIL: /bin/sh missing — local clones would break"; exit 1; }
docker run --rm --entrypoint /bin/bash "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: bash found in prod"; exit 1; }
docker run --rm --entrypoint /sbin/apk "$IMAGE" --version >/dev/null 2>&1 \
  && { echo "FAIL: apk-tools found in prod"; exit 1; }
echo "✓ busybox sh only"

echo "All git tests passed!"
