#!/bin/bash
# Smoke test for minimal-kafka-ui (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
port=18082

# Offline by design: the cluster points at a port nothing listens on, so the UI
# must boot, load the env-driven cluster config and report it offline — which
# exercises config binding, the REST API and the bundled frontend with no broker.
echo "Starting kafka-ui with an env-configured (unreachable) cluster..."
cid=$(docker run -d -p 127.0.0.1:$port:8080 \
  -e KAFKA_CLUSTERS_0_NAME=smoke -e KAFKA_CLUSTERS_0_BOOTSTRAPSERVERS=127.0.0.1:9 \
  "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 120); do
  if curl -fsS --max-time 3 "http://127.0.0.1:$port/actuator/health" >/dev/null 2>&1; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /actuator/health never answered"; docker logs "$cid" 2>&1 | tail -40; exit 1; }
health=$(curl -fsS --max-time 5 "http://127.0.0.1:$port/actuator/health")
echo "$health" | grep -q '"status":"UP"' || { echo "FAIL: health: $health"; exit 1; }
echo "✓ kafka-ui up: $health"

echo "Testing version..."
info=$(curl -fsS --max-time 5 "http://127.0.0.1:$port/actuator/info")
echo "$info" | grep -qE "\"version\":\"v?$EXPECTED\"" || { echo "FAIL: /actuator/info does not report $EXPECTED: $info"; exit 1; }
echo "✓ version $EXPECTED"

echo "Testing the env-configured cluster through the API..."
# The broker is unreachable, so the status is INITIALIZING until the Kafka
# client gives up and OFFLINE after; either proves the env config was bound.
clusters=$(curl -fsS --max-time 5 "http://127.0.0.1:$port/api/clusters")
echo "$clusters" | grep -q '"name":"smoke"' || { echo "FAIL: cluster not configured: $clusters"; exit 1; }
echo "$clusters" | grep -qE '"status":"(INITIALIZING|OFFLINE)"' || { echo "FAIL: unexpected cluster status: $clusters"; exit 1; }
echo "✓ cluster 'smoke' loaded from env"

echo "Testing the bundled frontend..."
page=$(curl -fsS --max-time 5 "http://127.0.0.1:$port/")
echo "$page" | grep -qi '<div id="root"' || { echo "FAIL: UI index not served: $(echo "$page" | head -c 300)"; exit 1; }
echo "✓ UI served"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All kafka-ui tests passed!"
