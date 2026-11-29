#!/bin/bash
# Smoke test for minimal-k8s-sidecar (prod).
set -eu  # NB: no pipefail — `docker run | grep` is SIGPIPE-prone

: "${IMAGE:?IMAGE env var required}"

echo "Testing k8s-sidecar modules import..."
imp=$(docker run --rm --entrypoint /opt/k8s-sidecar/venv/bin/python "$IMAGE" -c "import sidecar, kubernetes; print('import-ok', kubernetes.__version__)" 2>&1 || true)
echo "$imp" | grep -q 'import-ok' || { echo "FAIL: imports failed: $imp"; exit 1; }

# A real round trip with no cluster: a stub Kubernetes API (python3 on the host)
# serves one labelled ConfigMap; the sidecar runs in METHOD=LIST mode (list once,
# write, exit) through a kubeconfig that points at the stub.
echo "Testing k8s-sidecar writes a labelled ConfigMap to its folder (offline)..."
work=$(mktemp -d); chmod 0777 "$work"; mkdir -m 0777 "$work/out"
port=18443
cat > "$work/api.py" <<'PY'
import json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
CM = {"kind": "ConfigMapList", "apiVersion": "v1", "metadata": {"resourceVersion": "1"},
      "items": [{"metadata": {"name": "dash", "namespace": "default", "resourceVersion": "1",
                              "labels": {"grafana_dashboard": "1"}},
                 "data": {"hello.json": "{\"minimal\": true}"}}]}
class H(BaseHTTPRequestHandler):
    def do_GET(self):
        body = json.dumps(CM if "/configmaps" in self.path else {"kind": "Status"}).encode()
        self.send_response(200); self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
PY
cat > "$work/kubeconfig" <<YAML
apiVersion: v1
kind: Config
clusters: [{name: stub, cluster: {server: "http://127.0.0.1:$port"}}]
users: [{name: stub, user: {token: stub}}]
contexts: [{name: stub, context: {cluster: stub, user: stub, namespace: default}}]
current-context: stub
YAML
# sidecar.py always reads the pod's service-account namespace file (Kubernetes
# mounts it in every pod), so the test provides one at the same path.
printf 'default' > "$work/namespace"
chmod 0644 "$work/api.py" "$work/kubeconfig" "$work/namespace"
python3 "$work/api.py" "$port" & api=$!
trap 'kill "$api" 2>/dev/null || true; rm -rf "$work"' EXIT
sleep 1
out=$(timeout 90 docker run --rm --network host -v "$work:/w" -v "$work/namespace:/var/run/secrets/kubernetes.io/serviceaccount/namespace:ro" \
  -e KUBECONFIG=/w/kubeconfig -e LABEL=grafana_dashboard -e FOLDER=/w/out \
  -e METHOD=LIST -e NAMESPACE=default -e HEALTH_PORT=18080 "$IMAGE" 2>&1 || true)
[ -s "$work/out/hello.json" ] || { echo "FAIL: sidecar did not write hello.json"; echo "$out" | tail -20; exit 1; }
echo "✓ ConfigMap data written to the target folder"

echo "Verifying non-root..."
uid=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$uid" = "65532" ] || { echo "FAIL: expected uid 65532, got '$uid'"; exit 1; }

echo "Verifying no shell..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c "echo x" 2>/dev/null \
  && { echo "FAIL: shell found!"; exit 1; } \
  || echo "No shell (as expected)"

echo "All k8s-sidecar tests passed!"
