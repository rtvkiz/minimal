#!/bin/bash
# Smoke test for minimal-grafana (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

PORT=13000
pw=$(openssl rand -hex 12)
work=$(mktemp -d); chmod 0755 "$work"
# A provisioned datasource: proves the provisioning path, and the TestData
# plugin (core, frontend dist assembled by build-frontend.sh) loads.
mkdir -p "$work/datasources"
cat > "$work/datasources/testdata.yaml" <<'YAML'
apiVersion: 1
datasources:
  - name: Smoke TestData
    uid: smoke-testdata
    type: grafana-testdata-datasource
    access: proxy
YAML
chmod 0755 "$work/datasources"; chmod 0644 "$work/datasources/testdata.yaml"

echo "Testing grafana version..."
ver=$(docker run --rm "$IMAGE" -v 2>&1)
echo "$ver" | grep -qE 'Version [0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected version output: $ver"; exit 1; }
echo "✓ $ver"

echo "Testing grafana cli loads..."
cli=$(docker run --rm --entrypoint /usr/share/grafana/bin/grafana "$IMAGE" cli --help 2>&1)
echo "$cli" | grep -qi 'plugins' || { echo "FAIL: grafana cli did not load: $cli"; exit 1; }
echo "✓ grafana cli"

echo "Starting Grafana..."
cid=$(docker run -d -p 127.0.0.1:${PORT}:3000 \
  -e GF_SECURITY_ADMIN_PASSWORD="$pw" \
  -v "$work/datasources:/etc/grafana/provisioning/datasources:ro" \
  "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
ok=0
for _ in $(seq 1 90); do
  h=$(curl -fsS --max-time 3 "http://127.0.0.1:${PORT}/api/health" 2>/dev/null || true)
  if echo "$h" | grep -q '"database": *"ok"'; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /api/health never reported database ok"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
echo "✓ /api/health: $h"

echo "Testing admin auth and the SQLite store..."
me=$(curl -fsS --max-time 5 -u "admin:$pw" "http://127.0.0.1:${PORT}/api/user")
echo "$me" | grep -q '"isGrafanaAdmin":true' || { echo "FAIL: admin login failed: $me"; exit 1; }
echo "✓ admin authenticated"

echo "Testing the provisioned datasource..."
ds=$(curl -fsS --max-time 5 -u "admin:$pw" "http://127.0.0.1:${PORT}/api/datasources/uid/smoke-testdata")
echo "$ds" | grep -q '"type":"grafana-testdata-datasource"' || { echo "FAIL: provisioned datasource missing: $ds"; exit 1; }
echo "✓ datasource provisioned"

echo "Testing a datasource query through the backend..."
q=$(curl -fsS --max-time 10 -u "admin:$pw" -H 'Content-Type: application/json' \
  -d '{"queries":[{"refId":"A","datasource":{"uid":"smoke-testdata"},"scenarioId":"csv_metric_values","stringInput":"1,2,3"}],"from":"now-1h","to":"now"}' \
  "http://127.0.0.1:${PORT}/api/ds/query")
echo "$q" | grep -q '"A"' && echo "$q" | grep -q '"values"' || { echo "FAIL: query returned no frames: $q"; exit 1; }
echo "✓ query executed"

echo "Testing dashboard create + read back..."
d=$(curl -fsS --max-time 5 -u "admin:$pw" -H 'Content-Type: application/json' \
  -d '{"dashboard":{"uid":"smoke","title":"Smoke","panels":[]},"overwrite":true}' \
  "http://127.0.0.1:${PORT}/api/dashboards/db")
echo "$d" | grep -q '"status":"success"' || { echo "FAIL: dashboard save failed: $d"; exit 1; }
d=$(curl -fsS --max-time 5 -u "admin:$pw" "http://127.0.0.1:${PORT}/api/dashboards/uid/smoke")
echo "$d" | grep -q '"title":"Smoke"' || { echo "FAIL: dashboard read-back failed: $d"; exit 1; }
echo "✓ dashboard persisted"

echo "Testing the web frontend is served..."
html=$(curl -fsS --max-time 5 "http://127.0.0.1:${PORT}/login")
echo "$html" | grep -q 'public/build/' || { echo "FAIL: login page references no frontend bundle"; exit 1; }
asset=$(echo "$html" | grep -oE 'public/build/[^"]+\.js' | head -1)
[ -n "$asset" ] || { echo "FAIL: no JS bundle in login page"; exit 1; }
code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://127.0.0.1:${PORT}/${asset}")
[ "$code" = 200 ] || { echo "FAIL: $asset returned HTTP $code"; exit 1; }
echo "✓ frontend bundle served ($asset)"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All grafana tests passed!"
