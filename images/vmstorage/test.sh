#!/bin/bash
# Smoke test for minimal-vmstorage (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

P="vmstorage-test-$$"
NET="$P-net"
cleanup() {
  docker ps -aq --filter "name=^$P-" | xargs -r docker rm -f >/dev/null 2>&1 || true
  docker network rm "$NET" >/dev/null 2>&1 || true
  [ -z "${work:-}" ] || rm -rf "$work"
}
trap cleanup EXIT
docker network create "$NET" >/dev/null
ip() { docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"; }
# wait_ok URL: retry until a 2xx, print the body.
wait_ok() {
  local i out
  for i in $(seq 1 30); do
    out=$(curl -sf --max-time 5 "$1" 2>/dev/null) && { printf '%s' "$out"; return 0; }
    sleep 1
  done
  return 1
}
die() { echo "FAIL: $*"; docker ps -aq --filter "name=^$P-" | while read -r c; do docker logs "$c" 2>&1 | tail -20; done; exit 1; }

echo "Testing version..."
v=$(docker run --rm "$IMAGE" --version 2>&1)
echo "$v" | grep -qE '^vmstorage-v[0-9]+\.[0-9]+\.[0-9]+' || die "unexpected version: $v"
echo "✓ $v"

echo "Verifying non-root..."
u=$(docker inspect -f '{{.Config.User}}' "$IMAGE")
[ "$u" = 65532 ] || die "runs as '$u', want 65532"

echo "Testing vmstorage starts and writes to its data dir..."
docker run -d --name "$P-st" --network "$NET" "$IMAGE" >/dev/null
S=$(ip "$P-st")
h=$(wait_ok "http://$S:8482/health") || die "vmstorage not healthy"
[ "$h" = OK ] || die "health: $h"
snap=$(curl -sf -X POST "http://$S:8482/snapshot/create") || die "snapshot/create"
echo "$snap" | grep -q '"status":"ok"' || die "snapshot not created: $snap"
name=$(echo "$snap" | sed -n 's/.*"snapshot":"\([^"]*\)".*/\1/p')
l=$(curl -sf "http://$S:8482/snapshot/list") || die "snapshot/list"
echo "$l" | grep -q "$name" || die "snapshot $name not listed: $l"
echo "✓ snapshot $name created in /vmstorage-data"

# --- full cluster round-trip (vminsert -> vmstorage -> vmselect) -------------
# Each CI job builds only its own image, so the other two components come from
# a local build (`make vmstorage vminsert vmselect`) or the published image.
# Before the first publish neither exists and only the checks above run.
sibling() {
  local want="$1" c
  for c in "${IMAGE/minimal-vmstorage/minimal-$want}" "ghcr.io/rtvkiz/minimal-$want:latest"; do
    if docker image inspect "$c" >/dev/null 2>&1 || docker pull -q "$c" >/dev/null 2>&1; then
      printf '%s' "$c"; return 0
    fi
  done
  return 1
}
IMG_vminsert=$IMAGE; IMG_vmselect=$IMAGE; IMG_vmstorage=$IMAGE
ok=true
for s in vminsert vmselect vmstorage; do
  [ "$s" = vmstorage ] && continue
  img=$(sibling "$s") || { ok=false; break; }
  printf -v "IMG_$s" %s "$img"
done
if [ "$ok" = true ]; then
  echo "Testing cluster round-trip (insert -> storage -> select)..."
  docker run -d --name "$P-rt-st" --network "$NET" "$IMG_vmstorage" >/dev/null
  docker run -d --name "$P-rt-in" --network "$NET" "$IMG_vminsert" -storageNode="$P-rt-st:8400" >/dev/null
  docker run -d --name "$P-rt-se" --network "$NET" "$IMG_vmselect" -storageNode="$P-rt-st:8401" >/dev/null
  wait_ok "http://$(ip "$P-rt-st"):8482/health" >/dev/null || die "vmstorage not healthy"
  IN=$(ip "$P-rt-in"); SE=$(ip "$P-rt-se")
  wait_ok "http://$IN:8480/health" >/dev/null || die "vminsert not healthy"
  wait_ok "http://$SE:8481/health" >/dev/null || die "vmselect not healthy"
  ts=$(( ($(date +%s) - 120) * 1000 ))
  got=""
  for i in $(seq 1 30); do
    curl -sf --max-time 5 -X POST --data-binary "smoke_metric{job=\"roundtrip\"} 42 $ts" \
      "http://$IN:8480/insert/0/prometheus/api/v1/import/prometheus" >/dev/null 2>&1 || true
    curl -sf --max-time 5 -X POST "http://$(ip "$P-rt-st"):8482/internal/force_flush" >/dev/null 2>&1 || true
    got=$(curl -sf --max-time 5 "http://$SE:8481/select/0/prometheus/api/v1/export?match[]=smoke_metric" 2>/dev/null || true)
    echo "$got" | grep -q '"values":\[42' && break
    sleep 1
  done
  echo "$got" | grep -q '"job":"roundtrip"' && echo "$got" | grep -q '"values":\[42' \
    || die "sample did not come back through vmselect: $got"
  echo "✓ cluster round-trip: $got"
else
  echo "NOTE: cluster round-trip skipped — sibling images not available yet (first publish)"
fi

echo "Verifying no shell..."
if docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" >/dev/null 2>&1; then die "shell found"; fi
echo "✓ no shell"

echo "All vmstorage tests passed!"
