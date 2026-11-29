#!/bin/bash
# Smoke test for minimal-oathkeeper (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing oathkeeper version..."
ver=$(docker run --rm "$IMAGE" version 2>&1 || true)
echo "$ver" | grep -qE 'v[0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

work=$(mktemp -d); chmod 0755 "$work"
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
cid=""
# /health/ready stays 503 until a rule repository is loaded; this config has
# none, so liveness is the probe and the rules API proves the server is up.
cat > "$work/oathkeeper.yml" <<'YAML'
authenticators: { anonymous: { enabled: true, config: { subject: guest } } }
authorizers: { allow: { enabled: true } }
mutators: { noop: { enabled: true } }
YAML
chmod 0644 "$work/oathkeeper.yml"
echo "Testing oathkeeper serves its API (offline)..."
cid=$(docker run -d -p 14456:4456 -v "$work:/etc/oathkeeper:ro" "$IMAGE" serve -c /etc/oathkeeper/oathkeeper.yml)
ok=0
for _ in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:14456/health/alive >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: oathkeeper api did not answer http://127.0.0.1:14456/health/alive"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
rules=$(curl -fsS --max-time 10 http://127.0.0.1:14456/rules)
[ "$rules" = "[]" ] || { echo "FAIL: expected an empty rule list, got: $rules"; exit 1; }
echo "✓ rules API answers with the empty rule set"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All oathkeeper tests passed!"
