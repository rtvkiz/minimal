#!/bin/bash
# Smoke test for minimal-ryuk (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

session="minimal-ryuk-smoke-$$"
victim=""
cleanup() {
  docker rm -f "$session-ryuk" >/dev/null 2>&1 || true
  [ -n "$victim" ] && docker rm -f "$victim" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Starting ryuk with the Docker socket, as Testcontainers does..."
docker run -d --name "$session-ryuk" -p 127.0.0.1:18085:8080 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -e RYUK_CONNECTION_TIMEOUT=60s -e RYUK_RECONNECTION_TIMEOUT=2s -e RYUK_VERBOSE=true \
  "$IMAGE" >/dev/null

echo "Starting a container labelled for this session..."
victim=$(docker run -d --label "org.testcontainers.session-id=$session" busybox:stable sleep 300)

echo "Registering the session filter over ryuk's TCP protocol..."
ack=""
for _ in $(seq 1 30); do
  ack=$(timeout 5 bash -c "exec 3<>/dev/tcp/127.0.0.1/18085; printf 'label=org.testcontainers.session-id=$session\n' >&3; IFS= read -r l <&3; printf '%s' \"\$l\"" 2>/dev/null || true)
  [ "$ack" = "ACK" ] && break
  sleep 0.5
done
[ "$ack" = "ACK" ] || { echo "FAIL: ryuk did not ACK the filter (got '$ack')"; docker logs "$session-ryuk" 2>&1 | tail -20; exit 1; }
echo "✓ filter ACKed"

echo "Waiting for ryuk to reap the labelled container after disconnect..."
gone=0
for _ in $(seq 1 60); do
  if ! docker inspect "$victim" >/dev/null 2>&1; then gone=1; break; fi
  sleep 1
done
[ "$gone" = 1 ] || { echo "FAIL: labelled container was not removed"; docker logs "$session-ryuk" 2>&1 | tail -20; exit 1; }
victim=""
echo "✓ labelled container reaped through the Docker API"

echo "Verifying runs as root (declared prod-root exception: the Docker socket is root-owned)..."
u=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
case "$u" in ""|0|root|0:0) ;; *) echo "FAIL: expected root, got '$u'"; exit 1;; esac

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All ryuk tests passed!"
