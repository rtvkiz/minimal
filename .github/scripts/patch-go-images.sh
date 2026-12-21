#!/usr/bin/env bash
# shellcheck disable=SC2034  # every array here is consumed by patch-go-deps.yml
#
# Per-image registration for .github/workflows/patch-go-deps.yml, sourced by its
# "Scan Go images and generate patches" step. Onboarding a Go image means adding
# it to MODROOTS, MAIN_MODULES and BUILD_MARKERS below (make check-autoupdate
# enforces all three; see docs/onboarding.md §10).
#
# This lives outside the workflow because the step's run: script crossed 64 KiB
# as the catalog grew. actionlint pipes each run: script into shellcheck's stdin
# before starting it, so a script larger than the kernel pipe buffer (65536 B)
# deadlocks the lint forever (rhysd/actionlint#712, open, unfixed upstream).
# Keeping the data here keeps the run: block far below that and lets it shrink
# rather than grow with every image.

# Split $ from {{ so the values stay melange template vars ({{package.version}}).
D='$'

# Build dirs per image. Values are space-separated when an image is
# a multi-module monorepo (e.g. etcd's server/etcdctl/etcdutl each
# have their own go.mod; patching only the root has no effect on
# the built binaries). For single-module images, one path suffices.
declare -A MODROOTS=(
  [temporal-ui-server]="/home/build/ui-server-${D}{{package.version}}"
  [temporal-admin-tools]="/home/build/temporal-${D}{{package.version}}"
  [temporal-server]="/home/build/temporal-${D}{{package.version}}"
  [metallb]="/home/build/metallb-${D}{{package.version}}"
  [victoria-logs]="/home/build/VictoriaLogs-${D}{{package.version}}"
  [headscale]="/home/build/headscale-${D}{{package.version}}"
  [postgres-exporter]="/home/build/postgres_exporter-${D}{{package.version}}"
  [reloader]="/home/build/Reloader-${D}{{package.version}}"
  [flagger]="/home/build/flagger-${D}{{package.version}}"
  [kyverno]="/home/build/kyverno-${D}{{package.version}}"
  [external-secrets]="/home/build/external-secrets-${D}{{package.version}}"
  [kube-state-metrics]="/home/build/kube-state-metrics-${D}{{package.version}}"
  [redis-exporter]="/home/build/redis-exporter-${D}{{package.version}}"
  [caddy]="/home/build/caddy-${D}{{package.version}}"
  [traefik]="/home/build/traefik-${D}{{package.version}}"
  [nats]="/home/build/nats-server-${D}{{package.version}}"
  [minio]="/home/build/minio-${D}{{vars.minio_release}}"
  [prometheus]="/home/build/prometheus-${D}{{package.version}}"
  [alertmanager]="/home/build/alertmanager-${D}{{package.version}}"
  [etcd]="/home/build/etcd-${D}{{package.version}}/server /home/build/etcd-${D}{{package.version}}/etcdctl /home/build/etcd-${D}{{package.version}}/etcdutl"
  [jaeger]="/home/build/jaeger-${D}{{package.version}}"
  [victoria-metrics]="/home/build/VictoriaMetrics-${D}{{package.version}}"
  [otelcol]="/home/build/opentelemetry-collector-${D}{{package.version}}/cmd/otelcorecol"
  [gitea]="/home/build/gitea-${D}{{package.version}}"
  [coredns]="/home/build/coredns-${D}{{package.version}}"
  # openbao is a multi-module monorepo: api/, sdk/, and each of
  # api/auth/{approle,jwt,kubernetes,ldap,userpass} have their own
  # go.mod, and their packages get linked into the bao binary.
  # Patching only the root left transitive CVEs in those modules
  # unbumped (root cause of our openbao CVE delta vs wolfi-dev/os).
  [openbao]="/home/build/openbao-${D}{{package.version}} /home/build/openbao-${D}{{package.version}}/api /home/build/openbao-${D}{{package.version}}/sdk /home/build/openbao-${D}{{package.version}}/api/auth/approle /home/build/openbao-${D}{{package.version}}/api/auth/jwt /home/build/openbao-${D}{{package.version}}/api/auth/kubernetes /home/build/openbao-${D}{{package.version}}/api/auth/ldap /home/build/openbao-${D}{{package.version}}/api/auth/userpass"
  [loki]="/home/build/loki-${D}{{package.version}}"
  [helm]="/home/build/helm-${D}{{package.version}}"
  [kubectl]="/home/build/kubernetes-${D}{{package.version}}"
  [consul]="/home/build/consul-${D}{{package.version}}"
  [mailpit]="/home/build/mailpit-${D}{{package.version}}"
  [registry]="/home/build/distribution-${D}{{package.version}}"
  [tempo]="/home/build/tempo-${D}{{package.version}}"
  [telegraf]="/home/build/telegraf-${D}{{package.version}}"
  [mimir]="/home/build/mimir-${D}{{package.version}}"
  [opentofu]="/home/build/opentofu-${D}{{package.version}}"
  [trivy]="/home/build/trivy-${D}{{package.version}}"
  [thanos]="/home/build/thanos-${D}{{package.version}}"
  [cosign]="/home/build/cosign-${D}{{package.version}}"
  [zot]="/home/build/zot-${D}{{package.version}}"
  [syncthing]="/home/build/syncthing-${D}{{package.version}}"
  [nsq]="/home/build/nsq-${D}{{package.version}}"
  [gitlab-runner]="/home/build/gitlab-runner-v${D}{{package.version}}"
  [gitlab-runner-helper]="/home/build/gitlab-runner-v${D}{{package.version}}"
  [ryuk]="/home/build/ryuk-${D}{{package.version}}"
  [cloudflared]="/home/build/cloudflared-${D}{{package.version}}"
  [gatus]="/home/build/gatus-${D}{{package.version}}"
  [fake-gcs-server]="/home/build/fake-gcs-server-${D}{{package.version}}"
  [toxiproxy]="/home/build/toxiproxy-${D}{{package.version}}"
  [crossplane]="/home/build/crossplane-${D}{{package.version}}"
  [k6]="/home/build/k6-${D}{{package.version}}"
  [vmagent]="/home/build/vmagent-${D}{{package.version}}"
  [vmalert]="/home/build/vmalert-${D}{{package.version}}"
  [vmauth]="/home/build/vmauth-${D}{{package.version}}"
  [vminsert]="/home/build/vminsert-${D}{{package.version}}"
  [vmselect]="/home/build/vmselect-${D}{{package.version}}"
  [vmstorage]="/home/build/vmstorage-${D}{{package.version}}"
  [buildkit]="/home/build/buildkit-${D}{{package.version}}"
  [syft]="/home/build/syft-${D}{{package.version}}"
  [grype]="/home/build/grype-${D}{{package.version}}"
  [node-exporter]="/home/build/node_exporter-${D}{{package.version}}"
  [blackbox-exporter]="/home/build/blackbox_exporter-${D}{{package.version}}"
  [pushgateway]="/home/build/pushgateway-${D}{{package.version}}"
  [oras]="/home/build/oras-${D}{{package.version}}"
  [gitleaks]="/home/build/gitleaks-${D}{{package.version}}"
  [step-cli]="/home/build/step-cli-${D}{{package.version}}"
  [opa]="/home/build/opa-${D}{{package.version}}"
  [osv-scanner]="/home/build/osv-scanner-${D}{{package.version}}"
  [notation]="/home/build/notation-${D}{{package.version}}"
  [conftest]="/home/build/conftest-${D}{{package.version}}"
  [kubeconform]="/home/build/kubeconform-${D}{{package.version}}"
  [kube-bench]="/home/build/kube-bench-${D}{{package.version}}"
  [trufflehog]="/home/build/trufflehog-${D}{{package.version}}"
  [dex]="/home/build/dex-${D}{{package.version}}"
  [tailscale]="/home/build/tailscale-${D}{{package.version}}"
  [descheduler]="/home/build/descheduler-${D}{{package.version}}"
  [kube-vip]="/home/build/kube-vip-${D}{{package.version}}"
  [rclone]="/home/build/rclone-${D}{{package.version}}"
  [restic]="/home/build/restic-${D}{{package.version}}"
  [seaweedfs]="/home/build/seaweedfs-${D}{{package.version}}"
  [oauth2-proxy]="/home/build/oauth2-proxy-${D}{{package.version}}"
  [flux]="/home/build/flux-${D}{{package.version}}"
  [external-dns]="/home/build/external-dns-${D}{{package.version}}"
  [metrics-server]="/home/build/metrics-server-${D}{{package.version}}"
  [velero]="/home/build/velero-${D}{{package.version}}"
  [kaniko]="/home/build/kaniko-${D}{{package.version}}"
  [step-ca]="/home/build/step-ca-${D}{{package.version}}"
  [skopeo]="/home/build/skopeo-${D}{{package.version}}"
  [kustomize]="/home/build/kustomize-${D}{{package.version}}/kustomize"
  [sops]="/home/build/sops-${D}{{package.version}}"
  [crane]="/home/build/crane-${D}{{package.version}}"
  [kubeseal]="/home/build/kubeseal-${D}{{package.version}}"
  [cmctl]="/home/build/cmctl-${D}{{package.version}}"
  [sealed-secrets]="/home/build/sealed-secrets-${D}{{package.version}}"
  [cloudnative-pg]="/home/build/cloudnative-pg-${D}{{package.version}}"
  [argo-rollouts]="/home/build/argo-rollouts-${D}{{package.version}}"
  [keda]="/home/build/keda-${D}{{package.version}}"
  [karpenter]="/home/build/karpenter-${D}{{package.version}}"
  [argo-cd]="/home/build/argo-cd-${D}{{package.version}}"
  [argo-cd-repo-server]="/home/build/argo-cd-repo-server-${D}{{package.version}}"
  [trust-manager]="/home/build/trust-manager-${D}{{package.version}}"
  [chartmuseum]="/home/build/chartmuseum-${D}{{package.version}}"
  [prometheus-operator]="/home/build/prometheus-operator-${D}{{package.version}}"
  [kube-rbac-proxy]="/home/build/kube-rbac-proxy-${D}{{package.version}}"
  [percona-xtradb-cluster-operator]="/home/build/percona-xtradb-cluster-operator-${D}{{package.version}}"
  [kong-ingress-controller]="/home/build/kong-ingress-controller-${D}{{package.version}}"
  [amazon-cloudwatch-agent]="/home/build/amazon-cloudwatch-agent-${D}{{package.version}}"
  [aws-xray-daemon]="/home/build/aws-xray-daemon-${D}{{package.version}}"
  [aws-load-balancer-controller]="/home/build/aws-load-balancer-controller-${D}{{package.version}}"
  [aws-ebs-csi-driver]="/home/build/aws-ebs-csi-driver-${D}{{package.version}}"
  [gatekeeper]="/home/build/gatekeeper-${D}{{package.version}}"
  [envoy-gateway]="/home/build/envoy-gateway-${D}{{package.version}}"
  [falcosidekick]="/home/build/falcosidekick-${D}{{package.version}}"
  [whoami]="/home/build/whoami-${D}{{package.version}}"
  [aws-node-termination-handler]="/home/build/aws-node-termination-handler-${D}{{package.version}}"
  [cadvisor]="/home/build/cadvisor-${D}{{package.version}}/cmd"
  [nginx-prometheus-exporter]="/home/build/nginx-prometheus-exporter-${D}{{package.version}}"
  [memcached-exporter]="/home/build/memcached-exporter-${D}{{package.version}}"
  [helm-exporter]="/home/build/helm-exporter-${D}{{package.version}}"
  [local-path-provisioner]="/home/build/local-path-provisioner-${D}{{package.version}}"
  [velero-plugin-for-aws]="/home/build/velero-plugin-for-aws-${D}{{package.version}}"
  [hydra]="/home/build/hydra-${D}{{package.version}}"
  [kratos]="/home/build/kratos-${D}{{package.version}}"
  [oathkeeper]="/home/build/oathkeeper-${D}{{package.version}}"
  [keto]="/home/build/keto-${D}{{package.version}}"
  [statsd-exporter]="/home/build/statsd-exporter-${D}{{package.version}}"
  [graphite-exporter]="/home/build/graphite-exporter-${D}{{package.version}}"
  [consul-exporter]="/home/build/consul-exporter-${D}{{package.version}}"
  [snmp-exporter]="/home/build/snmp-exporter-${D}{{package.version}}"
  [kafka-exporter]="/home/build/kafka-exporter-${D}{{package.version}}"
  [mysqld-exporter]="/home/build/mysqld-exporter-${D}{{package.version}}"
  [elasticsearch-exporter]="/home/build/elasticsearch-exporter-${D}{{package.version}}"
  [apache-exporter]="/home/build/apache-exporter-${D}{{package.version}}"
  [mongodb-exporter]="/home/build/mongodb-exporter-${D}{{package.version}}"
  [configmap-reload]="/home/build/configmap-reload-${D}{{package.version}}"
  [contour]="/home/build/contour-${D}{{package.version}}"
  [cluster-autoscaler]="/home/build/cluster-autoscaler-${D}{{package.version}}/cluster-autoscaler"
  [helmfile]="/home/build/helmfile-${D}{{package.version}}"
  [regctl]="/home/build/regctl-${D}{{package.version}}"
  [stern]="/home/build/stern-${D}{{package.version}}"
  [prometheus-nats-exporter]="/home/build/prometheus-nats-exporter-${D}{{package.version}}"
  [grafana]="/home/build/grafana-${D}{{package.version}}"
  [adguardhome]="/home/build/adguardhome-${D}{{package.version}}"
  [authelia]="/home/build/authelia-${D}{{package.version}}"
  [woodpecker-agent]="/home/build/woodpecker-${D}{{package.version}}"
  [woodpecker-server]="/home/build/woodpecker-${D}{{package.version}}"
)

# Main module path per image. Grype's buildinfo scan reports the
# image's own module as a go-module match, so when upstream publishes
# a CVE against that module path the script would emit
# `go get <self>@<ver>`, which Go rejects with
# "package X is in the main module, so can't request version Y".
# Listing the main module here lets the FIXES filter drop self-bumps.
declare -A MAIN_MODULES=(
  [temporal-ui-server]="github.com/temporalio/ui-server/v2"
  [temporal-admin-tools]="go.temporal.io/server"
  [temporal-server]="go.temporal.io/server"
  [metallb]="go.universe.tf/metallb"
  [victoria-logs]="github.com/VictoriaMetrics/VictoriaLogs"
  [headscale]="github.com/juanfont/headscale"
  [postgres-exporter]="github.com/prometheus-community/postgres_exporter"
  [reloader]="github.com/stakater/Reloader"
  [flagger]="github.com/fluxcd/flagger"
  [kyverno]="github.com/kyverno/kyverno"
  [external-secrets]="github.com/external-secrets/external-secrets"
  [kube-state-metrics]="k8s.io/kube-state-metrics/v2"
  [redis-exporter]="github.com/oliver006/redis_exporter"
  [caddy]="github.com/caddyserver/caddy/v2"
  [traefik]="github.com/traefik/traefik/v3"
  [nats]="github.com/nats-io/nats-server/v2"
  [minio]="github.com/minio/minio"
  [prometheus]="github.com/prometheus/prometheus"
  [alertmanager]="github.com/prometheus/alertmanager"
  [etcd]="go.etcd.io/etcd/server/v3"
  [jaeger]="github.com/jaegertracing/jaeger"
  [victoria-metrics]="github.com/VictoriaMetrics/VictoriaMetrics"
  [otelcol]="go.opentelemetry.io/collector"
  [gitea]="code.gitea.io/gitea"
  [coredns]="github.com/coredns/coredns"
  [openbao]="github.com/openbao/openbao"
  [loki]="github.com/grafana/loki/v3"
  [helm]="helm.sh/helm/v3"
  [kubectl]="k8s.io/kubernetes"
  [consul]="github.com/hashicorp/consul"
  [mailpit]="github.com/axllent/mailpit"
  [registry]="github.com/distribution/distribution/v3"
  [tempo]="github.com/grafana/tempo"
  [telegraf]="github.com/influxdata/telegraf"
  [mimir]="github.com/grafana/mimir"
  [opentofu]="github.com/opentofu/opentofu"
  [trivy]="github.com/aquasecurity/trivy"
  [thanos]="github.com/thanos-io/thanos"
  [cosign]="github.com/sigstore/cosign/v3"
  [zot]="zotregistry.dev/zot/v2"
  [syncthing]="github.com/syncthing/syncthing"
  [nsq]="github.com/nsqio/nsq"
  [gitlab-runner]="gitlab.com/gitlab-org/gitlab-runner"
  [gitlab-runner-helper]="gitlab.com/gitlab-org/gitlab-runner"
  [ryuk]="github.com/testcontainers/moby-ryuk"
  [cloudflared]="github.com/cloudflare/cloudflared"
  [gatus]="github.com/TwiN/gatus/v5"
  [fake-gcs-server]="github.com/fsouza/fake-gcs-server"
  [toxiproxy]="github.com/Shopify/toxiproxy/v2"
  [crossplane]="github.com/crossplane/crossplane/v2"
  [k6]="go.k6.io/k6/v2"
  [vmagent]="github.com/VictoriaMetrics/VictoriaMetrics"
  [vmalert]="github.com/VictoriaMetrics/VictoriaMetrics"
  [vmauth]="github.com/VictoriaMetrics/VictoriaMetrics"
  [vminsert]="github.com/VictoriaMetrics/VictoriaMetrics"
  [vmselect]="github.com/VictoriaMetrics/VictoriaMetrics"
  [vmstorage]="github.com/VictoriaMetrics/VictoriaMetrics"
  [buildkit]="github.com/moby/buildkit"
  [syft]="github.com/anchore/syft"
  [grype]="github.com/anchore/grype"
  [node-exporter]="github.com/prometheus/node_exporter"
  [blackbox-exporter]="github.com/prometheus/blackbox_exporter"
  [pushgateway]="github.com/prometheus/pushgateway"
  [oras]="oras.land/oras"
  [gitleaks]="github.com/zricethezav/gitleaks/v8"
  [step-cli]="github.com/smallstep/cli"
  [opa]="github.com/open-policy-agent/opa"
  [osv-scanner]="github.com/google/osv-scanner/v2"
  [notation]="github.com/notaryproject/notation/v2"
  [conftest]="github.com/open-policy-agent/conftest"
  [kubeconform]="github.com/yannh/kubeconform"
  [kube-bench]="github.com/aquasecurity/kube-bench"
  [trufflehog]="github.com/trufflesecurity/trufflehog/v3"
  [dex]="github.com/dexidp/dex"
  [tailscale]="tailscale.com"
  [descheduler]="sigs.k8s.io/descheduler"
  [kube-vip]="github.com/kube-vip/kube-vip"
  [rclone]="github.com/rclone/rclone"
  [restic]="github.com/restic/restic"
  [seaweedfs]="github.com/seaweedfs/seaweedfs"
  [oauth2-proxy]="github.com/oauth2-proxy/oauth2-proxy/v7"
  [flux]="github.com/fluxcd/flux2/v2"
  [external-dns]="sigs.k8s.io/external-dns"
  [metrics-server]="sigs.k8s.io/metrics-server"
  [velero]="github.com/vmware-tanzu/velero"
  [kaniko]="github.com/GoogleContainerTools/kaniko"
  [step-ca]="github.com/smallstep/certificates"
  [skopeo]="go.podman.io/skopeo"
  [kustomize]="sigs.k8s.io/kustomize/kustomize/v5"
  [sops]="github.com/getsops/sops/v3"
  [crane]="github.com/google/go-containerregistry"
  [kubeseal]="github.com/bitnami/sealed-secrets"
  [cmctl]="github.com/cert-manager/cmctl/v2"
  [sealed-secrets]="github.com/bitnami/sealed-secrets"
  [cloudnative-pg]="github.com/cloudnative-pg/cloudnative-pg"
  [argo-rollouts]="github.com/argoproj/argo-rollouts"
  [keda]="github.com/kedacore/keda/v2"
  [karpenter]="github.com/aws/karpenter-provider-aws"
  [argo-cd]="github.com/argoproj/argo-cd/v3"
  [argo-cd-repo-server]="github.com/argoproj/argo-cd/v3"
  [trust-manager]="github.com/cert-manager/trust-manager"
  [chartmuseum]="helm.sh/chartmuseum"
  [prometheus-operator]="github.com/prometheus-operator/prometheus-operator"
  [kube-rbac-proxy]="github.com/brancz/kube-rbac-proxy"
  [percona-xtradb-cluster-operator]="github.com/percona/percona-xtradb-cluster-operator"
  [kong-ingress-controller]="github.com/kong/kubernetes-ingress-controller/v3"
  [amazon-cloudwatch-agent]="github.com/aws/amazon-cloudwatch-agent"
  [aws-xray-daemon]="github.com/aws/aws-xray-daemon"
  [aws-load-balancer-controller]="sigs.k8s.io/aws-load-balancer-controller/v3"
  [aws-ebs-csi-driver]="github.com/kubernetes-sigs/aws-ebs-csi-driver"
  [gatekeeper]="github.com/open-policy-agent/gatekeeper/v3"
  [envoy-gateway]="github.com/envoyproxy/gateway"
  [falcosidekick]="github.com/falcosecurity/falcosidekick"
  [whoami]="github.com/traefik/whoami"
  [aws-node-termination-handler]="github.com/aws/aws-node-termination-handler"
  [cadvisor]="github.com/google/cadvisor/cmd"
  [nginx-prometheus-exporter]="github.com/nginx/nginx-prometheus-exporter"
  [memcached-exporter]="github.com/prometheus/memcached_exporter"
  [helm-exporter]="github.com/sstarcher/helm-exporter"
  [local-path-provisioner]="github.com/rancher/local-path-provisioner"
  [velero-plugin-for-aws]="github.com/velero-io/velero-plugin-for-aws"
  [hydra]="github.com/ory/hydra/v2"
  [kratos]="github.com/ory/kratos"
  [oathkeeper]="github.com/ory/oathkeeper"
  [keto]="github.com/ory/keto"
  [statsd-exporter]="github.com/prometheus/statsd_exporter"
  [graphite-exporter]="github.com/prometheus/graphite_exporter"
  [consul-exporter]="github.com/prometheus/consul_exporter"
  [snmp-exporter]="github.com/prometheus/snmp_exporter"
  [kafka-exporter]="github.com/danielqsj/kafka_exporter"
  [mysqld-exporter]="github.com/prometheus/mysqld_exporter"
  [elasticsearch-exporter]="github.com/prometheus-community/elasticsearch_exporter"
  [apache-exporter]="github.com/Lusitaniae/apache_exporter"
  [mongodb-exporter]="github.com/percona/mongodb_exporter"
  [configmap-reload]="github.com/jimmidyson/configmap-reload"
  [contour]="github.com/projectcontour/contour"
  [cluster-autoscaler]="k8s.io/autoscaler/cluster-autoscaler"
  [helmfile]="github.com/helmfile/helmfile"
  [regctl]="github.com/regclient/regclient"
  [stern]="github.com/stern/stern"
  [prometheus-nats-exporter]="github.com/nats-io/prometheus-nats-exporter"
  [grafana]="github.com/grafana/grafana"
  [adguardhome]="github.com/AdguardTeam/AdGuardHome"
  [authelia]="github.com/authelia/authelia/v4"
  [woodpecker-agent]="go.woodpecker-ci.org/woodpecker/v3"
  [woodpecker-server]="go.woodpecker-ci.org/woodpecker/v3"
)

# Build step markers to insert before
declare -A BUILD_MARKERS=(
  [temporal-ui-server]='CGO_ENABLED=0 go build'
  [temporal-admin-tools]='CGO_ENABLED=0 go build'
  [temporal-server]='CGO_ENABLED=0 go build'
  [metallb]='CGO_ENABLED=0 go build'
  [victoria-logs]='CGO_ENABLED=0 go build'
  [headscale]='CGO_ENABLED=0 go build'
  [postgres-exporter]='CGO_ENABLED=0 go build'
  [reloader]='CGO_ENABLED=0 go build'
  [flagger]='CGO_ENABLED=0 go build'
  [kyverno]='CGO_ENABLED=0 go build'
  [external-secrets]='CGO_ENABLED=0 go build'
  [kube-state-metrics]='CGO_ENABLED=0 go build'
  [redis-exporter]='CGO_ENABLED=0 go build'
  [caddy]='# Build Caddy from source'
  [traefik]='# Build Traefik from source'
  [nats]='# Build NATS from source'
  [minio]='# Build MinIO from source'
  [prometheus]='# Build Prometheus from source'
  [alertmanager]='# Build alertmanager and amtool from source'
  [etcd]='# etcd 3.6 is a multi-module monorepo'
  [jaeger]='CGO_ENABLED=0 go build'
  [victoria-metrics]='CGO_ENABLED=0 go build'
  [otelcol]='CGO_ENABLED=0 go build'
  [gitea]='# Build frontend assets'
  [coredns]='CGO_ENABLED=0 go build'
  [openbao]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [loki]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [helm]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kubectl]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [consul]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [mailpit]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [registry]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [tempo]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [telegraf]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [mimir]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [opentofu]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  # trivy's build line carries GOEXPERIMENT=jsonv2 (it imports the
  # experimental encoding/json/v2), so the generic
  # "CGO_ENABLED=0 go build" marker doesn't substring-match and the
  # block was silently skipped. Match the unique jsonv2 build instead.
  [trivy]='GOEXPERIMENT=jsonv2 go build'
  [thanos]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [cosign]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [zot]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [syncthing]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [nsq]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [gitlab-runner]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [gitlab-runner-helper]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [ryuk]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [cloudflared]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [gatus]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [fake-gcs-server]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [toxiproxy]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [crossplane]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [k6]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [vmagent]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [vmalert]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [vmauth]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [vminsert]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [vmselect]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [vmstorage]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [buildkit]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [syft]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [grype]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [node-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [blackbox-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [pushgateway]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [oras]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [gitleaks]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [step-cli]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [opa]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [osv-scanner]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [notation]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [conftest]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kubeconform]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kube-bench]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [trufflehog]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [dex]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [tailscale]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [descheduler]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kube-vip]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [rclone]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [restic]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [seaweedfs]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [oauth2-proxy]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [flux]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [external-dns]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [metrics-server]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [velero]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kaniko]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [step-ca]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [skopeo]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kustomize]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [sops]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [crane]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kubeseal]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [cmctl]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [sealed-secrets]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [cloudnative-pg]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [argo-rollouts]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [keda]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [karpenter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [argo-cd]='GOTOOLCHAIN=local CGO_ENABLED=0 GODEBUG='
  [argo-cd-repo-server]='GOTOOLCHAIN=local CGO_ENABLED=0 GODEBUG='
  [trust-manager]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [chartmuseum]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [prometheus-operator]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kube-rbac-proxy]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [percona-xtradb-cluster-operator]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kong-ingress-controller]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [amazon-cloudwatch-agent]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [aws-xray-daemon]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [aws-load-balancer-controller]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [aws-ebs-csi-driver]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [gatekeeper]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [envoy-gateway]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [falcosidekick]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [whoami]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [aws-node-termination-handler]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [cadvisor]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [nginx-prometheus-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [memcached-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [helm-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [local-path-provisioner]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [velero-plugin-for-aws]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [hydra]='GOTOOLCHAIN=local CGO_ENABLED=1 go build'
  [kratos]='GOTOOLCHAIN=local CGO_ENABLED=1 go build'
  [oathkeeper]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [keto]='GOTOOLCHAIN=local CGO_ENABLED=1 go build'
  [statsd-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [graphite-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [consul-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [snmp-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [kafka-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [mysqld-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [elasticsearch-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [apache-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [mongodb-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [configmap-reload]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [contour]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [cluster-autoscaler]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [helmfile]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [regctl]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [stern]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [prometheus-nats-exporter]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [grafana]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [adguardhome]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [authelia]='GOTOOLCHAIN=local CGO_ENABLED=1'
  [woodpecker-agent]='GOTOOLCHAIN=local CGO_ENABLED=0 go build'
  [woodpecker-server]='GOTOOLCHAIN=local CGO_ENABLED=1 go build'
)

# Probe build command per test-and-keep image (see TESTKEEP_IMAGES
# below). Must match the image's REAL build (same tags/GOEXPERIMENT/
# target) or the compile-check makes wrong keep/drop calls. `-mod=mod`
# skips vendoring during probing; `-o /dev/null` discards the binary.
declare -A TESTKEEP_BUILD=(
  [caddy]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -o /dev/null ./cmd/caddy'
  [kaniko]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -o /dev/null ./cmd/executor'
  [skopeo]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -tags containers_image_openpgp -o /dev/null ./cmd/skopeo'
  [trivy]='GOTOOLCHAIN=local CGO_ENABLED=0 GOEXPERIMENT=jsonv2 go build -mod=mod -o /dev/null ./cmd/trivy'
  [opentofu]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -o /dev/null ./cmd/tofu'
  [thanos]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -tags netgo,slicelabels -o /dev/null ./cmd/thanos'
  # Every cloud provider's SDK is in one module graph (aws/azure/gcp/...),
  # the tangled-graph shape test-and-keep exists for.
  [cluster-autoscaler]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -o /dev/null .'
  # otel core v1.47 drags contrib otelhttp past the release that removed
  # otelhttp.DefaultClient, which pipeline/mutate/mutator_hydrator.go still uses.
  [oathkeeper]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -o /dev/null .'
  # Pins forks of otel collector/contrib at one release; a lone collector bump
  # (exporterhelper v0.164 vs ottl/xexporterhelper v0.150) breaks the compile.
  # No -o: building several mains compiles all four and discards the output.
  [amazon-cloudwatch-agent]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod ./cmd/amazon-cloudwatch-agent ./cmd/start-amazon-cloudwatch-agent ./cmd/config-translator ./cmd/workload-discovery'
  # Vendors otel collector + collector-contrib at one release; a lone
  # config/configgrpc or confighttp bump splits the collector family and
  # confmap/xconfmap and ottl stop compiling (PR #1313).
  [tempo]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod -o /dev/null ./cmd/tempo'
  # Pins go.yaml.in/yaml/v4 at v4.0.0-rc.6 for a vendored pb33f/libopenapi
  # v0.38.7 that uses yaml.Dumper.SetIndent (gone in v4.0.0). A grpc/otel bump
  # pulls grpc-gateway v2.34.0, which requires yaml/v4 v4.0.0, and libopenapi
  # stops compiling (#1328). Newer libopenapi moved to its own yaml fork, so
  # there is no drop-in bump; probe and keep only what compiles.
  [mimir]='GOTOOLCHAIN=local CGO_ENABLED=0 go build -mod=mod ./cmd/mimir ./cmd/mimirtool'
)
# Minimum dependency floor needed by a source compatibility backport
# before independently probing the generated candidates. This is a
# floor, not a cap: MVS and later candidates can still move it forward.
declare -A TESTKEEP_SEED=(
  [caddy]='github.com/google/cel-go@v0.29.2'
)
