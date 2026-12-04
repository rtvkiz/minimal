#!/bin/bash
# Smoke test for minimal-sftpgo (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing sftpgo version..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE '^SFTPGo [0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected sftpgo --version: $v"; exit 1; }
echo "✓ $(echo "$v" | head -1)"

echo "Starting sftpgo serve with a bootstrap admin..."
# Throwaway credentials, generated per run for an ephemeral container.
pw=$(openssl rand -hex 16)
upw=$(openssl rand -hex 16)
cid=$(docker run -d -p 127.0.0.1:18080:8080 -p 127.0.0.1:12022:2022 \
  -e SFTPGO_DATA_PROVIDER__CREATE_DEFAULT_ADMIN=true \
  -e SFTPGO_DEFAULT_ADMIN_USERNAME=admin \
  -e SFTPGO_DEFAULT_ADMIN_PASSWORD="$pw" \
  "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:18080/healthz >/dev/null 2>&1; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /healthz never answered"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
echo "✓ HTTP up"

echo "Testing the SFTP listener (SSH banner, host keys generated in the config dir)..."
banner=$(timeout 5 bash -c 'exec 3<>/dev/tcp/127.0.0.1/12022; IFS= read -r l <&3; printf "%s" "$l"' 2>/dev/null || true)
echo "$banner" | grep -q '^SSH-2\.0-' || { echo "FAIL: no SSH banner on 2022: '$banner'"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ $(echo "$banner" | tr -d '\r')"

echo "Testing the web admin renders (templates + static assets resolved)..."
html=$(curl -fsS --max-time 10 http://127.0.0.1:18080/web/admin/login)
echo "$html" | grep -qi 'sftpgo' || { echo "FAIL: admin login page did not render"; exit 1; }
css=$(curl -fsS --max-time 10 -o /dev/null -w '%{http_code}' "http://127.0.0.1:18080$(echo "$html" | grep -oE '/static/[^"]+\.css' | head -1)")
[ "$css" = 200 ] || { echo "FAIL: static asset returned $css"; exit 1; }
echo "✓ web admin and static assets served"

echo "Testing the REST API: admin token, create a user, upload and read back a file..."
atok=$(curl -fsS --max-time 10 -u "admin:$pw" http://127.0.0.1:18080/api/v2/token | jq -r .access_token)
[ -n "$atok" ] && [ "$atok" != null ] || { echo "FAIL: no admin token"; exit 1; }
curl -fsS --max-time 10 -H "Authorization: Bearer $atok" -H 'Content-Type: application/json' \
  -d "{\"username\":\"smoke\",\"password\":\"$upw\",\"status\":1,\"permissions\":{\"/\":[\"*\"]}}" \
  http://127.0.0.1:18080/api/v2/users >/dev/null || { echo "FAIL: create user"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
utok=$(curl -fsS --max-time 10 -u "smoke:$upw" http://127.0.0.1:18080/api/v2/user/token | jq -r .access_token)
[ -n "$utok" ] && [ "$utok" != null ] || { echo "FAIL: no user token"; exit 1; }
printf 'hello from minimal sftpgo' > /tmp/sftpgo-smoke-$$.txt
curl -fsS --max-time 10 -H "Authorization: Bearer $utok" \
  -F "filenames=@/tmp/sftpgo-smoke-$$.txt;filename=hello.txt" \
  "http://127.0.0.1:18080/api/v2/user/files?path=%2F" >/dev/null || { rm -f /tmp/sftpgo-smoke-$$.txt; echo "FAIL: upload"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
rm -f /tmp/sftpgo-smoke-$$.txt
got=$(curl -fsS --max-time 10 -H "Authorization: Bearer $utok" "http://127.0.0.1:18080/api/v2/user/files?path=hello.txt")
[ "$got" = "hello from minimal sftpgo" ] || { echo "FAIL: read back: $got"; exit 1; }
echo "✓ user created, file stored under /srv/sftpgo/data and read back"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All sftpgo tests passed!"
