#!/bin/bash
# Smoke test for minimal-mockserver-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing MockServer boots and serves an expectation from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  java -cp /usr/share/mockserver/mockserver.jar org.mockserver.cli.Main -serverPort 1080 >/tmp/log 2>&1 &
  for i in $(seq 1 90); do curl -fsS -X PUT http://127.0.0.1:1080/mockserver/status >/dev/null 2>&1 && break; sleep 1; done
  curl -fsS -X PUT -d "{\"httpRequest\":{\"path\":\"/dev\"},\"httpResponse\":{\"body\":\"dev-ok\"}}" http://127.0.0.1:1080/mockserver/expectation >/dev/null
  curl -fsS http://127.0.0.1:1080/dev' 2>&1) || { echo "FAIL: dev MockServer: $out"; exit 1; }
[ "$out" = "dev-ok" ] || { echo "FAIL: dev expectation returned: $out"; exit 1; }

echo "Testing bash, apk and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All mockserver-dev tests passed!"
