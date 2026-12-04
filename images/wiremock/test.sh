#!/bin/bash
# Smoke test for minimal-wiremock (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

work=$(mktemp -d); chmod 0755 "$work"
mkdir -p "$work/mappings" "$work/__files"
cat > "$work/mappings/hello.json" <<'JSON'
{ "request": { "method": "GET", "url": "/from-file" },
  "response": { "status": 200, "bodyFileName": "body.txt",
                "headers": { "Content-Type": "text/plain" } } }
JSON
printf 'served from __files' > "$work/__files/body.txt"
chmod -R a+rX "$work"

echo "Starting WireMock with a mounted mapping..."
cid=$(docker run -d -p 127.0.0.1:18081:8080 -v "$work/mappings:/home/wiremock/mappings:ro" \
  -v "$work/__files:/home/wiremock/__files:ro" "$IMAGE" --verbose)
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
ok=0
for _ in $(seq 1 90); do
  if curl -fsS --max-time 3 http://127.0.0.1:18081/__admin/health >/dev/null 2>&1; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: /__admin/health never answered"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
ver=$(curl -fsS --max-time 5 http://127.0.0.1:18081/__admin/version)
echo "$ver" | grep -qE '"version" *: *"3\.[0-9]+\.[0-9]+"' || { echo "FAIL: unexpected /__admin/version: $ver"; exit 1; }
echo "✓ WireMock up: $(echo "$ver" | tr -d " \n")"

echo "Testing the file-based mapping and __files body..."
got=$(curl -fsS --max-time 5 http://127.0.0.1:18081/from-file)
[ "$got" = "served from __files" ] || { echo "FAIL: /from-file returned '$got'"; exit 1; }
echo "✓ mapping loaded from /home/wiremock/mappings"

echo "Testing a stub created through the admin API..."
curl -fsS --max-time 5 -X POST -H 'Content-Type: application/json' \
  -d '{"request":{"method":"POST","urlPath":"/api/orders"},"response":{"status":201,"jsonBody":{"id":42,"state":"created"}}}' \
  http://127.0.0.1:18081/__admin/mappings >/dev/null
code=$(curl -s --max-time 5 -o "$work/resp" -w '%{http_code}' -X POST http://127.0.0.1:18081/api/orders -d '{}' 2>/dev/null || true)
[ "$code" = 201 ] || { echo "FAIL: stub returned HTTP $code"; exit 1; }
got=$(cat "$work/resp")
echo "$got" | grep -q '"state" *: *"created"' || { echo "FAIL: stub body: $got"; exit 1; }
miss=$(curl -s --max-time 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:18081/not-stubbed)
[ "$miss" = 404 ] || { echo "FAIL: unmatched request returned $miss, want 404"; exit 1; }
n=$(curl -fsS --max-time 5 -X POST -H 'Content-Type: application/json' \
  -d '{"method":"POST","url":"/api/orders"}' http://127.0.0.1:18081/__admin/requests/count)
echo "$n" | grep -q '"count" *: *1' || { echo "FAIL: request journal count: $n"; exit 1; }
echo "✓ admin-API stub matched, unmatched 404, request journal recorded"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All wiremock tests passed!"
