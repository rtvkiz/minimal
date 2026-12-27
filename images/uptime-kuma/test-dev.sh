#!/bin/bash
# Smoke test for minimal-uptime-kuma-dev.
# Same boot check as prod, PLUS: bash, apk, npm, sqlite3 and a C compiler.
set -eu
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

echo "Testing uptime-kuma version (expect $EXPECTED)..."
v=$(docker run --rm --network none --entrypoint /usr/bin/node "$IMAGE" -p "require('/usr/lib/uptime-kuma/package.json').version" 2>&1)
[ "$v" = "$EXPECTED" ] || { echo "FAIL: unexpected uptime-kuma version: $v"; exit 1; }

echo "Testing uptime-kuma boots and answers its API..."
vol="minimal-uptime-kuma-dev-smoke-$$"
docker volume create "$vol" >/dev/null
cid=$(docker run -d -e UPTIME_KUMA_DB_TYPE=sqlite -v "$vol:/app/data" "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; docker volume rm -f "$vol" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 120); do
  if docker exec "$cid" curl -sf http://127.0.0.1:3001/api/entry-page >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: uptime-kuma did not answer on :3001"; docker logs "$cid" 2>&1 | tail -40; exit 1; }

echo "Verifying bash, apk, npm, sqlite3 and cc present (dev only)..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c \
  'bash --version | head -1; apk --version; npm --version; sqlite3 --version; cc --version | head -1' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }

echo "All uptime-kuma-dev tests passed!"
