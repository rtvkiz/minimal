#!/bin/bash
# Smoke test for minimal-roundcube (prod).
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPECTED=$(grep -m1 '^  version:' "$here/melange.yaml" | awk '{print $2}')
container="minimal-roundcube-test-$$"
vol="minimal-roundcube-test-$$"
cleanup() {
  docker rm -f "$container" >/dev/null 2>&1 || true
  docker volume rm -f "$vol" >/dev/null 2>&1 || true
}
trap cleanup EXIT
probe() { python3 "$here/fcgi-probe.py" "$ip" 9000 "$@" 2>/dev/null; }
php_cli() { docker run --rm --network none -v "$vol:/var/roundcube/db" --entrypoint /usr/bin/php "$IMAGE" "$@" 2>&1; }

echo "Testing PHP-FPM configuration..."
fpmtest=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" -t 2>&1)
echo "$fpmtest" | grep -q "test is successful" || { echo "php-fpm config test failed: $fpmtest"; exit 1; }

echo "Testing Roundcube's required PHP extensions..."
mods=$(docker run --rm --entrypoint /usr/bin/php-fpm "$IMAGE" -m 2>&1)
# A packaged extension that fails to load is only a startup warning; it would
# otherwise just look like an absent module.
if echo "$mods" | grep -qi "warning"; then echo "FAIL: PHP startup warning: $mods"; exit 1; fi
for ext in pcre dom session xml intl json PDO mbstring openssl filter ctype curl fileinfo exif iconv ldap gd xmlwriter zip pdo_mysql pdo_pgsql pdo_sqlite opcache; do
  echo "$mods" | grep -qix "$ext" || echo "$mods" | grep -qix "Zend $ext" \
    || { echo "FAIL: missing PHP extension $ext"; exit 1; }
done

echo "Testing PHP settings from the image (upload limit from env, version hidden)..."
ini=$(docker run --rm -e ROUNDCUBEMAIL_UPLOAD_MAX_FILESIZE=12M --entrypoint /usr/bin/php-fpm "$IMAGE" -tt 2>&1)
echo "$ini" | grep -q "upload_max_filesize.*12M" || { echo "FAIL: pool did not pick up the env upload limit: $ini"; exit 1; }

echo "Testing the Roundcube login page through FastCGI (version $EXPECTED)..."
docker volume create "$vol" >/dev/null
docker run -d --name "$container" -v "$vol:/var/roundcube/db" "$IMAGE" >/dev/null
ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$container")
ready=false
for _ in $(seq 1 30); do
  if timeout 2 bash -c "</dev/tcp/${ip}/9000" 2>/dev/null; then ready=true; break; fi
  sleep 1
done
[ "$ready" = true ] || { docker logs "$container"; echo "php-fpm never accepted connections"; exit 1; }

login=$(probe /var/www/html/public_html/index.php)
echo "$login" | grep -q 'id="rcmloginuser"' || { echo "FAIL: login form did not render: $login"; exit 1; }
if echo "$login" | grep -qi "^X-Powered-By:"; then echo "FAIL: PHP version exposed"; exit 1; fi
cookie=$(echo "$login" | grep -i '^Set-Cookie: roundcube_sessid=' | head -1 | sed -E 's/^[Ss]et-[Cc]ookie: ([^;]+).*/\1/' | tr -d '\r')
token=$(echo "$login" | grep -o 'name="_token" value="[^"]*"' | head -1 | sed -E 's/.*value="([^"]*)"/\1/')
[ -n "$cookie" ] && [ -n "$token" ] || { echo "FAIL: no session cookie/token: $login"; exit 1; }

echo "Testing skin assets are served through static.php..."
css=$(probe /var/www/html/public_html/static.php --path-info /skins/elastic/styles/styles.min.css)
echo "$css" | grep -qi "^Content-Type: text/css" || { echo "FAIL: static.php did not serve CSS: $(echo "$css" | head -5)"; exit 1; }

echo "Testing a login POST reaches IMAP (session + CSRF token round-trip via SQLite)..."
# No IMAP server here: the expected outcome is Roundcube's storage error,
# which it only reaches after the session (in SQLite) validated the token.
post=$(probe /var/www/html/public_html/index.php --query "_task=login" --cookie "$cookie" \
  --post "_token=$token&_task=login&_action=login&_timezone=UTC&_url=&_user=smoke&_pass=smoke")
if echo "$post" | grep -qiE "invalidrequest|Invalid request"; then echo "FAIL: CSRF/session round-trip broken: $post"; exit 1; fi
echo "$post" | grep -qiE "storageerror|Connection to storage server failed" \
  || { echo "FAIL: login did not reach IMAP: $post"; exit 1; }

echo "Testing the SQLite schema and des_key were created in the volume..."
db=$(php_cli -r '$d = new PDO("sqlite:/var/roundcube/db/sqlite.db");
  echo $d->query("SELECT count(*) FROM session")->fetchColumn(), " ",
       $d->query("SELECT value FROM system WHERE name = \"roundcube-version\"")->fetchColumn(), "\n";
  echo strlen(trim(file_get_contents("/var/roundcube/db/.des_key"))), "\n";')
echo "$db" | head -1 | grep -qE '^[1-9][0-9]* [0-9]+' || { echo "FAIL: no session row / schema version: $db"; exit 1; }
[ "$(echo "$db" | sed -n 2p)" = "24" ] || { echo "FAIL: des_key not generated: $db"; exit 1; }

echo "Testing the maintenance CLI (bin/updatedb.sh) against that database..."
upd=$(php_cli bin/updatedb.sh --dir=SQL --package=roundcube)
if echo "$upd" | grep -qiE "error|fatal|warning"; then echo "FAIL: updatedb: $upd"; exit 1; fi

logs=$(docker logs "$container" 2>&1)
if echo "$logs" | grep -qE "PHP (Fatal|Warning|Deprecated|Parse)"; then
  echo "FAIL: PHP reported errors while serving: $logs"; exit 1
fi

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying production image has no shell..."
if docker run --rm --entrypoint /bin/sh "$IMAGE" -c 'echo shell-found' >/dev/null 2>&1; then
  echo "FAIL: production image contains /bin/sh"; exit 1
fi

echo "All roundcube tests passed!"
