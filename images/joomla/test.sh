#!/bin/bash
# Smoke test for minimal-joomla (prod): PHP-FPM + Joomla over real FastCGI.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
container="minimal-joomla-test-$$"
cleanup() { docker rm -f "$container" >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "Testing PHP-FPM version..."
version=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" --version 2>&1)
echo "$version" | grep -q "fpm-fcgi" || { echo "Not an FPM build: $version"; exit 1; }

echo "Testing PHP-FPM configuration..."
fpmtest=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" -t 2>&1)
echo "$fpmtest" | grep -q "test is successful" || { echo "php-fpm config test failed: $fpmtest"; exit 1; }

echo "Testing Joomla-required PHP extensions..."
mods=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" -m 2>&1)
# A packaged extension that fails to load is only a startup warning; it would
# otherwise just look like an absent module.
if echo "$mods" | grep -qi "warning"; then echo "FAIL: PHP startup warning: $mods"; exit 1; fi
for ext in json SimpleXML dom zlib gd mbstring xml intl mysqli pdo_mysql pdo_pgsql zip sodium opcache; do
  echo "$mods" | grep -qix "$ext" || echo "$mods" | grep -qix "Zend $ext" \
    || { echo "FAIL: missing PHP extension $ext"; exit 1; }
done

echo "Testing a real FastCGI request through Joomla..."
docker run -d --name "$container" "$IMAGE" >/dev/null
ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$container")
ready=false
for _ in $(seq 1 30); do
  if timeout 2 bash -c "</dev/tcp/${ip}/9000" 2>/dev/null; then ready=true; break; fi
  sleep 1
done
[ "$ready" = true ] || { docker logs "$container"; echo "php-fpm never accepted connections"; exit 1; }
probe() { python3 "$here/fcgi-probe.py" "$ip" 9000 "$1" 2>/dev/null || true; }
front=$(probe /usr/share/joomla/index.php)
echo "$front" | grep -qi "^Location:.*installation/index.php" \
  || { echo "FAIL: front controller did not redirect to the installer: $front"; exit 1; }
echo "✓ unconfigured site redirects to the installer"
inst=$(probe /usr/share/joomla/installation/index.php)
echo "$inst" | grep -q "X-Powered-By: PHP" || { echo "FAIL: no PHP response: $inst"; exit 1; }
echo "$inst" | grep -q "Joomla Installer" || { echo "FAIL: Joomla installer did not render: $(echo "$inst" | head -40)"; exit 1; }
echo "✓ Joomla Installer rendered"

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
echo "All joomla tests passed!"
