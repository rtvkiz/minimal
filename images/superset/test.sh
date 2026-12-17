#!/bin/bash
# Smoke test for minimal-superset (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
KEY="SUPERSET_SECRET_KEY=smoke-test-secret-key-0123456789abcdef"
vol="superset-smoke-$$"
cid=""
cleanup() {
  [ -n "$cid" ] && docker rm -f "$cid" >/dev/null 2>&1 || true
  docker volume rm "$vol" >/dev/null 2>&1 || true
}
trap cleanup EXIT
cli() { docker run --rm -e "$KEY" -v "$vol:/app/superset_home" --entrypoint superset "$IMAGE" "$@"; }

echo "Testing superset version (expect $EXPECTED)..."
v=$(docker run --rm --network none -e "$KEY" --entrypoint superset "$IMAGE" version 2>&1 || true)
echo "$v" | grep -q "$EXPECTED" || { echo "FAIL: unexpected version output: $v"; exit 1; }

echo "Testing it refuses the built-in SECRET_KEY..."
out=$(docker run --rm --network none --entrypoint superset "$IMAGE" version 2>&1 || true)
echo "$out" | grep -q "insecure SECRET_KEY" || { echo "FAIL: started without a secret key: $out"; exit 1; }

echo "Testing first-run setup on the SQLite metadata DB (db upgrade, create-admin, init)..."
docker volume create "$vol" >/dev/null
out=$(cli db upgrade 2>&1) || { echo "FAIL: db upgrade: $out"; exit 1; }
out=$(cli fab create-admin --username admin --firstname Smoke --lastname Test \
  --email admin@example.com --password smoke-pass-1 2>&1) || { echo "FAIL: create-admin: $out"; exit 1; }
echo "$out" | grep -q "Admin User admin created" || { echo "FAIL: create-admin: $out"; exit 1; }
out=$(cli init 2>&1) || { echo "FAIL: init: $out"; exit 1; }
echo "✓ metadata DB initialised"

echo "Testing the gunicorn server, API login and the built frontend..."
cid=$(docker run -d -e "$KEY" -v "$vol:/app/superset_home" "$IMAGE")
ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$cid")
B="http://$ip:8088"
h=""
for _ in $(seq 1 60); do
  h=$(curl -fsS --max-time 3 "$B/health" 2>/dev/null || true)
  [ "$h" = "OK" ] && break
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 2
done
[ "$h" = "OK" ] || { echo "FAIL: /health never returned OK"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
echo "✓ /health OK"
login=$(curl -fsS --max-time 30 -X POST "$B/api/v1/security/login" -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"smoke-pass-1","provider":"db","refresh":false}')
tok=$(echo "$login" | python3 -c 'import json,sys; print(json.load(sys.stdin)["access_token"])') \
  || { echo "FAIL: login returned no token: $login"; exit 1; }
dbs=$(curl -fsS --max-time 30 "$B/api/v1/database/" -H "Authorization: Bearer $tok")
echo "$dbs" | grep -q '"count":' || { echo "FAIL: authenticated API call failed: ${dbs:0:300}"; exit 1; }
echo "✓ API login and authenticated request"
page=$(curl -fsS --max-time 30 "$B/login/")
asset=$(echo "$page" | grep -oE 'src="/static/assets/[^"]+\.entry\.js"' | head -1 | sed 's/^src="//;s/"$//')
[ -n "$asset" ] && curl -fsS --max-time 30 -o /dev/null "$B$asset" \
  || { echo "FAIL: frontend bundle '$asset' not served"; exit 1; }
echo "✓ frontend bundle served ($asset)"

echo "Testing the Postgres driver is importable..."
docker run --rm --network none --entrypoint /opt/superset/bin/python "$IMAGE" \
  -c 'import psycopg2; print(psycopg2.__libpq_version__)' >/dev/null \
  || { echo "FAIL: psycopg2 does not load"; exit 1; }
echo "✓ psycopg2 loads against libpq"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All superset tests passed!"
