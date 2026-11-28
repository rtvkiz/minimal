#!/bin/bash
# Smoke test for minimal-yourls (prod): PHP-FPM + YOURLS over real FastCGI.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
container="minimal-yourls-test-$$"
cleanup() { docker rm -f "$container" >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "Testing PHP-FPM version..."
version=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" --version 2>&1)
echo "$version" | grep -q "fpm-fcgi" || { echo "Not an FPM build: $version"; exit 1; }

echo "Testing PHP-FPM configuration..."
fpmtest=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" -t 2>&1)
echo "$fpmtest" | grep -q "test is successful" || { echo "php-fpm config test failed: $fpmtest"; exit 1; }

echo "Testing YOURLS-required PHP extensions..."
mods=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" -m 2>&1)
# A packaged extension that fails to load is only a startup warning; it would
# otherwise just look like an absent module.
if echo "$mods" | grep -qi "warning"; then echo "FAIL: PHP startup warning: $mods"; exit 1; fi
for ext in dom filter hash pcre PDO pdo_mysql ctype mbstring curl opcache; do
  echo "$mods" | grep -qix "$ext" || echo "$mods" | grep -qix "Zend $ext" \
    || { echo "FAIL: missing PHP extension $ext"; exit 1; }
done

echo "Testing a real FastCGI request through YOURLS..."
docker run -d --name "$container" "$IMAGE" >/dev/null
ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$container")
ready=false
for _ in $(seq 1 30); do
  if timeout 2 bash -c "</dev/tcp/${ip}/9000" 2>/dev/null; then ready=true; break; fi
  sleep 1
done
[ "$ready" = true ] || { docker logs "$container"; echo "php-fpm never accepted connections"; exit 1; }
probe() { python3 "$here/fcgi-probe.py" "$ip" 9000 "$1" 2>/dev/null || true; }
# Fails closed: with no YOURLS_COOKIEKEY in the environment YOURLS refuses to
# start rather than sign cookies with an empty key.
adm=$(probe /usr/share/yourls/admin/index.php)
echo "$adm" | grep -q "X-Powered-By: PHP" || { echo "FAIL: no PHP response: $adm"; exit 1; }
echo "$adm" | grep -q "YOURLS_COOKIEKEY is undefined" \
  || { echo "FAIL: YOURLS started without a cookie key: $(echo "$adm" | head -40)"; exit 1; }
echo "✓ refuses to run without YOURLS_COOKIEKEY"
# With a key but no database reachable, YOURLS must boot (config.php parsed,
# vendor autoloaded, env read) and stop at its own DB-connection error page.
keyed="$container-keyed"
docker run -d --name "$keyed" -e YOURLS_COOKIEKEY=minimal-smoke-0123456789abcdef "$IMAGE" >/dev/null
trap 'cleanup; docker rm -f "$keyed" >/dev/null 2>&1 || true' EXIT
kip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$keyed")
for _ in $(seq 1 30); do timeout 2 bash -c "</dev/tcp/${kip}/9000" 2>/dev/null && break; sleep 1; done
adm=$(python3 "$here/fcgi-probe.py" "$kip" 9000 /usr/share/yourls/admin/index.php 2>/dev/null || true)
echo "$adm" | grep -q "Incorrect DB config, or could not connect to DB" \
  || { echo "FAIL: YOURLS did not reach its DB-connection check: $(echo "$adm" | head -40)"; exit 1; }
echo "✓ YOURLS booted from env config and stopped at the DB check"

logs=$(docker logs "$container" 2>&1)
if echo "$logs" | grep -qE "PHP (Fatal|Parse)"; then
  echo "FAIL: PHP reported errors while serving: $logs"
  exit 1
fi

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying production image has no shell..."
if docker run --rm --entrypoint /bin/sh "$IMAGE" -c 'echo shell-found' >/dev/null 2>&1; then
  echo "FAIL: production image contains /bin/sh"
  exit 1
fi
echo "All yourls tests passed!"
