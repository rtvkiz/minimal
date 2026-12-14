#!/bin/bash
# Smoke test for minimal-locust (prod).
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

net="minimal-locust-smoke-$$"
work=$(mktemp -d)
cleanup() {
  docker rm -f "$net-web" "$net-worker" >/dev/null 2>&1 || true
  docker network rm "$net" >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

echo "Testing locust version (expect $EXPECTED)..."
v=$(docker run --rm --network none "$IMAGE" --version 2>&1)
echo "$v" | grep -q "^locust $EXPECTED " || { echo "FAIL: unexpected version: $v"; exit 1; }

# Readable by uid 65532 (mktemp is 0700/0600).
chmod 0755 "$work"
cat > "$work/locustfile.py" <<'PY'
from locust import HttpUser, task, constant

class Smoke(HttpUser):
    wait_time = constant(0.1)

    @task
    def index(self):
        self.client.get("/")
PY
chmod 0644 "$work/locustfile.py"

docker network create "$net" >/dev/null

echo "Testing the web UI serves (the target for the load run below)..."
docker run -d --name "$net-web" --network "$net" -v "$work:/mnt/locust:ro" \
  "$IMAGE" -f /mnt/locust/locustfile.py --host http://127.0.0.1:8089 >/dev/null
ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$net-web")
ui=""
for _ in $(seq 1 30); do
  ui=$(curl -fsS "http://$ip:8089/" 2>/dev/null) && break
  sleep 1
done
echo "$ui" | grep -qi "<title>Locust" || { docker logs "$net-web"; echo "FAIL: web UI did not serve: $ui"; exit 1; }

echo "Testing a distributed headless run (master + worker over :5557)..."
docker run -d --name "$net-worker" --network "$net" -v "$work:/mnt/locust:ro" \
  "$IMAGE" -f /mnt/locust/locustfile.py --worker --master-host "$net-master" >/dev/null
# --json prints the final per-endpoint stats on stdout; logs go to stderr.
errlog=$(mktemp)
set +e
run=$(docker run --rm --name "$net-master" --network "$net" -v "$work:/mnt/locust:ro" \
  "$IMAGE" -f /mnt/locust/locustfile.py --master --headless --expect-workers 1 \
  -u 2 -r 2 -t 5s --host "http://$net-web:8089" --json 2>"$errlog")
rc=$?
set -e
logs=$(cat "$errlog"); rm -f "$errlog"
[ "$rc" -eq 0 ] || { echo "FAIL: headless run exited $rc: $logs"; docker logs "$net-worker" 2>&1 | tail -20; exit 1; }
# Require real traffic and no errors.
stats=$(echo "$run" | python3 -c '
import json, sys
data = json.load(sys.stdin)
print(sum(e["num_requests"] for e in data), sum(e["num_failures"] for e in data))') \
  || { echo "FAIL: no JSON stats: $run $logs"; exit 1; }
read -r reqs fails <<<"$stats"
[ "$reqs" -gt 0 ] && [ "$fails" -eq 0 ] || { echo "FAIL: requests=$reqs failures=$fails: $logs"; exit 1; }
echo "  $reqs requests, $fails failures"

if echo "$logs" | grep -q "Traceback"; then echo "FAIL: traceback during run: $logs"; exit 1; fi

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found"; exit 1; } || echo "No shell (as expected)"

echo "All locust tests passed!"
