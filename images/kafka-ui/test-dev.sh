#!/bin/bash
# Smoke test for minimal-kafka-ui-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

echo "Testing kafka-ui boots and answers its health check from inside the container..."
out=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c '
  java --add-opens java.rmi/javax.rmi.ssl=ALL-UNNAMED -jar /usr/share/kafka-ui/kafka-ui.jar >/tmp/log 2>&1 &
  for i in $(seq 1 120); do curl -fsS http://127.0.0.1:8080/actuator/health 2>/dev/null && exit 0; sleep 1; done
  tail -30 /tmp/log; exit 1' 2>&1) || { echo "FAIL: dev kafka-ui: $out"; exit 1; }
echo "$out" | grep -q '"status":"UP"' || { echo "FAIL: dev health: $out"; exit 1; }

echo "Testing bash, apk and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All kafka-ui-dev tests passed!"
