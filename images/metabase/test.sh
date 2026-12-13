#!/bin/bash
# Smoke test for minimal-metabase (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
port=18084
# Generated per run: a literal password in a test trips secret scanners.
pass="Sm0ke-$(openssl rand -hex 12)"

echo "Starting Metabase on the default H2 application database..."
cid=$(docker run -d -p 127.0.0.1:$port:3000 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
# First boot runs every application-database migration; allow for a slow runner.
for _ in $(seq 1 300); do
  h=$(curl -fsS --max-time 3 "http://127.0.0.1:$port/api/health" 2>/dev/null || true)
  if echo "$h" | grep -q '"status":"ok"'; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /api/health never reported ok"; docker logs "$cid" 2>&1 | tail -40; exit 1; }
echo "✓ Metabase healthy"

echo "Testing version..."
props=$(curl -fsS --max-time 10 "http://127.0.0.1:$port/api/session/properties")
echo "$props" | grep -q "\"tag\":\"v$EXPECTED\"" || { echo "FAIL: session properties do not report v$EXPECTED"; exit 1; }
echo "✓ version v$EXPECTED (OSS)"

echo "Testing first-run setup writes to the application database..."
token=$(echo "$props" | sed -n 's/.*"setup-token":"\([^"]*\)".*/\1/p')
[ -n "$token" ] || { echo "FAIL: no setup-token (instance already set up?)"; exit 1; }
setup=$(curl -fsS --max-time 60 -X POST -H 'Content-Type: application/json' \
  -d "{\"token\":\"$token\",\"user\":{\"first_name\":\"Smoke\",\"last_name\":\"Test\",\"email\":\"smoke@example.com\",\"password\":\"$pass\"},\"prefs\":{\"site_name\":\"smoke\",\"allow_tracking\":false}}" \
  "http://127.0.0.1:$port/api/setup")
echo "$setup" | grep -q '"id"' || { echo "FAIL: setup did not return a session: $setup"; exit 1; }
login=$(curl -fsS --max-time 30 -X POST -H 'Content-Type: application/json' \
  -d "{\"username\":\"smoke@example.com\",\"password\":\"$pass\"}" "http://127.0.0.1:$port/api/session")
sid=$(echo "$login" | sed -n 's/.*"id":"\([^"]*\)".*/\1/p')
[ -n "$sid" ] || { echo "FAIL: login failed: $login"; exit 1; }
me=$(curl -fsS --max-time 10 -H "X-Metabase-Session: $sid" "http://127.0.0.1:$port/api/user/current")
echo "$me" | grep -q '"email":"smoke@example.com"' || { echo "FAIL: /api/user/current: $me"; exit 1; }
echo "✓ admin created, logged in, read back from H2 in /metabase-data"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All metabase tests passed!"
