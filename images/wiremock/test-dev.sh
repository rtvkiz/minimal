#!/bin/bash
# Smoke test for minimal-wiremock-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing WireMock boots and serves a stub from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  java -cp /usr/share/wiremock/wiremock-standalone.jar wiremock.Run --port 8080 >/tmp/log 2>&1 &
  for i in $(seq 1 60); do curl -fsS http://127.0.0.1:8080/__admin/health >/dev/null 2>&1 && break; sleep 1; done
  curl -fsS -X POST -d "{\"request\":{\"url\":\"/dev\"},\"response\":{\"body\":\"dev-ok\"}}" http://127.0.0.1:8080/__admin/mappings >/dev/null
  curl -fsS http://127.0.0.1:8080/dev' 2>&1) || { echo "FAIL: dev WireMock: $out"; exit 1; }
[ "$out" = "dev-ok" ] || { echo "FAIL: dev stub returned: $out"; exit 1; }

echo "Testing bash, apk and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All wiremock-dev tests passed!"
