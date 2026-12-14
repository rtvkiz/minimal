"""Minimal FastCGI client for the roundcube smoke test.

Sends one request straight to PHP-FPM (no web server in the image) and
prints the raw CGI response (headers + body). Supports what a Roundcube
login round-trip needs: query string, PATH_INFO, a cookie and a POST body.
"""
import argparse
import socket
import struct
import sys

p = argparse.ArgumentParser()
p.add_argument("host")
p.add_argument("port", type=int)
p.add_argument("script", help="SCRIPT_FILENAME, e.g. /var/www/html/public_html/index.php")
p.add_argument("--query", default="")
p.add_argument("--path-info", default="")
p.add_argument("--cookie", default="")
p.add_argument("--post", default=None, help="urlencoded body; switches to POST")
a = p.parse_args()

docroot = "/var/www/html/public_html"
script_name = a.script[len(docroot):] if a.script.startswith(docroot) else a.script
uri = script_name + a.path_info + ("?" + a.query if a.query else "")
body = (a.post or "").encode()


def rec(t, rid, data=b""):
    pad = (8 - len(data) % 8) % 8
    return struct.pack("!BBHHBB", 1, t, rid, len(data), pad, 0) + data + b"\0" * pad


def enc(n, v):
    n, v = n.encode(), v.encode()

    def ln(x):
        return struct.pack("!B", len(x)) if len(x) < 128 else struct.pack("!I", len(x) | 0x80000000)

    return ln(n) + ln(v) + n + v


params = {
    "SCRIPT_FILENAME": a.script, "SCRIPT_NAME": script_name, "PATH_INFO": a.path_info,
    "REQUEST_METHOD": "POST" if a.post is not None else "GET",
    "REQUEST_URI": uri, "QUERY_STRING": a.query, "DOCUMENT_ROOT": docroot,
    "SERVER_PROTOCOL": "HTTP/1.1", "GATEWAY_INTERFACE": "CGI/1.1",
    "SERVER_SOFTWARE": "smoketest", "REMOTE_ADDR": "127.0.0.1", "SERVER_NAME": "localhost",
    "HTTP_HOST": "localhost", "SERVER_PORT": "80", "HTTP_USER_AGENT": "minimal-smoketest",
}
if a.cookie:
    params["HTTP_COOKIE"] = a.cookie
if a.post is not None:
    params["CONTENT_TYPE"] = "application/x-www-form-urlencoded"
    params["CONTENT_LENGTH"] = str(len(body))

s = socket.create_connection((a.host, a.port), timeout=25)
s.sendall(rec(1, 1, struct.pack("!HB5x", 1, 0)))
s.sendall(rec(4, 1, b"".join(enc(k, v) for k, v in params.items())))
s.sendall(rec(4, 1))
if body:
    s.sendall(rec(5, 1, body))
s.sendall(rec(5, 1))
out = b""
while True:
    hdr = s.recv(8)
    if len(hdr) < 8:
        break
    _, t, _, clen, plen, _ = struct.unpack("!BBHHBB", hdr)
    data = b""
    while len(data) < clen + plen:
        chunk = s.recv(clen + plen - len(data))
        if not chunk:
            break
        data += chunk
    if t == 6:
        out += data[:clen]
    elif t == 7:
        sys.stderr.write(data[:clen].decode("utf8", "replace"))
    elif t == 3:
        break
sys.stdout.write(out.decode("utf8", "replace"))
