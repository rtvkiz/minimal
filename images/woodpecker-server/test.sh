#!/bin/bash
# Smoke test for minimal-woodpecker-server (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing woodpecker-server version..."
ver=$(docker run --rm "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE '^woodpecker-server version [0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }
want=$(echo "$ver" | awk '{print $3}')

echo "Testing the server boots on SQLite and serves API + embedded UI (offline)..."
# A forge must be configured, but setup never contacts it: a dummy Gitea is enough.
secret=$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')
cid=$(docker run -d -p 18000:8000 \
  -e WOODPECKER_HOST=http://localhost:18000 \
  -e WOODPECKER_AGENT_SECRET="$secret" \
  -e WOODPECKER_GITEA=true -e WOODPECKER_GITEA_URL=http://gitea.invalid \
  -e WOODPECKER_GITEA_CLIENT=smoke -e WOODPECKER_GITEA_SECRET=smoke \
  "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 45); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 3 http://127.0.0.1:18000/healthz || true)
  if [ "$code" = 204 ]; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /healthz never returned 204"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ /healthz 204"

v=$(curl -fsS http://127.0.0.1:18000/version)
echo "$v" | grep -q "\"version\":\"$want\"" || { echo "FAIL: /version reported: $v"; exit 1; }
echo "✓ /version $want"

# The UI is go:embed'ed web/dist: index.html must come back and the JS bundle
# it references must be served too (an empty dist would still compile).
index=$(curl -fsS http://127.0.0.1:18000/)
echo "$index" | grep -q '<div id="app"' || { echo "FAIL: / did not serve the web UI"; exit 1; }
js=$(echo "$index" | grep -oE 'src="/assets/[^"]+\.js"' | head -1 | cut -d'"' -f2)
[ -n "$js" ] || { echo "FAIL: index.html references no /assets/*.js"; exit 1; }
curl -fsS -o /dev/null "http://127.0.0.1:18000$js" || { echo "FAIL: UI asset $js not served"; exit 1; }
echo "✓ embedded UI served ($js)"

# The SQLite datastore is the CGO part of the build.
docker cp "$cid":/var/lib/woodpecker/woodpecker.sqlite - >/dev/null 2>&1 \
  || { echo "FAIL: /var/lib/woodpecker/woodpecker.sqlite not created"; exit 1; }
echo "✓ SQLite datastore created as nonroot"

# Upstream's HEALTHCHECK command must work without a shell.
docker exec "$cid" /usr/bin/woodpecker-server ping >/dev/null 2>&1 \
  || { echo "FAIL: woodpecker-server ping (upstream HEALTHCHECK) failed"; exit 1; }
echo "✓ woodpecker-server ping"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All woodpecker-server tests passed!"
