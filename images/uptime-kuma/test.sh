#!/bin/bash
# Smoke test for minimal-uptime-kuma (prod).
set -eu
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

echo "Testing uptime-kuma version (expect $EXPECTED)..."
v=$(docker run --rm --network none --entrypoint /usr/bin/node "$IMAGE" -p "require('/usr/lib/uptime-kuma/package.json').version" 2>&1)
[ "$v" = "$EXPECTED" ] || { echo "FAIL: unexpected uptime-kuma version: $v"; exit 1; }

echo "Testing the runtime Node satisfies Uptime Kuma's engines.node..."
e=$(docker run --rm --network none --entrypoint /usr/bin/node "$IMAGE" -e "
  const semver = require('/usr/lib/uptime-kuma/node_modules/semver');
  const range = require('/usr/lib/uptime-kuma/package.json').engines.node;
  const ok = semver.satisfies(process.versions.node, range);
  console.log((ok ? 'ok' : 'UNSUPPORTED') + ' node ' + process.versions.node + ' vs ' + range);
  process.exit(ok ? 0 : 1);" 2>&1) || { echo "FAIL: $e"; exit 1; }
echo "  $e"

echo "Testing the native SQLite driver loads..."
s=$(docker run --rm --network none --entrypoint /usr/bin/node "$IMAGE" -e "
  const s = require('/usr/lib/uptime-kuma/node_modules/@louislam/sqlite3');
  new s.Database(':memory:').get('select sqlite_version() as v', (e, r) => {
    if (e) { console.log(e.message); process.exit(1); }
    console.log('sqlite ' + r.v); });" 2>&1) || { echo "FAIL: sqlite3: $s"; exit 1; }
echo "  $s"

echo "Testing the MongoDB monitor loads its driver (pinned past 4.x, see melange.yaml)..."
m=$(docker run --rm --network none --entrypoint /usr/bin/node "$IMAGE" -e "
  const v = require('/usr/lib/uptime-kuma/node_modules/mongodb/package.json').version;
  require('/usr/lib/uptime-kuma/server/monitor-types/mongodb.js');
  console.log('mongodb ' + v); process.exit(parseInt(v) >= 7 ? 0 : 1);" 2>&1) \
  || { echo "FAIL: mongodb driver: $m"; exit 1; }
echo "  $m"

echo "Testing ping (the ping monitor runs /bin/ping) works as non-root..."
p=$(docker run --rm --network none --entrypoint /bin/ping "$IMAGE" -c 1 -W 2 127.0.0.1 2>&1) \
  || { echo "FAIL: ping: $p"; exit 1; }

echo "Testing uptime-kuma boots on SQLite in a fresh data volume and serves HTTP..."
# A fresh named volume exercises database setup and the knex migrations.
vol="minimal-uptime-kuma-smoke-$$"
docker volume create "$vol" >/dev/null
port=13001
cid=$(docker run -d -p "127.0.0.1:${port}:3001" -e UPTIME_KUMA_DB_TYPE=sqlite \
        -v "$vol:/app/data" "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; docker volume rm -f "$vol" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 120); do
  if curl -sf "http://127.0.0.1:${port}/api/entry-page" >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: uptime-kuma did not answer on :3001"; docker logs "$cid" 2>&1 | tail -40; exit 1; }

entry=$(curl -sf "http://127.0.0.1:${port}/api/entry-page")
echo "$entry" | grep -q '"type"' || { echo "FAIL: entry-page API: $entry"; exit 1; }
# / redirects to /dashboard, which serves the pre-built frontend (dist/).
home=$(curl -sfL "http://127.0.0.1:${port}/")
echo "$home" | grep -q '<title>Uptime Kuma</title>' || { echo "FAIL: frontend (dist/) not served"; exit 1; }
echo "$home" | grep -q 'id="app"' || { echo "FAIL: frontend app root missing"; exit 1; }

echo "Testing the bundled healthcheck succeeds..."
h=$(docker exec "$cid" /usr/bin/node extra/healthcheck.js 2>&1) || { echo "FAIL: healthcheck: $h"; exit 1; }

echo "Testing the SQLite database was created in the data volume..."
db=$(docker exec "$cid" /usr/bin/node -e "
  const fs = require('fs');
  const ok = fs.existsSync('/app/data/kuma.db') && fs.existsSync('/app/data/db-config.json');
  console.log('kuma.db+db-config.json=' + ok); process.exit(ok ? 0 : 1);" 2>&1) \
  || { echo "FAIL: data volume: $db"; exit 1; }
echo "  $db"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found"; exit 1; } || echo "No shell (as expected)"

echo "All uptime-kuma tests passed!"
