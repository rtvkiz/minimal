#!/bin/bash
# Smoke test for minimal-openresty (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone
: "${IMAGE:?IMAGE env var required}"

echo "Testing openresty version..."
v=$(docker run --rm --entrypoint /usr/local/openresty/nginx/sbin/nginx "$IMAGE" -V 2>&1)
echo "$v" | grep -qE 'nginx version: openresty/1\.[0-9]+\.[0-9]+\.[0-9]+' || { echo "FAIL: unexpected nginx -V: $v"; exit 1; }
for m in http_ssl_module http_v2_module stream_ssl_module ngx_lua; do
  echo "$v" | grep -q "$m" || { echo "FAIL: built without $m"; exit 1; }
done
echo "✓ $(echo "$v" | head -1)"

echo "Testing the packaged config passes nginx -t..."
t=$(docker run --rm --entrypoint /usr/local/openresty/nginx/sbin/nginx "$IMAGE" -t 2>&1) \
  || { echo "FAIL: nginx -t: $t"; exit 1; }

work=$(mktemp -d); chmod 0755 "$work"
cat > "$work/default.conf" <<'CONF'
lua_shared_dict hits 1m;
server {
    listen 8080;
    location = /healthz { return 200 "ok\n"; }
    location = /lua {
        default_type application/json;
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local str = require "resty.string"
            local n = ngx.shared.hits:incr("n", 1, 0)
            ngx.say(cjson.encode({ hello = ngx.var.arg_name, n = n,
                                   md5 = ngx.md5("minimal"), hex = str.to_hex("ok") }))
        }
    }
    location = /proxied { proxy_pass http://127.0.0.1:8080/lua?name=via-proxy; }
}
CONF
chmod 0644 "$work/default.conf"

echo "Starting OpenResty with a Lua site..."
cid=$(docker run -d -p 127.0.0.1:18082:8080 -v "$work/default.conf:/etc/nginx/conf.d/default.conf:ro" "$IMAGE")
trap 'docker rm -f "$cid" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
ok=0
for _ in $(seq 1 30); do
  if curl -fsS --max-time 3 http://127.0.0.1:18082/healthz >/dev/null 2>&1; then ok=1; break; fi
  [ -n "$(docker ps -q --filter id="$cid")" ] || break
  sleep 0.5
done
[ "$ok" = 1 ] || { echo "FAIL: server never answered"; docker logs "$cid" 2>&1 | tail -20; exit 1; }

echo "Testing content_by_lua with cjson, resty.string and a shared dict..."
a=$(curl -fsS --max-time 5 'http://127.0.0.1:18082/lua?name=smoke')
b=$(curl -fsS --max-time 5 'http://127.0.0.1:18082/lua?name=smoke')
echo "$a" | grep -q '"hello":"smoke"' || { echo "FAIL: lua response: $a"; exit 1; }
md5=$(printf minimal | md5sum | cut -d' ' -f1)
echo "$a" | grep -q "\"md5\":\"$md5\"" || { echo "FAIL: ngx.md5: $a"; exit 1; }
echo "$a" | grep -q '"hex":"6f6b"' || { echo "FAIL: resty.string: $a"; exit 1; }
echo "$b" | grep -q '"n":2' || { echo "FAIL: shared dict did not count across requests: $a / $b"; exit 1; }
echo "✓ Lua, cjson, resty.string and lua_shared_dict work"

echo "Testing proxy_pass (proxy temp path writable as nonroot)..."
p=$(curl -fsS --max-time 5 http://127.0.0.1:18082/proxied)
echo "$p" | grep -q '"hello":"via-proxy"' || { echo "FAIL: proxied response: $p"; exit 1; }
echo "✓ proxied through upstream"

docker logs "$cid" 2>&1 | grep -q '"GET /lua?name=smoke HTTP/1.1" 200' || { echo "FAIL: access log not on stdout"; docker logs "$cid" 2>&1 | tail; exit 1; }
echo "✓ access log on stdout"

echo "Testing the stock default site..."
cid2=$(docker run -d -p 127.0.0.1:18083:8080 "$IMAGE")
ok=0
for _ in $(seq 1 30); do
  if curl -fsS --max-time 3 http://127.0.0.1:18083/ 2>/dev/null | grep -qi openresty; then ok=1; break; fi
  sleep 0.5
done
docker rm -f "$cid2" >/dev/null 2>&1 || true
[ "$ok" = 1 ] || { echo "FAIL: default site did not serve the OpenResty welcome page"; exit 1; }
echo "✓ default site on 8080"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell and no Perl tooling..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; }
docker run --rm --entrypoint /usr/bin/perl "$IMAGE" -v >/dev/null 2>&1 \
  && { echo "FAIL: perl found!"; exit 1; }
echo "No shell, no perl (as expected)"

echo "All openresty tests passed!"
