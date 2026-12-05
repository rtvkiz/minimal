#!/bin/bash
# Smoke test for minimal-toxiproxy (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing toxiproxy versions..."
v=$(docker run --rm "$IMAGE" -version 2>&1)
echo "$v" | grep -qE '2\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected server -version: $v"; exit 1; }
cv=$(docker run --rm --entrypoint /toxiproxy-cli "$IMAGE" --version 2>&1)
echo "$cv" | grep -qE '2\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected /toxiproxy-cli --version: $cv"; exit 1; }
echo "✓ server $(echo "$v" | grep -oE '2\.[0-9]+\.[0-9]+' | head -1), cli via /toxiproxy-cli"

echo "Starting toxiproxy-server..."
cid=$(docker run -d -p 127.0.0.1:18474:8474 -p 127.0.0.1:20000:20000 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 30); do
  if curl -fsS --max-time 3 http://127.0.0.1:18474/version >/dev/null 2>&1; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 0.5
done
[ "$ok" = 1 ] || { echo "FAIL: API never answered"; docker logs "$cid" 2>&1 | tail -20; exit 1; }

echo "Creating a proxy in front of the API itself and routing through it..."
curl -fsS --max-time 5 -X POST http://127.0.0.1:18474/proxies \
  -d '{"name":"self","listen":"0.0.0.0:20000","upstream":"127.0.0.1:8474"}' >/dev/null
through=$(curl -fsS --max-time 5 http://127.0.0.1:20000/version)
echo "$through" | grep -qE '2\.[0-9]+\.[0-9]+' || { echo "FAIL: request through the proxy: $through"; exit 1; }
echo "✓ traffic flows through the proxy"

echo "Adding a 1500 ms latency toxic with toxiproxy-cli (docker exec, no shell)..."
docker exec "$cid" /toxiproxy-cli toxic add -t latency -a latency=1500 self >/dev/null
start=$(date +%s%N)
curl -fsS --max-time 10 http://127.0.0.1:20000/version >/dev/null
ms=$(( ($(date +%s%N) - start) / 1000000 ))
[ "$ms" -ge 1400 ] || { echo "FAIL: latency toxic not applied (${ms} ms)"; exit 1; }
list=$(docker exec "$cid" /toxiproxy-cli list 2>&1)
echo "$list" | grep -q 'self' || { echo "FAIL: cli list: $list"; exit 1; }
echo "✓ latency toxic applied (${ms} ms); cli lists the proxy"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All toxiproxy tests passed!"
