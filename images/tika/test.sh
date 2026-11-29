#!/bin/bash
# Smoke test for minimal-tika (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Starting tika-server..."
cid=$(docker run -d -p 19998:9998 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 120); do
  if curl -fsS --max-time 3 http://127.0.0.1:19998/version >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: tika-server did not answer http://127.0.0.1:19998/version"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
ver=$(curl -fsS --max-time 10 http://127.0.0.1:19998/version)
echo "$ver" | grep -qE '^Apache Tika [0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected /version: $ver"; exit 1; }
echo "✓ $ver"

echo "Testing Tika extracts text and detects types (offline)..."
txt=$(printf 'hello from minimal tika' | curl -fsS --max-time 30 -X PUT -H 'Content-Type: text/plain' -H 'Accept: text/plain' --data-binary @- http://127.0.0.1:19998/tika)
echo "$txt" | grep -q 'hello from minimal tika' || { echo "FAIL: /tika returned: $txt"; exit 1; }
echo "✓ text extracted through /tika"
html='<html><head><title>minimal smoke</title></head><body><p>parsed body</p></body></html>'
meta=$(printf '%s' "$html" | curl -fsS --max-time 30 -X PUT -H 'Accept: application/json' --data-binary @- http://127.0.0.1:19998/meta)
echo "$meta" | grep -q 'minimal smoke' || { echo "FAIL: /meta did not report the HTML title: $meta"; exit 1; }
echo "$meta" | grep -q 'text/html' || { echo "FAIL: /meta did not detect text/html: $meta"; exit 1; }
echo "✓ HTML detected and its title extracted through /meta"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All tika tests passed!"
