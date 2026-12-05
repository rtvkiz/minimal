#!/bin/bash
# Smoke test for minimal-k6 (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing k6 version..."
v=$(docker run --rm "$IMAGE" version 2>&1)
echo "$v" | grep -qE 'k6 v2\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected version: $v"; exit 1; }
echo "✓ $(echo "$v" | head -1)"

net="k6-test-$$"
cleanup() { docker rm -f "$net-srv" >/dev/null 2>&1 || true; docker network rm "$net" >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "Testing a scripted run from stdin (checks + thresholds, no network)..."
out=$(docker run -i --rm --network none "$IMAGE" run --quiet --iterations 5 - 2>&1 <<'JS'
import { check } from 'k6';
import { Counter } from 'k6/metrics';
const runs = new Counter('smoke_runs');
export const options = { thresholds: { checks: ['rate==1.0'] } };
export default function () {
  runs.add(1);
  check(JSON.parse('{"ok":true}'), { 'json parsed': (o) => o.ok === true });
}
JS
) || { echo "FAIL: k6 run: $out"; exit 1; }
echo "$out" | grep -q 'json parsed' || { echo "FAIL: check missing from summary: $out"; exit 1; }
echo "$out" | grep -qE 'smoke_runs[^0-9]*5' || { echo "FAIL: custom counter: $out"; exit 1; }
echo "✓ 5 iterations, checks and custom metric reported"

echo "Testing HTTP load against a local server..."
docker network create --internal "$net" >/dev/null
docker run -d --name "$net-srv" --network "$net" busybox:stable sh -c 'mkdir -p /www && echo ok > /www/index.html && httpd -f -p 8080 -h /www' >/dev/null
out=$(docker run -i --rm --network "$net" -e TARGET="http://$net-srv:8080/" "$IMAGE" run --quiet --vus 2 --iterations 10 - 2>&1 <<'JS'
import http from 'k6/http';
import { check, sleep } from 'k6';
export const options = { thresholds: { http_req_failed: ['rate==0'] } };
export default function () {
  let r;
  for (let i = 0; i < 20; i++) { r = http.get(__ENV.TARGET); if (r.status === 200) break; sleep(0.25); }
  check(r, { 'status 200': (x) => x.status === 200 });
}
JS
) || { echo "FAIL: HTTP run: $out"; exit 1; }
echo "$out" | grep -q 'status 200' || { echo "FAIL: HTTP check: $out"; exit 1; }
echo "✓ HTTP requests from 2 VUs succeeded"

echo "Testing a failing threshold exits non-zero..."
if docker run -i --rm --network none "$IMAGE" run --quiet --iterations 1 - >/dev/null 2>&1 <<'JS'
import { check } from 'k6';
export const options = { thresholds: { checks: ['rate==1.0'] } };
export default function () { check(1, { 'fails': (x) => x === 2 }); }
JS
then echo "FAIL: crossed threshold did not fail the run"; exit 1; fi
echo "✓ threshold breach fails the run"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All k6 tests passed!"
