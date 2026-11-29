#!/bin/bash
# Smoke test for minimal-keto (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing keto version..."
ver=$(docker run --rm "$IMAGE" version 2>&1 || true)
echo "$ver" | grep -qE 'v[0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

work=$(mktemp -d); chmod 0755 "$work"
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
cid=""
cat > "$work/keto.yml" <<'YAML'
dsn: memory
namespaces:
  - { id: 0, name: files }
YAML
chmod 0644 "$work/keto.yml"
echo "Testing keto writes and checks a relation tuple (in-memory, offline)..."
cid=$(docker run -d -p 14466:4466 -p 14467:4467 -v "$work:/etc/keto:ro" "$IMAGE" serve -c /etc/keto/keto.yml)
ok=0
for _ in $(seq 1 60); do
  if curl -fsS --max-time 3 http://127.0.0.1:14466/health/ready >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: keto read API did not answer http://127.0.0.1:14466/health/ready"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
curl -fsS --max-time 10 -X PUT -H 'Content-Type: application/json' \
  -d '{"namespace":"files","object":"readme","relation":"view","subject_id":"alice"}' \
  http://127.0.0.1:14467/admin/relation-tuples >/dev/null || { echo "FAIL: relation-tuple write rejected"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
yes=$(curl -fsS --max-time 10 'http://127.0.0.1:14466/relation-tuples/check?namespace=files&object=readme&relation=view&subject_id=alice')
echo "$yes" | grep -q '"allowed":true' || { echo "FAIL: check for alice returned: $yes"; exit 1; }
no=$(curl -sS --max-time 10 'http://127.0.0.1:14466/relation-tuples/check?namespace=files&object=readme&relation=view&subject_id=bob')
echo "$no" | grep -q '"allowed":false' || { echo "FAIL: check for bob returned: $no"; exit 1; }
echo "✓ permission check allows alice and denies bob"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All keto tests passed!"
