#!/bin/bash
set -euo pipefail

echo "Testing Redis starts..."
docker run -d --name redis-test "$IMAGE"
sleep 2

if docker ps | grep -q redis-test; then
  echo "Redis is running"
  docker logs redis-test
  docker stop redis-test && docker rm redis-test
else
  echo "Redis failed to start, checking logs..."
  docker logs redis-test 2>&1 || true
  docker rm redis-test 2>/dev/null || true
  exit 1
fi

echo "Testing Redis CLI..."
docker network create redis-test-net 2>/dev/null || true
docker run -d --network redis-test-net --name redis-cli-test "$IMAGE"
sleep 2
docker run --rm --network redis-test-net --entrypoint /usr/bin/redis-cli "$IMAGE" -h redis-cli-test PING
docker stop redis-cli-test && docker rm redis-cli-test
docker network rm redis-test-net 2>/dev/null || true

# The site's /compare/bitnami/redis-sentinel/ and /compare/bitnami/redis-cluster/
# pages say this image replaces those Bitnami images with no extra binaries:
# Sentinel is `redis-server --sentinel`, cluster mode is `--cluster-enabled yes`
# plus `redis-cli --cluster create`. Both are asserted here so the pages cannot
# outlive a build that drops either mode.
ip_of() { docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"; }
cleanup_modes() {
  docker rm -f redis-sm redis-ss redis-c1 redis-c2 redis-c3 >/dev/null 2>&1 || true
  docker network rm redis-mode-net >/dev/null 2>&1 || true
  [ -n "${SENTINEL_DIR:-}" ] && rm -rf "$SENTINEL_DIR"
}
trap cleanup_modes EXIT
docker network create redis-mode-net >/dev/null

echo "Testing Sentinel mode..."
docker run -d --network redis-mode-net --name redis-sm "$IMAGE" --protected-mode no >/dev/null
sleep 1
SENTINEL_DIR=$(mktemp -d)
# Sentinel rewrites its own config file, so it must be writable by the image's UID.
printf 'port 26379\nsentinel monitor mymaster %s 6379 1\n' "$(ip_of redis-sm)" > "$SENTINEL_DIR/sentinel.conf"
chmod 777 "$SENTINEL_DIR"; chmod 666 "$SENTINEL_DIR/sentinel.conf"
docker run -d --network redis-mode-net --name redis-ss -v "$SENTINEL_DIR:/conf" "$IMAGE" /conf/sentinel.conf --sentinel >/dev/null
ok=""
for _ in $(seq 1 15); do
  if docker run --rm --network redis-mode-net --entrypoint /usr/bin/redis-cli "$IMAGE" -h redis-ss -p 26379 info sentinel 2>/dev/null \
       | grep -q 'name=mymaster,status=ok'; then ok=1; break; fi
  sleep 1
done
if [ -z "$ok" ]; then echo "FAIL: sentinel never reported mymaster status=ok"; docker logs redis-ss 2>&1 | tail -20; exit 1; fi
echo "Sentinel is monitoring the master"

echo "Testing cluster mode..."
# Redis 8.12+ refuses to start a cluster node with an unauthenticated cluster bus
# unless told the port is trusted (or tls-cluster is on).
for n in 1 2 3; do
  docker run -d --network redis-mode-net --name "redis-c$n" "$IMAGE" \
    --cluster-enabled yes --cluster-bus-port-protected-mode no --protected-mode no \
    --cluster-config-file /tmp/nodes.conf --dir /tmp >/dev/null
done
sleep 2
docker run --rm --network redis-mode-net --entrypoint /usr/bin/redis-cli "$IMAGE" \
  --cluster create "$(ip_of redis-c1):6379" "$(ip_of redis-c2):6379" "$(ip_of redis-c3):6379" --cluster-yes >/dev/null
ok=""
for _ in $(seq 1 20); do
  if docker run --rm --network redis-mode-net --entrypoint /usr/bin/redis-cli "$IMAGE" -h redis-c1 cluster info 2>/dev/null \
       | grep -q 'cluster_state:ok'; then ok=1; break; fi
  sleep 1
done
if [ -z "$ok" ]; then echo "FAIL: cluster never reached cluster_state:ok"; docker logs redis-c1 2>&1 | tail -20; exit 1; fi
docker run --rm --network redis-mode-net --entrypoint /usr/bin/redis-cli "$IMAGE" -c -h redis-c1 set mode-test ok >/dev/null
got=$(docker run --rm --network redis-mode-net --entrypoint /usr/bin/redis-cli "$IMAGE" -c -h redis-c2 get mode-test)
[ "$got" = "ok" ] || { echo "FAIL: cross-node read returned '$got'"; exit 1; }
echo "Cluster formed and serves cross-node reads"
