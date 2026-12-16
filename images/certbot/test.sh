#!/bin/bash
# Smoke test for minimal-certbot (prod).
set -eu  # NB: no pipefail — `docker run | grep -q` is SIGPIPE-prone in CI
: "${IMAGE:?IMAGE env var required}"

EXPECTED=$(grep -m1 '^  version:' "$(dirname "$0")/melange.yaml" | awk '{print $2}')
# Let's Encrypt's own ACME test server, pinned: the issuance check below runs
# a real ACME flow against it instead of the production CA.
PEBBLE="ghcr.io/letsencrypt/pebble:2.10.3"

net="minimal-certbot-smoke-$$"
vol="minimal-certbot-smoke-$$"
cleanup() {
  docker rm -f "$net-pebble" >/dev/null 2>&1 || true
  docker volume rm -f "$vol" >/dev/null 2>&1 || true
  docker network rm "$net" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Testing certbot version (expect $EXPECTED)..."
v=$(docker run --rm --network none "$IMAGE" --version 2>&1)
[ "$v" = "certbot $EXPECTED" ] || { echo "FAIL: unexpected version: $v"; exit 1; }

echo "Testing the bundled authenticators load..."
# `manual` is installed too, but upstream marks it hidden from this listing.
p=$(docker run --rm --network none "$IMAGE" plugins --text 2>&1)
for plugin in standalone webroot; do
  echo "$p" | grep -q "^\* $plugin" || { echo "FAIL: plugin $plugin missing: $p"; exit 1; }
done

echo "Testing an empty certificate store as nonroot..."
c=$(docker run --rm --network none "$IMAGE" certificates 2>&1)
echo "$c" | grep -q "No certificates found" || { echo "FAIL: certificates: $c"; exit 1; }

echo "Testing a real ACME issuance (http-01, standalone) against pebble..."
for _ in 1 2 3; do docker pull -q "$PEBBLE" >/dev/null 2>&1 && break; sleep 5; done
docker network create "$net" >/dev/null
docker volume create "$vol" >/dev/null
docker run -d --name "$net-pebble" --network "$net" --network-alias pebble \
  -e PEBBLE_VA_NOSLEEP=1 "$PEBBLE" >/dev/null
ready=false
for _ in $(seq 1 30); do
  if docker logs "$net-pebble" 2>&1 | grep -q "Listening on"; then ready=true; break; fi
  sleep 1
done
[ "$ready" = true ] || { docker logs "$net-pebble"; echo "FAIL: pebble did not start"; exit 1; }

# pebble's VA resolves the name through Docker's DNS to this container and
# fetches the challenge from certbot's standalone server on :5002.
domain="acme-smoke.example.com"
set +e
issue=$(docker run --rm --network "$net" --network-alias "$domain" -v "$vol:/etc/letsencrypt" \
  "$IMAGE" certonly --standalone --http-01-port 5002 --non-interactive --agree-tos \
  --register-unsafely-without-email --no-verify-ssl \
  --server https://pebble:14000/dir -d "$domain" 2>&1)
rc=$?
set -e
[ "$rc" -eq 0 ] || { echo "FAIL: issuance failed ($rc): $issue"; docker logs "$net-pebble" 2>&1 | tail -20; exit 1; }
echo "$issue" | grep -q "Successfully received certificate" || { echo "FAIL: no certificate: $issue"; exit 1; }

listed=$(docker run --rm --network none -v "$vol:/etc/letsencrypt" "$IMAGE" certificates 2>&1)
echo "$listed" | grep -qE "(Domains|Identifiers): $domain" || { echo "FAIL: issued cert not listed: $listed"; exit 1; }
echo "$listed" | grep -q "/etc/letsencrypt/live/$domain/fullchain.pem" \
  || { echo "FAIL: live/ symlinks missing: $listed"; exit 1; }

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1 \
  && { echo "FAIL: shell found"; exit 1; } || echo "No shell (as expected)"

echo "All certbot tests passed!"
