#!/bin/bash
# Smoke test for minimal-snmp-exporter (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing snmp-exporter version..."
ver=$(docker run --rm --entrypoint /usr/bin/snmp_exporter "$IMAGE" --version 2>&1 || true)
echo "$ver" | grep -qE 'snmp_exporter, version [0-9]+\.[0-9]+\.[0-9]+' \
  || { echo "FAIL: unexpected version output: $ver"; exit 1; }

echo "Testing snmp-exporter loads upstream snmp.yml and serves (offline)..."
cid=$(docker run -d -p 19116:9116 "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
ok=0
for _ in $(seq 1 45); do
  if curl -fsS --max-time 3 http://127.0.0.1:19116/metrics >/dev/null 2>&1; then ok=1; break; fi
  if [ -z "$(docker ps -q --filter id="$cid")" ]; then break; fi
  sleep 1
done
[ "$ok" = 1 ] || { echo "FAIL: snmp-exporter did not serve /metrics"; docker logs "$cid" 2>&1 | tail -20; exit 1; }
body=$(curl -fsS --max-time 5 http://127.0.0.1:19116/metrics)
echo "$body" | grep -q 'snmp_exporter_build_info' \
  || { echo "FAIL: snmp_exporter_build_info metric missing"; exit 1; }
echo "✓ snmp_exporter_build_info metric"
cfg=$(curl -fsS --max-time 5 http://127.0.0.1:19116/config)
echo "$cfg" | grep -q 'if_mib' \
  || { echo "FAIL: /config does not show the if_mib module from snmp.yml"; exit 1; }
echo "✓ upstream snmp.yml loaded (if_mib module present)"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All snmp-exporter tests passed!"
