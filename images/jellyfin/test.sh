#!/bin/bash
# Smoke test for minimal-jellyfin (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

cid=""
cleanup() { [ -n "$cid" ] && docker rm -f "$cid" >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "Starting jellyfin and waiting for /health..."
cid=$(docker run -d "$IMAGE")
ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$cid")
B="http://$ip:8096"
h=""
for _ in $(seq 1 90); do
  h=$(curl -fsS --max-time 3 "$B/health" 2>/dev/null || true)
  [ "$h" = "Healthy" ] && break
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 2
done
[ "$h" = "Healthy" ] || { echo "FAIL: /health never reported Healthy (last: '$h')"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
echo "✓ Healthy"

echo "Testing the server reports a version..."
info=$(curl -fsS "$B/System/Info/Public")
echo "$info" | grep -qiE '"version":"[0-9]+\.[0-9]+' || { echo "FAIL: no version in $info"; exit 1; }
echo "✓ $(echo "$info" | grep -oiE '"version":"[^"]+"')"

echo "Testing the web client is served (jellyfin-web)..."
page=$(curl -fsS "$B/web/")
echo "$page" | grep -q "<title>Jellyfin" || { echo "FAIL: /web/ did not serve the client"; exit 1; }
bundle=$(echo "$page" | grep -oE 'main\.jellyfin\.bundle\.js[^"]*' | head -1)
[ -n "$bundle" ] && curl -fsS -o /dev/null "$B/web/$bundle" || { echo "FAIL: web bundle '$bundle' not served"; exit 1; }
echo "✓ web client and bundle"

echo "Testing ffmpeg was found..."
docker logs "$cid" 2>&1 | grep -q "Found ffmpeg version" || { echo "FAIL: jellyfin did not find ffmpeg"; docker logs "$cid" 2>&1 | grep -i ffmpeg; exit 1; }
echo "✓ ffmpeg detected"

echo "Testing first-run setup and a login (database writes)..."
curl -fsS -o /dev/null -X POST "$B/Startup/Configuration" -H 'Content-Type: application/json' \
  -d '{"UICulture":"en-US","MetadataCountryCode":"US","PreferredMetadataLanguage":"en"}'
curl -fsS -o /dev/null "$B/Startup/User"
curl -fsS -o /dev/null -X POST "$B/Startup/User" -H 'Content-Type: application/json' \
  -d '{"Name":"smoke","Password":"smoke-pass-1"}'
curl -fsS -o /dev/null -X POST "$B/Startup/Complete"
auth=$(curl -fsS -X POST "$B/Users/AuthenticateByName" -H 'Content-Type: application/json' \
  -H 'Authorization: MediaBrowser Client="smoke", Device="smoke", DeviceId="smoke-1", Version="1.0"' \
  -d '{"Username":"smoke","Pw":"smoke-pass-1"}')
echo "$auth" | grep -qi '"AccessToken":"[0-9a-f]\{16,\}"' || { echo "FAIL: login returned no token: ${auth:0:300}"; exit 1; }
echo "$auth" | grep -qi '"IsAdministrator":true' || { echo "FAIL: wizard user is not an administrator"; exit 1; }
echo "✓ admin created and logged in"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All jellyfin tests passed!"
