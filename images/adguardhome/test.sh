#!/bin/bash
# Smoke test for minimal-adguardhome (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing AdGuardHome version..."
ver=$(docker run --rm "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'AdGuard Home, version v[0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }
want=$(echo "$ver" | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+')

echo "Testing first run as nonroot: setup wizard -> login -> DNS blocking (offline)..."
# First launch with no config is the path that used to demand root (see the
# patch in melange.yaml); DNS binds :53 as uid 65532.
cid=$(docker run -d -p 13000:3000 -p 15353:53/udp "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
B=http://127.0.0.1:13000
pw=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
ok=0
for _ in $(seq 1 45); do
  if curl -fsS --max-time 3 "$B/control/install/get_addresses" >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: setup wizard never came up"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ setup wizard up on :3000 (first run, nonroot)"

curl -fsS -o /dev/null -X POST "$B/control/install/configure" -H 'Content-Type: application/json' \
  -d "{\"web\":{\"ip\":\"0.0.0.0\",\"port\":3000},\"dns\":{\"ip\":\"0.0.0.0\",\"port\":53},\"username\":\"admin\",\"password\":\"$pw\"}" \
  || { echo "FAIL: install/configure rejected"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ wizard configured DNS on :53"

jar=$(mktemp); trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -f "$jar"' EXIT
logged=0
for _ in $(seq 1 20); do
  if curl -fsS -o /dev/null -c "$jar" -X POST "$B/control/login" -H 'Content-Type: application/json' \
       -d "{\"name\":\"admin\",\"password\":\"$pw\"}" 2>/dev/null; then logged=1; break; fi
  sleep 1
done
[ "$logged" = 1 ] || { echo "FAIL: login failed after configure"; docker logs "$cid" 2>&1 | tail -20; exit 1; }

status=$(curl -fsS -b "$jar" "$B/control/status")
echo "$status" | grep -q '"running":true' || { echo "FAIL: DNS not running: $status"; exit 1; }
echo "$status" | grep -q "\"version\":\"$want\"" || { echo "FAIL: status version: $status"; exit 1; }
echo "✓ /control/status: DNS running, $want"

# The admin UI is go:embed'ed: the dashboard page must be served.
curl -fsS -b "$jar" "$B/" | grep -qi '<html' || { echo "FAIL: admin UI not served"; exit 1; }
echo "✓ embedded admin UI served"

curl -fsS -o /dev/null -b "$jar" -X POST "$B/control/filtering/set_rules" -H 'Content-Type: application/json' \
  -d '{"rules":["||blocked.minimal.test^"]}' || { echo "FAIL: set_rules rejected"; exit 1; }

# A real DNS query over UDP to :53 (no dig on every runner, so a raw packet).
# A blocked name answers 0.0.0.0 without any upstream resolver.
ans=$(python3 - <<'PY'
import socket, struct
q = struct.pack(">HHHHHH", 0x1234, 0x0100, 1, 0, 0, 0)
q += b"".join(bytes([len(p)]) + p.encode() for p in "blocked.minimal.test".split(".")) + b"\0"
q += struct.pack(">HH", 1, 1)
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.settimeout(3)
for _ in range(10):
    try:
        s.sendto(q, ("127.0.0.1", 15353)); r = s.recv(512); break
    except OSError:
        pass
else:
    print("noanswer"); raise SystemExit
an = struct.unpack(">H", r[6:8])[0]
print(".".join(map(str, r[-4:])) if an else "nxans")
PY
)
[ "$ans" = "0.0.0.0" ] || { echo "FAIL: blocked.minimal.test answered '$ans', want 0.0.0.0"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
echo "✓ DNS on :53 blocked blocked.minimal.test -> 0.0.0.0"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All adguardhome tests passed!"
