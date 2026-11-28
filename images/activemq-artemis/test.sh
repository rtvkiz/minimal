#!/bin/bash
# Smoke test for minimal-activemq-artemis (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing activemq-artemis version..."
ver=$(docker run --rm "$IMAGE" version 2>&1 || true)
echo "$ver" | grep -qE 'Artemis[^0-9]*[0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected version output: $ver"; exit 1; }

echo "Testing activemq-artemis round-trips messages (offline)..."
cid=$(docker run -d -p 18161:8161 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 120); do
  if curl -fsS --max-time 3 http://127.0.0.1:18161/ >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: artemis web console did not answer http://127.0.0.1:18161/"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
up=0
for _ in $(seq 1 60); do
  if docker logs "$cid" 2>&1 | grep -q 'AMQ221007'; then up=1; break; fi
  sleep 1
done
[ "$up" = 1 ] || { echo "FAIL: broker never logged AMQ221007 (server now live)"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
echo "✓ broker live"
prod=$(docker run --rm --network "container:$cid" --entrypoint /usr/lib/jvm/java-25-openjdk/bin/java "$IMAGE" \
  -classpath /usr/share/artemis/lib/artemis-boot.jar -Dartemis.home=/usr/share/artemis org.apache.activemq.artemis.boot.Artemis \
  producer --url tcp://127.0.0.1:61616 --user artemis --password artemis \
  --destination queue://minimal.smoke --message-count 5 2>&1 || true)
echo "$prod" | grep -qiE 'Produced: 5 messages' || { echo "FAIL: producer output: $prod"; exit 1; }
cons=$(docker run --rm --network "container:$cid" --entrypoint /usr/lib/jvm/java-25-openjdk/bin/java "$IMAGE" \
  -classpath /usr/share/artemis/lib/artemis-boot.jar -Dartemis.home=/usr/share/artemis org.apache.activemq.artemis.boot.Artemis \
  consumer --url tcp://127.0.0.1:61616 --user artemis --password artemis \
  --destination queue://minimal.smoke --message-count 5 --receive-timeout 20000 2>&1 || true)
echo "$cons" | grep -qiE 'Consumed: 5 messages' || { echo "FAIL: consumer output: $cons"; exit 1; }
echo "✓ 5 messages produced and consumed over the core protocol"
bad=$(docker run --rm --network "container:$cid" --entrypoint /usr/lib/jvm/java-25-openjdk/bin/java "$IMAGE" \
  -classpath /usr/share/artemis/lib/artemis-boot.jar -Dartemis.home=/usr/share/artemis org.apache.activemq.artemis.boot.Artemis \
  producer --url tcp://127.0.0.1:61616 --user nobody --password wrong \
  --destination queue://minimal.smoke --message-count 1 2>&1 || true)
echo "$bad" | grep -qiE 'AMQ229031|security|authenticat' || { echo "FAIL: bad credentials were not rejected: $bad"; exit 1; }
echo "✓ login required (bad credentials rejected)"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All activemq-artemis tests passed!"
