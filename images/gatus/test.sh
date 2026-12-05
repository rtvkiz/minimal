#!/bin/bash
# Smoke test for minimal-gatus (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

work=$(mktemp -d); chmod 0755 "$work"
# Gatus watching its own /health: an offline check that exercises the
# scheduler, the HTTP client, condition evaluation and the status API.
cat > "$work/config.yaml" <<'YAML'
endpoints:
  - name: self
    group: smoke
    url: "http://127.0.0.1:8080/health"
    interval: 1s
    conditions:
      - "[STATUS] == 200"
      - "[BODY].status == UP"
YAML
chmod 0644 "$work/config.yaml"

echo "Starting Gatus with a self-check config..."
cid=$(docker run -d -p 127.0.0.1:18086:8080 -v "$work/config.yaml:/config/config.yaml:ro" "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
ok=0
for _ in $(seq 1 30); do
  if curl -fsS --max-time 3 http://127.0.0.1:18086/health 2>/dev/null | grep -q UP; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 0.5
done
[ "$ok" = 1 ] || { echo "FAIL: /health never answered"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ /health UP"

echo "Testing the endpoint check runs and reports success..."
res=""
for _ in $(seq 1 20); do
  res=$(curl -fsS --max-time 5 http://127.0.0.1:18086/api/v1/endpoints/statuses)
  echo "$res" | grep -q '"success":true' && break
  sleep 1
done
echo "$res" | grep -q '"name":"self"' || { echo "FAIL: endpoint missing from statuses: $res"; exit 1; }
echo "$res" | grep -q '"success":true' || { echo "FAIL: no successful result: $res"; docker logs "$cid" 2>&1 | tail; exit 1; }
echo "✓ self-check recorded as successful"

echo "Testing the embedded web UI is served..."
html=$(curl -fsS --max-time 5 http://127.0.0.1:18086/)
echo "$html" | grep -qi '<html' || { echo "FAIL: UI did not render"; exit 1; }
echo "✓ web UI served"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All gatus tests passed!"
