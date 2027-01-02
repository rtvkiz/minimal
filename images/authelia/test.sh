#!/bin/bash
# Smoke test for minimal-authelia (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing authelia version..."
ver=$(docker run --rm "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'authelia version v[0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

echo "Testing password hashing (argon2id)..."
pw=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
digest=$(docker run --rm "$IMAGE" crypto hash generate argon2 --password "$pw" 2>&1 \
  | sed -n 's/^Digest: //p')
echo "$digest" | grep -q '^\$argon2id\$' || { echo "FAIL: no argon2id digest: $digest"; exit 1; }

# Minimal offline config: file users, SQLite storage, filesystem notifier.
cfg=$(mktemp -d)
chmod 0777 "$cfg"   # the container writes db.sqlite3 + notification.txt as uid 65532
cid=""
trap '[ -n "$cid" ] && docker rm -f "$cid" >/dev/null 2>&1; rm -rf "$cfg"' EXIT
k1=$(head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 64)
k2=$(head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 64)
k3=$(head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 64)
cat > "$cfg/configuration.yml" <<YAML
server:
  address: 'tcp://0.0.0.0:9091'
log:
  level: info
identity_validation:
  reset_password:
    jwt_secret: '$k1'
authentication_backend:
  file:
    path: /config/users.yml
access_control:
  default_policy: one_factor
session:
  secret: '$k2'
  cookies:
    - domain: 'example.com'
      authelia_url: 'https://auth.example.com'
storage:
  encryption_key: '$k3'
  local:
    path: /config/db.sqlite3
notifier:
  filesystem:
    filename: /config/notification.txt
YAML
cat > "$cfg/users.yml" <<YAML
users:
  smoke:
    displayname: 'Smoke Test'
    password: '$digest'
    email: smoke@example.com
YAML
chmod 0644 "$cfg"/*.yml

echo "Testing validate-config..."
out=$(docker run --rm -v "$cfg:/config" "$IMAGE" validate-config 2>&1) \
  || { echo "FAIL: validate-config: $out"; exit 1; }
echo "✓ configuration valid"

echo "Testing the server boots and serves the portal + API (offline)..."
cid=$(docker run -d -p 19091:9091 -v "$cfg:/config" "$IMAGE")
B=http://127.0.0.1:19091
H=(-H 'Host: auth.example.com' -H 'X-Forwarded-Proto: https')
ok=0
for _ in $(seq 1 45); do
  if curl -fsS --max-time 3 "$B/api/health" 2>/dev/null | grep -q '"OK"'; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /api/health never OK"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ /api/health OK"

# The portal is go:embed'ed public_html: index.html and the JS it references.
index=$(curl -fsS "${H[@]}" "$B/")
js=$(echo "$index" | grep -oE 'src="[^"]*static/js/[^"]+\.js"' | head -1 | sed 's/^src="\.\{0,1\}//; s/"$//')
[ -n "$js" ] || { echo "FAIL: portal index.html references no static/js bundle"; echo "$index" | head -20; exit 1; }
curl -fsS -o /dev/null "${H[@]}" "$B/${js#/}" || { echo "FAIL: portal asset $js not served"; exit 1; }
echo "✓ embedded portal served ($js)"

# First-factor login against the file backend, session stored in SQLite.
resp=$(curl -sS "${H[@]}" -H 'Content-Type: application/json' -X POST "$B/api/firstfactor" \
  -d "{\"username\":\"smoke\",\"password\":\"$pw\"}")
echo "$resp" | grep -q '"status":"OK"' || { echo "FAIL: first factor login: $resp"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
bad=$(curl -sS "${H[@]}" -H 'Content-Type: application/json' -X POST "$B/api/firstfactor" \
  -d '{"username":"smoke","password":"wrong-password"}')
echo "$bad" | grep -q '"status":"KO"' || { echo "FAIL: a wrong password was not rejected: $bad"; exit 1; }
echo "✓ first-factor login (and rejection of a wrong password)"
[ -s "$cfg/db.sqlite3" ] || { echo "FAIL: SQLite storage not created"; exit 1; }
echo "✓ SQLite storage written as nonroot"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All authelia tests passed!"
