#!/bin/bash
# Smoke test for minimal-roundcube-dev.
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')

echo "Testing Roundcube's version and config load from the CLI..."
out=$(docker run --rm --network none --entrypoint /bin/bash "$IMAGE" -c \
  'cd /var/www/html && php -r "require \"program/include/iniset.php\"; echo RCMAIL_VERSION, \" \", rcube::get_instance()->config->get(\"skin\");"' 2>&1)
[ "$out" = "$EXPECTED elastic" ] || { echo "FAIL: dev CLI: $out"; exit 1; }

echo "Testing PHP-FPM starts..."
fpm=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" -t 2>&1)
echo "$fpm" | grep -q "test is successful" || { echo "FAIL: php-fpm -t: $fpm"; exit 1; }

echo "Testing bash, apk, curl and jq present..."
tools=$(docker run --rm --entrypoint /bin/bash "$IMAGE" -c 'apk --version && curl --version | head -1 && jq --version' 2>&1) \
  || { echo "FAIL: dev tooling missing: $tools"; exit 1; }
echo "$tools"

echo "All roundcube-dev tests passed!"
