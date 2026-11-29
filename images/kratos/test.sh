#!/bin/bash
# Smoke test for minimal-kratos (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing kratos version..."
ver=$(docker run --rm "$IMAGE" version 2>&1 || true)
echo "$ver" | grep -qE 'v[0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

work=$(mktemp -d); chmod 0755 "$work"
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
cid=""
schema=$(printf '%s' '{"$id":"x","$schema":"http://json-schema.org/draft-07/schema#","type":"object","properties":{"traits":{"type":"object","properties":{"email":{"type":"string","format":"email","ory.sh/kratos":{"credentials":{"password":{"identifier":true}}}}}}}}' | base64 -w0)
cat > "$work/kratos.yml" <<YAML
dsn: memory
serve:
  public: { base_url: http://127.0.0.1:4433/ }
  admin: { base_url: http://127.0.0.1:4434/ }
selfservice:
  default_browser_return_url: http://127.0.0.1/
  methods: { password: { enabled: true } }
identity:
  default_schema_id: default
  schemas:
    - { id: default, url: "base64://$schema" }
YAML
chmod 0644 "$work/kratos.yml"
echo "Testing kratos serves and starts a registration flow (in-memory, offline)..."
cid=$(docker run -d -p 14433:4433 -p 14434:4434 -v "$work:/etc/kratos:ro" "$IMAGE" serve -c /etc/kratos/kratos.yml --dev)
ok=0
for _ in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:14434/admin/health/ready >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: kratos admin did not answer http://127.0.0.1:14434/admin/health/ready"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
flow=$(curl -fsS --max-time 10 -H 'Accept: application/json' http://127.0.0.1:14433/self-service/registration/api)
echo "$flow" | grep -q '"ui"' || { echo "FAIL: registration flow returned: $flow"; exit 1; }
echo "✓ API registration flow created"
ids=$(curl -fsS --max-time 10 http://127.0.0.1:14434/admin/identities)
[ "$ids" = "[]" ] || { echo "FAIL: expected an empty identity list, got: $ids"; exit 1; }
echo "✓ admin identities API answers"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All kratos tests passed!"
