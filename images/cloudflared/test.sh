#!/bin/bash
# Smoke test for minimal-cloudflared (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing the default command (version)..."
v=$(docker run --rm "$IMAGE" 2>&1)
echo "$v" | grep -qE '^cloudflared version 20[0-9]{2}\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected version: $v"; exit 1; }
echo "✓ $v"

work=$(mktemp -d); chmod 0755 "$work"
trap 'rm -rf "$work"' EXIT
cat > "$work/config.yml" <<'YAML'
tunnel: 00000000-0000-0000-0000-000000000000
ingress:
  - hostname: app.example.com
    service: http://app:8080
  - hostname: "*.example.com"
    path: ^/api/
    service: http://api:9000
  - service: http_status:404
YAML
chmod 0644 "$work/config.yml"

echo "Testing ingress validation and rule matching (offline)..."
val=$(docker run --rm --network none -v "$work:/etc/cloudflared:ro" "$IMAGE" \
  tunnel --config /etc/cloudflared/config.yml ingress validate 2>&1) || { echo "FAIL: ingress validate: $val"; exit 1; }
r1=$(docker run --rm --network none -v "$work:/etc/cloudflared:ro" "$IMAGE" \
  tunnel --config /etc/cloudflared/config.yml ingress rule https://app.example.com/ 2>&1)
echo "$r1" | grep -q 'http://app:8080' || { echo "FAIL: rule for app.example.com: $r1"; exit 1; }
r2=$(docker run --rm --network none -v "$work:/etc/cloudflared:ro" "$IMAGE" \
  tunnel --config /etc/cloudflared/config.yml ingress rule https://x.example.com/api/v1 2>&1)
echo "$r2" | grep -q 'http://api:9000' || { echo "FAIL: wildcard/path rule: $r2"; exit 1; }
printf 'ingress:\n  - hostname: a.example.com\n    service: http://a\n' > "$work/bad.yml"; chmod 0644 "$work/bad.yml"
if docker run --rm --network none -v "$work:/etc/cloudflared:ro" "$IMAGE" \
     tunnel --config /etc/cloudflared/bad.yml ingress validate >/dev/null 2>&1; then
  echo "FAIL: config without a catch-all rule validated"; exit 1
fi
echo "✓ ingress config parsed, rules matched, invalid config rejected"

echo "Verifying NO_AUTOUPDATE is set..."
docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$IMAGE" | grep -qx 'NO_AUTOUPDATE=true' \
  || { echo "FAIL: NO_AUTOUPDATE not set"; exit 1; }

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All cloudflared tests passed!"
