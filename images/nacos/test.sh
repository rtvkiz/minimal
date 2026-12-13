#!/bin/bash
# Smoke test for minimal-nacos (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
api=18849; console=18081
B="http://127.0.0.1:$api/nacos"
# Generated per run: literal secrets in a test trip secret scanners.
token=$(openssl rand -base64 32)
pass="Sm0ke-$(openssl rand -hex 12)"

echo "Starting Nacos (standalone, embedded storage, auth on)..."
cid=$(docker run -d -p 127.0.0.1:$api:8848 -p 127.0.0.1:$console:8080 \
  -e NACOS_AUTH_TOKEN="$token" -e NACOS_AUTH_IDENTITY_KEY=smoke-key -e NACOS_AUTH_IDENTITY_VALUE=smoke-value \
  "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 180); do
  r=$(curl -fsS --max-time 3 "$B/v3/admin/core/state/readiness" 2>/dev/null || true)
  if echo "$r" | grep -q '"data":"ok"'; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: server API never became ready"; docker logs "$cid" 2>&1 | grep -E 'ERROR|Caused by' | tail -10; exit 1; }
logs=$(docker logs "$cid" 2>&1)
echo "$logs" | grep -q 'Nacos started successfully in stand alone mode with embedded storage' \
  || { echo "FAIL: not standalone with embedded storage"; exit 1; }
# The console starts a moment after the server API.
c=""
for _ in $(seq 1 60); do
  c=$(curl -fsS --max-time 3 "http://127.0.0.1:$console/v3/console/health/readiness" 2>/dev/null || true)
  echo "$c" | grep -q '"data":"ok"' && break
  sleep 1
done
echo "$c" | grep -q '"data":"ok"' || { echo "FAIL: console not ready: $c"; exit 1; }
state=$(curl -fsS --max-time 5 "$B/v3/admin/core/state")
echo "$state" | grep -q "\"version\":\"$EXPECTED\"" || { echo "FAIL: state does not report $EXPECTED"; exit 1; }
echo "✓ Nacos $EXPECTED ready (server API :8848, console :8080)"

echo "Testing auth is enforced, and the env-provided token key signs logins..."
anon=$(curl -s --max-time 5 -o /dev/null -w '%{http_code}' "$B/v3/admin/cs/config?dataId=x&groupName=DEFAULT_GROUP")
[ "$anon" = 401 ] || [ "$anon" = 403 ] || { echo "FAIL: anonymous admin call returned $anon"; exit 1; }
init=$(curl -fsS --max-time 10 -X POST "$B/v3/auth/user/admin" -d "password=$pass")
echo "$init" | grep -q '"username":"nacos"' || { echo "FAIL: admin init: $init"; exit 1; }
tk=""
# The new admin user is visible to login a moment after it is created.
for _ in $(seq 1 20); do
  tk=$(curl -fsS --max-time 10 -X POST "$B/v3/auth/user/login" -d "username=nacos&password=$pass" 2>/dev/null \
    | sed -n 's/.*"accessToken":"\([^"]*\)".*/\1/p')
  [ -n "$tk" ] && break
  sleep 1
done
[ -n "$tk" ] || { echo "FAIL: login never returned a token"; exit 1; }
echo "✓ anonymous admin call refused ($anon); admin initialised and logged in"

echo "Testing config publish and read-back..."
pub=$(curl -fsS --max-time 10 -X POST -H "accessToken: $tk" "$B/v3/admin/cs/config" \
  -d 'dataId=smoke.properties&groupName=DEFAULT_GROUP&content=hello=nacos')
echo "$pub" | grep -q '"data":true' || { echo "FAIL: publish: $pub"; exit 1; }
got=""
for _ in $(seq 1 20); do
  got=$(curl -fsS --max-time 10 -H "accessToken: $tk" "$B/v3/admin/cs/config?dataId=smoke.properties&groupName=DEFAULT_GROUP" 2>/dev/null || true)
  echo "$got" | grep -q 'hello=nacos' && break
  sleep 1
done
echo "$got" | grep -q 'hello=nacos' || { echo "FAIL: config read-back: $got"; exit 1; }
echo "✓ config stored and read back"

echo "Testing service registration and discovery (persistent instance, RocksDB)..."
reg=$(curl -fsS --max-time 10 -X POST -H "accessToken: $tk" "$B/v3/admin/ns/instance" \
  -d 'serviceName=smoke-svc&ip=10.0.0.7&port=8080&ephemeral=false')
echo "$reg" | grep -q '"data":"ok"' || { echo "FAIL: register: $reg"; exit 1; }
list=""
for _ in $(seq 1 20); do
  list=$(curl -fsS --max-time 10 -H "accessToken: $tk" "$B/v3/client/ns/instance/list?serviceName=smoke-svc" 2>/dev/null || true)
  echo "$list" | grep -q '"ip":"10.0.0.7"' && break
  sleep 1
done
echo "$list" | grep -q '"ip":"10.0.0.7"' || { echo "FAIL: instance not discovered: $list"; exit 1; }
echo "✓ instance registered and discovered"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All nacos tests passed!"
