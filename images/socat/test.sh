#!/bin/bash
# Smoke test for minimal-socat (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing socat version..."
v=$(docker run --rm "$IMAGE" -V 2>&1)
echo "$v" | grep -qE 'socat version 1\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected socat -V: $v"; exit 1; }
echo "$v" | grep -q 'define WITH_OPENSSL 1' || { echo "FAIL: socat built without OpenSSL"; exit 1; }
echo "✓ $(echo "$v" | grep -oE 'socat version [0-9.]+')"

net="socat-test-$$"
work=$(mktemp -d); chmod 0755 "$work"
cleanup() {
  docker rm -f "$net-tcp" "$net-tls" >/dev/null 2>&1 || true
  docker network rm "$net" >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT
docker network create --internal "$net" >/dev/null

# relay <server-name> <address>: send a line through the image as a client.
relay() {
  local out="" i
  for i in $(seq 1 20); do
    out=$(printf '%s\n' "$3" | docker run -i --rm --network "$net" "$IMAGE" -t 2 - "$2" 2>/dev/null) && [ -n "$out" ] && break
    sleep 0.5
  done
  printf '%s' "$out"
}

echo "Testing a TCP echo relay (socat server <-> socat client)..."
docker run -d --name "$net-tcp" --network "$net" "$IMAGE" TCP-LISTEN:9000,reuseaddr,fork PIPE >/dev/null
out=$(relay "$net-tcp" "TCP:$net-tcp:9000" "hello over tcp")
[ "$out" = "hello over tcp" ] || { echo "FAIL: TCP relay returned '$out'"; docker logs "$net-tcp" 2>&1 | tail; exit 1; }
echo "✓ TCP round-trip"

echo "Testing a TLS echo relay (OpenSSL addresses)..."
openssl req -x509 -newkey rsa:2048 -nodes -keyout "$work/key.pem" -out "$work/cert.pem" \
  -subj "/CN=$net-tls" -days 1 >/dev/null 2>&1
cat "$work/key.pem" "$work/cert.pem" > "$work/server.pem"; chmod 0644 "$work/server.pem" "$work/cert.pem"
docker run -d --name "$net-tls" --network "$net" -v "$work:/certs:ro" "$IMAGE" \
  OPENSSL-LISTEN:9443,cert=/certs/server.pem,verify=0,reuseaddr,fork PIPE >/dev/null
out=""
for _ in $(seq 1 20); do
  out=$(printf 'hello over tls\n' | docker run -i --rm --network "$net" -v "$work:/certs:ro" "$IMAGE" \
    -t 2 - "OPENSSL:$net-tls:9443,cafile=/certs/cert.pem" 2>"$work/tls.err") && [ -n "$out" ] && break
  sleep 0.5
done
[ "$out" = "hello over tls" ] || { echo "FAIL: TLS relay returned '$out'"; cat "$work/tls.err"; docker logs "$net-tls" 2>&1 | tail; exit 1; }
echo "✓ TLS round-trip with certificate verification"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All socat tests passed!"
