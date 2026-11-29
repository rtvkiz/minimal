#!/bin/bash
# Smoke test for minimal-hydra (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing hydra version..."
ver=$(docker run --rm "$IMAGE" version 2>&1 || true)
echo "$ver" | grep -qE 'v[0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

echo "Testing hydra serves and issues an OAuth2 client (in-memory, offline)..."
cid=$(docker run -d -p 14444:4444 -p 14445:4445 -e DSN=memory -e SECRETS_SYSTEM=minimal-smoke-test-secret-0123 "$IMAGE" serve all --dev)
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:14445/health/ready >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: hydra admin did not answer http://127.0.0.1:14445/health/ready"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
resp=$(curl -fsS --max-time 10 -X POST -H 'Content-Type: application/json' \
  -d '{"client_name":"minimal-smoke","grant_types":["client_credentials"]}' http://127.0.0.1:14445/admin/clients)
echo "$resp" | grep -q '"client_id"' || { echo "FAIL: client creation returned: $resp"; exit 1; }
echo "✓ OAuth2 client created through the admin API"
disc=$(curl -fsS --max-time 10 http://127.0.0.1:14444/.well-known/openid-configuration)
echo "$disc" | grep -q '"token_endpoint"' || { echo "FAIL: OIDC discovery missing token_endpoint: $disc"; exit 1; }
echo "✓ OpenID Connect discovery served on the public port"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All hydra tests passed!"
