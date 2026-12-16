#!/bin/bash
# Smoke test for minimal-swagger-ui (prod).
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

c1="minimal-swagger-ui-test-$$"
c2="$c1-spec"
c3="$c1-config"
work=$(mktemp -d)
cleanup() { docker rm -f "$c1" "$c2" "$c3" >/dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT

wait_http() {  # <ip> -> 0 once nginx answers
  for _ in $(seq 1 30); do
    curl -fsS -o /dev/null "http://$1:8080/" 2>/dev/null && return 0
    sleep 1
  done
  return 1
}
ip_of() { docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"; }

echo "Testing the nginx config..."
t=$(docker run --rm --entrypoint /usr/sbin/nginx "$IMAGE" -t 2>&1)
echo "$t" | grep -q "test is successful" || { echo "FAIL: nginx -t: $t"; exit 1; }

echo "Testing the UI serves with no mounts (petstore default), read-only rootfs..."
docker run -d --name "$c1" --read-only --tmpfs /tmp "$IMAGE" >/dev/null
ip=$(ip_of "$c1")
wait_http "$ip" || { docker logs "$c1"; echo "FAIL: nginx did not answer"; exit 1; }
idx=$(curl -fsS "http://$ip:8080/")
echo "$idx" | grep -q "<title>Swagger UI</title>" || { echo "FAIL: index: $idx"; exit 1; }
bundle=$(curl -fsS "http://$ip:8080/swagger-ui-bundle.js" | head -c 2000000)
echo "$bundle" | grep -q "PACKAGE_VERSION:\"$EXPECTED\"" || { echo "FAIL: bundle is not $EXPECTED"; exit 1; }
gz=$(curl -fsS -o /dev/null -w '%{http_code} %header{content-encoding}' -H 'Accept-Encoding: gzip' "http://$ip:8080/swagger-ui-bundle.js")
[ "$gz" = "200 gzip" ] || { echo "FAIL: gzip_static not served: $gz"; exit 1; }
cfg=$(curl -fsS "http://$ip:8080/swagger-config.json")
echo "$cfg" | grep -q "petstore.swagger.io" || { echo "FAIL: default config: $cfg"; exit 1; }
hdrs=$(curl -fsS -D - -o /dev/null "http://$ip:8080/")
echo "$hdrs" | grep -qi "^Access-Control-Allow-Origin: \*" || { echo "FAIL: CORS header missing: $hdrs"; exit 1; }
echo "$hdrs" | grep -qi "^X-Frame-Options: DENY" || { echo "FAIL: framing header missing: $hdrs"; exit 1; }
if echo "$hdrs" | grep -qi "^Server: nginx/"; then echo "FAIL: nginx version exposed: $hdrs"; exit 1; fi
code=$(curl -s -o /dev/null -w '%{http_code}' "http://$ip:8080/_defaults/petstore.json")
[ "$code" = "404" ] || { echo "FAIL: internal location reachable ($code)"; exit 1; }

echo "Testing a mounted spec at /app/swagger.json (upstream's SWAGGER_JSON default)..."
chmod 0755 "$work"
cat > "$work/swagger.json" <<'JSON'
{"openapi": "3.0.3", "info": {"title": "minimal-smoke-api", "version": "1.0.0"},
 "paths": {"/ping": {"get": {"responses": {"200": {"description": "pong"}}}}}}
JSON
chmod 0644 "$work/swagger.json"
docker run -d --name "$c2" -v "$work/swagger.json:/app/swagger.json:ro" "$IMAGE" >/dev/null
ip=$(ip_of "$c2")
wait_http "$ip" || { docker logs "$c2"; echo "FAIL: nginx did not answer"; exit 1; }
cfg=$(curl -fsS "http://$ip:8080/swagger-config.json")
echo "$cfg" | grep -q '"url": "./swagger.json"' || { echo "FAIL: local config: $cfg"; exit 1; }
spec=$(curl -fsS "http://$ip:8080/swagger.json")
echo "$spec" | grep -q "minimal-smoke-api" || { echo "FAIL: mounted spec not served: $spec"; exit 1; }

echo "Testing a mounted /app/swagger-config.json takes precedence..."
mkdir -p "$work/app" && chmod 0755 "$work/app"
echo '{"urls": [{"url": "./a.yaml", "name": "A"}], "urls.primaryName": "A"}' > "$work/app/swagger-config.json"
printf 'openapi: 3.0.3\ninfo: {title: yaml-smoke, version: "1"}\npaths: {}\n' > "$work/app/a.yaml"
chmod 0644 "$work/app/"*
cp "$work/swagger.json" "$work/app/" && chmod 0644 "$work/app/swagger.json"
docker run -d --name "$c3" -v "$work/app:/app:ro" "$IMAGE" >/dev/null
ip=$(ip_of "$c3")
wait_http "$ip" || { docker logs "$c3"; echo "FAIL: nginx did not answer"; exit 1; }
cfg=$(curl -fsS "http://$ip:8080/swagger-config.json")
echo "$cfg" | grep -q '"urls.primaryName": "A"' || { echo "FAIL: mounted config not used: $cfg"; exit 1; }
yaml=$(curl -fsS -D - "http://$ip:8080/a.yaml")
echo "$yaml" | grep -qi "^Content-Type: text/plain" || { echo "FAIL: yaml content type: $yaml"; exit 1; }
echo "$yaml" | grep -q "yaml-smoke" || { echo "FAIL: yaml spec not served: $yaml"; exit 1; }

logs=$(docker logs "$c1" 2>&1; docker logs "$c2" 2>&1; docker logs "$c3" 2>&1)
if echo "$logs" | grep -qE "\[(emerg|alert|crit|error)\]"; then echo "FAIL: nginx errors: $logs"; exit 1; fi

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found"; exit 1; } || echo "No shell (as expected)"

echo "All swagger-ui tests passed!"
