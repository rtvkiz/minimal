#!/bin/bash
# Smoke test for minimal-mockserver (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
port=18083

echo "Testing the JRE carries the CVE-2026-114938 fix (>= 25.0.5.1)..."
jv=$(docker run --rm --entrypoint /usr/lib/jvm/java-25-openjdk/bin/java "$IMAGE" -XshowSettings:properties -version 2>&1)
rt=$(echo "$jv" | sed -n 's/^ *java\.runtime\.version = \([0-9.]*\).*/\1/p')
[ -n "$rt" ] || { echo "FAIL: could not read java.runtime.version: $jv"; exit 1; }
[ "$(printf '%s\n25.0.5.1\n' "$rt" | sort -V | head -1)" = "25.0.5.1" ] \
  || { echo "FAIL: JRE $rt predates the CVE-2026-114938 fix"; exit 1; }
echo "✓ JRE $rt"

# /config is upstream's contract: mockserver.properties there is read at startup.
work=$(mktemp -d); chmod 0755 "$work"
cat > "$work/mockserver.properties" <<'PROPS'
mockserver.initializationJsonPath=/config/init.json
PROPS
cat > "$work/init.json" <<'JSON'
[{ "httpRequest": { "method": "GET", "path": "/from-config" },
   "httpResponse": { "statusCode": 200, "body": "loaded from /config" } }]
JSON
chmod -R a+rX "$work"

echo "Starting MockServer with a mounted /config..."
cid=$(docker run -d -p 127.0.0.1:$port:1080 -v "$work:/config:ro" "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
ok=0
for _ in $(seq 1 90); do
  if curl -fsS --max-time 3 -X PUT "http://127.0.0.1:$port/mockserver/status" >/dev/null 2>&1; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /mockserver/status never answered"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
status=$(curl -fsS --max-time 5 -X PUT "http://127.0.0.1:$port/mockserver/status")
echo "$status" | grep -q '"ports" *: *\[ *1080 *\]' || { echo "FAIL: not on 1080: $status"; exit 1; }
echo "$status" | grep -q "\"version\" *: *\"$EXPECTED\"" || { echo "FAIL: status does not report $EXPECTED: $status"; exit 1; }
echo "✓ MockServer $EXPECTED up on 1080"

echo "Testing the expectation loaded from /config..."
got=$(curl -fsS --max-time 5 "http://127.0.0.1:$port/from-config")
[ "$got" = "loaded from /config" ] || { echo "FAIL: /from-config returned '$got'"; exit 1; }
echo "✓ initializationJsonPath read from /config/mockserver.properties"

echo "Testing an expectation created through the REST API, and verification..."
curl -fsS --max-time 5 -X PUT -H 'Content-Type: application/json' \
  -d '{"httpRequest":{"method":"POST","path":"/api/orders"},"httpResponse":{"statusCode":201,"body":{"id":42}}}' \
  "http://127.0.0.1:$port/mockserver/expectation" >/dev/null
code=$(curl -s --max-time 5 -o "$work/resp" -w '%{http_code}' -X POST "http://127.0.0.1:$port/api/orders" -d '{}' 2>/dev/null || true)
[ "$code" = 201 ] || { echo "FAIL: expectation returned HTTP $code"; exit 1; }
# An unmatched request is proxied onward by MockServer 9 (502 here, with no
# upstream), so assert only that it did not hit the expectation.
miss=$(curl -s --max-time 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/not-mocked")
[ "$miss" != 201 ] || { echo "FAIL: unmatched request matched the expectation"; exit 1; }
vcode=$(curl -s --max-time 5 -o /dev/null -w '%{http_code}' -X PUT -H 'Content-Type: application/json' \
  -d '{"httpRequest":{"method":"POST","path":"/api/orders"},"times":{"atLeast":1,"atMost":1}}' \
  "http://127.0.0.1:$port/mockserver/verify")
[ "$vcode" = 202 ] || { echo "FAIL: verify returned HTTP $vcode, want 202"; exit 1; }
echo "✓ API expectation matched, unmatched request not matched, request verified"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All mockserver tests passed!"
