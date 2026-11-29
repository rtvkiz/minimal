#!/bin/bash
# Smoke test for minimal-wildfly (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing wildfly version..."
ver=$(docker run --rm "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'WildFly.* [0-9]+\.[0-9]+\.[0-9]+\.Final' || { echo "FAIL: unexpected --version output: $ver"; exit 1; }

echo "Testing wildfly boots read-only and serves a deployed WAR (offline)..."
work=$(mktemp -d); chmod 0777 "$work"
python3 - "$work/smoke.war" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w") as z:
    z.writestr("index.html", "<html><body>minimal-wildfly-smoke</body></html>")
PY
chmod 0644 "$work/smoke.war"
cid=$(docker run -d -p 18080:8080 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
ok=0
for _ in $(seq 1 120); do
  if curl -fsS --max-time 3 http://127.0.0.1:18080/ >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: wildfly did not answer http://127.0.0.1:18080/"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
docker cp "$work/smoke.war" "$cid:/var/lib/wildfly/deployments/smoke.war"
got=0
for _ in $(seq 1 60); do
  body=$(curl -fsS --max-time 5 http://127.0.0.1:18080/smoke/ 2>/dev/null || true)
  if echo "$body" | grep -q 'minimal-wildfly-smoke'; then got=1; break; fi
  sleep 1
done
[ "$got" = 1 ] || { echo "FAIL: deployed WAR never served /smoke/"; docker logs "$cid" 2>&1 | tail -30; exit 1; }
echo "✓ WAR hot-deployed from /var/lib/wildfly/deployments and served"
docker logs "$cid" 2>&1 | grep -q 'WFLYSRV0025' || { echo "FAIL: no WFLYSRV0025 started line"; exit 1; }
if docker logs "$cid" 2>&1 | grep -qE 'ERROR.*(WFLYDS0042|denied|Read-only)'; then
  echo "FAIL: server logged a write/permission error"; docker logs "$cid" 2>&1 | grep ERROR | head; exit 1
fi
echo "✓ booted with no write or permission errors"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All wildfly tests passed!"
