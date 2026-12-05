#!/bin/bash
# Smoke test for minimal-fake-gcs-server (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

work=$(mktemp -d); chmod 0755 "$work"
mkdir -p "$work/seed"
printf 'seeded object' > "$work/seed/hello.txt"
chmod -R a+rX "$work"

echo "Starting fake-gcs-server (http, filesystem backend) with a seeded bucket..."
cid=$(docker run -d -p 127.0.0.1:14443:4443 -v "$work:/data:ro" "$IMAGE" -scheme http -port 4443)
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
B=http://127.0.0.1:14443/storage/v1
ok=0
for _ in $(seq 1 30); do
  if curl -fsS --max-time 3 "$B/b" >/dev/null 2>&1; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 0.5
done
[ "$ok" = 1 ] || { echo "FAIL: JSON API never answered"; docker logs "$cid" 2>&1 | tail -20; exit 1; }

echo "Testing the seeded bucket and object..."
b=$(curl -fsS --max-time 5 "$B/b")
echo "$b" | grep -q '"name": *"seed"' || { echo "FAIL: bucket list: $b"; exit 1; }
got=$(curl -fsS --max-time 5 "$B/b/seed/o/hello.txt?alt=media")
[ "$got" = "seeded object" ] || { echo "FAIL: seeded object: $got"; exit 1; }
echo "✓ /data seeded bucket 'seed' with its object"

echo "Testing create bucket, media upload and download..."
curl -fsS --max-time 5 -X POST -H 'Content-Type: application/json' -d '{"name":"smoke"}' "$B/b" >/dev/null
curl -fsS --max-time 5 -X POST -H 'Content-Type: text/plain' --data-binary 'uploaded object' \
  "http://127.0.0.1:14443/upload/storage/v1/b/smoke/o?uploadType=media&name=dir/up.txt" >/dev/null
got=$(curl -fsS --max-time 5 "$B/b/smoke/o/dir%2Fup.txt?alt=media")
[ "$got" = "uploaded object" ] || { echo "FAIL: uploaded object: $got"; exit 1; }
meta=$(curl -fsS --max-time 5 "$B/b/smoke/o/dir%2Fup.txt")
echo "$meta" | grep -q '"size": *"15"' || { echo "FAIL: object metadata: $meta"; exit 1; }
echo "✓ bucket created, object uploaded to /storage and read back"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All fake-gcs-server tests passed!"
