#!/bin/bash
# Smoke test for minimal-element-web (prod).
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

c1="minimal-element-web-test-$$"
c2="$c1-config"
work=$(mktemp -d)
cleanup() { docker rm -f "$c1" "$c2" >/dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT

wait_http() {
  for _ in $(seq 1 30); do
    curl -fsS -o /dev/null "http://$1:8080/" 2>/dev/null && return 0
    sleep 1
  done
  return 1
}
ip_of() { docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"; }

echo "Testing the nginx config..."
t=$(docker run --rm --entrypoint /usr/sbin/nginx "$IMAGE" -e /dev/stderr -t 2>&1)
echo "$t" | grep -q "test is successful" || { echo "FAIL: nginx -t: $t"; exit 1; }

echo "Testing Element serves on a read-only rootfs (version $EXPECTED)..."
docker run -d --name "$c1" --read-only --tmpfs /tmp "$IMAGE" >/dev/null
ip=$(ip_of "$c1")
wait_http "$ip" || { docker logs "$c1"; echo "FAIL: nginx did not answer"; exit 1; }
idx=$(curl -fsS -D - "http://$ip:8080/")
echo "$idx" | grep -q "<title>Element</title>" || { echo "FAIL: index: $idx"; exit 1; }
echo "$idx" | grep -qi "^Cache-Control: no-cache" || { echo "FAIL: index must revalidate: $idx"; exit 1; }
echo "$idx" | grep -qi "^X-Frame-Options: SAMEORIGIN" || { echo "FAIL: framing header missing: $idx"; exit 1; }
echo "$idx" | grep -qi "^X-Content-Type-Options: nosniff" || { echo "FAIL: nosniff missing: $idx"; exit 1; }
if echo "$idx" | grep -qi "^Server: nginx/"; then echo "FAIL: nginx version exposed: $idx"; exit 1; fi
v=$(curl -fsS "http://$ip:8080/version")
[ "$v" = "v$EXPECTED" ] || { echo "FAIL: /version is '$v'"; exit 1; }
cfg=$(curl -fsS "http://$ip:8080/config.json")
echo "$cfg" | grep -q '"m.homeserver"' || { echo "FAIL: default config.json: $cfg"; exit 1; }

echo "Testing every script and stylesheet index.html references is served..."
refs=$(echo "$idx" | grep -oE '(src|href)="[^"]+\.(js|css)"' | sed -E 's/^(src|href)="//; s/"$//')
[ -n "$refs" ] || { echo "FAIL: no assets referenced by index.html"; exit 1; }
for r in $refs; do
  case "$r" in http*) continue ;; esac
  code=$(curl -s -o /dev/null -w '%{http_code}' "http://$ip:8080/${r#/}")
  [ "$code" = "200" ] || { echo "FAIL: $r -> $code"; exit 1; }
done
first=$(echo "$refs" | grep '\.js$' | head -1)
gz=$(curl -fsS -o /dev/null -w '%header{content-encoding}' -H 'Accept-Encoding: gzip' "http://$ip:8080/${first#/}")
[ "$gz" = "gzip" ] || { echo "FAIL: bundles not compressed ($gz)"; exit 1; }
wasm=$(curl -fsS -o /dev/null -w '%{content_type}' "http://$ip:8080/decoderWorker.min.wasm")
[ "$wasm" = "application/wasm" ] || { echo "FAIL: wasm content type: $wasm"; exit 1; }
code=$(curl -s -o /dev/null -w '%{http_code}' "http://$ip:8080/sw.js.map")
[ "$code" = "404" ] || { echo "FAIL: source maps still shipped ($code)"; exit 1; }

echo "Testing a mounted /app/config.json replaces the default..."
chmod 0755 "$work"
echo '{"default_server_config": {"m.homeserver": {"base_url": "https://matrix.smoke.example", "server_name": "smoke.example"}}, "brand": "SmokeChat"}' > "$work/config.json"
chmod 0644 "$work/config.json"
docker run -d --name "$c2" -v "$work/config.json:/app/config.json:ro" "$IMAGE" >/dev/null
ip=$(ip_of "$c2")
wait_http "$ip" || { docker logs "$c2"; echo "FAIL: nginx did not answer"; exit 1; }
cfg=$(curl -fsS -D - "http://$ip:8080/config.json")
echo "$cfg" | grep -q "SmokeChat" || { echo "FAIL: mounted config not served: $cfg"; exit 1; }
echo "$cfg" | grep -qi "^Cache-Control: no-cache" || { echo "FAIL: config must revalidate: $cfg"; exit 1; }

logs=$(docker logs "$c1" 2>&1; docker logs "$c2" 2>&1)
if echo "$logs" | grep -qE "\[(emerg|alert|crit|error)\]"; then echo "FAIL: nginx errors: $logs"; exit 1; fi

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found"; exit 1; } || echo "No shell (as expected)"

echo "All element-web tests passed!"
