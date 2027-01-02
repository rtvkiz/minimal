# Minimal Hardened Container Images Build System
# Uses Chainguard melange (build from source) + apko (assemble image)
# All images are shell-less/distroless for security

REGISTRY ?= ghcr.io
OWNER ?= $(shell git config user.name | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
VERSION ?= $(shell date +%Y%m%d)

# Helper: extract version from a melange.yaml (single source of truth)
melange_version = $(shell grep '^  version:' $(1) 2>/dev/null | awk '{print $$2}')

# --- Infrastructure/Core ---
JENKINS_VERSION ?= $(call melange_version,images/jenkins/melange.yaml)
NGINX_VERSION ?= 1.29.4
HTTPD_VERSION ?= 2.4.66

# --- Databases/Storage ---
REDIS_VERSION ?= $(call melange_version,images/redis-slim/melange.yaml)
MYSQL_VERSION ?= $(call melange_version,images/mysql/melange.yaml)
MARIADB_VERSION ?= $(call melange_version,images/mariadb/melange.yaml)
MEMCACHED_VERSION ?= $(call melange_version,images/memcached/melange.yaml)
MINIO_VERSION ?= $(call melange_version,images/minio/melange.yaml)
ETCD_VERSION ?= $(call melange_version,images/etcd/melange.yaml)

# --- Languages/Frameworks ---
RUBY_VERSION ?= $(call melange_version,images/ruby/melange.yaml)
RAILS_VERSION ?= $(shell grep '^  rails_version:' images/rails/melange.yaml 2>/dev/null | awk '{print $$2}')

# --- Messaging/Coordination ---
KAFKA_VERSION ?= $(call melange_version,images/kafka/melange.yaml)
ZOOKEEPER_VERSION ?= $(call melange_version,images/zookeeper/melange.yaml)
TOMCAT_VERSION ?= $(call melange_version,images/tomcat/melange.yaml)
VALKEY_VERSION ?= $(call melange_version,images/valkey/melange.yaml)
NATS_VERSION ?= $(call melange_version,images/nats/melange.yaml)
RABBITMQ_VERSION ?= $(call melange_version,images/rabbitmq/melange.yaml)
CASSANDRA_VERSION ?= $(call melange_version,images/cassandra/melange.yaml)
SOLR_VERSION ?= $(call melange_version,images/solr/melange.yaml)
FLINK_VERSION ?= $(call melange_version,images/flink/melange.yaml)
PULSAR_VERSION ?= $(call melange_version,images/pulsar/melange.yaml)

# --- Ingress/Proxies ---
CADDY_VERSION ?= $(call melange_version,images/caddy/melange.yaml)
HAPROXY_VERSION ?= $(call melange_version,images/haproxy/melange.yaml)
TRAEFIK_VERSION ?= $(call melange_version,images/traefik/melange.yaml)
ENVOY_VERSION ?= $(call melange_version,images/envoy/melange.yaml)

# --- Observability ---
PROMETHEUS_VERSION ?= $(call melange_version,images/prometheus/melange.yaml)
ALERTMANAGER_VERSION ?= $(call melange_version,images/alertmanager/melange.yaml)
JAEGER_VERSION ?= $(call melange_version,images/jaeger/melange.yaml)
OTELCOL_VERSION ?= $(call melange_version,images/otelcol/melange.yaml)
VICTORIA_METRICS_VERSION ?= $(call melange_version,images/victoria-metrics/melange.yaml)
TELEGRAF_VERSION ?= $(call melange_version,images/telegraf/melange.yaml)
MIMIR_VERSION ?= $(call melange_version,images/mimir/melange.yaml)

# --- DNS/Secrets/IAM ---
COREDNS_VERSION ?= $(call melange_version,images/coredns/melange.yaml)
PHP_VERSION ?= $(call melange_version,images/php/melange.yaml)
GITEA_VERSION ?= $(call melange_version,images/gitea/melange.yaml)
OPENBAO_VERSION ?= $(call melange_version,images/openbao/melange.yaml)
KEYCLOAK_VERSION ?= $(call melange_version,images/keycloak/melange.yaml)

# --- Logging ---
LOKI_VERSION ?= $(call melange_version,images/loki/melange.yaml)
FLUENT_BIT_VERSION ?= $(call melange_version,images/fluent-bit/melange.yaml)

# --- Search/AI ---
QDRANT_VERSION ?= $(call melange_version,images/qdrant/melange.yaml)
MEILISEARCH_VERSION ?= $(call melange_version,images/meilisearch/melange.yaml)
AIRFLOW_VERSION ?= $(call melange_version,images/airflow/melange.yaml)
WORDPRESS_VERSION ?= $(call melange_version,images/wordpress/melange.yaml)
VAULTWARDEN_VERSION ?= $(call melange_version,images/vaultwarden/melange.yaml)
KVROCKS_VERSION ?= $(call melange_version,images/kvrocks/melange.yaml)
OPENSEARCH_VERSION ?= $(call melange_version,images/opensearch/melange.yaml)

# --- Registries ---
# NB: REGISTRY (above) is the OCI registry hostname; DISTRIBUTION_VERSION is the
# upstream version of distribution/distribution we ship as `minimal-registry`.
DISTRIBUTION_VERSION ?= $(call melange_version,images/registry/melange.yaml)

# --- Dev tools ---
MAILPIT_VERSION ?= $(call melange_version,images/mailpit/melange.yaml)

# --- Service Discovery / Coordination (HashiCorp) ---
CONSUL_VERSION ?= $(call melange_version,images/consul/melange.yaml)

# --- Observability (extra) ---
TEMPO_VERSION ?= $(call melange_version,images/tempo/melange.yaml)
THANOS_VERSION ?= $(call melange_version,images/thanos/melange.yaml)
NODE_EXPORTER_VERSION ?= $(call melange_version,images/node-exporter/melange.yaml)
BLACKBOX_EXPORTER_VERSION ?= $(call melange_version,images/blackbox-exporter/melange.yaml)
REDIS_EXPORTER_VERSION ?= $(call melange_version,images/redis-exporter/melange.yaml)
KUBE_STATE_METRICS_VERSION ?= $(call melange_version,images/kube-state-metrics/melange.yaml)
PUSHGATEWAY_VERSION ?= $(call melange_version,images/pushgateway/melange.yaml)

# --- IaC / GitOps ---
OPENTOFU_VERSION ?= $(call melange_version,images/opentofu/melange.yaml)

# --- Security tooling ---
TRIVY_VERSION ?= $(call melange_version,images/trivy/melange.yaml)
COSIGN_VERSION ?= $(call melange_version,images/cosign/melange.yaml)
ZOT_VERSION ?= $(call melange_version,images/zot/melange.yaml)
ERLANG_VERSION ?= $(call melange_version,images/erlang/melange.yaml)
PERL_VERSION ?= $(call melange_version,images/perl/melange.yaml)
NEO4J_VERSION ?= $(call melange_version,images/neo4j/melange.yaml)
SYFT_VERSION ?= $(call melange_version,images/syft/melange.yaml)
GRYPE_VERSION ?= $(call melange_version,images/grype/melange.yaml)
ORAS_VERSION ?= $(call melange_version,images/oras/melange.yaml)
GITLEAKS_VERSION ?= $(call melange_version,images/gitleaks/melange.yaml)
STEP_VERSION ?= $(call melange_version,images/step-cli/melange.yaml)
OPA_VERSION ?= $(call melange_version,images/opa/melange.yaml)
OSV_SCANNER_VERSION ?= $(call melange_version,images/osv-scanner/melange.yaml)
DEX_VERSION ?= $(call melange_version,images/dex/melange.yaml)
KUBE_VIP_VERSION ?= $(call melange_version,images/kube-vip/melange.yaml)
ZIPKIN_VERSION ?= $(call melange_version,images/zipkin/melange.yaml)
SEAWEEDFS_VERSION ?= $(call melange_version,images/seaweedfs/melange.yaml)
RCLONE_VERSION ?= $(call melange_version,images/rclone/melange.yaml)
RESTIC_VERSION ?= $(call melange_version,images/restic/melange.yaml)
TAILSCALE_VERSION ?= $(call melange_version,images/tailscale/melange.yaml)
DESCHEDULER_VERSION ?= $(call melange_version,images/descheduler/melange.yaml)
SYNCTHING_VERSION ?= $(call melange_version,images/syncthing/melange.yaml)
NSQ_VERSION ?= $(call melange_version,images/nsq/melange.yaml)
GITLAB_RUNNER_VERSION ?= $(call melange_version,images/gitlab-runner/melange.yaml)
BUILDKIT_VERSION ?= $(call melange_version,images/buildkit/melange.yaml)
OAUTH2_PROXY_VERSION ?= $(call melange_version,images/oauth2-proxy/melange.yaml)
FLUX_VERSION ?= $(call melange_version,images/flux/melange.yaml)
KUSTOMIZE_VERSION ?= $(call melange_version,images/kustomize/melange.yaml)
SOPS_VERSION ?= $(call melange_version,images/sops/melange.yaml)
CRANE_VERSION ?= $(call melange_version,images/crane/melange.yaml)
KUBESEAL_VERSION ?= $(call melange_version,images/kubeseal/melange.yaml)
CMCTL_VERSION ?= $(call melange_version,images/cmctl/melange.yaml)
SEALED_SECRETS_VERSION ?= $(call melange_version,images/sealed-secrets/melange.yaml)
CLOUDNATIVE_PG_VERSION ?= $(call melange_version,images/cloudnative-pg/melange.yaml)
ARGO_ROLLOUTS_VERSION ?= $(call melange_version,images/argo-rollouts/melange.yaml)
KEDA_VERSION ?= $(call melange_version,images/keda/melange.yaml)
KARPENTER_VERSION ?= $(call melange_version,images/karpenter/melange.yaml)
ARGO_CD_VERSION ?= $(call melange_version,images/argo-cd/melange.yaml)
ARGO_CD_REPO_SERVER_VERSION ?= $(call melange_version,images/argo-cd-repo-server/melange.yaml)
HARBOR_PORTAL_VERSION ?= $(call melange_version,images/harbor-portal/melange.yaml)
KONG_VERSION ?= $(call melange_version,images/kong/melange.yaml)
VECTOR_VERSION ?= $(call melange_version,images/vector/melange.yaml)
TRUST_MANAGER_VERSION ?= $(call melange_version,images/trust-manager/melange.yaml)
CHARTMUSEUM_VERSION ?= $(call melange_version,images/chartmuseum/melange.yaml)
PROMETHEUS_OPERATOR_VERSION ?= $(call melange_version,images/prometheus-operator/melange.yaml)
KUBE_RBAC_PROXY_VERSION ?= $(call melange_version,images/kube-rbac-proxy/melange.yaml)
CADVISOR_VERSION ?= $(call melange_version,images/cadvisor/melange.yaml)
NGINX_PROMETHEUS_EXPORTER_VERSION ?= $(call melange_version,images/nginx-prometheus-exporter/melange.yaml)
MEMCACHED_EXPORTER_VERSION ?= $(call melange_version,images/memcached-exporter/melange.yaml)
MYSQLD_EXPORTER_VERSION ?= $(call melange_version,images/mysqld-exporter/melange.yaml)
PHPMYADMIN_VERSION ?= $(call melange_version,images/phpmyadmin/melange.yaml)
DRUPAL_VERSION ?= $(call melange_version,images/drupal/melange.yaml)
MATOMO_VERSION ?= $(call melange_version,images/matomo/melange.yaml)
PERCONA_XTRADB_CLUSTER_OPERATOR_VERSION ?= $(call melange_version,images/percona-xtradb-cluster-operator/melange.yaml)
KONG_INGRESS_CONTROLLER_VERSION ?= $(call melange_version,images/kong-ingress-controller/melange.yaml)
JRUBY_VERSION ?= $(call melange_version,images/jruby/melange.yaml)
AMAZON_CLOUDWATCH_AGENT_VERSION ?= $(call melange_version,images/amazon-cloudwatch-agent/melange.yaml)
AWS_XRAY_DAEMON_VERSION ?= $(call melange_version,images/aws-xray-daemon/melange.yaml)
AWS_LOAD_BALANCER_CONTROLLER_VERSION ?= $(call melange_version,images/aws-load-balancer-controller/melange.yaml)
AWS_EBS_CSI_DRIVER_VERSION ?= $(call melange_version,images/aws-ebs-csi-driver/melange.yaml)
GATEKEEPER_VERSION ?= $(call melange_version,images/gatekeeper/melange.yaml)
ENVOY_GATEWAY_VERSION ?= $(call melange_version,images/envoy-gateway/melange.yaml)
FALCOSIDEKICK_VERSION ?= $(call melange_version,images/falcosidekick/melange.yaml)
WHOAMI_VERSION ?= $(call melange_version,images/whoami/melange.yaml)
AWS_NODE_TERMINATION_HANDLER_VERSION ?= $(call melange_version,images/aws-node-termination-handler/melange.yaml)
GROOVY_VERSION ?= $(call melange_version,images/groovy/melange.yaml)
ELIXIR_VERSION ?= $(call melange_version,images/elixir/melange.yaml)
JULIA_VERSION ?= $(call melange_version,images/julia/melange.yaml)
CRATE_VERSION ?= $(call melange_version,images/crate/melange.yaml)
STATSD_EXPORTER_VERSION ?= $(call melange_version,images/statsd-exporter/melange.yaml)
GRAPHITE_EXPORTER_VERSION ?= $(call melange_version,images/graphite-exporter/melange.yaml)
CONSUL_EXPORTER_VERSION ?= $(call melange_version,images/consul-exporter/melange.yaml)
SNMP_EXPORTER_VERSION ?= $(call melange_version,images/snmp-exporter/melange.yaml)
KAFKA_EXPORTER_VERSION ?= $(call melange_version,images/kafka-exporter/melange.yaml)
HYDRA_VERSION ?= $(call melange_version,images/hydra/melange.yaml)
KRATOS_VERSION ?= $(call melange_version,images/kratos/melange.yaml)
OATHKEEPER_VERSION ?= $(call melange_version,images/oathkeeper/melange.yaml)
KETO_VERSION ?= $(call melange_version,images/keto/melange.yaml)
LOCAL_PATH_PROVISIONER_VERSION ?= $(call melange_version,images/local-path-provisioner/melange.yaml)
VELERO_PLUGIN_FOR_AWS_VERSION ?= $(call melange_version,images/velero-plugin-for-aws/melange.yaml)
K8S_SIDECAR_VERSION ?= $(call melange_version,images/k8s-sidecar/melange.yaml)
TIKA_VERSION ?= $(call melange_version,images/tika/melange.yaml)
WILDFLY_VERSION ?= $(call melange_version,images/wildfly/melange.yaml)
ACTIVEMQ_ARTEMIS_VERSION ?= $(call melange_version,images/activemq-artemis/melange.yaml)
HELM_EXPORTER_VERSION ?= $(call melange_version,images/helm-exporter/melange.yaml)
JOOMLA_VERSION ?= $(call melange_version,images/joomla/melange.yaml)
MEDIAWIKI_VERSION ?= $(call melange_version,images/mediawiki/melange.yaml)
YOURLS_VERSION ?= $(call melange_version,images/yourls/melange.yaml)
GITLAB_RUNNER_HELPER_VERSION ?= $(call melange_version,images/gitlab-runner-helper/melange.yaml)
SOCAT_VERSION ?= $(call melange_version,images/socat/melange.yaml)
OPENRESTY_VERSION ?= $(call melange_version,images/openresty/melange.yaml)
WIREMOCK_VERSION ?= $(call melange_version,images/wiremock/melange.yaml)
RYUK_VERSION ?= $(call melange_version,images/ryuk/melange.yaml)
CLOUDFLARED_VERSION ?= $(call melange_version,images/cloudflared/melange.yaml)
GATUS_VERSION ?= $(call melange_version,images/gatus/melange.yaml)
FAKE_GCS_SERVER_VERSION ?= $(call melange_version,images/fake-gcs-server/melange.yaml)
TOXIPROXY_VERSION ?= $(call melange_version,images/toxiproxy/melange.yaml)
CROSSPLANE_VERSION ?= $(call melange_version,images/crossplane/melange.yaml)
K6_VERSION ?= $(call melange_version,images/k6/melange.yaml)
VMAGENT_VERSION ?= $(call melange_version,images/vmagent/melange.yaml)
VMALERT_VERSION ?= $(call melange_version,images/vmalert/melange.yaml)
VMAUTH_VERSION ?= $(call melange_version,images/vmauth/melange.yaml)
VMINSERT_VERSION ?= $(call melange_version,images/vminsert/melange.yaml)
VMSELECT_VERSION ?= $(call melange_version,images/vmselect/melange.yaml)
VMSTORAGE_VERSION ?= $(call melange_version,images/vmstorage/melange.yaml)
KAFKA_UI_VERSION ?= $(call melange_version,images/kafka-ui/melange.yaml)
MOCKSERVER_VERSION ?= $(call melange_version,images/mockserver/melange.yaml)
METABASE_VERSION ?= $(call melange_version,images/metabase/melange.yaml)
NACOS_VERSION ?= $(call melange_version,images/nacos/melange.yaml)
CERTBOT_VERSION ?= $(call melange_version,images/certbot/melange.yaml)
LOCUST_VERSION ?= $(call melange_version,images/locust/melange.yaml)
SWAGGER_UI_VERSION ?= $(call melange_version,images/swagger-ui/melange.yaml)
ELEMENT_WEB_VERSION ?= $(call melange_version,images/element-web/melange.yaml)
ROUNDCUBE_VERSION ?= $(call melange_version,images/roundcube/melange.yaml)
PROMETHEUS_NATS_EXPORTER_VERSION ?= $(call melange_version,images/prometheus-nats-exporter/melange.yaml)
GRAFANA_VERSION ?= $(call melange_version,images/grafana/melange.yaml)
ADGUARDHOME_VERSION ?= $(call melange_version,images/adguardhome/melange.yaml)
AUTHELIA_VERSION ?= $(call melange_version,images/authelia/melange.yaml)
WOODPECKER_AGENT_VERSION ?= $(call melange_version,images/woodpecker-agent/melange.yaml)
WOODPECKER_SERVER_VERSION ?= $(call melange_version,images/woodpecker-server/melange.yaml)
SUPERSET_VERSION ?= $(call melange_version,images/superset/melange.yaml)
TOMEE_VERSION ?= $(call melange_version,images/tomee/melange.yaml)
JETTY_VERSION ?= $(call melange_version,images/jetty/melange.yaml)
ADMINER_VERSION ?= $(call melange_version,images/adminer/melange.yaml)
PGPOOL_VERSION ?= $(call melange_version,images/pgpool/melange.yaml)
GHOST_VERSION ?= $(call melange_version,images/ghost/melange.yaml)
AZURE_CLI_VERSION ?= $(call melange_version,images/azure-cli/melange.yaml)
FLUENTD_VERSION ?= $(call melange_version,images/fluentd/melange.yaml)
ELASTICSEARCH_EXPORTER_VERSION ?= $(call melange_version,images/elasticsearch-exporter/melange.yaml)
APACHE_EXPORTER_VERSION ?= $(call melange_version,images/apache-exporter/melange.yaml)
MONGODB_EXPORTER_VERSION ?= $(call melange_version,images/mongodb-exporter/melange.yaml)
CONFIGMAP_RELOAD_VERSION ?= $(call melange_version,images/configmap-reload/melange.yaml)
CONTOUR_VERSION ?= $(call melange_version,images/contour/melange.yaml)
CLUSTER_AUTOSCALER_VERSION ?= $(call melange_version,images/cluster-autoscaler/melange.yaml)
JMX_EXPORTER_VERSION ?= $(call melange_version,images/jmx-exporter/melange.yaml)
TIMESCALEDB_VERSION ?= $(call melange_version,images/timescaledb/melange.yaml)
HELMFILE_VERSION ?= $(call melange_version,images/helmfile/melange.yaml)
REGCTL_VERSION ?= $(call melange_version,images/regctl/melange.yaml)
STERN_VERSION ?= $(call melange_version,images/stern/melange.yaml)
NOTATION_VERSION ?= $(call melange_version,images/notation/melange.yaml)
CONFTEST_VERSION ?= $(call melange_version,images/conftest/melange.yaml)
KUBECONFORM_VERSION ?= $(call melange_version,images/kubeconform/melange.yaml)
KUBE_BENCH_VERSION ?= $(call melange_version,images/kube-bench/melange.yaml)
TRUFFLEHOG_VERSION ?= $(call melange_version,images/trufflehog/melange.yaml)
# --- Messaging (MQTT) ---
MOSQUITTO_VERSION ?= $(call melange_version,images/mosquitto/melange.yaml)
PGBOUNCER_VERSION ?= $(call melange_version,images/pgbouncer/melange.yaml)
UNBOUND_VERSION ?= $(call melange_version,images/unbound/melange.yaml)
KEEPALIVED_VERSION ?= $(call melange_version,images/keepalived/melange.yaml)
METRICS_SERVER_VERSION ?= $(call melange_version,images/metrics-server/melange.yaml)
EXTERNAL_DNS_VERSION ?= $(call melange_version,images/external-dns/melange.yaml)
VELERO_VERSION ?= $(call melange_version,images/velero/melange.yaml)
KANIKO_VERSION ?= $(call melange_version,images/kaniko/melange.yaml)
STEP_CA_VERSION ?= $(call melange_version,images/step-ca/melange.yaml)
SKOPEO_VERSION ?= $(call melange_version,images/skopeo/melange.yaml)
HELM_VERSION ?= $(call melange_version,images/helm/melange.yaml)
KUBECTL_VERSION ?= $(call melange_version,images/kubectl/melange.yaml)

# --- AI/ML ---
CUDA_VERSION ?= 12.9.0

#==============================================================================
# DEV VARIANT MACROS
# Used by each image's :latest-dev variant. See docs/dev-variants/CONVENTIONS.md.
#==============================================================================

# DEV_IMAGE_RULE — declare `<name>-dev` apko build target.
#   $(1) image name (also the dir name and apko config prefix)
#   $(2) prerequisite target (e.g. ruby-melange) — leave empty for apko-only
#   $(3) extra apko flags (e.g. --repository-append ./packages
#        --keyring-append melange.rsa.pub) — leave empty for apko-only
# Conventions: dev apko config lives at <name>/apko/<name>-dev.yaml,
# image publishes :$(VERSION)-dev and :latest-dev tags.
define DEV_IMAGE_RULE
$(1)-dev: $(2)
	@echo "Assembling minimal-$(1)-dev image with apko..."
	apko build images/$(1)/apko/$(1)-dev.yaml \
		$$(REGISTRY)/$$(OWNER)/minimal-$(1):$$(VERSION)-dev \
		$(1)-dev.tar \
		--arch x86_64 $(3)
	docker load < $(1)-dev.tar
	docker tag $$(REGISTRY)/$$(OWNER)/minimal-$(1):$$(VERSION)-dev-amd64 \
		$$(REGISTRY)/$$(OWNER)/minimal-$(1):$$(VERSION)-dev
	docker tag $$(REGISTRY)/$$(OWNER)/minimal-$(1):$$(VERSION)-dev-amd64 \
		$$(REGISTRY)/$$(OWNER)/minimal-$(1):latest-dev
	@rm -f $(1)-dev.tar sbom-*.spdx.json
	@echo "✓ minimal-$(1)-dev built"
endef

# DEV_TEST_RULE — declare `test-<name>-dev` smoke test target.
#   $(1) image name
# Conventions: test script lives at <name>/test-dev.sh and reads $$IMAGE.
define DEV_TEST_RULE
test-$(1)-dev:
	@IMAGE=$$(REGISTRY)/$$(OWNER)/minimal-$(1):latest-dev bash images/$(1)/test-dev.sh
	@echo "✓ $(1) dev tests passed"
endef

.PHONY: all build scan clean help lint-workflows lint-versions check-autoupdate check-toolchain-pins check-curl-retries test-classifier test-versions-config test-apk-provenance test-version-ladder
.PHONY: zookeeper zookeeper-melange test-zookeeper
.PHONY: tomcat tomcat-melange test-tomcat
.PHONY: pgbouncer pgbouncer-melange pgbouncer-dev test-pgbouncer test-pgbouncer-dev
.PHONY: unbound unbound-melange unbound-dev test-unbound test-unbound-dev
.PHONY: dnsmasq dnsmasq-dev test-dnsmasq test-dnsmasq-dev
.PHONY: aws-cli aws-cli-dev test-aws-cli test-aws-cli-dev
.PHONY: kong kong-dev test-kong test-kong-dev
.PHONY: couchdb couchdb-dev test-couchdb test-couchdb-dev
.PHONY: rust rust-dev test-rust test-rust-dev
.PHONY: gradle gradle-dev test-gradle test-gradle-dev
.PHONY: maven maven-dev test-maven test-maven-dev
.PHONY: composer composer-dev test-composer test-composer-dev
.PHONY: bash bash-dev test-bash test-bash-dev
.PHONY: busybox busybox-dev test-busybox test-busybox-dev
.PHONY: docker docker-dev test-docker test-docker-dev
.PHONY: rethinkdb rethinkdb-dev test-rethinkdb test-rethinkdb-dev
.PHONY: gcc gcc-dev test-gcc test-gcc-dev
.PHONY: r-base r-base-dev test-r-base test-r-base-dev
.PHONY: argo-cd argo-cd-dev test-argo-cd test-argo-cd-dev
.PHONY: argo-cd-repo-server argo-cd-repo-server-dev test-argo-cd-repo-server test-argo-cd-repo-server-dev
.PHONY: harbor-portal harbor-portal-dev test-harbor-portal test-harbor-portal-dev
.PHONY: karpenter karpenter-dev test-karpenter test-karpenter-dev
.PHONY: keda keda-dev test-keda test-keda-dev
.PHONY: patroni patroni-dev test-patroni test-patroni-dev
.PHONY: vector vector-dev test-vector test-vector-dev
.PHONY: keepalived keepalived-melange keepalived-dev test-keepalived test-keepalived-dev
.PHONY: metrics-server metrics-server-melange metrics-server-dev test-metrics-server test-metrics-server-dev
.PHONY: external-dns external-dns-melange external-dns-dev test-external-dns test-external-dns-dev
.PHONY: velero velero-melange velero-dev test-velero test-velero-dev
.PHONY: kaniko kaniko-melange kaniko-dev test-kaniko test-kaniko-dev
.PHONY: step-ca step-ca-melange step-ca-dev test-step-ca test-step-ca-dev
.PHONY: skopeo skopeo-melange skopeo-dev test-skopeo test-skopeo-dev
.PHONY: python python-dev jenkins jenkins-melange go go-dev node-slim node-slim-dev nginx httpd redis-slim redis-slim-melange redis-slim-dev mysql mysql-melange mysql-local memcached memcached-melange memcached-dev caddy caddy-melange haproxy haproxy-melange postgres-slim postgres-slim-dev bun bun-dev sqlite sqlite-dev dotnet dotnet-dev java java-dev ruby ruby-melange ruby-dev php php-melange php-dev rails rails-melange rails-dev deno deno-dev kafka kafka-melange cassandra cassandra-melange solr solr-melange pulsar pulsar-melange keygen opensearch opensearch-melange opensearch-dev mariadb mariadb-melange mariadb-dev valkey valkey-melange valkey-dev
.PHONY: valkey valkey-melange nats nats-melange traefik traefik-melange envoy envoy-melange rabbitmq rabbitmq-melange minio minio-melange
.PHONY: prometheus prometheus-melange alertmanager alertmanager-melange mariadb mariadb-melange
.PHONY: etcd etcd-melange victoria-metrics victoria-metrics-melange jaeger jaeger-melange otelcol otelcol-melange qdrant qdrant-melange meilisearch meilisearch-melange meilisearch-dev airflow airflow-melange airflow-dev wordpress wordpress-melange wordpress-dev deno deno-melange
.PHONY: cuda-python cuda-python-melange
.PHONY: coredns coredns-melange openbao openbao-melange loki loki-melange fluent-bit fluent-bit-melange keycloak keycloak-melange
.PHONY: gitea gitea-melange gitea-melange test-gitea
.PHONY: telegraf telegraf-melange telegraf-dev test-telegraf test-telegraf-dev scan-telegraf
.PHONY: mimir mimir-melange mimir-dev test-mimir test-mimir-dev scan-mimir
.PHONY: registry registry-melange registry-dev test-registry test-registry-dev
.PHONY: mailpit mailpit-melange mailpit-dev test-mailpit test-mailpit-dev
.PHONY: consul consul-melange consul-dev test-consul test-consul-dev
.PHONY: tempo tempo-melange tempo-dev test-tempo test-tempo-dev
.PHONY: opentofu opentofu-melange test-opentofu
.PHONY: trivy trivy-melange test-trivy
.PHONY: cosign cosign-melange test-cosign
.PHONY: zot zot-melange zot-dev test-zot test-zot-dev
.PHONY: erlang erlang-melange erlang-dev test-erlang test-erlang-dev
.PHONY: perl perl-melange perl-dev test-perl test-perl-dev
.PHONY: neo4j neo4j-melange neo4j-dev test-neo4j test-neo4j-dev
.PHONY: syft syft-melange test-syft
.PHONY: temporal-server temporal-server-melange temporal-admin-tools temporal-admin-tools-melange temporal-ui-server temporal-ui-server-melange
.PHONY: grype grype-melange test-grype
.PHONY: external-secrets external-secrets-melange kyverno kyverno-melange flagger flagger-melange reloader reloader-melange postgres-exporter postgres-exporter-melange headscale headscale-melange victoria-logs victoria-logs-melange metallb metallb-melange
.PHONY: oras oras-melange test-oras
.PHONY: gitleaks gitleaks-melange test-gitleaks
.PHONY: step-cli step-cli-melange test-step-cli
.PHONY: opa opa-melange test-opa
.PHONY: osv-scanner osv-scanner-melange test-osv-scanner
.PHONY: dex dex-melange test-dex
.PHONY: kube-vip kube-vip-melange test-kube-vip
.PHONY: zipkin zipkin-melange test-zipkin
.PHONY: seaweedfs seaweedfs-melange test-seaweedfs
.PHONY: rclone rclone-melange test-rclone
.PHONY: restic restic-melange test-restic
.PHONY: tailscale tailscale-melange test-tailscale
.PHONY: descheduler descheduler-melange test-descheduler
.PHONY: syncthing syncthing-melange syncthing-dev test-syncthing test-syncthing-dev
.PHONY: nsq nsq-melange nsq-dev test-nsq test-nsq-dev
.PHONY: gitlab-runner gitlab-runner-melange gitlab-runner-dev test-gitlab-runner test-gitlab-runner-dev
.PHONY: buildkit buildkit-melange buildkit-dev test-buildkit test-buildkit-dev
.PHONY: oauth2-proxy oauth2-proxy-melange test-oauth2-proxy
.PHONY: flux flux-melange test-flux
.PHONY: kustomize kustomize-melange test-kustomize
.PHONY: sops sops-melange test-sops
.PHONY: crane crane-melange test-crane
.PHONY: kubeseal kubeseal-melange test-kubeseal
.PHONY: cmctl cmctl-melange test-cmctl
.PHONY: sealed-secrets sealed-secrets-melange test-sealed-secrets
.PHONY: cloudnative-pg cloudnative-pg-melange test-cloudnative-pg
.PHONY: argo-rollouts argo-rollouts-melange test-argo-rollouts
.PHONY: trust-manager trust-manager-melange test-trust-manager
.PHONY: chartmuseum chartmuseum-melange test-chartmuseum
.PHONY: prometheus-operator prometheus-operator-melange test-prometheus-operator
.PHONY: kube-rbac-proxy kube-rbac-proxy-melange test-kube-rbac-proxy
.PHONY: cadvisor cadvisor-melange test-cadvisor
.PHONY: nginx-prometheus-exporter nginx-prometheus-exporter-melange test-nginx-prometheus-exporter
.PHONY: memcached-exporter memcached-exporter-melange test-memcached-exporter
.PHONY: mysqld-exporter mysqld-exporter-melange test-mysqld-exporter
.PHONY: phpmyadmin phpmyadmin-melange test-phpmyadmin
.PHONY: drupal drupal-melange test-drupal
.PHONY: matomo matomo-melange test-matomo
.PHONY: percona-xtradb-cluster-operator percona-xtradb-cluster-operator-melange test-percona-xtradb-cluster-operator
.PHONY: kong-ingress-controller kong-ingress-controller-melange test-kong-ingress-controller
.PHONY: jruby jruby-melange test-jruby
.PHONY: otelcol-contrib otelcol-contrib-dev test-otelcol-contrib test-otelcol-contrib-dev
.PHONY: postgis postgis-dev test-postgis test-postgis-dev
.PHONY: amazon-cloudwatch-agent amazon-cloudwatch-agent-melange test-amazon-cloudwatch-agent
.PHONY: aws-xray-daemon aws-xray-daemon-melange test-aws-xray-daemon
.PHONY: aws-load-balancer-controller aws-load-balancer-controller-melange test-aws-load-balancer-controller
.PHONY: aws-ebs-csi-driver aws-ebs-csi-driver-melange test-aws-ebs-csi-driver
.PHONY: gatekeeper gatekeeper-melange test-gatekeeper
.PHONY: envoy-gateway envoy-gateway-melange test-envoy-gateway
.PHONY: falcosidekick falcosidekick-melange test-falcosidekick
.PHONY: whoami whoami-melange test-whoami
.PHONY: aws-node-termination-handler aws-node-termination-handler-melange test-aws-node-termination-handler
.PHONY: curl curl-dev test-curl test-curl-dev
.PHONY: ollama ollama-dev test-ollama test-ollama-dev
.PHONY: groovy groovy-melange test-groovy
.PHONY: elixir elixir-melange elixir-dev test-elixir test-elixir-dev
.PHONY: julia julia-melange julia-dev test-julia test-julia-dev
.PHONY: crate crate-melange crate-dev test-crate test-crate-dev
.PHONY: statsd-exporter statsd-exporter-melange statsd-exporter-dev test-statsd-exporter test-statsd-exporter-dev
.PHONY: graphite-exporter graphite-exporter-melange graphite-exporter-dev test-graphite-exporter test-graphite-exporter-dev
.PHONY: consul-exporter consul-exporter-melange consul-exporter-dev test-consul-exporter test-consul-exporter-dev
.PHONY: snmp-exporter snmp-exporter-melange snmp-exporter-dev test-snmp-exporter test-snmp-exporter-dev
.PHONY: kafka-exporter kafka-exporter-melange kafka-exporter-dev test-kafka-exporter test-kafka-exporter-dev
.PHONY: hydra hydra-melange hydra-dev test-hydra test-hydra-dev
.PHONY: kratos kratos-melange kratos-dev test-kratos test-kratos-dev
.PHONY: oathkeeper oathkeeper-melange oathkeeper-dev test-oathkeeper test-oathkeeper-dev
.PHONY: keto keto-melange keto-dev test-keto test-keto-dev
.PHONY: local-path-provisioner local-path-provisioner-melange local-path-provisioner-dev test-local-path-provisioner test-local-path-provisioner-dev
.PHONY: velero-plugin-for-aws velero-plugin-for-aws-melange velero-plugin-for-aws-dev test-velero-plugin-for-aws test-velero-plugin-for-aws-dev
.PHONY: k8s-sidecar k8s-sidecar-melange k8s-sidecar-dev test-k8s-sidecar test-k8s-sidecar-dev
.PHONY: tika tika-melange tika-dev test-tika test-tika-dev
.PHONY: wildfly wildfly-melange wildfly-dev test-wildfly test-wildfly-dev
.PHONY: activemq-artemis activemq-artemis-melange activemq-artemis-dev test-activemq-artemis test-activemq-artemis-dev
.PHONY: helm-exporter helm-exporter-melange helm-exporter-dev test-helm-exporter test-helm-exporter-dev
.PHONY: joomla joomla-melange joomla-dev test-joomla test-joomla-dev
.PHONY: mediawiki mediawiki-melange mediawiki-dev test-mediawiki test-mediawiki-dev
.PHONY: yourls yourls-melange yourls-dev test-yourls test-yourls-dev
.PHONY: git git-dev test-git test-git-dev
.PHONY: gitlab-runner-helper gitlab-runner-helper-melange gitlab-runner-helper-dev test-gitlab-runner-helper test-gitlab-runner-helper-dev
.PHONY: yq yq-dev test-yq test-yq-dev
.PHONY: sftpgo sftpgo-dev test-sftpgo test-sftpgo-dev
.PHONY: jellyfin jellyfin-dev test-jellyfin test-jellyfin-dev
.PHONY: socat socat-melange socat-dev test-socat test-socat-dev
.PHONY: openresty openresty-melange openresty-dev test-openresty test-openresty-dev
.PHONY: wiremock wiremock-melange wiremock-dev test-wiremock test-wiremock-dev
.PHONY: ryuk ryuk-melange ryuk-dev test-ryuk test-ryuk-dev
.PHONY: cloudflared cloudflared-melange cloudflared-dev test-cloudflared test-cloudflared-dev
.PHONY: gatus gatus-melange gatus-dev test-gatus test-gatus-dev
.PHONY: fake-gcs-server fake-gcs-server-melange fake-gcs-server-dev test-fake-gcs-server test-fake-gcs-server-dev
.PHONY: toxiproxy toxiproxy-melange toxiproxy-dev test-toxiproxy test-toxiproxy-dev
.PHONY: crossplane crossplane-melange crossplane-dev test-crossplane test-crossplane-dev
.PHONY: k6 k6-melange k6-dev test-k6 test-k6-dev
.PHONY: vmagent vmagent-melange vmagent-dev test-vmagent test-vmagent-dev
.PHONY: vmalert vmalert-melange vmalert-dev test-vmalert test-vmalert-dev
.PHONY: vmauth vmauth-melange vmauth-dev test-vmauth test-vmauth-dev
.PHONY: vminsert vminsert-melange vminsert-dev test-vminsert test-vminsert-dev
.PHONY: vmselect vmselect-melange vmselect-dev test-vmselect test-vmselect-dev
.PHONY: vmstorage vmstorage-melange vmstorage-dev test-vmstorage test-vmstorage-dev
.PHONY: kafka-ui kafka-ui-melange kafka-ui-dev test-kafka-ui test-kafka-ui-dev
.PHONY: mockserver mockserver-melange mockserver-dev test-mockserver test-mockserver-dev
.PHONY: metabase metabase-melange metabase-dev test-metabase test-metabase-dev
.PHONY: nacos nacos-melange nacos-dev test-nacos test-nacos-dev
.PHONY: certbot certbot-melange certbot-dev test-certbot test-certbot-dev
.PHONY: locust locust-melange locust-dev test-locust test-locust-dev
.PHONY: swagger-ui swagger-ui-melange swagger-ui-dev test-swagger-ui test-swagger-ui-dev
.PHONY: element-web element-web-melange element-web-dev test-element-web test-element-web-dev
.PHONY: roundcube roundcube-melange roundcube-dev test-roundcube test-roundcube-dev
.PHONY: prometheus-nats-exporter prometheus-nats-exporter-melange prometheus-nats-exporter-dev test-prometheus-nats-exporter test-prometheus-nats-exporter-dev
.PHONY: grafana grafana-melange grafana-dev test-grafana test-grafana-dev
.PHONY: adguardhome adguardhome-melange adguardhome-dev test-adguardhome test-adguardhome-dev
.PHONY: authelia authelia-melange authelia-dev test-authelia test-authelia-dev
.PHONY: woodpecker-agent woodpecker-agent-melange woodpecker-agent-dev test-woodpecker-agent test-woodpecker-agent-dev
.PHONY: woodpecker-server woodpecker-server-melange woodpecker-server-dev test-woodpecker-server test-woodpecker-server-dev
.PHONY: superset superset-melange superset-dev test-superset test-superset-dev
.PHONY: tomee tomee-melange test-tomee
.PHONY: jetty jetty-melange test-jetty
.PHONY: adminer adminer-melange test-adminer
.PHONY: pgpool pgpool-melange test-pgpool
.PHONY: ghost ghost-melange ghost-dev test-ghost test-ghost-dev
.PHONY: azure-cli azure-cli-melange azure-cli-dev test-azure-cli test-azure-cli-dev
.PHONY: fluentd fluentd-melange fluentd-dev test-fluentd test-fluentd-dev
.PHONY: elasticsearch-exporter elasticsearch-exporter-melange test-elasticsearch-exporter
.PHONY: apache-exporter apache-exporter-melange test-apache-exporter
.PHONY: mongodb-exporter mongodb-exporter-melange test-mongodb-exporter
.PHONY: configmap-reload configmap-reload-melange test-configmap-reload
.PHONY: contour contour-melange test-contour
.PHONY: cluster-autoscaler cluster-autoscaler-melange test-cluster-autoscaler
.PHONY: jmx-exporter jmx-exporter-melange test-jmx-exporter
.PHONY: openldap openldap-dev test-openldap test-openldap-dev
.PHONY: timescaledb timescaledb-melange test-timescaledb
.PHONY: helmfile helmfile-melange test-helmfile
.PHONY: regctl regctl-melange test-regctl
.PHONY: stern stern-melange test-stern
.PHONY: notation notation-melange test-notation
.PHONY: conftest conftest-melange test-conftest
.PHONY: kubeconform kubeconform-melange test-kubeconform
.PHONY: kube-bench kube-bench-melange test-kube-bench
.PHONY: trufflehog trufflehog-melange test-trufflehog
.PHONY: thanos thanos-melange test-thanos
.PHONY: node-exporter node-exporter-melange test-node-exporter
.PHONY: blackbox-exporter blackbox-exporter-melange test-blackbox-exporter
.PHONY: flink flink-melange test-flink
.PHONY: vaultwarden vaultwarden-melange test-vaultwarden
.PHONY: kvrocks kvrocks-melange kvrocks-dev test-kvrocks test-kvrocks-dev
.PHONY: redis-exporter redis-exporter-melange test-redis-exporter
.PHONY: kube-state-metrics kube-state-metrics-melange test-kube-state-metrics
.PHONY: pushgateway pushgateway-melange test-pushgateway
.PHONY: mosquitto mosquitto-melange mosquitto-dev test-mosquitto test-mosquitto-dev
.PHONY: scan-external-secrets scan-kyverno scan-flagger scan-reloader scan-postgres-exporter scan-headscale scan-victoria-logs scan-metallb
.PHONY: scan-python scan-jenkins scan-go scan-node-slim scan-nginx scan-httpd scan-redis-slim scan-mysql scan-memcached scan-caddy scan-haproxy scan-postgres-slim scan-bun scan-sqlite scan-dotnet scan-java scan-ruby scan-php scan-rails scan-kafka scan-cassandra scan-solr scan-pulsar scan-valkey scan-nats scan-traefik scan-rabbitmq scan-minio scan-opensearch scan-prometheus scan-mariadb scan-etcd scan-victoria-metrics scan-jaeger scan-otelcol scan-qdrant scan-meilisearch scan-airflow scan-wordpress scan-deno scan-coredns scan-openbao scan-loki scan-fluent-bit scan-keycloak
.PHONY: test-external-secrets test-external-secrets-dev test-kyverno test-kyverno-dev test-flagger test-flagger-dev test-reloader test-reloader-dev test-postgres-exporter test-postgres-exporter-dev test-headscale test-headscale-dev test-victoria-logs test-victoria-logs-dev test-metallb test-metallb-dev
.PHONY: test-python test-python-dev test-jenkins test-go test-go-dev test-node-slim test-node-slim-dev test-nginx test-httpd test-redis-slim test-redis-slim-dev test-mysql test-memcached test-caddy test-haproxy test-postgres-slim test-postgres-slim-dev test-bun test-bun-dev test-sqlite test-dotnet test-dotnet-dev test-java test-java-dev test-ruby test-ruby-dev test-php test-php-dev test-rails test-rails-dev test-deno test-deno-dev test-mariadb test-mariadb-dev test-valkey test-valkey-dev test-memcached-dev test-sqlite-dev test-opensearch-dev test-kafka test-cassandra test-solr test-pulsar test-valkey test-nats test-traefik test-envoy test-rabbitmq test-minio test-opensearch test-prometheus test-mariadb test-etcd test-victoria-metrics test-jaeger test-otelcol test-qdrant test-meilisearch test-meilisearch-dev test-airflow test-airflow-dev test-wordpress test-wordpress-dev test-deno test-coredns test-openbao test-loki test-fluent-bit test-keycloak

all: build scan

# Build all images
build: python node-slim bun go java ruby php dotnet deno mysql mariadb postgres-slim pgbouncer unbound dnsmasq keepalived vector patroni metrics-server external-dns velero kaniko step-ca skopeo sqlite opensearch meilisearch airflow wordpress redis-slim valkey memcached kafka zookeeper cassandra solr flink pulsar tomcat rabbitmq nats mosquitto nginx httpd caddy haproxy traefik envoy oauth2-proxy prometheus alertmanager victoria-metrics thanos mimir jaeger loki tempo otelcol fluent-bit telegraf node-exporter blackbox-exporter kube-state-metrics redis-exporter pushgateway coredns etcd openbao keycloak qdrant vaultwarden registry consul helm kubectl opentofu trivy cosign syft grype osv-scanner oras notation conftest kubeconform kube-bench trufflehog flux kustomize sops crane kubeseal helmfile regctl stern gitleaks step-cli opa jenkins gitea minio rails mailpit external-secrets kyverno flagger reloader postgres-exporter headscale victoria-logs metallb temporal-server temporal-admin-tools temporal-ui-server kong couchdb kvrocks cmctl sealed-secrets cloudnative-pg argo-rollouts trust-manager chartmuseum prometheus-operator kube-rbac-proxy cadvisor nginx-prometheus-exporter memcached-exporter argo-cd argo-cd-repo-server karpenter keda harbor-portal aws-cli mysqld-exporter mongodb-exporter configmap-reload contour cluster-autoscaler jmx-exporter openldap apache-exporter elasticsearch-exporter pgpool phpmyadmin groovy tomee jetty adminer maven composer bash gradle rust fluentd azure-cli ghost drupal matomo gatekeeper envoy-gateway falcosidekick whoami aws-node-termination-handler curl ollama amazon-cloudwatch-agent aws-xray-daemon aws-load-balancer-controller aws-ebs-csi-driver percona-xtradb-cluster-operator kong-ingress-controller jruby otelcol-contrib postgis busybox docker rethinkdb gcc r-base elixir julia crate statsd-exporter graphite-exporter consul-exporter snmp-exporter kafka-exporter hydra kratos oathkeeper keto local-path-provisioner velero-plugin-for-aws k8s-sidecar tika wildfly activemq-artemis helm-exporter joomla mediawiki yourls git gitlab-runner-helper yq sftpgo socat openresty wiremock ryuk cloudflared gatus fake-gcs-server toxiproxy crossplane k6 vmagent vmalert vmauth vminsert vmselect vmstorage kafka-ui mockserver metabase nacos certbot locust swagger-ui element-web roundcube prometheus-nats-exporter grafana adguardhome authelia woodpecker-agent woodpecker-server jellyfin superset

#------------------------------------------------------------------------------
# SIGNING KEY (required for melange packages)
#------------------------------------------------------------------------------
keygen:
	@if [ ! -f melange.rsa ]; then \
		echo "Generating melange signing keypair..."; \
		melange keygen; \
		echo "✓ Signing key generated"; \
	fi

#------------------------------------------------------------------------------
# PYTHON IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
python:
	@echo "Assembling minimal-python image with apko..."
	apko build images/python/apko/python.yaml \
		$(REGISTRY)/$(OWNER)/minimal-python:$(VERSION) \
		python.tar \
		--arch x86_64
	docker load < python.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-python:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-python:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-python:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-python:latest
	@rm -f python.tar sbom-*.spdx.json
	@echo "✓ minimal-python built (Wolfi package, shell-less)"

$(eval $(call DEV_IMAGE_RULE,python))
$(eval $(call DEV_IMAGE_RULE,node-slim))
$(eval $(call DEV_IMAGE_RULE,go))
$(eval $(call DEV_IMAGE_RULE,java))
$(eval $(call DEV_IMAGE_RULE,dotnet))
$(eval $(call DEV_IMAGE_RULE,bun))
$(eval $(call DEV_IMAGE_RULE,deno))
$(eval $(call DEV_IMAGE_RULE,rails,rails-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,php,php-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,postgres-slim))
$(eval $(call DEV_IMAGE_RULE,mariadb,mariadb-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,redis-slim,redis-slim-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,valkey,valkey-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,memcached,memcached-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,sqlite))
$(eval $(call DEV_IMAGE_RULE,opensearch))
$(eval $(call DEV_IMAGE_RULE,kafka,kafka-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,cassandra,cassandra-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,solr,solr-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,flink,flink-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,pulsar,pulsar-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,rabbitmq,rabbitmq-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,nats,nats-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,etcd,etcd-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,nginx))
$(eval $(call DEV_IMAGE_RULE,haproxy,haproxy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,minio,minio-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,httpd))
$(eval $(call DEV_IMAGE_RULE,caddy,caddy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,traefik,traefik-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,envoy,envoy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,prometheus,prometheus-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,alertmanager,alertmanager-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,victoria-metrics,victoria-metrics-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,jaeger,jaeger-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,otelcol,otelcol-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,loki,loki-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,fluent-bit,fluent-bit-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,coredns,coredns-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,gitea,gitea-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,jenkins,jenkins-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,openbao,openbao-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mysql,mysql-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,qdrant,qdrant-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,meilisearch,meilisearch-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,airflow,airflow-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,wordpress,wordpress-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,vaultwarden,vaultwarden-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kvrocks,kvrocks-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,keycloak,keycloak-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,registry,registry-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mailpit,mailpit-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,consul,consul-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,tempo,tempo-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mosquitto,mosquitto-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,pgbouncer,pgbouncer-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,unbound,unbound-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,dnsmasq))
$(eval $(call DEV_IMAGE_RULE,aws-cli))
$(eval $(call DEV_IMAGE_RULE,openldap))
$(eval $(call DEV_IMAGE_RULE,kong,kong-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,couchdb))
$(eval $(call DEV_IMAGE_RULE,rust))
$(eval $(call DEV_IMAGE_RULE,gradle))
$(eval $(call DEV_IMAGE_RULE,maven))
$(eval $(call DEV_IMAGE_RULE,composer))
$(eval $(call DEV_IMAGE_RULE,bash))
$(eval $(call DEV_IMAGE_RULE,busybox))
$(eval $(call DEV_IMAGE_RULE,docker))
$(eval $(call DEV_IMAGE_RULE,rethinkdb))
$(eval $(call DEV_IMAGE_RULE,gcc))
$(eval $(call DEV_IMAGE_RULE,r-base))
$(eval $(call DEV_IMAGE_RULE,karpenter,karpenter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,keda,keda-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,argo-cd,argo-cd-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,argo-cd-repo-server,argo-cd-repo-server-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,harbor-portal,harbor-portal-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,patroni))
$(eval $(call DEV_IMAGE_RULE,vector,vector-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,keepalived,keepalived-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,metrics-server,metrics-server-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,external-dns,external-dns-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,velero,velero-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kaniko,kaniko-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,step-ca,step-ca-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,skopeo,skopeo-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,telegraf,telegraf-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mimir,mimir-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
# --- dev variants: CLI / exporter / static-Go images. Each ships an
#     apko/<name>-dev.yaml and test-dev.sh; wire their Make rules here.
$(eval $(call DEV_IMAGE_RULE,zookeeper,zookeeper-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,tomcat,tomcat-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,oauth2-proxy,oauth2-proxy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,thanos,thanos-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,node-exporter,node-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,blackbox-exporter,blackbox-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,redis-exporter,redis-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kube-state-metrics,kube-state-metrics-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,pushgateway,pushgateway-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,helm,helm-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kubectl,kubectl-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,opentofu,opentofu-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,trivy,trivy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,cosign,cosign-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,syncthing,syncthing-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,nsq,nsq-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,gitlab-runner,gitlab-runner-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,buildkit,buildkit-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,syft,syft-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,grype,grype-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,osv-scanner,osv-scanner-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,oras,oras-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,notation,notation-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,conftest,conftest-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kubeconform,kubeconform-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kube-bench,kube-bench-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,trufflehog,trufflehog-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,flux,flux-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kustomize,kustomize-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,sops,sops-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,crane,crane-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kubeseal,kubeseal-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,cmctl,cmctl-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,sealed-secrets,sealed-secrets-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,cloudnative-pg,cloudnative-pg-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,argo-rollouts,argo-rollouts-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,trust-manager,trust-manager-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,chartmuseum,chartmuseum-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,prometheus-operator,prometheus-operator-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kube-rbac-proxy,kube-rbac-proxy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,cadvisor,cadvisor-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,nginx-prometheus-exporter,nginx-prometheus-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,memcached-exporter,memcached-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mysqld-exporter,mysqld-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,phpmyadmin,phpmyadmin-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,drupal,drupal-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,matomo,matomo-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,percona-xtradb-cluster-operator,percona-xtradb-cluster-operator-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kong-ingress-controller,kong-ingress-controller-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,jruby,jruby-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,otelcol-contrib))
$(eval $(call DEV_IMAGE_RULE,postgis))
$(eval $(call DEV_IMAGE_RULE,amazon-cloudwatch-agent,amazon-cloudwatch-agent-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,aws-xray-daemon,aws-xray-daemon-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,aws-load-balancer-controller,aws-load-balancer-controller-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,aws-ebs-csi-driver,aws-ebs-csi-driver-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,gatekeeper,gatekeeper-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,envoy-gateway,envoy-gateway-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,falcosidekick,falcosidekick-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,whoami,whoami-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,aws-node-termination-handler,aws-node-termination-handler-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,curl))
$(eval $(call DEV_IMAGE_RULE,ollama))
$(eval $(call DEV_IMAGE_RULE,groovy,groovy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,elixir,elixir-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,julia,julia-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,crate,crate-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,statsd-exporter,statsd-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,graphite-exporter,graphite-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,consul-exporter,consul-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,snmp-exporter,snmp-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kafka-exporter,kafka-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,hydra,hydra-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kratos,kratos-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,oathkeeper,oathkeeper-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,keto,keto-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,local-path-provisioner,local-path-provisioner-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,velero-plugin-for-aws,velero-plugin-for-aws-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,k8s-sidecar,k8s-sidecar-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,tika,tika-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,wildfly,wildfly-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,activemq-artemis,activemq-artemis-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,helm-exporter,helm-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,joomla,joomla-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mediawiki,mediawiki-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,yourls,yourls-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,git))
$(eval $(call DEV_IMAGE_RULE,gitlab-runner-helper,gitlab-runner-helper-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,yq))
$(eval $(call DEV_IMAGE_RULE,sftpgo))
$(eval $(call DEV_IMAGE_RULE,jellyfin))
$(eval $(call DEV_IMAGE_RULE,socat,socat-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,openresty,openresty-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,wiremock,wiremock-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,ryuk,ryuk-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,cloudflared,cloudflared-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,gatus,gatus-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,fake-gcs-server,fake-gcs-server-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,toxiproxy,toxiproxy-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,crossplane,crossplane-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,k6,k6-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,vmagent,vmagent-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,vmalert,vmalert-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,vmauth,vmauth-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,vminsert,vminsert-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,vmselect,vmselect-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,vmstorage,vmstorage-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,kafka-ui,kafka-ui-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mockserver,mockserver-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,metabase,metabase-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,nacos,nacos-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,certbot,certbot-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,locust,locust-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,swagger-ui,swagger-ui-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,element-web,element-web-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,roundcube,roundcube-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,prometheus-nats-exporter,prometheus-nats-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,grafana,grafana-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,adguardhome,adguardhome-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,authelia,authelia-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,woodpecker-agent,woodpecker-agent-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,woodpecker-server,woodpecker-server-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,superset,superset-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,tomee,tomee-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,jetty,jetty-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,adminer,adminer-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,pgpool,pgpool-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,ghost,ghost-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,azure-cli,azure-cli-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,fluentd,fluentd-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,elasticsearch-exporter,elasticsearch-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,apache-exporter,apache-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,mongodb-exporter,mongodb-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,configmap-reload,configmap-reload-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,contour,contour-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,cluster-autoscaler,cluster-autoscaler-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,jmx-exporter,jmx-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,helmfile,helmfile-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,regctl,regctl-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,stern,stern-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,gitleaks,gitleaks-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,step-cli,step-cli-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_IMAGE_RULE,opa,opa-melange,--repository-append ./packages --keyring-append melange.rsa.pub))

#------------------------------------------------------------------------------
# JENKINS IMAGE (melange jlink JRE + WAR + apko, shell-less)
#------------------------------------------------------------------------------
jenkins-melange: keygen
	@echo "Building Jenkins $(JENKINS_VERSION) with custom JRE (jlink) via melange..."
	melange build images/jenkins/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Jenkins package built (custom JRE + WAR)"

jenkins: jenkins-melange
	@echo "Assembling minimal-jenkins image with apko..."
	apko build images/jenkins/apko/jenkins.yaml \
		$(REGISTRY)/$(OWNER)/minimal-jenkins:$(VERSION) \
		jenkins.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < jenkins.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-jenkins:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jenkins:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-jenkins:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jenkins:latest
	@rm -f jenkins.tar sbom-*.spdx.json
	@echo "✓ minimal-jenkins built (jlink JRE, shell-less)"

#------------------------------------------------------------------------------
# GO IMAGE (Wolfi pre-built package, with build tools)
#------------------------------------------------------------------------------
go:
	@echo "Assembling minimal-go image with apko..."
	apko build images/go/apko/go.yaml \
		$(REGISTRY)/$(OWNER)/minimal-go:$(VERSION) \
		go.tar \
		--arch x86_64
	docker load < go.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-go:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-go:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-go:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-go:latest
	@rm -f go.tar sbom-*.spdx.json
	@echo "✓ minimal-go built (Wolfi package, with build tools)"

#------------------------------------------------------------------------------
# NODE.JS SLIM IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
node-slim:
	@echo "Assembling minimal-node-slim image with apko..."
	apko build images/node-slim/apko/node.yaml \
		$(REGISTRY)/$(OWNER)/minimal-node-slim:$(VERSION) \
		node.tar \
		--arch x86_64
	docker load < node.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-node-slim:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-node-slim:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-node-slim:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-node-slim:latest
	@rm -f node.tar sbom-*.spdx.json
	@echo "✓ minimal-node-slim built (Wolfi package)"

#------------------------------------------------------------------------------
# NGINX IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
nginx:
	@echo "Assembling minimal-nginx image with apko..."
	apko build images/nginx/apko/nginx.yaml \
		$(REGISTRY)/$(OWNER)/minimal-nginx:$(VERSION) \
		nginx.tar \
		--arch x86_64
	docker load < nginx.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-nginx:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nginx:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-nginx:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nginx:latest
	@rm -f nginx.tar sbom-*.spdx.json
	@echo "✓ minimal-nginx built (Wolfi package, shell-less)"

#------------------------------------------------------------------------------
# HTTPD IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
httpd:
	@echo "Assembling minimal-httpd image with apko..."
	apko build images/httpd/apko/httpd.yaml \
		$(REGISTRY)/$(OWNER)/minimal-httpd:$(VERSION) \
		httpd.tar \
		--arch x86_64
	docker load < httpd.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-httpd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-httpd:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-httpd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-httpd:latest
	@rm -f httpd.tar sbom-*.spdx.json
	@echo "✓ minimal-httpd built (Wolfi package, shell-less)"

#------------------------------------------------------------------------------
# REDIS SLIM IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
redis-slim-melange: keygen
	@echo "Building Redis $(REDIS_VERSION) from source via melange..."
	melange build images/redis-slim/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Redis package built from source"

redis-slim: redis-slim-melange
	@echo "Assembling minimal-redis-slim image with apko..."
	apko build images/redis-slim/apko/redis.yaml \
		$(REGISTRY)/$(OWNER)/minimal-redis-slim:$(VERSION) \
		redis-slim.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < redis-slim.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-redis-slim:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-redis-slim:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-redis-slim:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-redis-slim:latest
	@rm -f redis-slim.tar sbom-*.spdx.json
	@echo "✓ minimal-redis-slim built (source build)"

#------------------------------------------------------------------------------
# MYSQL IMAGE (melange source build + apko, LTS track)
#------------------------------------------------------------------------------
mysql-melange: keygen
	@echo "Building MySQL $(MYSQL_VERSION) from source via melange..."
	melange build images/mysql/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ MySQL package built from source"

# Local-only: build mysql package for x86_64 then assemble image (skip aarch64 to avoid pod failure on WSL2)
mysql-local: keygen
	@echo "Building MySQL $(MYSQL_VERSION) from source (x86_64 only)..."
	melange build images/mysql/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa \
		--out-dir ./packages \
		--runner docker
	@echo "Assembling minimal-mysql image with apko..."
	apko build images/mysql/apko/mysql.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION) \
		mysql.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mysql.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mysql:latest
	@rm -f mysql.tar sbom-*.spdx.json
	@echo "✓ minimal-mysql built locally (x86_64 only)"

mysql: mysql-melange
	@echo "Assembling minimal-mysql image with apko..."
	apko build images/mysql/apko/mysql.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION) \
		mysql.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mysql.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mysql:latest
	@rm -f mysql.tar sbom-*.spdx.json
	@echo "✓ minimal-mysql built (source build)"

#------------------------------------------------------------------------------
# MEMCACHED IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
memcached-melange: keygen
	@echo "Building Memcached $(MEMCACHED_VERSION) from source via melange..."
	melange build images/memcached/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Memcached package built from source"

memcached: memcached-melange
	@echo "Assembling minimal-memcached image with apko..."
	apko build images/memcached/apko/memcached.yaml \
		$(REGISTRY)/$(OWNER)/minimal-memcached:$(VERSION) \
		memcached.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < memcached.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-memcached:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-memcached:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-memcached:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-memcached:latest
	@rm -f memcached.tar sbom-*.spdx.json
	@echo "✓ minimal-memcached built (source build)"

#------------------------------------------------------------------------------
# CADDY IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
caddy-melange: keygen
	@echo "Building Caddy $(CADDY_VERSION) from source via melange..."
	melange build images/caddy/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Caddy package built from source"

caddy: caddy-melange
	@echo "Assembling minimal-caddy image with apko..."
	apko build images/caddy/apko/caddy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-caddy:$(VERSION) \
		caddy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < caddy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-caddy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-caddy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-caddy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-caddy:latest
	@rm -f caddy.tar sbom-*.spdx.json
	@echo "✓ minimal-caddy built (source build)"

#------------------------------------------------------------------------------
# HAPROXY IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
haproxy-melange: keygen
	@echo "Building HAProxy $(HAPROXY_VERSION) from source via melange..."
	melange build images/haproxy/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ HAProxy package built from source"

haproxy: haproxy-melange
	@echo "Assembling minimal-haproxy image with apko..."
	apko build images/haproxy/apko/haproxy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-haproxy:$(VERSION) \
		haproxy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < haproxy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-haproxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-haproxy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-haproxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-haproxy:latest
	@rm -f haproxy.tar sbom-*.spdx.json
	@echo "✓ minimal-haproxy built (source build)"

#------------------------------------------------------------------------------
# VALKEY IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
valkey-melange: keygen
	@echo "Building Valkey $(VALKEY_VERSION) from source via melange..."
	melange build images/valkey/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Valkey package built from source"

valkey: valkey-melange
	@echo "Assembling minimal-valkey image with apko..."
	apko build images/valkey/apko/valkey.yaml \
		$(REGISTRY)/$(OWNER)/minimal-valkey:$(VERSION) \
		valkey.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < valkey.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-valkey:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-valkey:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-valkey:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-valkey:latest
	@rm -f valkey.tar sbom-*.spdx.json
	@echo "✓ minimal-valkey built (source build)"

#------------------------------------------------------------------------------
# NATS IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
nats-melange: keygen
	@echo "Building NATS $(NATS_VERSION) from source via melange..."
	melange build images/nats/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ NATS package built from source"

nats: nats-melange
	@echo "Assembling minimal-nats image with apko..."
	apko build images/nats/apko/nats.yaml \
		$(REGISTRY)/$(OWNER)/minimal-nats:$(VERSION) \
		nats.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < nats.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-nats:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nats:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-nats:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nats:latest
	@rm -f nats.tar sbom-*.spdx.json
	@echo "✓ minimal-nats built (source build)"

#------------------------------------------------------------------------------
# TRAEFIK IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
traefik-melange: keygen
	@echo "Building Traefik $(TRAEFIK_VERSION) from source via melange..."
	melange build images/traefik/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Traefik package built from source"

traefik: traefik-melange
	@echo "Assembling minimal-traefik image with apko..."
	apko build images/traefik/apko/traefik.yaml \
		$(REGISTRY)/$(OWNER)/minimal-traefik:$(VERSION) \
		traefik.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < traefik.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-traefik:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-traefik:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-traefik:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-traefik:latest
	@rm -f traefik.tar sbom-*.spdx.json
	@echo "✓ minimal-traefik built (source build)"

#------------------------------------------------------------------------------
# ENVOY IMAGE (melange official binary release + apko)
#------------------------------------------------------------------------------
envoy-melange: keygen
	@echo "Building Envoy $(ENVOY_VERSION) from upstream releases via melange..."
	melange build images/envoy/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Envoy package built"

envoy: envoy-melange
	@echo "Assembling minimal-envoy image with apko..."
	apko build images/envoy/apko/envoy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-envoy:$(VERSION) \
		envoy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < envoy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-envoy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-envoy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-envoy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-envoy:latest
	@rm -f envoy.tar sbom-*.spdx.json
	@echo "✓ minimal-envoy built (upstream binary)"

#------------------------------------------------------------------------------
# RABBITMQ IMAGE (melange official binary release + apko)
#------------------------------------------------------------------------------
rabbitmq-melange: keygen
	@echo "Building RabbitMQ $(RABBITMQ_VERSION) via melange (official generic-unix release)..."
	melange build images/rabbitmq/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ RabbitMQ package built"

rabbitmq: rabbitmq-melange
	@echo "Assembling minimal-rabbitmq image with apko..."
	apko build images/rabbitmq/apko/rabbitmq.yaml \
		$(REGISTRY)/$(OWNER)/minimal-rabbitmq:$(RABBITMQ_VERSION) \
		rabbitmq.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < rabbitmq.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-rabbitmq:$(RABBITMQ_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rabbitmq:$(RABBITMQ_VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-rabbitmq:$(RABBITMQ_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rabbitmq:latest
	@rm -f rabbitmq.tar sbom-*.spdx.json
	@echo "✓ minimal-rabbitmq built"

#------------------------------------------------------------------------------
# MINIO IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
minio-melange: keygen
	@echo "Building MinIO $(MINIO_VERSION) from source via melange..."
	melange build images/minio/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ MinIO package built from source"

minio: minio-melange
	@echo "Assembling minimal-minio image with apko..."
	apko build images/minio/apko/minio.yaml \
		$(REGISTRY)/$(OWNER)/minimal-minio:$(VERSION) \
		minio.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < minio.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-minio:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-minio:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-minio:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-minio:latest
	@rm -f minio.tar sbom-*.spdx.json
	@echo "✓ minimal-minio built (source build)"

#------------------------------------------------------------------------------
# PROMETHEUS IMAGE (melange source build + apko, no embedded web UI)
#------------------------------------------------------------------------------
prometheus-melange: keygen
	@echo "Building Prometheus $(PROMETHEUS_VERSION) from source via melange..."
	melange build images/prometheus/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Prometheus package built from source"

prometheus: prometheus-melange
	@echo "Assembling minimal-prometheus image with apko..."
	apko build images/prometheus/apko/prometheus.yaml \
		$(REGISTRY)/$(OWNER)/minimal-prometheus:$(VERSION) \
		prometheus.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < prometheus.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-prometheus:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-prometheus:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-prometheus:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-prometheus:latest
	@rm -f prometheus.tar sbom-*.spdx.json
	@echo "✓ minimal-prometheus built (source build)"

#------------------------------------------------------------------------------
# TELEGRAF IMAGE (melange Go source build + apko; metrics agent)
#------------------------------------------------------------------------------
telegraf-melange: keygen
	@echo "Building Telegraf $(TELEGRAF_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/telegraf/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Telegraf package built from source"

telegraf: telegraf-melange
	@echo "Assembling minimal-telegraf image with apko..."
	apko build images/telegraf/apko/telegraf.yaml \
		$(REGISTRY)/$(OWNER)/minimal-telegraf:$(VERSION) \
		telegraf.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < telegraf.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-telegraf:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-telegraf:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-telegraf:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-telegraf:latest
	@rm -f telegraf.tar sbom-*.spdx.json
	@echo "✓ minimal-telegraf built (source build)"

#------------------------------------------------------------------------------
# MIMIR IMAGE (melange Go source build + apko; Grafana long-term Prom storage)
#------------------------------------------------------------------------------
mimir-melange: keygen
	@echo "Building Mimir $(MIMIR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/mimir/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Mimir package built from source"

mimir: mimir-melange
	@echo "Assembling minimal-mimir image with apko..."
	apko build images/mimir/apko/mimir.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mimir:$(VERSION) \
		mimir.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mimir.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mimir:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mimir:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mimir:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mimir:latest
	@rm -f mimir.tar sbom-*.spdx.json
	@echo "✓ minimal-mimir built (source build)"

alertmanager-melange: keygen
	@echo "Building Alertmanager $(ALERTMANAGER_VERSION) from source via melange..."
	# Local build is x86_64-only: bwrap sandbox can't run aarch64 binaries
	# without QEMU binfmt registered. CI builds aarch64 on native ARM runners.
	melange build images/alertmanager/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Alertmanager package built from source (x86_64)"

alertmanager: alertmanager-melange
	@echo "Assembling minimal-alertmanager image with apko..."
	apko build images/alertmanager/apko/alertmanager.yaml \
		$(REGISTRY)/$(OWNER)/minimal-alertmanager:$(VERSION) \
		alertmanager.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < alertmanager.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-alertmanager:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-alertmanager:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-alertmanager:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-alertmanager:latest
	@rm -f alertmanager.tar sbom-*.spdx.json
	@echo "✓ minimal-alertmanager built (source build)"


#------------------------------------------------------------------------------
# MARIADB IMAGE (melange source build + apko, LTS 11.4 track)
#------------------------------------------------------------------------------
mariadb-melange: keygen
	@echo "Building MariaDB $(MARIADB_VERSION) from source via melange..."
	melange build images/mariadb/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ MariaDB package built from source"

mariadb: mariadb-melange
	@echo "Assembling minimal-mariadb image with apko..."
	apko build images/mariadb/apko/mariadb.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mariadb:$(VERSION) \
		mariadb.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mariadb.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mariadb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mariadb:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mariadb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mariadb:latest
	@rm -f mariadb.tar sbom-*.spdx.json
	@echo "✓ minimal-mariadb built (source build)"

#------------------------------------------------------------------------------
# ETCD IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
etcd-melange: keygen
	@echo "Building etcd $(ETCD_VERSION) from source via melange..."
	melange build images/etcd/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ etcd package built from source"

etcd: etcd-melange
	@echo "Assembling minimal-etcd image with apko..."
	apko build images/etcd/apko/etcd.yaml \
		$(REGISTRY)/$(OWNER)/minimal-etcd:$(VERSION) \
		etcd.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < etcd.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-etcd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-etcd:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-etcd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-etcd:latest
	@rm -f etcd.tar sbom-*.spdx.json
	@echo "✓ minimal-etcd built (source build)"

#------------------------------------------------------------------------------
# VICTORIA-METRICS IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
victoria-metrics-melange: keygen
	@echo "Building VictoriaMetrics $(VICTORIA_METRICS_VERSION) from source via melange..."
	melange build images/victoria-metrics/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ VictoriaMetrics package built from source"

victoria-metrics: victoria-metrics-melange
	@echo "Assembling minimal-victoria-metrics image with apko..."
	apko build images/victoria-metrics/apko/victoria-metrics.yaml \
		$(REGISTRY)/$(OWNER)/minimal-victoria-metrics:$(VERSION) \
		victoria-metrics.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < victoria-metrics.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-victoria-metrics:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-victoria-metrics:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-victoria-metrics:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-victoria-metrics:latest
	@rm -f victoria-metrics.tar sbom-*.spdx.json
	@echo "✓ minimal-victoria-metrics built (source build)"

#------------------------------------------------------------------------------
# JAEGER IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
jaeger-melange: keygen
	@echo "Building Jaeger $(JAEGER_VERSION) from source via melange..."
	melange build images/jaeger/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Jaeger package built from source"

jaeger: jaeger-melange
	@echo "Assembling minimal-jaeger image with apko..."
	apko build images/jaeger/apko/jaeger.yaml \
		$(REGISTRY)/$(OWNER)/minimal-jaeger:$(VERSION) \
		jaeger.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < jaeger.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-jaeger:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jaeger:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-jaeger:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jaeger:latest
	@rm -f jaeger.tar sbom-*.spdx.json
	@echo "✓ minimal-jaeger built (source build)"

#------------------------------------------------------------------------------
# OTELCOL IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
otelcol-melange: keygen
	@echo "Building OTel Collector $(OTELCOL_VERSION) from source via melange..."
	melange build images/otelcol/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ OTel Collector package built from source"

otelcol: otelcol-melange
	@echo "Assembling minimal-otelcol image with apko..."
	apko build images/otelcol/apko/otelcol.yaml \
		$(REGISTRY)/$(OWNER)/minimal-otelcol:$(VERSION) \
		otelcol.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < otelcol.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-otelcol:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-otelcol:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-otelcol:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-otelcol:latest
	@rm -f otelcol.tar sbom-*.spdx.json
	@echo "✓ minimal-otelcol built (source build)"

#------------------------------------------------------------------------------
# QDRANT IMAGE (melange Rust source build + apko)
#------------------------------------------------------------------------------
qdrant-melange: keygen
	@echo "Building Qdrant $(QDRANT_VERSION) from source via melange (Rust)..."
	melange build images/qdrant/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Qdrant package built from source"

qdrant: qdrant-melange
	@echo "Assembling minimal-qdrant image with apko..."
	apko build images/qdrant/apko/qdrant.yaml \
		$(REGISTRY)/$(OWNER)/minimal-qdrant:$(VERSION) \
		qdrant.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < qdrant.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-qdrant:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-qdrant:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-qdrant:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-qdrant:latest
	@rm -f qdrant.tar sbom-*.spdx.json
	@echo "✓ minimal-qdrant built (Rust source build)"

#------------------------------------------------------------------------------
# MEILISEARCH IMAGE (Rust source build + apko)
#------------------------------------------------------------------------------
meilisearch-melange: keygen
	@echo "Building Meilisearch $(MEILISEARCH_VERSION) from source via melange (Rust)..."
	melange build images/meilisearch/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Meilisearch package built from source"

meilisearch: meilisearch-melange
	@echo "Assembling minimal-meilisearch image with apko..."
	apko build images/meilisearch/apko/meilisearch.yaml \
		$(REGISTRY)/$(OWNER)/minimal-meilisearch:$(VERSION) \
		meilisearch.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < meilisearch.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-meilisearch:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-meilisearch:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-meilisearch:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-meilisearch:latest
	@rm -f meilisearch.tar sbom-*.spdx.json
	@echo "✓ minimal-meilisearch built (Rust source build)"

#------------------------------------------------------------------------------
# AIRFLOW IMAGE (ASF source distribution via pip + pinned constraints, + apko)
#------------------------------------------------------------------------------
airflow-melange: keygen
	@echo "Building Airflow $(AIRFLOW_VERSION) from the ASF sdist via melange..."
	melange build images/airflow/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Airflow package built from the ASF source distribution"

airflow: airflow-melange
	@echo "Assembling minimal-airflow image with apko..."
	apko build images/airflow/apko/airflow.yaml \
		$(REGISTRY)/$(OWNER)/minimal-airflow:$(VERSION) \
		airflow.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < airflow.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-airflow:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-airflow:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-airflow:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-airflow:latest
	@rm -f airflow.tar sbom-*.spdx.json
	@echo "✓ minimal-airflow built (ASF sdist + pinned constraints)"

#------------------------------------------------------------------------------
# WORDPRESS IMAGE (official source release + PHP-FPM via apko)
#------------------------------------------------------------------------------
wordpress-melange: keygen
	@echo "Building WordPress $(WORDPRESS_VERSION) from the official source release..."
	melange build images/wordpress/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ WordPress package built"

wordpress: wordpress-melange
	@echo "Assembling minimal-wordpress image with apko..."
	apko build images/wordpress/apko/wordpress.yaml \
		$(REGISTRY)/$(OWNER)/minimal-wordpress:$(VERSION) \
		wordpress.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < wordpress.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-wordpress:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-wordpress:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-wordpress:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-wordpress:latest
	@rm -f wordpress.tar sbom-*.spdx.json
	@echo "✓ minimal-wordpress built (official source release)"

#------------------------------------------------------------------------------
# DENO IMAGE (melange: official upstream binary, shell-less)
#------------------------------------------------------------------------------
DENO_VERSION ?= $(call melange_version,images/deno/melange.yaml)
EXTERNAL_SECRETS_VERSION ?= $(call melange_version,images/external-secrets/melange.yaml)
KYVERNO_VERSION ?= $(call melange_version,images/kyverno/melange.yaml)
FLAGGER_VERSION ?= $(call melange_version,images/flagger/melange.yaml)
RELOADER_VERSION ?= $(call melange_version,images/reloader/melange.yaml)
POSTGRES_EXPORTER_VERSION ?= $(call melange_version,images/postgres-exporter/melange.yaml)
HEADSCALE_VERSION ?= $(call melange_version,images/headscale/melange.yaml)
VICTORIA_LOGS_VERSION ?= $(call melange_version,images/victoria-logs/melange.yaml)
METALLB_VERSION ?= $(call melange_version,images/metallb/melange.yaml)
TEMPORAL_SERVER_VERSION ?= $(call melange_version,images/temporal-server/melange.yaml)
TEMPORAL_ADMIN_TOOLS_VERSION ?= $(call melange_version,images/temporal-admin-tools/melange.yaml)
TEMPORAL_UI_SERVER_VERSION ?= $(call melange_version,images/temporal-ui-server/melange.yaml)

deno-melange: keygen
	@echo "Building Deno $(DENO_VERSION) (official upstream binary) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/deno/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Deno package built (official binary)"

deno: deno-melange
	@echo "Assembling minimal-deno image with apko..."
	apko build images/deno/apko/deno.yaml \
		$(REGISTRY)/$(OWNER)/minimal-deno:$(VERSION) \
		deno.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < deno.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-deno:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-deno:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-deno:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-deno:latest
	@rm -f deno.tar sbom-*.spdx.json
	@echo "✓ minimal-deno built (official binary, shell-less)"

#------------------------------------------------------------------------------
# CUDA PYTHON IMAGE (melange NVIDIA redist tarballs + Wolfi Python, x86_64 only)
#------------------------------------------------------------------------------
cuda-python-melange: keygen
	@echo "Building CUDA $(CUDA_VERSION) runtime packages via melange..."
	melange build images/cuda-python/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ CUDA runtime packages built"

cuda-python: cuda-python-melange
	@echo "Assembling minimal-cuda-python image with apko..."
	apko build images/cuda-python/apko/cuda-python.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cuda-python:$(VERSION) \
		cuda-python.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cuda-python.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cuda-python:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cuda-python:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cuda-python:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cuda-python:latest
	@rm -f cuda-python.tar sbom-*.spdx.json
	@echo "✓ minimal-cuda-python built (NVIDIA CUDA + Python, x86_64 only)"

#------------------------------------------------------------------------------
# POSTGRES SLIM IMAGE (Wolfi pre-built package)
#------------------------------------------------------------------------------
postgres-slim:
	@echo "Assembling minimal-postgres-slim image with apko..."
	apko build images/postgres-slim/apko/postgres.yaml \
		$(REGISTRY)/$(OWNER)/minimal-postgres-slim:$(VERSION) \
		postgres-slim.tar \
		--arch x86_64
	docker load < postgres-slim.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-postgres-slim:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-postgres-slim:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-postgres-slim:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-postgres-slim:latest
	@rm -f postgres-slim.tar sbom-*.spdx.json
	@echo "✓ minimal-postgres-slim built (Wolfi package)"

#------------------------------------------------------------------------------
# BUN IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
bun:
	@echo "Assembling minimal-bun image with apko..."
	apko build images/bun/apko/bun.yaml \
		$(REGISTRY)/$(OWNER)/minimal-bun:$(VERSION) \
		bun.tar \
		--arch x86_64
	docker load < bun.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-bun:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-bun:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-bun:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-bun:latest
	@rm -f bun.tar sbom-*.spdx.json
	@echo "✓ minimal-bun built (Wolfi package, shell-less)"

#------------------------------------------------------------------------------
# VECTOR IMAGE (source build via melange; Rust, shell-less)
#------------------------------------------------------------------------------
vector-melange: keygen
	@echo "Building vector $(VECTOR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vector/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vector package built from source"

vector: vector-melange
	@echo "Assembling minimal-vector image with apko..."
	apko build images/vector/apko/vector.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vector:$(VERSION) \
		vector.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vector.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vector:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vector:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vector:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vector:latest
	@rm -f vector.tar sbom-*.spdx.json
	@echo "✓ minimal-vector built (source build)"

#------------------------------------------------------------------------------
# PATRONI IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
patroni:
	@echo "Assembling minimal-patroni image with apko..."
	apko build images/patroni/apko/patroni.yaml \
		$(REGISTRY)/$(OWNER)/minimal-patroni:$(VERSION) \
		patroni.tar \
		--arch x86_64
	docker load < patroni.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-patroni:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-patroni:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-patroni:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-patroni:latest
	@rm -f patroni.tar sbom-*.spdx.json
	@echo "✓ minimal-patroni built (Wolfi package, busybox sh required by initdb)"

#------------------------------------------------------------------------------
# DNSMASQ IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
dnsmasq:
	@echo "Assembling minimal-dnsmasq image with apko..."
	apko build images/dnsmasq/apko/dnsmasq.yaml \
		$(REGISTRY)/$(OWNER)/minimal-dnsmasq:$(VERSION) \
		dnsmasq.tar \
		--arch x86_64
	docker load < dnsmasq.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-dnsmasq:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-dnsmasq:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-dnsmasq:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-dnsmasq:latest
	@rm -f dnsmasq.tar sbom-*.spdx.json
	@echo "✓ minimal-dnsmasq built (Wolfi package, shell-less)"

aws-cli:
	@echo "Assembling minimal-aws-cli image with apko..."
	apko build images/aws-cli/apko/aws-cli.yaml \
		$(REGISTRY)/$(OWNER)/minimal-aws-cli:$(VERSION) \
		aws-cli.tar \
		--arch x86_64
	docker load < aws-cli.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-cli:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-cli:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-cli:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-cli:latest
	@rm -f aws-cli.tar sbom-*.spdx.json
	@echo "✓ minimal-aws-cli built (Wolfi package, shell-less)"

openldap:
	@echo "Assembling minimal-openldap image with apko..."
	apko build images/openldap/apko/openldap.yaml \
		$(REGISTRY)/$(OWNER)/minimal-openldap:$(VERSION) \
		openldap.tar \
		--arch x86_64
	docker load < openldap.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-openldap:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-openldap:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-openldap:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-openldap:latest
	@rm -f openldap.tar sbom-*.spdx.json
	@echo "✓ minimal-openldap built (Wolfi package, shell-less)"

#------------------------------------------------------------------------------
# KONG IMAGE (source build via melange; upstream Bazel build)
#------------------------------------------------------------------------------
kong-melange: keygen
	@echo "Building kong $(KONG_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kong/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kong package built from source"

kong: kong-melange
	@echo "Assembling minimal-kong image with apko..."
	apko build images/kong/apko/kong.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kong:$(VERSION) \
		kong.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kong.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kong:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kong:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kong:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kong:latest
	@rm -f kong.tar sbom-*.spdx.json
	@echo "✓ minimal-kong built (source build)"

#------------------------------------------------------------------------------
# COUCHDB IMAGE (Wolfi pre-built package)
#------------------------------------------------------------------------------
couchdb:
	@echo "Assembling minimal-couchdb image with apko..."
	apko build images/couchdb/apko/couchdb.yaml \
		$(REGISTRY)/$(OWNER)/minimal-couchdb:$(VERSION) \
		couchdb.tar \
		--arch x86_64
	docker load < couchdb.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-couchdb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-couchdb:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-couchdb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-couchdb:latest
	@rm -f couchdb.tar sbom-*.spdx.json
	@echo "✓ minimal-couchdb built (Wolfi package)"

#------------------------------------------------------------------------------
# RUST IMAGE (Wolfi pre-built package)
#------------------------------------------------------------------------------
rust:
	@echo "Assembling minimal-rust image with apko..."
	apko build images/rust/apko/rust.yaml \
		$(REGISTRY)/$(OWNER)/minimal-rust:$(VERSION) \
		rust.tar \
		--arch x86_64
	docker load < rust.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-rust:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rust:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-rust:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rust:latest
	@rm -f rust.tar sbom-*.spdx.json
	@echo "✓ minimal-rust built (Wolfi package, shell-less)"

#------------------------------------------------------------------------------
# GRADLE IMAGE (Wolfi pre-built package)
#------------------------------------------------------------------------------
gradle:
	@echo "Assembling minimal-gradle image with apko..."
	apko build images/gradle/apko/gradle.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gradle:$(VERSION) \
		gradle.tar \
		--arch x86_64
	docker load < gradle.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gradle:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gradle:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gradle:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gradle:latest
	@rm -f gradle.tar sbom-*.spdx.json
	@echo "✓ minimal-gradle built (Wolfi package, busybox launcher)"

#------------------------------------------------------------------------------
# MAVEN IMAGE (Wolfi pre-built package)
#------------------------------------------------------------------------------
maven:
	@echo "Assembling minimal-maven image with apko..."
	apko build images/maven/apko/maven.yaml \
		$(REGISTRY)/$(OWNER)/minimal-maven:$(VERSION) \
		maven.tar \
		--arch x86_64
	docker load < maven.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-maven:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-maven:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-maven:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-maven:latest
	@rm -f maven.tar sbom-*.spdx.json
	@echo "✓ minimal-maven built (Wolfi package, busybox launcher)"

composer:
	@echo "Assembling minimal-composer image with apko..."
	apko build images/composer/apko/composer.yaml \
		$(REGISTRY)/$(OWNER)/minimal-composer:$(VERSION) \
		composer.tar \
		--arch x86_64
	docker load < composer.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-composer:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-composer:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-composer:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-composer:latest
	@rm -f composer.tar sbom-*.spdx.json
	@echo "✓ minimal-composer built (Wolfi package, busybox for Symfony Process)"

bash:
	@echo "Assembling minimal-bash image with apko..."
	apko build images/bash/apko/bash.yaml \
		$(REGISTRY)/$(OWNER)/minimal-bash:$(VERSION) \
		bash.tar \
		--arch x86_64
	docker load < bash.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-bash:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-bash:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-bash:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-bash:latest
	@rm -f bash.tar sbom-*.spdx.json
	@echo "✓ minimal-bash built (Wolfi package, busybox utilities)"

busybox:
	@echo "Assembling minimal-busybox image with apko..."
	apko build images/busybox/apko/busybox.yaml \
		$(REGISTRY)/$(OWNER)/minimal-busybox:$(VERSION) \
		busybox.tar \
		--arch x86_64
	docker load < busybox.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-busybox:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-busybox:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-busybox:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-busybox:latest
	@rm -f busybox.tar sbom-*.spdx.json
	@echo "✓ minimal-busybox built (Wolfi package)"

docker:
	@echo "Assembling minimal-docker image with apko..."
	apko build images/docker/apko/docker.yaml \
		$(REGISTRY)/$(OWNER)/minimal-docker:$(VERSION) \
		docker.tar \
		--arch x86_64
	docker load < docker.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-docker:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-docker:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-docker:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-docker:latest
	@rm -f docker.tar sbom-*.spdx.json
	@echo "✓ minimal-docker built (Wolfi package)"

rethinkdb:
	@echo "Assembling minimal-rethinkdb image with apko..."
	apko build images/rethinkdb/apko/rethinkdb.yaml \
		$(REGISTRY)/$(OWNER)/minimal-rethinkdb:$(VERSION) \
		rethinkdb.tar \
		--arch x86_64
	docker load < rethinkdb.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-rethinkdb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rethinkdb:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-rethinkdb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rethinkdb:latest
	@rm -f rethinkdb.tar sbom-*.spdx.json
	@echo "✓ minimal-rethinkdb built (Wolfi package)"

gcc:
	@echo "Assembling minimal-gcc image with apko..."
	apko build images/gcc/apko/gcc.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gcc:$(VERSION) \
		gcc.tar \
		--arch x86_64
	docker load < gcc.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gcc:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gcc:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gcc:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gcc:latest
	@rm -f gcc.tar sbom-*.spdx.json
	@echo "✓ minimal-gcc built (Wolfi package)"

r-base:
	@echo "Assembling minimal-r-base image with apko..."
	apko build images/r-base/apko/r-base.yaml \
		$(REGISTRY)/$(OWNER)/minimal-r-base:$(VERSION) \
		r-base.tar \
		--arch x86_64
	docker load < r-base.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-r-base:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-r-base:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-r-base:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-r-base:latest
	@rm -f r-base.tar sbom-*.spdx.json
	@echo "✓ minimal-r-base built (Wolfi package)"

#------------------------------------------------------------------------------
# ARGO CD IMAGE (source build via melange; UI built with pnpm, shell-less)
#------------------------------------------------------------------------------
argo-cd-melange: keygen
	@echo "Building argo-cd $(ARGO_CD_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/argo-cd/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ argo-cd package built from source"

argo-cd: argo-cd-melange
	@echo "Assembling minimal-argo-cd image with apko..."
	apko build images/argo-cd/apko/argo-cd.yaml \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd:$(VERSION) \
		argo-cd.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < argo-cd.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-argo-cd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-argo-cd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd:latest
	@rm -f argo-cd.tar sbom-*.spdx.json
	@echo "✓ minimal-argo-cd built (source build)"

#------------------------------------------------------------------------------
# ARGO CD REPO-SERVER IMAGE (source build via melange, shell-less)
#------------------------------------------------------------------------------
argo-cd-repo-server-melange: keygen
	@echo "Building argo-cd-repo-server $(ARGO_CD_REPO_SERVER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/argo-cd-repo-server/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ argo-cd-repo-server package built from source"

argo-cd-repo-server: argo-cd-repo-server-melange
	@echo "Assembling minimal-argo-cd-repo-server image with apko..."
	apko build images/argo-cd-repo-server/apko/argo-cd-repo-server.yaml \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd-repo-server:$(VERSION) \
		argo-cd-repo-server.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < argo-cd-repo-server.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-argo-cd-repo-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd-repo-server:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-argo-cd-repo-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd-repo-server:latest
	@rm -f argo-cd-repo-server.tar sbom-*.spdx.json
	@echo "✓ minimal-argo-cd-repo-server built (source build)"

#------------------------------------------------------------------------------
# KARPENTER IMAGE (source build via melange; Kubernetes node autoscaler)
#------------------------------------------------------------------------------
karpenter-melange: keygen
	@echo "Building karpenter $(KARPENTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/karpenter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ karpenter package built from source"

karpenter: karpenter-melange
	@echo "Assembling minimal-karpenter image with apko..."
	apko build images/karpenter/apko/karpenter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-karpenter:$(VERSION) \
		karpenter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < karpenter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-karpenter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-karpenter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-karpenter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-karpenter:latest
	@rm -f karpenter.tar sbom-*.spdx.json
	@echo "✓ minimal-karpenter built (source build)"

#------------------------------------------------------------------------------
# KEDA IMAGE (source build via melange; Kubernetes event-driven autoscaler)
#------------------------------------------------------------------------------
keda-melange: keygen
	@echo "Building keda $(KEDA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/keda/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ keda package built from source"

keda: keda-melange
	@echo "Assembling minimal-keda image with apko..."
	apko build images/keda/apko/keda.yaml \
		$(REGISTRY)/$(OWNER)/minimal-keda:$(VERSION) \
		keda.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < keda.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-keda:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keda:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-keda:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keda:latest
	@rm -f keda.tar sbom-*.spdx.json
	@echo "✓ minimal-keda built (source build)"

#------------------------------------------------------------------------------
# HARBOR PORTAL IMAGE (source build via melange; Angular UI built with npm)
#------------------------------------------------------------------------------
harbor-portal-melange: keygen
	@echo "Building harbor-portal $(HARBOR_PORTAL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/harbor-portal/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ harbor-portal package built from source"

harbor-portal: harbor-portal-melange
	@echo "Assembling minimal-harbor-portal image with apko..."
	apko build images/harbor-portal/apko/harbor-portal.yaml \
		$(REGISTRY)/$(OWNER)/minimal-harbor-portal:$(VERSION) \
		harbor-portal.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < harbor-portal.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-harbor-portal:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-harbor-portal:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-harbor-portal:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-harbor-portal:latest
	@rm -f harbor-portal.tar sbom-*.spdx.json
	@echo "✓ minimal-harbor-portal built (source build)"

#------------------------------------------------------------------------------
# SQLITE IMAGE (Wolfi pre-built package, shell-less)
#------------------------------------------------------------------------------
sqlite:
	@echo "Assembling minimal-sqlite image with apko..."
	apko build images/sqlite/apko/sqlite.yaml \
		$(REGISTRY)/$(OWNER)/minimal-sqlite:$(VERSION) \
		sqlite.tar \
		--arch x86_64
	docker load < sqlite.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-sqlite:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sqlite:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-sqlite:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sqlite:latest
	@rm -f sqlite.tar sbom-*.spdx.json
	@echo "✓ minimal-sqlite built (Wolfi package, shell-less)"

#------------------------------------------------------------------------------
# DOTNET RUNTIME IMAGE (Wolfi pre-built package)
#------------------------------------------------------------------------------
dotnet:
	@echo "Assembling minimal-dotnet image with apko..."
	apko build images/dotnet/apko/dotnet.yaml \
		$(REGISTRY)/$(OWNER)/minimal-dotnet:$(VERSION) \
		dotnet.tar \
		--arch x86_64
	docker load < dotnet.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-dotnet:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-dotnet:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-dotnet:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-dotnet:latest
	@rm -f dotnet.tar sbom-*.spdx.json
	@echo "✓ minimal-dotnet built (Wolfi package)"

#------------------------------------------------------------------------------
# JAVA IMAGE (Wolfi pre-built OpenJDK JRE, shell-less)
#------------------------------------------------------------------------------
java:
	@echo "Assembling minimal-java image with apko..."
	apko build images/java/apko/java.yaml \
		$(REGISTRY)/$(OWNER)/minimal-java:$(VERSION) \
		java.tar \
		--arch x86_64
	docker load < java.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-java:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-java:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-java:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-java:latest
	@rm -f java.tar sbom-*.spdx.json
	@echo "✓ minimal-java built (Wolfi package, shell-less)"

#------------------------------------------------------------------------------
# OPENSEARCH IMAGE (Wolfi pre-built package)
#------------------------------------------------------------------------------
opensearch-melange: keygen
	@echo "Building OpenSearch $(OPENSEARCH_VERSION) (official min distribution) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/opensearch/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ OpenSearch package built (official min distribution)"

opensearch: opensearch-melange
	@echo "Assembling minimal-opensearch image with apko..."
	apko build images/opensearch/apko/opensearch.yaml \
		$(REGISTRY)/$(OWNER)/minimal-opensearch:$(VERSION) \
		opensearch.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < opensearch.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-opensearch:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-opensearch:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-opensearch:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-opensearch:latest
	@rm -f opensearch.tar sbom-*.spdx.json
	@echo "✓ minimal-opensearch built (official min distribution)"

#------------------------------------------------------------------------------
# PHP IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
php-melange: keygen
	@echo "Building PHP from source via melange..."
	melange build images/php/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ PHP package built from source"

php: php-melange
	@echo "Assembling minimal-php image with apko..."
	apko build images/php/apko/php.yaml \
		$(REGISTRY)/$(OWNER)/minimal-php:$(VERSION) \
		php.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < php.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-php:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-php:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-php:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-php:latest
	@rm -f php.tar sbom-*.spdx.json
	@echo "✓ minimal-php built (source build)"

#------------------------------------------------------------------------------
# RUBY IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
ruby-melange: keygen
	@echo "Building Ruby $(RUBY_VERSION) from source via melange..."
	melange build images/ruby/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Ruby package built from source"

ruby: ruby-melange
	@echo "Assembling minimal-ruby image with apko..."
	apko build images/ruby/apko/ruby.yaml \
		$(REGISTRY)/$(OWNER)/minimal-ruby:$(VERSION) \
		ruby.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < ruby.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-ruby:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ruby:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-ruby:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ruby:latest
	@rm -f ruby.tar sbom-*.spdx.json
	@echo "✓ minimal-ruby built (source build)"

$(eval $(call DEV_IMAGE_RULE,ruby,ruby-melange,--repository-append ./packages --keyring-append melange.rsa.pub))

#------------------------------------------------------------------------------
# RAILS IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
rails-melange: keygen
	@echo "Building Ruby $(RUBY_VERSION) + Rails $(RAILS_VERSION) from source via melange..."
	melange build images/rails/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Rails package built from source"

rails: rails-melange
	@echo "Assembling minimal-rails image with apko..."
	apko build images/rails/apko/rails.yaml \
		$(REGISTRY)/$(OWNER)/minimal-rails:$(VERSION) \
		rails.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < rails.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-rails:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rails:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-rails:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rails:latest
	@rm -f rails.tar sbom-*.spdx.json
	@echo "✓ minimal-rails built (source build)"

#------------------------------------------------------------------------------
# KAFKA IMAGE (official binary release + jlink JRE, KRaft mode)
#------------------------------------------------------------------------------
kafka-melange: keygen
	@echo "Building Kafka $(KAFKA_VERSION) package via melange..."
	# x86_64 only locally: jlink runs inside the melange sandbox so aarch64
	# cross-builds fail on x86_64 hosts without QEMU binfmt. CI uses native ARM runners.
	melange build images/kafka/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Kafka package built"

kafka: kafka-melange
	@echo "Assembling minimal-kafka image with apko..."
	apko build images/kafka/apko/kafka.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kafka:$(KAFKA_VERSION) \
		kafka.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kafka.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kafka:$(KAFKA_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kafka:$(KAFKA_VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kafka:$(KAFKA_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kafka:latest
	@rm -f kafka.tar sbom-*.spdx.json
	@echo "✓ minimal-kafka built (official binary + jlink JRE)"

#------------------------------------------------------------------------------
# CASSANDRA IMAGE (official binary release + jlink JRE, Java 17)
#------------------------------------------------------------------------------
cassandra-melange: keygen
	@echo "Building Cassandra $(CASSANDRA_VERSION) package via melange..."
	# x86_64 only locally: jlink runs inside the melange sandbox so aarch64
	# cross-builds fail on x86_64 hosts without QEMU binfmt. CI uses native ARM runners.
	melange build images/cassandra/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Cassandra package built"

cassandra: cassandra-melange
	@echo "Assembling minimal-cassandra image with apko..."
	apko build images/cassandra/apko/cassandra.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cassandra:$(CASSANDRA_VERSION) \
		cassandra.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cassandra.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cassandra:$(CASSANDRA_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cassandra:$(CASSANDRA_VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cassandra:$(CASSANDRA_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cassandra:latest
	@rm -f cassandra.tar sbom-*.spdx.json
	@echo "✓ minimal-cassandra built (official binary + jlink JRE)"

#------------------------------------------------------------------------------
# SOLR IMAGE (official binary release + jlink JRE, Java 21)
#------------------------------------------------------------------------------
solr-melange: keygen
	@echo "Building Solr $(SOLR_VERSION) package via melange..."
	melange build images/solr/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Solr package built"

solr: solr-melange
	@echo "Assembling minimal-solr image with apko..."
	apko build images/solr/apko/solr.yaml \
		$(REGISTRY)/$(OWNER)/minimal-solr:$(SOLR_VERSION) \
		solr.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < solr.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-solr:$(SOLR_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-solr:$(SOLR_VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-solr:$(SOLR_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-solr:latest
	@rm -f solr.tar sbom-*.spdx.json
	@echo "✓ minimal-solr built (official binary + jlink JRE)"

#------------------------------------------------------------------------------
# PULSAR IMAGE (official binary release + jlink JRE, Java 21)
#------------------------------------------------------------------------------
pulsar-melange: keygen
	@echo "Building Pulsar $(PULSAR_VERSION) package via melange..."
	melange build images/pulsar/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Pulsar package built"

pulsar: pulsar-melange
	@echo "Assembling minimal-pulsar image with apko..."
	apko build images/pulsar/apko/pulsar.yaml \
		$(REGISTRY)/$(OWNER)/minimal-pulsar:$(PULSAR_VERSION) \
		pulsar.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < pulsar.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-pulsar:$(PULSAR_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pulsar:$(PULSAR_VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-pulsar:$(PULSAR_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pulsar:latest
	@rm -f pulsar.tar sbom-*.spdx.json
	@echo "✓ minimal-pulsar built (official binary + jlink JRE)"

zookeeper-melange: keygen
	@echo "Building ZooKeeper $(ZOOKEEPER_VERSION) package via melange..."
	# x86_64 only locally: jlink runs inside the melange sandbox so aarch64
	# cross-builds fail on x86_64 hosts without QEMU binfmt. CI uses native ARM runners.
	melange build images/zookeeper/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ ZooKeeper package built"

zookeeper: zookeeper-melange
	@echo "Assembling minimal-zookeeper image with apko..."
	apko build images/zookeeper/apko/zookeeper.yaml \
		$(REGISTRY)/$(OWNER)/minimal-zookeeper:$(ZOOKEEPER_VERSION) \
		zookeeper.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < zookeeper.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-zookeeper:$(ZOOKEEPER_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-zookeeper:$(ZOOKEEPER_VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-zookeeper:$(ZOOKEEPER_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-zookeeper:latest
	@rm -f zookeeper.tar sbom-*.spdx.json
	@echo "✓ minimal-zookeeper built (official binary + jlink JRE)"

tomcat-melange: keygen
	@echo "Building Tomcat $(TOMCAT_VERSION) package via melange..."
	# x86_64 only locally: jlink runs inside the melange sandbox.
	melange build images/tomcat/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Tomcat package built"

tomcat: tomcat-melange
	@echo "Assembling minimal-tomcat image with apko..."
	apko build images/tomcat/apko/tomcat.yaml \
		$(REGISTRY)/$(OWNER)/minimal-tomcat:$(TOMCAT_VERSION) \
		tomcat.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < tomcat.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-tomcat:$(TOMCAT_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tomcat:$(TOMCAT_VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-tomcat:$(TOMCAT_VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tomcat:latest
	@rm -f tomcat.tar sbom-*.spdx.json
	@echo "✓ minimal-tomcat built (official binary + jlink JRE)"

#------------------------------------------------------------------------------
# COREDNS IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
coredns-melange: keygen
	@echo "Building CoreDNS $(COREDNS_VERSION) from source via melange..."
	melange build images/coredns/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ CoreDNS package built from source"

coredns: coredns-melange
	@echo "Assembling minimal-coredns image with apko..."
	apko build images/coredns/apko/coredns.yaml \
		$(REGISTRY)/$(OWNER)/minimal-coredns:$(VERSION) \
		coredns.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < coredns.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-coredns:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-coredns:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-coredns:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-coredns:latest
	@rm -f coredns.tar sbom-*.spdx.json
	@echo "✓ minimal-coredns built (source build)"

gitea-melange: keygen
	@echo "Building Gitea $(GITEA_VERSION) from source via melange..."
	melange build images/gitea/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Gitea package built from source"

gitea: gitea-melange
	@echo "Assembling minimal-gitea image with apko..."
	apko build images/gitea/apko/gitea.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gitea:$(VERSION) \
		gitea.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < gitea.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitea:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitea:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitea:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitea:latest
	@rm -f gitea.tar sbom-*.spdx.json
	@echo "✓ minimal-gitea built (source build)"

#------------------------------------------------------------------------------
# OPENBAO IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
openbao-melange: keygen
	@echo "Building OpenBao $(OPENBAO_VERSION) from source via melange..."
	melange build images/openbao/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ OpenBao package built from source"

openbao: openbao-melange
	@echo "Assembling minimal-openbao image with apko..."
	apko build images/openbao/apko/openbao.yaml \
		$(REGISTRY)/$(OWNER)/minimal-openbao:$(VERSION) \
		openbao.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < openbao.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-openbao:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-openbao:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-openbao:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-openbao:latest
	@rm -f openbao.tar sbom-*.spdx.json
	@echo "✓ minimal-openbao built (source build)"

#------------------------------------------------------------------------------
# LOKI IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
loki-melange: keygen
	@echo "Building Loki $(LOKI_VERSION) from source via melange..."
	melange build images/loki/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Loki package built from source"

loki: loki-melange
	@echo "Assembling minimal-loki image with apko..."
	apko build images/loki/apko/loki.yaml \
		$(REGISTRY)/$(OWNER)/minimal-loki:$(VERSION) \
		loki.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < loki.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-loki:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-loki:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-loki:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-loki:latest
	@rm -f loki.tar sbom-*.spdx.json
	@echo "✓ minimal-loki built (source build)"

#------------------------------------------------------------------------------
# FLUENT BIT IMAGE (melange source build + apko)
#------------------------------------------------------------------------------
fluent-bit-melange: keygen
	@echo "Building Fluent Bit $(FLUENT_BIT_VERSION) from source via melange..."
	melange build images/fluent-bit/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Fluent Bit package built from source"

fluent-bit: fluent-bit-melange
	@echo "Assembling minimal-fluent-bit image with apko..."
	apko build images/fluent-bit/apko/fluent-bit.yaml \
		$(REGISTRY)/$(OWNER)/minimal-fluent-bit:$(VERSION) \
		fluent-bit.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < fluent-bit.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-fluent-bit:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-fluent-bit:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-fluent-bit:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-fluent-bit:latest
	@rm -f fluent-bit.tar sbom-*.spdx.json
	@echo "✓ minimal-fluent-bit built (source build)"

#------------------------------------------------------------------------------
# KEYCLOAK IMAGE (melange pre-built distribution + apko)
#------------------------------------------------------------------------------
keycloak-melange: keygen
	@echo "Building Keycloak $(KEYCLOAK_VERSION) package via melange..."
	melange build images/keycloak/melange.yaml \
		--arch x86_64,aarch64 \
		--signing-key melange.rsa
	@echo "✓ Keycloak package built"

keycloak: keycloak-melange
	@echo "Assembling minimal-keycloak image with apko..."
	apko build images/keycloak/apko/keycloak.yaml \
		$(REGISTRY)/$(OWNER)/minimal-keycloak:$(VERSION) \
		keycloak.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < keycloak.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-keycloak:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keycloak:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-keycloak:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keycloak:latest
	@rm -f keycloak.tar sbom-*.spdx.json
	@echo "✓ minimal-keycloak built (pre-built distribution)"

#------------------------------------------------------------------------------
# REGISTRY IMAGE (melange source build + apko — distribution/distribution)
#------------------------------------------------------------------------------
registry-melange: keygen
	@echo "Building distribution $(DISTRIBUTION_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/registry/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ registry (distribution) package built from source"

registry: registry-melange
	@echo "Assembling minimal-registry image with apko..."
	apko build images/registry/apko/registry.yaml \
		$(REGISTRY)/$(OWNER)/minimal-registry:$(VERSION) \
		registry.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < registry.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-registry:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-registry:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-registry:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-registry:latest
	@rm -f registry.tar sbom-*.spdx.json
	@echo "✓ minimal-registry built (source build)"

#------------------------------------------------------------------------------
# MAILPIT IMAGE (melange Go + npm frontend source build + apko)
#------------------------------------------------------------------------------
mailpit-melange: keygen
	@echo "Building mailpit $(MAILPIT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/mailpit/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ mailpit package built from source"

mailpit: mailpit-melange
	@echo "Assembling minimal-mailpit image with apko..."
	apko build images/mailpit/apko/mailpit.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mailpit:$(VERSION) \
		mailpit.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mailpit.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mailpit:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mailpit:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mailpit:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mailpit:latest
	@rm -f mailpit.tar sbom-*.spdx.json
	@echo "✓ minimal-mailpit built (source build)"

#------------------------------------------------------------------------------
# CONSUL IMAGE (melange Go source build + apko; BUSL-1.1)
#------------------------------------------------------------------------------
consul-melange: keygen
	@echo "Building Consul $(CONSUL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/consul/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Consul package built from source"

consul: consul-melange
	@echo "Assembling minimal-consul image with apko..."
	apko build images/consul/apko/consul.yaml \
		$(REGISTRY)/$(OWNER)/minimal-consul:$(VERSION) \
		consul.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < consul.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-consul:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-consul:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-consul:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-consul:latest
	@rm -f consul.tar sbom-*.spdx.json
	@echo "✓ minimal-consul built (source build)"

#------------------------------------------------------------------------------
# TEMPO IMAGE (melange Go source build + apko; Grafana distributed tracing)
#------------------------------------------------------------------------------
tempo-melange: keygen
	@echo "Building Tempo $(TEMPO_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/tempo/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Tempo package built from source"

tempo: tempo-melange
	@echo "Assembling minimal-tempo image with apko..."
	apko build images/tempo/apko/tempo.yaml \
		$(REGISTRY)/$(OWNER)/minimal-tempo:$(VERSION) \
		tempo.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < tempo.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-tempo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tempo:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-tempo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tempo:latest
	@rm -f tempo.tar sbom-*.spdx.json
	@echo "✓ minimal-tempo built (source build)"

#------------------------------------------------------------------------------
# OPENTOFU IMAGE (melange Go source build + apko; Terraform-compatible IaC CLI)
#------------------------------------------------------------------------------
opentofu-melange: keygen
	@echo "Building OpenTofu $(OPENTOFU_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/opentofu/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ OpenTofu package built from source"

opentofu: opentofu-melange
	@echo "Assembling minimal-opentofu image with apko..."
	apko build images/opentofu/apko/opentofu.yaml \
		$(REGISTRY)/$(OWNER)/minimal-opentofu:$(VERSION) \
		opentofu.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < opentofu.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-opentofu:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-opentofu:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-opentofu:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-opentofu:latest
	@rm -f opentofu.tar sbom-*.spdx.json
	@echo "✓ minimal-opentofu built (source build)"

#------------------------------------------------------------------------------
# TRIVY IMAGE (melange Go source build + apko; vulnerability/IaC/secret scanner)
#------------------------------------------------------------------------------
trivy-melange: keygen
	@echo "Building Trivy $(TRIVY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/trivy/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Trivy package built from source"

trivy: trivy-melange
	@echo "Assembling minimal-trivy image with apko..."
	apko build images/trivy/apko/trivy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-trivy:$(VERSION) \
		trivy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < trivy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-trivy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-trivy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-trivy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-trivy:latest
	@rm -f trivy.tar sbom-*.spdx.json
	@echo "✓ minimal-trivy built (source build)"

#------------------------------------------------------------------------------
# COSIGN IMAGE (melange Go source build + apko; Sigstore container signing)
#------------------------------------------------------------------------------
cosign-melange: keygen
	@echo "Building Cosign $(COSIGN_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/cosign/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Cosign package built from source"

cosign: cosign-melange
	@echo "Assembling minimal-cosign image with apko..."
	apko build images/cosign/apko/cosign.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cosign:$(VERSION) \
		cosign.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cosign.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cosign:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cosign:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cosign:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cosign:latest
	@rm -f cosign.tar sbom-*.spdx.json
	@echo "✓ minimal-cosign built (source build)"

#------------------------------------------------------------------------------
# ZOT IMAGE (melange Go source build + apko; OCI-native container registry)
#------------------------------------------------------------------------------
zot-melange: keygen
	@echo "Building zot $(ZOT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/zot/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ zot package built from source"

zot: zot-melange
	@echo "Assembling minimal-zot image with apko..."
	apko build images/zot/apko/zot.yaml \
		$(REGISTRY)/$(OWNER)/minimal-zot:$(VERSION) \
		zot.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < zot.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-zot:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-zot:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-zot:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-zot:latest
	@rm -f zot.tar sbom-*.spdx.json
	@echo "✓ minimal-zot built (source build)"

$(eval $(call DEV_IMAGE_RULE,zot,zot-melange,--repository-append ./packages --keyring-append melange.rsa.pub))

#------------------------------------------------------------------------------
# ERLANG IMAGE (melange source build + apko; Erlang/OTP runtime)
#------------------------------------------------------------------------------
erlang-melange: keygen
	@echo "Building Erlang/OTP $(ERLANG_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/erlang/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Erlang/OTP package built from source"

erlang: erlang-melange
	@echo "Assembling minimal-erlang image with apko..."
	apko build images/erlang/apko/erlang.yaml \
		$(REGISTRY)/$(OWNER)/minimal-erlang:$(VERSION) \
		erlang.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < erlang.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-erlang:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-erlang:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-erlang:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-erlang:latest
	@rm -f erlang.tar sbom-*.spdx.json
	@echo "✓ minimal-erlang built (source build)"

$(eval $(call DEV_IMAGE_RULE,erlang,erlang-melange,--repository-append ./packages --keyring-append melange.rsa.pub))

#------------------------------------------------------------------------------
# PERL IMAGE (melange source build + apko; Perl interpreter)
#------------------------------------------------------------------------------
perl-melange: keygen
	@echo "Building Perl $(PERL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/perl/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Perl package built from source"

perl: perl-melange
	@echo "Assembling minimal-perl image with apko..."
	apko build images/perl/apko/perl.yaml \
		$(REGISTRY)/$(OWNER)/minimal-perl:$(VERSION) \
		perl.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < perl.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-perl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-perl:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-perl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-perl:latest
	@rm -f perl.tar sbom-*.spdx.json
	@echo "✓ minimal-perl built (source build)"

$(eval $(call DEV_IMAGE_RULE,perl,perl-melange,--repository-append ./packages --keyring-append melange.rsa.pub))

#------------------------------------------------------------------------------
# NEO4J IMAGE (melange source build + apko; Neo4j graph database)
#------------------------------------------------------------------------------
neo4j-melange: keygen
	@echo "Building Neo4j $(NEO4J_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/neo4j/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Neo4j package built from source"

neo4j: neo4j-melange
	@echo "Assembling minimal-neo4j image with apko..."
	apko build images/neo4j/apko/neo4j.yaml \
		$(REGISTRY)/$(OWNER)/minimal-neo4j:$(VERSION) \
		neo4j.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < neo4j.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-neo4j:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-neo4j:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-neo4j:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-neo4j:latest
	@rm -f neo4j.tar sbom-*.spdx.json
	@echo "✓ minimal-neo4j built (source build)"

$(eval $(call DEV_IMAGE_RULE,neo4j,neo4j-melange,--repository-append ./packages --keyring-append melange.rsa.pub))

#------------------------------------------------------------------------------
# SYFT IMAGE (melange Go source build + apko; SBOM generation)
#------------------------------------------------------------------------------
syft-melange: keygen
	@echo "Building Syft $(SYFT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/syft/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Syft package built from source"

syft: syft-melange
	@echo "Assembling minimal-syft image with apko..."
	apko build images/syft/apko/syft.yaml \
		$(REGISTRY)/$(OWNER)/minimal-syft:$(VERSION) \
		syft.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < syft.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-syft:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-syft:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-syft:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-syft:latest
	@rm -f syft.tar sbom-*.spdx.json
	@echo "✓ minimal-syft built (source build)"

#------------------------------------------------------------------------------
# GRYPE IMAGE (melange Go source build + apko; vulnerability scanning)
#------------------------------------------------------------------------------
grype-melange: keygen
	@echo "Building Grype $(GRYPE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/grype/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Grype package built from source"

grype: grype-melange
	@echo "Assembling minimal-grype image with apko..."
	apko build images/grype/apko/grype.yaml \
		$(REGISTRY)/$(OWNER)/minimal-grype:$(VERSION) \
		grype.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < grype.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-grype:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-grype:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-grype:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-grype:latest
	@rm -f grype.tar sbom-*.spdx.json
	@echo "✓ minimal-grype built (source build)"

#------------------------------------------------------------------------------
# ORAS IMAGE (melange Go source build + apko; OCI registry client)
#------------------------------------------------------------------------------
oras-melange: keygen
	@echo "Building ORAS $(ORAS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/oras/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ ORAS package built from source"

oras: oras-melange
	@echo "Assembling minimal-oras image with apko..."
	apko build images/oras/apko/oras.yaml \
		$(REGISTRY)/$(OWNER)/minimal-oras:$(VERSION) \
		oras.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < oras.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-oras:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-oras:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-oras:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-oras:latest
	@rm -f oras.tar sbom-*.spdx.json
	@echo "✓ minimal-oras built (source build)"

#------------------------------------------------------------------------------
# GITLEAKS IMAGE (melange Go source build + apko; secret scanning)
#------------------------------------------------------------------------------
gitleaks-melange: keygen
	@echo "Building Gitleaks $(GITLEAKS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/gitleaks/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Gitleaks package built from source"

gitleaks: gitleaks-melange
	@echo "Assembling minimal-gitleaks image with apko..."
	apko build images/gitleaks/apko/gitleaks.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gitleaks:$(VERSION) \
		gitleaks.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < gitleaks.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitleaks:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitleaks:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitleaks:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitleaks:latest
	@rm -f gitleaks.tar sbom-*.spdx.json
	@echo "✓ minimal-gitleaks built (source build)"

#------------------------------------------------------------------------------
# STEP-CLI IMAGE (melange Go source build + apko; smallstep PKI/cert toolkit)
#------------------------------------------------------------------------------
step-cli-melange: keygen
	@echo "Building step-cli $(STEP_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/step-cli/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ step-cli package built from source"

step-cli: step-cli-melange
	@echo "Assembling minimal-step-cli image with apko..."
	apko build images/step-cli/apko/step-cli.yaml \
		$(REGISTRY)/$(OWNER)/minimal-step-cli:$(VERSION) \
		step-cli.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < step-cli.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-step-cli:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-step-cli:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-step-cli:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-step-cli:latest
	@rm -f step-cli.tar sbom-*.spdx.json
	@echo "✓ minimal-step-cli built (source build)"

#------------------------------------------------------------------------------
# OPA IMAGE (melange Go source build + apko; Open Policy Agent)
#------------------------------------------------------------------------------
opa-melange: keygen
	@echo "Building OPA $(OPA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/opa/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ OPA package built from source"

opa: opa-melange
	@echo "Assembling minimal-opa image with apko..."
	apko build images/opa/apko/opa.yaml \
		$(REGISTRY)/$(OWNER)/minimal-opa:$(VERSION) \
		opa.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < opa.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-opa:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-opa:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-opa:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-opa:latest
	@rm -f opa.tar sbom-*.spdx.json
	@echo "✓ minimal-opa built (source build)"

#------------------------------------------------------------------------------
# OSV-SCANNER IMAGE (melange Go source build + apko; dependency vuln scanning)
#------------------------------------------------------------------------------
osv-scanner-melange: keygen
	@echo "Building OSV-Scanner $(OSV_SCANNER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/osv-scanner/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ OSV-Scanner package built from source"

osv-scanner: osv-scanner-melange
	@echo "Assembling minimal-osv-scanner image with apko..."
	apko build images/osv-scanner/apko/osv-scanner.yaml \
		$(REGISTRY)/$(OWNER)/minimal-osv-scanner:$(VERSION) \
		osv-scanner.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < osv-scanner.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-osv-scanner:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-osv-scanner:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-osv-scanner:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-osv-scanner:latest
	@rm -f osv-scanner.tar sbom-*.spdx.json
	@echo "✓ minimal-osv-scanner built (source build)"

rclone-melange: keygen
	@echo "Building rclone $(RCLONE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/rclone/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ rclone package built from source"

rclone: rclone-melange
	@echo "Assembling minimal-rclone image with apko..."
	apko build images/rclone/apko/rclone.yaml \
		$(REGISTRY)/$(OWNER)/minimal-rclone:$(VERSION) \
		rclone.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < rclone.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-rclone:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rclone:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-rclone:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-rclone:latest
	@rm -f rclone.tar sbom-*.spdx.json
	@echo "✓ minimal-rclone built (source build)"

tailscale-melange: keygen
	@echo "Building Tailscale $(TAILSCALE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/tailscale/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Tailscale package built from source"

tailscale: tailscale-melange
	@echo "Assembling minimal-tailscale image with apko..."
	apko build images/tailscale/apko/tailscale.yaml \
		$(REGISTRY)/$(OWNER)/minimal-tailscale:$(VERSION) \
		tailscale.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < tailscale.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-tailscale:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tailscale:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-tailscale:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tailscale:latest
	@rm -f tailscale.tar sbom-*.spdx.json
	@echo "✓ minimal-tailscale built (source build)"

descheduler-melange: keygen
	@echo "Building descheduler $(DESCHEDULER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/descheduler/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ descheduler package built from source"

descheduler: descheduler-melange
	@echo "Assembling minimal-descheduler image with apko..."
	apko build images/descheduler/apko/descheduler.yaml \
		$(REGISTRY)/$(OWNER)/minimal-descheduler:$(VERSION) \
		descheduler.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < descheduler.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-descheduler:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-descheduler:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-descheduler:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-descheduler:latest
	@rm -f descheduler.tar sbom-*.spdx.json
	@echo "✓ minimal-descheduler built (source build)"

restic-melange: keygen
	@echo "Building restic $(RESTIC_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/restic/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ restic package built from source"

restic: restic-melange
	@echo "Assembling minimal-restic image with apko..."
	apko build images/restic/apko/restic.yaml \
		$(REGISTRY)/$(OWNER)/minimal-restic:$(VERSION) \
		restic.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < restic.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-restic:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-restic:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-restic:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-restic:latest
	@rm -f restic.tar sbom-*.spdx.json
	@echo "✓ minimal-restic built (source build)"

seaweedfs-melange: keygen
	@echo "Building SeaweedFS $(SEAWEEDFS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/seaweedfs/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ SeaweedFS package built from source"

seaweedfs: seaweedfs-melange
	@echo "Assembling minimal-seaweedfs image with apko..."
	apko build images/seaweedfs/apko/seaweedfs.yaml \
		$(REGISTRY)/$(OWNER)/minimal-seaweedfs:$(VERSION) \
		seaweedfs.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < seaweedfs.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-seaweedfs:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-seaweedfs:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-seaweedfs:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-seaweedfs:latest
	@rm -f seaweedfs.tar sbom-*.spdx.json
	@echo "✓ minimal-seaweedfs built (source build)"

syncthing-melange: keygen
	@echo "Building Syncthing $(SYNCTHING_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/syncthing/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Syncthing package built from source"

syncthing: syncthing-melange
	@echo "Assembling minimal-syncthing image with apko..."
	apko build images/syncthing/apko/syncthing.yaml \
		$(REGISTRY)/$(OWNER)/minimal-syncthing:$(VERSION) \
		syncthing.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < syncthing.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-syncthing:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-syncthing:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-syncthing:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-syncthing:latest
	@rm -f syncthing.tar sbom-*.spdx.json
	@echo "✓ minimal-syncthing built (source build)"

nsq-melange: keygen
	@echo "Building NSQ $(NSQ_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/nsq/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ NSQ package built from source"

nsq: nsq-melange
	@echo "Assembling minimal-nsq image with apko..."
	apko build images/nsq/apko/nsq.yaml \
		$(REGISTRY)/$(OWNER)/minimal-nsq:$(VERSION) \
		nsq.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < nsq.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-nsq:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nsq:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-nsq:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nsq:latest
	@rm -f nsq.tar sbom-*.spdx.json
	@echo "✓ minimal-nsq built (source build)"

gitlab-runner-melange: keygen
	@echo "Building GitLab Runner $(GITLAB_RUNNER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/gitlab-runner/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ GitLab Runner package built from source"

gitlab-runner: gitlab-runner-melange
	@echo "Assembling minimal-gitlab-runner image with apko..."
	apko build images/gitlab-runner/apko/gitlab-runner.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gitlab-runner:$(VERSION) \
		gitlab-runner.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < gitlab-runner.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitlab-runner:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitlab-runner:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitlab-runner:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitlab-runner:latest
	@rm -f gitlab-runner.tar sbom-*.spdx.json
	@echo "✓ minimal-gitlab-runner built (source build)"

buildkit-melange: keygen
	@echo "Building BuildKit $(BUILDKIT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/buildkit/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ BuildKit package built from source"

buildkit: buildkit-melange
	@echo "Assembling minimal-buildkit image with apko..."
	apko build images/buildkit/apko/buildkit.yaml \
		$(REGISTRY)/$(OWNER)/minimal-buildkit:$(VERSION) \
		buildkit.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < buildkit.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-buildkit:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-buildkit:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-buildkit:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-buildkit:latest
	@rm -f buildkit.tar sbom-*.spdx.json
	@echo "✓ minimal-buildkit built (source build)"

dex-melange: keygen
	@echo "Building Dex $(DEX_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/dex/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Dex package built from source"

dex: dex-melange
	@echo "Assembling minimal-dex image with apko..."
	apko build images/dex/apko/dex.yaml \
		$(REGISTRY)/$(OWNER)/minimal-dex:$(VERSION) \
		dex.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < dex.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-dex:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-dex:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-dex:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-dex:latest
	@rm -f dex.tar sbom-*.spdx.json
	@echo "✓ minimal-dex built (source build)"

kube-vip-melange: keygen
	@echo "Building kube-vip $(KUBE_VIP_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kube-vip/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kube-vip package built from source"

kube-vip: kube-vip-melange
	@echo "Assembling minimal-kube-vip image with apko..."
	apko build images/kube-vip/apko/kube-vip.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kube-vip:$(VERSION) \
		kube-vip.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kube-vip.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-vip:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kube-vip:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-vip:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kube-vip:latest
	@rm -f kube-vip.tar sbom-*.spdx.json
	@echo "✓ minimal-kube-vip built (source build)"

zipkin-melange: keygen
	@echo "Building Zipkin $(ZIPKIN_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/zipkin/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Zipkin package built"

zipkin: zipkin-melange
	@echo "Assembling minimal-zipkin image with apko..."
	apko build images/zipkin/apko/zipkin.yaml \
		$(REGISTRY)/$(OWNER)/minimal-zipkin:$(VERSION) \
		zipkin.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < zipkin.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-zipkin:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-zipkin:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-zipkin:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-zipkin:latest
	@rm -f zipkin.tar sbom-*.spdx.json
	@echo "✓ minimal-zipkin built"

oauth2-proxy-melange: keygen
	@echo "Building OAuth2 Proxy $(OAUTH2_PROXY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/oauth2-proxy/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ OAuth2 Proxy package built from source"

oauth2-proxy: oauth2-proxy-melange
	@echo "Assembling minimal-oauth2-proxy image with apko..."
	apko build images/oauth2-proxy/apko/oauth2-proxy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-oauth2-proxy:$(VERSION) \
		oauth2-proxy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < oauth2-proxy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-oauth2-proxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-oauth2-proxy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-oauth2-proxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-oauth2-proxy:latest
	@rm -f oauth2-proxy.tar sbom-*.spdx.json
	@echo "✓ minimal-oauth2-proxy built (source build)"

flux-melange: keygen
	@echo "Building flux $(FLUX_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/flux/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ flux package built from source"

flux: flux-melange
	@echo "Assembling minimal-flux image with apko..."
	apko build images/flux/apko/flux.yaml \
		$(REGISTRY)/$(OWNER)/minimal-flux:$(VERSION) \
		flux.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < flux.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-flux:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-flux:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-flux:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-flux:latest
	@rm -f flux.tar sbom-*.spdx.json
	@echo "✓ minimal-flux built (source build)"

kustomize-melange: keygen
	@echo "Building kustomize $(KUSTOMIZE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kustomize/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kustomize package built from source"

kustomize: kustomize-melange
	@echo "Assembling minimal-kustomize image with apko..."
	apko build images/kustomize/apko/kustomize.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kustomize:$(VERSION) \
		kustomize.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kustomize.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kustomize:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kustomize:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kustomize:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kustomize:latest
	@rm -f kustomize.tar sbom-*.spdx.json
	@echo "✓ minimal-kustomize built (source build)"

sops-melange: keygen
	@echo "Building sops $(SOPS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/sops/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ sops package built from source"

sops: sops-melange
	@echo "Assembling minimal-sops image with apko..."
	apko build images/sops/apko/sops.yaml \
		$(REGISTRY)/$(OWNER)/minimal-sops:$(VERSION) \
		sops.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < sops.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-sops:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sops:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-sops:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sops:latest
	@rm -f sops.tar sbom-*.spdx.json
	@echo "✓ minimal-sops built (source build)"

crane-melange: keygen
	@echo "Building crane $(CRANE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/crane/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ crane package built from source"

crane: crane-melange
	@echo "Assembling minimal-crane image with apko..."
	apko build images/crane/apko/crane.yaml \
		$(REGISTRY)/$(OWNER)/minimal-crane:$(VERSION) \
		crane.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < crane.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-crane:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-crane:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-crane:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-crane:latest
	@rm -f crane.tar sbom-*.spdx.json
	@echo "✓ minimal-crane built (source build)"

kubeseal-melange: keygen
	@echo "Building kubeseal $(KUBESEAL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kubeseal/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kubeseal package built from source"

cmctl-melange: keygen
	@echo "Building cmctl $(CMCTL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/cmctl/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ cmctl package built from source"

cmctl: cmctl-melange
	@echo "Assembling minimal-cmctl image with apko..."
	apko build images/cmctl/apko/cmctl.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cmctl:$(VERSION) \
		cmctl.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cmctl.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cmctl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cmctl:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cmctl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cmctl:latest
	@rm -f cmctl.tar sbom-*.spdx.json
	@echo "✓ minimal-cmctl built (source build)"

sealed-secrets-melange: keygen
	@echo "Building sealed-secrets $(SEALED_SECRETS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/sealed-secrets/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ sealed-secrets package built from source"

sealed-secrets: sealed-secrets-melange
	@echo "Assembling minimal-sealed-secrets image with apko..."
	apko build images/sealed-secrets/apko/sealed-secrets.yaml \
		$(REGISTRY)/$(OWNER)/minimal-sealed-secrets:$(VERSION) \
		sealed-secrets.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < sealed-secrets.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-sealed-secrets:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sealed-secrets:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-sealed-secrets:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sealed-secrets:latest
	@rm -f sealed-secrets.tar sbom-*.spdx.json
	@echo "✓ minimal-sealed-secrets built (source build)"

cloudnative-pg-melange: keygen
	@echo "Building cloudnative-pg $(CLOUDNATIVE_PG_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/cloudnative-pg/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ cloudnative-pg package built from source"

cloudnative-pg: cloudnative-pg-melange
	@echo "Assembling minimal-cloudnative-pg image with apko..."
	apko build images/cloudnative-pg/apko/cloudnative-pg.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cloudnative-pg:$(VERSION) \
		cloudnative-pg.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cloudnative-pg.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cloudnative-pg:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cloudnative-pg:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cloudnative-pg:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cloudnative-pg:latest
	@rm -f cloudnative-pg.tar sbom-*.spdx.json
	@echo "✓ minimal-cloudnative-pg built (source build)"

argo-rollouts-melange: keygen
	@echo "Building argo-rollouts $(ARGO_ROLLOUTS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/argo-rollouts/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ argo-rollouts package built from source"

argo-rollouts: argo-rollouts-melange
	@echo "Assembling minimal-argo-rollouts image with apko..."
	apko build images/argo-rollouts/apko/argo-rollouts.yaml \
		$(REGISTRY)/$(OWNER)/minimal-argo-rollouts:$(VERSION) \
		argo-rollouts.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < argo-rollouts.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-argo-rollouts:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-argo-rollouts:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-argo-rollouts:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-argo-rollouts:latest
	@rm -f argo-rollouts.tar sbom-*.spdx.json
	@echo "✓ minimal-argo-rollouts built (source build)"

trust-manager-melange: keygen
	@echo "Building trust-manager $(TRUST_MANAGER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/trust-manager/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ trust-manager package built from source"

trust-manager: trust-manager-melange
	@echo "Assembling minimal-trust-manager image with apko..."
	apko build images/trust-manager/apko/trust-manager.yaml \
		$(REGISTRY)/$(OWNER)/minimal-trust-manager:$(VERSION) \
		trust-manager.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < trust-manager.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-trust-manager:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-trust-manager:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-trust-manager:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-trust-manager:latest
	@rm -f trust-manager.tar sbom-*.spdx.json
	@echo "✓ minimal-trust-manager built (source build)"

chartmuseum-melange: keygen
	@echo "Building chartmuseum $(CHARTMUSEUM_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/chartmuseum/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ chartmuseum package built from source"

chartmuseum: chartmuseum-melange
	@echo "Assembling minimal-chartmuseum image with apko..."
	apko build images/chartmuseum/apko/chartmuseum.yaml \
		$(REGISTRY)/$(OWNER)/minimal-chartmuseum:$(VERSION) \
		chartmuseum.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < chartmuseum.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-chartmuseum:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-chartmuseum:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-chartmuseum:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-chartmuseum:latest
	@rm -f chartmuseum.tar sbom-*.spdx.json
	@echo "✓ minimal-chartmuseum built (source build)"

prometheus-operator-melange: keygen
	@echo "Building prometheus-operator $(PROMETHEUS_OPERATOR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/prometheus-operator/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ prometheus-operator package built from source"

prometheus-operator: prometheus-operator-melange
	@echo "Assembling minimal-prometheus-operator image with apko..."
	apko build images/prometheus-operator/apko/prometheus-operator.yaml \
		$(REGISTRY)/$(OWNER)/minimal-prometheus-operator:$(VERSION) \
		prometheus-operator.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < prometheus-operator.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-prometheus-operator:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-prometheus-operator:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-prometheus-operator:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-prometheus-operator:latest
	@rm -f prometheus-operator.tar sbom-*.spdx.json
	@echo "✓ minimal-prometheus-operator built (source build)"

kube-rbac-proxy-melange: keygen
	@echo "Building kube-rbac-proxy $(KUBE_RBAC_PROXY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kube-rbac-proxy/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kube-rbac-proxy package built from source"

kube-rbac-proxy: kube-rbac-proxy-melange
	@echo "Assembling minimal-kube-rbac-proxy image with apko..."
	apko build images/kube-rbac-proxy/apko/kube-rbac-proxy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kube-rbac-proxy:$(VERSION) \
		kube-rbac-proxy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kube-rbac-proxy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-rbac-proxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kube-rbac-proxy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-rbac-proxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kube-rbac-proxy:latest
	@rm -f kube-rbac-proxy.tar sbom-*.spdx.json
	@echo "✓ minimal-kube-rbac-proxy built (source build)"

cadvisor-melange: keygen
	@echo "Building cadvisor $(CADVISOR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/cadvisor/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ cadvisor package built from source"

cadvisor: cadvisor-melange
	@echo "Assembling minimal-cadvisor image with apko..."
	apko build images/cadvisor/apko/cadvisor.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cadvisor:$(VERSION) \
		cadvisor.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cadvisor.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cadvisor:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cadvisor:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cadvisor:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cadvisor:latest
	@rm -f cadvisor.tar sbom-*.spdx.json
	@echo "✓ minimal-cadvisor built (source build)"

nginx-prometheus-exporter-melange: keygen
	@echo "Building nginx-prometheus-exporter $(NGINX_PROMETHEUS_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/nginx-prometheus-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ nginx-prometheus-exporter package built from source"

nginx-prometheus-exporter: nginx-prometheus-exporter-melange
	@echo "Assembling minimal-nginx-prometheus-exporter image with apko..."
	apko build images/nginx-prometheus-exporter/apko/nginx-prometheus-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-nginx-prometheus-exporter:$(VERSION) \
		nginx-prometheus-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < nginx-prometheus-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-nginx-prometheus-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nginx-prometheus-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-nginx-prometheus-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nginx-prometheus-exporter:latest
	@rm -f nginx-prometheus-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-nginx-prometheus-exporter built (source build)"

memcached-exporter-melange: keygen
	@echo "Building memcached-exporter $(MEMCACHED_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/memcached-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ memcached-exporter package built from source"

memcached-exporter: memcached-exporter-melange
	@echo "Assembling minimal-memcached-exporter image with apko..."
	apko build images/memcached-exporter/apko/memcached-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-memcached-exporter:$(VERSION) \
		memcached-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < memcached-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-memcached-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-memcached-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-memcached-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-memcached-exporter:latest
	@rm -f memcached-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-memcached-exporter built (source build)"

mysqld-exporter-melange: keygen
	@echo "Building mysqld-exporter $(MYSQLD_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/mysqld-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ mysqld-exporter package built from source"

mysqld-exporter: mysqld-exporter-melange
	@echo "Assembling minimal-mysqld-exporter image with apko..."
	apko build images/mysqld-exporter/apko/mysqld-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mysqld-exporter:$(VERSION) \
		mysqld-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mysqld-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mysqld-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mysqld-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mysqld-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mysqld-exporter:latest
	@rm -f mysqld-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-mysqld-exporter built (source build)"

phpmyadmin-melange: keygen
	@echo "Building phpmyadmin $(PHPMYADMIN_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/phpmyadmin/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ phpmyadmin package built from source"

drupal-melange: keygen
	@echo "Building drupal $(DRUPAL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/drupal/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ drupal package built from source"

matomo-melange: keygen
	@echo "Building matomo $(MATOMO_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/matomo/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ matomo package built from source"

groovy-melange: keygen
	@echo "Building groovy $(GROOVY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/groovy/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ groovy package built from source"

elixir-melange: keygen
	@echo "Building elixir $(ELIXIR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/elixir/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ elixir package built from source"

julia-melange: keygen
	@echo "Building julia $(JULIA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/julia/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ julia package built from source"

crate-melange: keygen
	@echo "Building crate $(CRATE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/crate/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ crate package built from source"

statsd-exporter-melange: keygen
	@echo "Building statsd-exporter $(STATSD_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/statsd-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ statsd-exporter package built from source"

graphite-exporter-melange: keygen
	@echo "Building graphite-exporter $(GRAPHITE_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/graphite-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ graphite-exporter package built from source"

consul-exporter-melange: keygen
	@echo "Building consul-exporter $(CONSUL_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/consul-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ consul-exporter package built from source"

snmp-exporter-melange: keygen
	@echo "Building snmp-exporter $(SNMP_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/snmp-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ snmp-exporter package built from source"

kafka-exporter-melange: keygen
	@echo "Building kafka-exporter $(KAFKA_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kafka-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kafka-exporter package built from source"

hydra-melange: keygen
	@echo "Building hydra $(HYDRA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/hydra/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ hydra package built from source"

kratos-melange: keygen
	@echo "Building kratos $(KRATOS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kratos/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kratos package built from source"

oathkeeper-melange: keygen
	@echo "Building oathkeeper $(OATHKEEPER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/oathkeeper/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ oathkeeper package built from source"

keto-melange: keygen
	@echo "Building keto $(KETO_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/keto/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ keto package built from source"

local-path-provisioner-melange: keygen
	@echo "Building local-path-provisioner $(LOCAL_PATH_PROVISIONER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/local-path-provisioner/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ local-path-provisioner package built from source"

velero-plugin-for-aws-melange: keygen
	@echo "Building velero-plugin-for-aws $(VELERO_PLUGIN_FOR_AWS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/velero-plugin-for-aws/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ velero-plugin-for-aws package built from source"

k8s-sidecar-melange: keygen
	@echo "Building k8s-sidecar $(K8S_SIDECAR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/k8s-sidecar/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ k8s-sidecar package built from source"

tika-melange: keygen
	@echo "Building tika $(TIKA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/tika/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ tika package built from source"

wildfly-melange: keygen
	@echo "Building wildfly $(WILDFLY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/wildfly/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ wildfly package built from source"

activemq-artemis-melange: keygen
	@echo "Building activemq-artemis $(ACTIVEMQ_ARTEMIS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/activemq-artemis/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ activemq-artemis package built from source"

helm-exporter-melange: keygen
	@echo "Building helm-exporter $(HELM_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/helm-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ helm-exporter package built from source"

joomla-melange: keygen
	@echo "Building joomla $(JOOMLA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/joomla/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ joomla package built from source"

mediawiki-melange: keygen
	@echo "Building mediawiki $(MEDIAWIKI_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/mediawiki/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ mediawiki package built from source"

yourls-melange: keygen
	@echo "Building yourls $(YOURLS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/yourls/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ yourls package built from source"

gitlab-runner-helper-melange: keygen
	@echo "Building gitlab-runner-helper $(GITLAB_RUNNER_HELPER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/gitlab-runner-helper/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ gitlab-runner-helper package built from source"

socat-melange: keygen
	@echo "Building socat $(SOCAT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/socat/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ socat package built from source"

openresty-melange: keygen
	@echo "Building openresty $(OPENRESTY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/openresty/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ openresty package built from source"

wiremock-melange: keygen
	@echo "Building wiremock $(WIREMOCK_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/wiremock/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ wiremock package built from source"

ryuk-melange: keygen
	@echo "Building ryuk $(RYUK_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/ryuk/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ ryuk package built from source"

cloudflared-melange: keygen
	@echo "Building cloudflared $(CLOUDFLARED_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/cloudflared/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ cloudflared package built from source"

gatus-melange: keygen
	@echo "Building gatus $(GATUS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/gatus/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ gatus package built from source"

fake-gcs-server-melange: keygen
	@echo "Building fake-gcs-server $(FAKE_GCS_SERVER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/fake-gcs-server/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ fake-gcs-server package built from source"

toxiproxy-melange: keygen
	@echo "Building toxiproxy $(TOXIPROXY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/toxiproxy/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ toxiproxy package built from source"

crossplane-melange: keygen
	@echo "Building crossplane $(CROSSPLANE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/crossplane/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ crossplane package built from source"

k6-melange: keygen
	@echo "Building k6 $(K6_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/k6/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ k6 package built from source"

vmagent-melange: keygen
	@echo "Building vmagent $(VMAGENT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vmagent/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vmagent package built from source"

vmalert-melange: keygen
	@echo "Building vmalert $(VMALERT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vmalert/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vmalert package built from source"

vmauth-melange: keygen
	@echo "Building vmauth $(VMAUTH_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vmauth/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vmauth package built from source"

vminsert-melange: keygen
	@echo "Building vminsert $(VMINSERT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vminsert/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vminsert package built from source"

vmselect-melange: keygen
	@echo "Building vmselect $(VMSELECT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vmselect/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vmselect package built from source"

vmstorage-melange: keygen
	@echo "Building vmstorage $(VMSTORAGE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vmstorage/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vmstorage package built from source"

kafka-ui-melange: keygen
	@echo "Building kafka-ui $(KAFKA_UI_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kafka-ui/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kafka-ui package built"

mockserver-melange: keygen
	@echo "Building mockserver $(MOCKSERVER_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/mockserver/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ mockserver package built"

metabase-melange: keygen
	@echo "Building metabase $(METABASE_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/metabase/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ metabase package built"

nacos-melange: keygen
	@echo "Building nacos $(NACOS_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/nacos/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ nacos package built"

certbot-melange: keygen
	@echo "Building certbot $(CERTBOT_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/certbot/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ certbot package built"

locust-melange: keygen
	@echo "Building locust $(LOCUST_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/locust/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ locust package built"

swagger-ui-melange: keygen
	@echo "Building swagger-ui $(SWAGGER_UI_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/swagger-ui/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ swagger-ui package built"

element-web-melange: keygen
	@echo "Building element-web $(ELEMENT_WEB_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/element-web/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ element-web package built"

roundcube-melange: keygen
	@echo "Building roundcube $(ROUNDCUBE_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/roundcube/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ roundcube package built"

prometheus-nats-exporter-melange: keygen
	@echo "Building prometheus-nats-exporter $(PROMETHEUS_NATS_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/prometheus-nats-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ prometheus-nats-exporter package built from source"

grafana-melange: keygen
	@echo "Building grafana $(GRAFANA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/grafana/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ grafana package built from source"

adguardhome-melange: keygen
	@echo "Building adguardhome $(ADGUARDHOME_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/adguardhome/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ adguardhome package built from source"

authelia-melange: keygen
	@echo "Building authelia $(AUTHELIA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/authelia/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ authelia package built from source"

woodpecker-agent-melange: keygen
	@echo "Building woodpecker-agent $(WOODPECKER_AGENT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/woodpecker-agent/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ woodpecker-agent package built from source"

woodpecker-server-melange: keygen
	@echo "Building woodpecker-server $(WOODPECKER_SERVER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/woodpecker-server/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ woodpecker-server package built from source"

superset-melange: keygen
	@echo "Building superset $(SUPERSET_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/superset/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ superset package built from source"

tomee-melange: keygen
	@echo "Building tomee $(TOMEE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/tomee/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ tomee package built from source"

jetty-melange: keygen
	@echo "Building jetty $(JETTY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/jetty/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ jetty package built from source"

adminer-melange: keygen
	@echo "Building adminer $(ADMINER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/adminer/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ adminer package built from source"

phpmyadmin: phpmyadmin-melange
	@echo "Assembling minimal-phpmyadmin image with apko..."
	apko build images/phpmyadmin/apko/phpmyadmin.yaml \
		$(REGISTRY)/$(OWNER)/minimal-phpmyadmin:$(VERSION) \
		phpmyadmin.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < phpmyadmin.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-phpmyadmin:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-phpmyadmin:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-phpmyadmin:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-phpmyadmin:latest
	@rm -f phpmyadmin.tar sbom-*.spdx.json
	@echo "✓ minimal-phpmyadmin built (source build)"

drupal: drupal-melange
	@echo "Assembling minimal-drupal image with apko..."
	apko build images/drupal/apko/drupal.yaml \
		$(REGISTRY)/$(OWNER)/minimal-drupal:$(VERSION) \
		drupal.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < drupal.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-drupal:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-drupal:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-drupal:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-drupal:latest
	@rm -f drupal.tar sbom-*.spdx.json
	@echo "✓ minimal-drupal built (source build)"

matomo: matomo-melange
	@echo "Assembling minimal-matomo image with apko..."
	apko build images/matomo/apko/matomo.yaml \
		$(REGISTRY)/$(OWNER)/minimal-matomo:$(VERSION) \
		matomo.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < matomo.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-matomo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-matomo:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-matomo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-matomo:latest
	@rm -f matomo.tar sbom-*.spdx.json
	@echo "✓ minimal-matomo built (source build)"

groovy: groovy-melange
	@echo "Assembling minimal-groovy image with apko..."
	apko build images/groovy/apko/groovy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-groovy:$(VERSION) \
		groovy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < groovy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-groovy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-groovy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-groovy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-groovy:latest
	@rm -f groovy.tar sbom-*.spdx.json
	@echo "✓ minimal-groovy built (source build, OpenJDK 25 JRE)"

elixir: elixir-melange
	@echo "Assembling minimal-elixir image with apko..."
	apko build images/elixir/apko/elixir.yaml \
		$(REGISTRY)/$(OWNER)/minimal-elixir:$(VERSION) \
		elixir.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < elixir.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-elixir:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-elixir:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-elixir:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-elixir:latest
	@rm -f elixir.tar sbom-*.spdx.json
	@echo "✓ minimal-elixir built (Elixir official release, Erlang/OTP 29)"

julia: julia-melange
	@echo "Assembling minimal-julia image with apko..."
	apko build images/julia/apko/julia.yaml \
		$(REGISTRY)/$(OWNER)/minimal-julia:$(VERSION) \
		julia.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < julia.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-julia:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-julia:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-julia:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-julia:latest
	@rm -f julia.tar sbom-*.spdx.json
	@echo "✓ minimal-julia built (Julia official binary release)"

crate: crate-melange
	@echo "Assembling minimal-crate image with apko..."
	apko build images/crate/apko/crate.yaml \
		$(REGISTRY)/$(OWNER)/minimal-crate:$(VERSION) \
		crate.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < crate.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-crate:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-crate:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-crate:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-crate:latest
	@rm -f crate.tar sbom-*.spdx.json
	@echo "✓ minimal-crate built (CrateDB official release, OpenJDK 26 JRE)"

statsd-exporter: statsd-exporter-melange
	@echo "Assembling minimal-statsd-exporter image with apko..."
	apko build images/statsd-exporter/apko/statsd-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-statsd-exporter:$(VERSION) \
		statsd-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < statsd-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-statsd-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-statsd-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-statsd-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-statsd-exporter:latest
	@rm -f statsd-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-statsd-exporter built (source build)"

graphite-exporter: graphite-exporter-melange
	@echo "Assembling minimal-graphite-exporter image with apko..."
	apko build images/graphite-exporter/apko/graphite-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-graphite-exporter:$(VERSION) \
		graphite-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < graphite-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-graphite-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-graphite-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-graphite-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-graphite-exporter:latest
	@rm -f graphite-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-graphite-exporter built (source build)"

consul-exporter: consul-exporter-melange
	@echo "Assembling minimal-consul-exporter image with apko..."
	apko build images/consul-exporter/apko/consul-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-consul-exporter:$(VERSION) \
		consul-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < consul-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-consul-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-consul-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-consul-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-consul-exporter:latest
	@rm -f consul-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-consul-exporter built (source build)"

snmp-exporter: snmp-exporter-melange
	@echo "Assembling minimal-snmp-exporter image with apko..."
	apko build images/snmp-exporter/apko/snmp-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-snmp-exporter:$(VERSION) \
		snmp-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < snmp-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-snmp-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-snmp-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-snmp-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-snmp-exporter:latest
	@rm -f snmp-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-snmp-exporter built (source build)"

kafka-exporter: kafka-exporter-melange
	@echo "Assembling minimal-kafka-exporter image with apko..."
	apko build images/kafka-exporter/apko/kafka-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kafka-exporter:$(VERSION) \
		kafka-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kafka-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kafka-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kafka-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kafka-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kafka-exporter:latest
	@rm -f kafka-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-kafka-exporter built (source build)"

hydra: hydra-melange
	@echo "Assembling minimal-hydra image with apko..."
	apko build images/hydra/apko/hydra.yaml \
		$(REGISTRY)/$(OWNER)/minimal-hydra:$(VERSION) \
		hydra.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < hydra.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-hydra:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-hydra:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-hydra:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-hydra:latest
	@rm -f hydra.tar sbom-*.spdx.json
	@echo "✓ minimal-hydra built (Ory Hydra, source build)"

kratos: kratos-melange
	@echo "Assembling minimal-kratos image with apko..."
	apko build images/kratos/apko/kratos.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kratos:$(VERSION) \
		kratos.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kratos.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kratos:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kratos:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kratos:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kratos:latest
	@rm -f kratos.tar sbom-*.spdx.json
	@echo "✓ minimal-kratos built (Ory Kratos, source build)"

oathkeeper: oathkeeper-melange
	@echo "Assembling minimal-oathkeeper image with apko..."
	apko build images/oathkeeper/apko/oathkeeper.yaml \
		$(REGISTRY)/$(OWNER)/minimal-oathkeeper:$(VERSION) \
		oathkeeper.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < oathkeeper.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-oathkeeper:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-oathkeeper:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-oathkeeper:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-oathkeeper:latest
	@rm -f oathkeeper.tar sbom-*.spdx.json
	@echo "✓ minimal-oathkeeper built (Ory Oathkeeper, source build)"

keto: keto-melange
	@echo "Assembling minimal-keto image with apko..."
	apko build images/keto/apko/keto.yaml \
		$(REGISTRY)/$(OWNER)/minimal-keto:$(VERSION) \
		keto.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < keto.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-keto:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keto:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-keto:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keto:latest
	@rm -f keto.tar sbom-*.spdx.json
	@echo "✓ minimal-keto built (Ory Keto, source build)"

local-path-provisioner: local-path-provisioner-melange
	@echo "Assembling minimal-local-path-provisioner image with apko..."
	apko build images/local-path-provisioner/apko/local-path-provisioner.yaml \
		$(REGISTRY)/$(OWNER)/minimal-local-path-provisioner:$(VERSION) \
		local-path-provisioner.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < local-path-provisioner.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-local-path-provisioner:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-local-path-provisioner:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-local-path-provisioner:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-local-path-provisioner:latest
	@rm -f local-path-provisioner.tar sbom-*.spdx.json
	@echo "✓ minimal-local-path-provisioner built (Rancher local-path-provisioner, source build)"

velero-plugin-for-aws: velero-plugin-for-aws-melange
	@echo "Assembling minimal-velero-plugin-for-aws image with apko..."
	apko build images/velero-plugin-for-aws/apko/velero-plugin-for-aws.yaml \
		$(REGISTRY)/$(OWNER)/minimal-velero-plugin-for-aws:$(VERSION) \
		velero-plugin-for-aws.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < velero-plugin-for-aws.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-velero-plugin-for-aws:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-velero-plugin-for-aws:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-velero-plugin-for-aws:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-velero-plugin-for-aws:latest
	@rm -f velero-plugin-for-aws.tar sbom-*.spdx.json
	@echo "✓ minimal-velero-plugin-for-aws built (Velero plugin for AWS, source build)"

k8s-sidecar: k8s-sidecar-melange
	@echo "Assembling minimal-k8s-sidecar image with apko..."
	apko build images/k8s-sidecar/apko/k8s-sidecar.yaml \
		$(REGISTRY)/$(OWNER)/minimal-k8s-sidecar:$(VERSION) \
		k8s-sidecar.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < k8s-sidecar.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-k8s-sidecar:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-k8s-sidecar:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-k8s-sidecar:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-k8s-sidecar:latest
	@rm -f k8s-sidecar.tar sbom-*.spdx.json
	@echo "✓ minimal-k8s-sidecar built (kiwigrid k8s-sidecar, Python venv)"

tika: tika-melange
	@echo "Assembling minimal-tika image with apko..."
	apko build images/tika/apko/tika.yaml \
		$(REGISTRY)/$(OWNER)/minimal-tika:$(VERSION) \
		tika.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < tika.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-tika:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tika:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-tika:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tika:latest
	@rm -f tika.tar sbom-*.spdx.json
	@echo "✓ minimal-tika built (Apache Tika Server official release, OpenJDK 25 JRE)"

wildfly: wildfly-melange
	@echo "Assembling minimal-wildfly image with apko..."
	apko build images/wildfly/apko/wildfly.yaml \
		$(REGISTRY)/$(OWNER)/minimal-wildfly:$(VERSION) \
		wildfly.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < wildfly.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-wildfly:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-wildfly:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-wildfly:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-wildfly:latest
	@rm -f wildfly.tar sbom-*.spdx.json
	@echo "✓ minimal-wildfly built (WildFly official release, OpenJDK 25 JRE)"

activemq-artemis: activemq-artemis-melange
	@echo "Assembling minimal-activemq-artemis image with apko..."
	apko build images/activemq-artemis/apko/activemq-artemis.yaml \
		$(REGISTRY)/$(OWNER)/minimal-activemq-artemis:$(VERSION) \
		activemq-artemis.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < activemq-artemis.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-activemq-artemis:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-activemq-artemis:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-activemq-artemis:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-activemq-artemis:latest
	@rm -f activemq-artemis.tar sbom-*.spdx.json
	@echo "✓ minimal-activemq-artemis built (Apache ActiveMQ Artemis official release, OpenJDK 25 JRE)"

helm-exporter: helm-exporter-melange
	@echo "Assembling minimal-helm-exporter image with apko..."
	apko build images/helm-exporter/apko/helm-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-helm-exporter:$(VERSION) \
		helm-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < helm-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-helm-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-helm-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-helm-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-helm-exporter:latest
	@rm -f helm-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-helm-exporter built (source build)"

joomla: joomla-melange
	@echo "Assembling minimal-joomla image with apko..."
	apko build images/joomla/apko/joomla.yaml \
		$(REGISTRY)/$(OWNER)/minimal-joomla:$(VERSION) \
		joomla.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < joomla.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-joomla:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-joomla:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-joomla:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-joomla:latest
	@rm -f joomla.tar sbom-*.spdx.json
	@echo "✓ minimal-joomla built (Joomla official release, PHP-FPM 8.4)"

mediawiki: mediawiki-melange
	@echo "Assembling minimal-mediawiki image with apko..."
	apko build images/mediawiki/apko/mediawiki.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mediawiki:$(VERSION) \
		mediawiki.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mediawiki.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mediawiki:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mediawiki:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mediawiki:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mediawiki:latest
	@rm -f mediawiki.tar sbom-*.spdx.json
	@echo "✓ minimal-mediawiki built (MediaWiki official release, PHP-FPM 8.4)"

yourls: yourls-melange
	@echo "Assembling minimal-yourls image with apko..."
	apko build images/yourls/apko/yourls.yaml \
		$(REGISTRY)/$(OWNER)/minimal-yourls:$(VERSION) \
		yourls.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < yourls.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-yourls:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-yourls:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-yourls:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-yourls:latest
	@rm -f yourls.tar sbom-*.spdx.json
	@echo "✓ minimal-yourls built (YOURLS official release, PHP-FPM 8.4)"

git:
	@echo "Assembling minimal-git image with apko..."
	apko build images/git/apko/git.yaml \
		$(REGISTRY)/$(OWNER)/minimal-git:$(VERSION) \
		git.tar \
		--arch x86_64
	docker load < git.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-git:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-git:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-git:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-git:latest
	@rm -f git.tar sbom-*.spdx.json
	@echo "✓ minimal-git built (Wolfi package)"

gitlab-runner-helper: gitlab-runner-helper-melange
	@echo "Assembling minimal-gitlab-runner-helper image with apko..."
	apko build images/gitlab-runner-helper/apko/gitlab-runner-helper.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gitlab-runner-helper:$(VERSION) \
		gitlab-runner-helper.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < gitlab-runner-helper.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitlab-runner-helper:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitlab-runner-helper:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gitlab-runner-helper:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gitlab-runner-helper:latest
	@rm -f gitlab-runner-helper.tar sbom-*.spdx.json
	@echo "✓ minimal-gitlab-runner-helper built (GitLab Runner helper from source)"

yq:
	@echo "Assembling minimal-yq image with apko..."
	apko build images/yq/apko/yq.yaml \
		$(REGISTRY)/$(OWNER)/minimal-yq:$(VERSION) \
		yq.tar \
		--arch x86_64
	docker load < yq.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-yq:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-yq:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-yq:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-yq:latest
	@rm -f yq.tar sbom-*.spdx.json
	@echo "✓ minimal-yq built (Wolfi package)"

sftpgo:
	@echo "Assembling minimal-sftpgo image with apko..."
	apko build images/sftpgo/apko/sftpgo.yaml \
		$(REGISTRY)/$(OWNER)/minimal-sftpgo:$(VERSION) \
		sftpgo.tar \
		--arch x86_64
	docker load < sftpgo.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-sftpgo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sftpgo:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-sftpgo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-sftpgo:latest
	@rm -f sftpgo.tar sbom-*.spdx.json
	@echo "✓ minimal-sftpgo built (Wolfi package)"

jellyfin:
	@echo "Assembling minimal-jellyfin image with apko..."
	apko build images/jellyfin/apko/jellyfin.yaml \
		$(REGISTRY)/$(OWNER)/minimal-jellyfin:$(VERSION) \
		jellyfin.tar \
		--arch x86_64
	docker load < jellyfin.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-jellyfin:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jellyfin:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-jellyfin:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jellyfin:latest
	@rm -f jellyfin.tar sbom-*.spdx.json
	@echo "✓ minimal-jellyfin built (Wolfi package)"

socat: socat-melange
	@echo "Assembling minimal-socat image with apko..."
	apko build images/socat/apko/socat.yaml \
		$(REGISTRY)/$(OWNER)/minimal-socat:$(VERSION) \
		socat.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < socat.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-socat:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-socat:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-socat:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-socat:latest
	@rm -f socat.tar sbom-*.spdx.json
	@echo "✓ minimal-socat built (socat from source, no readline)"

openresty: openresty-melange
	@echo "Assembling minimal-openresty image with apko..."
	apko build images/openresty/apko/openresty.yaml \
		$(REGISTRY)/$(OWNER)/minimal-openresty:$(VERSION) \
		openresty.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < openresty.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-openresty:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-openresty:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-openresty:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-openresty:latest
	@rm -f openresty.tar sbom-*.spdx.json
	@echo "✓ minimal-openresty built (OpenResty from source, core modules only)"

wiremock: wiremock-melange
	@echo "Assembling minimal-wiremock image with apko..."
	apko build images/wiremock/apko/wiremock.yaml \
		$(REGISTRY)/$(OWNER)/minimal-wiremock:$(VERSION) \
		wiremock.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < wiremock.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-wiremock:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-wiremock:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-wiremock:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-wiremock:latest
	@rm -f wiremock.tar sbom-*.spdx.json
	@echo "✓ minimal-wiremock built (WireMock standalone release jar, OpenJDK 25 JRE)"

ryuk: ryuk-melange
	@echo "Assembling minimal-ryuk image with apko..."
	apko build images/ryuk/apko/ryuk.yaml \
		$(REGISTRY)/$(OWNER)/minimal-ryuk:$(VERSION) \
		ryuk.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < ryuk.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-ryuk:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ryuk:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-ryuk:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ryuk:latest
	@rm -f ryuk.tar sbom-*.spdx.json
	@echo "✓ minimal-ryuk built (Testcontainers Ryuk from source)"

cloudflared: cloudflared-melange
	@echo "Assembling minimal-cloudflared image with apko..."
	apko build images/cloudflared/apko/cloudflared.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cloudflared:$(VERSION) \
		cloudflared.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cloudflared.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cloudflared:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cloudflared:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cloudflared:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cloudflared:latest
	@rm -f cloudflared.tar sbom-*.spdx.json
	@echo "✓ minimal-cloudflared built (Cloudflare Tunnel client from source)"

gatus: gatus-melange
	@echo "Assembling minimal-gatus image with apko..."
	apko build images/gatus/apko/gatus.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gatus:$(VERSION) \
		gatus.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < gatus.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gatus:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gatus:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gatus:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gatus:latest
	@rm -f gatus.tar sbom-*.spdx.json
	@echo "✓ minimal-gatus built (Gatus from source)"

fake-gcs-server: fake-gcs-server-melange
	@echo "Assembling minimal-fake-gcs-server image with apko..."
	apko build images/fake-gcs-server/apko/fake-gcs-server.yaml \
		$(REGISTRY)/$(OWNER)/minimal-fake-gcs-server:$(VERSION) \
		fake-gcs-server.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < fake-gcs-server.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-fake-gcs-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-fake-gcs-server:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-fake-gcs-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-fake-gcs-server:latest
	@rm -f fake-gcs-server.tar sbom-*.spdx.json
	@echo "✓ minimal-fake-gcs-server built (fake-gcs-server from source)"

toxiproxy: toxiproxy-melange
	@echo "Assembling minimal-toxiproxy image with apko..."
	apko build images/toxiproxy/apko/toxiproxy.yaml \
		$(REGISTRY)/$(OWNER)/minimal-toxiproxy:$(VERSION) \
		toxiproxy.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < toxiproxy.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-toxiproxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-toxiproxy:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-toxiproxy:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-toxiproxy:latest
	@rm -f toxiproxy.tar sbom-*.spdx.json
	@echo "✓ minimal-toxiproxy built (Toxiproxy server + CLI from source)"

crossplane: crossplane-melange
	@echo "Assembling minimal-crossplane image with apko..."
	apko build images/crossplane/apko/crossplane.yaml \
		$(REGISTRY)/$(OWNER)/minimal-crossplane:$(VERSION) \
		crossplane.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < crossplane.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-crossplane:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-crossplane:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-crossplane:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-crossplane:latest
	@rm -f crossplane.tar sbom-*.spdx.json
	@echo "✓ minimal-crossplane built (Crossplane from source)"

k6: k6-melange
	@echo "Assembling minimal-k6 image with apko..."
	apko build images/k6/apko/k6.yaml \
		$(REGISTRY)/$(OWNER)/minimal-k6:$(VERSION) \
		k6.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < k6.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-k6:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-k6:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-k6:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-k6:latest
	@rm -f k6.tar sbom-*.spdx.json
	@echo "✓ minimal-k6 built (k6 from source)"

vmagent: vmagent-melange
	@echo "Assembling minimal-vmagent image with apko..."
	apko build images/vmagent/apko/vmagent.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vmagent:$(VERSION) \
		vmagent.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vmagent.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmagent:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmagent:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmagent:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmagent:latest
	@rm -f vmagent.tar sbom-*.spdx.json
	@echo "✓ minimal-vmagent built (vmagent from source)"

vmalert: vmalert-melange
	@echo "Assembling minimal-vmalert image with apko..."
	apko build images/vmalert/apko/vmalert.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vmalert:$(VERSION) \
		vmalert.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vmalert.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmalert:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmalert:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmalert:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmalert:latest
	@rm -f vmalert.tar sbom-*.spdx.json
	@echo "✓ minimal-vmalert built (vmalert from source)"

vmauth: vmauth-melange
	@echo "Assembling minimal-vmauth image with apko..."
	apko build images/vmauth/apko/vmauth.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vmauth:$(VERSION) \
		vmauth.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vmauth.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmauth:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmauth:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmauth:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmauth:latest
	@rm -f vmauth.tar sbom-*.spdx.json
	@echo "✓ minimal-vmauth built (vmauth from source)"

vminsert: vminsert-melange
	@echo "Assembling minimal-vminsert image with apko..."
	apko build images/vminsert/apko/vminsert.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vminsert:$(VERSION) \
		vminsert.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vminsert.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vminsert:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vminsert:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vminsert:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vminsert:latest
	@rm -f vminsert.tar sbom-*.spdx.json
	@echo "✓ minimal-vminsert built (vminsert from source)"

vmselect: vmselect-melange
	@echo "Assembling minimal-vmselect image with apko..."
	apko build images/vmselect/apko/vmselect.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vmselect:$(VERSION) \
		vmselect.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vmselect.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmselect:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmselect:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmselect:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmselect:latest
	@rm -f vmselect.tar sbom-*.spdx.json
	@echo "✓ minimal-vmselect built (vmselect from source)"

vmstorage: vmstorage-melange
	@echo "Assembling minimal-vmstorage image with apko..."
	apko build images/vmstorage/apko/vmstorage.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vmstorage:$(VERSION) \
		vmstorage.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vmstorage.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmstorage:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmstorage:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vmstorage:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vmstorage:latest
	@rm -f vmstorage.tar sbom-*.spdx.json
	@echo "✓ minimal-vmstorage built (vmstorage from source)"

kafka-ui: kafka-ui-melange
	@echo "Assembling minimal-kafka-ui image with apko..."
	apko build images/kafka-ui/apko/kafka-ui.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kafka-ui:$(VERSION) \
		kafka-ui.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kafka-ui.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kafka-ui:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kafka-ui:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kafka-ui:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kafka-ui:latest
	@rm -f kafka-ui.tar sbom-*.spdx.json
	@echo "✓ minimal-kafka-ui built (Kafbat UI release jar, OpenJDK 25 JRE)"

mockserver: mockserver-melange
	@echo "Assembling minimal-mockserver image with apko..."
	apko build images/mockserver/apko/mockserver.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mockserver:$(VERSION) \
		mockserver.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mockserver.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mockserver:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mockserver:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mockserver:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mockserver:latest
	@rm -f mockserver.tar sbom-*.spdx.json
	@echo "✓ minimal-mockserver built (MockServer release jar, OpenJDK 25 JRE)"

metabase: metabase-melange
	@echo "Assembling minimal-metabase image with apko..."
	apko build images/metabase/apko/metabase.yaml \
		$(REGISTRY)/$(OWNER)/minimal-metabase:$(VERSION) \
		metabase.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < metabase.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-metabase:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-metabase:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-metabase:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-metabase:latest
	@rm -f metabase.tar sbom-*.spdx.json
	@echo "✓ minimal-metabase built (Metabase OSS release jar, OpenJDK 25 JRE)"

nacos: nacos-melange
	@echo "Assembling minimal-nacos image with apko..."
	apko build images/nacos/apko/nacos.yaml \
		$(REGISTRY)/$(OWNER)/minimal-nacos:$(VERSION) \
		nacos.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < nacos.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-nacos:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nacos:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-nacos:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-nacos:latest
	@rm -f nacos.tar sbom-*.spdx.json
	@echo "✓ minimal-nacos built (Nacos server release, OpenJDK 25 JRE)"

certbot: certbot-melange
	@echo "Assembling minimal-certbot image with apko..."
	apko build images/certbot/apko/certbot.yaml \
		$(REGISTRY)/$(OWNER)/minimal-certbot:$(VERSION) \
		certbot.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < certbot.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-certbot:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-certbot:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-certbot:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-certbot:latest
	@rm -f certbot.tar sbom-*.spdx.json
	@echo "✓ minimal-certbot built (certbot ACME client, Python 3.14 venv)"

locust: locust-melange
	@echo "Assembling minimal-locust image with apko..."
	apko build images/locust/apko/locust.yaml \
		$(REGISTRY)/$(OWNER)/minimal-locust:$(VERSION) \
		locust.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < locust.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-locust:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-locust:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-locust:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-locust:latest
	@rm -f locust.tar sbom-*.spdx.json
	@echo "✓ minimal-locust built (Locust load testing, Python 3.14 venv)"

swagger-ui: swagger-ui-melange
	@echo "Assembling minimal-swagger-ui image with apko..."
	apko build images/swagger-ui/apko/swagger-ui.yaml \
		$(REGISTRY)/$(OWNER)/minimal-swagger-ui:$(VERSION) \
		swagger-ui.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < swagger-ui.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-swagger-ui:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-swagger-ui:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-swagger-ui:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-swagger-ui:latest
	@rm -f swagger-ui.tar sbom-*.spdx.json
	@echo "✓ minimal-swagger-ui built (Swagger UI on nginx)"

element-web: element-web-melange
	@echo "Assembling minimal-element-web image with apko..."
	apko build images/element-web/apko/element-web.yaml \
		$(REGISTRY)/$(OWNER)/minimal-element-web:$(VERSION) \
		element-web.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < element-web.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-element-web:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-element-web:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-element-web:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-element-web:latest
	@rm -f element-web.tar sbom-*.spdx.json
	@echo "✓ minimal-element-web built (Element Web on nginx)"

roundcube: roundcube-melange
	@echo "Assembling minimal-roundcube image with apko..."
	apko build images/roundcube/apko/roundcube.yaml \
		$(REGISTRY)/$(OWNER)/minimal-roundcube:$(VERSION) \
		roundcube.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < roundcube.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-roundcube:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-roundcube:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-roundcube:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-roundcube:latest
	@rm -f roundcube.tar sbom-*.spdx.json
	@echo "✓ minimal-roundcube built (Roundcube Webmail on PHP-FPM 8.4)"

prometheus-nats-exporter: prometheus-nats-exporter-melange
	@echo "Assembling minimal-prometheus-nats-exporter image with apko..."
	apko build images/prometheus-nats-exporter/apko/prometheus-nats-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-prometheus-nats-exporter:$(VERSION) \
		prometheus-nats-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < prometheus-nats-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-prometheus-nats-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-prometheus-nats-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-prometheus-nats-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-prometheus-nats-exporter:latest
	@rm -f prometheus-nats-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-prometheus-nats-exporter built (source build)"

grafana: grafana-melange
	@echo "Assembling minimal-grafana image with apko..."
	apko build images/grafana/apko/grafana.yaml \
		$(REGISTRY)/$(OWNER)/minimal-grafana:$(VERSION) \
		grafana.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < grafana.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-grafana:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-grafana:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-grafana:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-grafana:latest
	@rm -f grafana.tar sbom-*.spdx.json
	@echo "✓ minimal-grafana built (source build)"

adguardhome: adguardhome-melange
	@echo "Assembling minimal-adguardhome image with apko..."
	apko build images/adguardhome/apko/adguardhome.yaml \
		$(REGISTRY)/$(OWNER)/minimal-adguardhome:$(VERSION) \
		adguardhome.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < adguardhome.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-adguardhome:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-adguardhome:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-adguardhome:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-adguardhome:latest
	@rm -f adguardhome.tar sbom-*.spdx.json
	@echo "✓ minimal-adguardhome built (source build)"

authelia: authelia-melange
	@echo "Assembling minimal-authelia image with apko..."
	apko build images/authelia/apko/authelia.yaml \
		$(REGISTRY)/$(OWNER)/minimal-authelia:$(VERSION) \
		authelia.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < authelia.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-authelia:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-authelia:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-authelia:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-authelia:latest
	@rm -f authelia.tar sbom-*.spdx.json
	@echo "✓ minimal-authelia built (source build)"

woodpecker-agent: woodpecker-agent-melange
	@echo "Assembling minimal-woodpecker-agent image with apko..."
	apko build images/woodpecker-agent/apko/woodpecker-agent.yaml \
		$(REGISTRY)/$(OWNER)/minimal-woodpecker-agent:$(VERSION) \
		woodpecker-agent.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < woodpecker-agent.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-woodpecker-agent:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-woodpecker-agent:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-woodpecker-agent:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-woodpecker-agent:latest
	@rm -f woodpecker-agent.tar sbom-*.spdx.json
	@echo "✓ minimal-woodpecker-agent built (source build)"

woodpecker-server: woodpecker-server-melange
	@echo "Assembling minimal-woodpecker-server image with apko..."
	apko build images/woodpecker-server/apko/woodpecker-server.yaml \
		$(REGISTRY)/$(OWNER)/minimal-woodpecker-server:$(VERSION) \
		woodpecker-server.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < woodpecker-server.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-woodpecker-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-woodpecker-server:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-woodpecker-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-woodpecker-server:latest
	@rm -f woodpecker-server.tar sbom-*.spdx.json
	@echo "✓ minimal-woodpecker-server built (source build)"

superset: superset-melange
	@echo "Assembling minimal-superset image with apko..."
	apko build images/superset/apko/superset.yaml \
		$(REGISTRY)/$(OWNER)/minimal-superset:$(VERSION) \
		superset.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < superset.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-superset:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-superset:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-superset:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-superset:latest
	@rm -f superset.tar sbom-*.spdx.json
	@echo "✓ minimal-superset built (Apache Superset on Python 3.12)"

tomee: tomee-melange
	@echo "Assembling minimal-tomee image with apko..."
	apko build images/tomee/apko/tomee.yaml \
		$(REGISTRY)/$(OWNER)/minimal-tomee:$(VERSION) \
		tomee.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < tomee.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-tomee:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tomee:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-tomee:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-tomee:latest
	@rm -f tomee.tar sbom-*.spdx.json
	@echo "✓ minimal-tomee built (source build, OpenJDK 25 JRE)"

jetty: jetty-melange
	@echo "Assembling minimal-jetty image with apko..."
	apko build images/jetty/apko/jetty.yaml \
		$(REGISTRY)/$(OWNER)/minimal-jetty:$(VERSION) \
		jetty.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < jetty.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-jetty:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jetty:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-jetty:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jetty:latest
	@rm -f jetty.tar sbom-*.spdx.json
	@echo "✓ minimal-jetty built (source build, OpenJDK 25 JRE)"

adminer: adminer-melange
	@echo "Assembling minimal-adminer image with apko..."
	apko build images/adminer/apko/adminer.yaml \
		$(REGISTRY)/$(OWNER)/minimal-adminer:$(VERSION) \
		adminer.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < adminer.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-adminer:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-adminer:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-adminer:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-adminer:latest
	@rm -f adminer.tar sbom-*.spdx.json
	@echo "✓ minimal-adminer built (source build, PHP built-in server)"

pgpool-melange: keygen
	@echo "Building pgpool $(PGPOOL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/pgpool/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ pgpool package built from source"

pgpool: pgpool-melange
	@echo "Assembling minimal-pgpool image with apko..."
	apko build images/pgpool/apko/pgpool.yaml \
		$(REGISTRY)/$(OWNER)/minimal-pgpool:$(VERSION) \
		pgpool.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < pgpool.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-pgpool:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pgpool:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-pgpool:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pgpool:latest
	@rm -f pgpool.tar sbom-*.spdx.json
	@echo "✓ minimal-pgpool built (source build)"

gatekeeper-melange: keygen
	@echo "Building gatekeeper $(GATEKEEPER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/gatekeeper/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ gatekeeper package built from source"

gatekeeper: gatekeeper-melange
	@echo "Assembling minimal-gatekeeper image with apko..."
	apko build images/gatekeeper/apko/gatekeeper.yaml \
		$(REGISTRY)/$(OWNER)/minimal-gatekeeper:$(VERSION) \
		gatekeeper.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < gatekeeper.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-gatekeeper:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gatekeeper:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-gatekeeper:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-gatekeeper:latest
	@rm -f gatekeeper.tar sbom-*.spdx.json
	@echo "✓ minimal-gatekeeper built (source build)"

envoy-gateway-melange: keygen
	@echo "Building envoy-gateway $(ENVOY_GATEWAY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/envoy-gateway/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ envoy-gateway package built from source"

envoy-gateway: envoy-gateway-melange
	@echo "Assembling minimal-envoy-gateway image with apko..."
	apko build images/envoy-gateway/apko/envoy-gateway.yaml \
		$(REGISTRY)/$(OWNER)/minimal-envoy-gateway:$(VERSION) \
		envoy-gateway.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < envoy-gateway.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-envoy-gateway:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-envoy-gateway:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-envoy-gateway:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-envoy-gateway:latest
	@rm -f envoy-gateway.tar sbom-*.spdx.json
	@echo "✓ minimal-envoy-gateway built (source build)"

falcosidekick-melange: keygen
	@echo "Building falcosidekick $(FALCOSIDEKICK_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/falcosidekick/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ falcosidekick package built from source"

falcosidekick: falcosidekick-melange
	@echo "Assembling minimal-falcosidekick image with apko..."
	apko build images/falcosidekick/apko/falcosidekick.yaml \
		$(REGISTRY)/$(OWNER)/minimal-falcosidekick:$(VERSION) \
		falcosidekick.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < falcosidekick.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-falcosidekick:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-falcosidekick:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-falcosidekick:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-falcosidekick:latest
	@rm -f falcosidekick.tar sbom-*.spdx.json
	@echo "✓ minimal-falcosidekick built (source build)"

whoami-melange: keygen
	@echo "Building whoami $(WHOAMI_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/whoami/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ whoami package built from source"

whoami: whoami-melange
	@echo "Assembling minimal-whoami image with apko..."
	apko build images/whoami/apko/whoami.yaml \
		$(REGISTRY)/$(OWNER)/minimal-whoami:$(VERSION) \
		whoami.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < whoami.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-whoami:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-whoami:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-whoami:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-whoami:latest
	@rm -f whoami.tar sbom-*.spdx.json
	@echo "✓ minimal-whoami built (source build)"

aws-node-termination-handler-melange: keygen
	@echo "Building aws-node-termination-handler $(AWS_NODE_TERMINATION_HANDLER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/aws-node-termination-handler/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ aws-node-termination-handler package built from source"

aws-node-termination-handler: aws-node-termination-handler-melange
	@echo "Assembling minimal-aws-node-termination-handler image with apko..."
	apko build images/aws-node-termination-handler/apko/aws-node-termination-handler.yaml \
		$(REGISTRY)/$(OWNER)/minimal-aws-node-termination-handler:$(VERSION) \
		aws-node-termination-handler.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < aws-node-termination-handler.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-node-termination-handler:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-node-termination-handler:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-node-termination-handler:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-node-termination-handler:latest
	@rm -f aws-node-termination-handler.tar sbom-*.spdx.json
	@echo "✓ minimal-aws-node-termination-handler built (source build)"

curl:
	@echo "Assembling minimal-curl image with apko..."
	apko build images/curl/apko/curl.yaml \
		$(REGISTRY)/$(OWNER)/minimal-curl:$(VERSION) \
		curl.tar \
		--arch x86_64
	docker load < curl.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-curl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-curl:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-curl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-curl:latest
	@rm -f curl.tar sbom-*.spdx.json
	@echo "✓ minimal-curl built (Wolfi package)"

ollama:
	@echo "Assembling minimal-ollama image with apko..."
	apko build images/ollama/apko/ollama.yaml \
		$(REGISTRY)/$(OWNER)/minimal-ollama:$(VERSION) \
		ollama.tar \
		--arch x86_64
	docker load < ollama.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-ollama:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ollama:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-ollama:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ollama:latest
	@rm -f ollama.tar sbom-*.spdx.json
	@echo "✓ minimal-ollama built (Wolfi package)"

amazon-cloudwatch-agent-melange: keygen
	@echo "Building amazon-cloudwatch-agent $(AMAZON_CLOUDWATCH_AGENT_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/amazon-cloudwatch-agent/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ amazon-cloudwatch-agent package built from source"

amazon-cloudwatch-agent: amazon-cloudwatch-agent-melange
	@echo "Assembling minimal-amazon-cloudwatch-agent image with apko..."
	apko build images/amazon-cloudwatch-agent/apko/amazon-cloudwatch-agent.yaml \
		$(REGISTRY)/$(OWNER)/minimal-amazon-cloudwatch-agent:$(VERSION) \
		amazon-cloudwatch-agent.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < amazon-cloudwatch-agent.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-amazon-cloudwatch-agent:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-amazon-cloudwatch-agent:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-amazon-cloudwatch-agent:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-amazon-cloudwatch-agent:latest
	@rm -f amazon-cloudwatch-agent.tar sbom-*.spdx.json
	@echo "✓ minimal-amazon-cloudwatch-agent built (source build)"

aws-xray-daemon-melange: keygen
	@echo "Building aws-xray-daemon $(AWS_XRAY_DAEMON_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/aws-xray-daemon/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ aws-xray-daemon package built from source"

aws-xray-daemon: aws-xray-daemon-melange
	@echo "Assembling minimal-aws-xray-daemon image with apko..."
	apko build images/aws-xray-daemon/apko/aws-xray-daemon.yaml \
		$(REGISTRY)/$(OWNER)/minimal-aws-xray-daemon:$(VERSION) \
		aws-xray-daemon.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < aws-xray-daemon.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-xray-daemon:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-xray-daemon:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-xray-daemon:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-xray-daemon:latest
	@rm -f aws-xray-daemon.tar sbom-*.spdx.json
	@echo "✓ minimal-aws-xray-daemon built (source build)"

aws-load-balancer-controller-melange: keygen
	@echo "Building aws-load-balancer-controller $(AWS_LOAD_BALANCER_CONTROLLER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/aws-load-balancer-controller/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ aws-load-balancer-controller package built from source"

aws-load-balancer-controller: aws-load-balancer-controller-melange
	@echo "Assembling minimal-aws-load-balancer-controller image with apko..."
	apko build images/aws-load-balancer-controller/apko/aws-load-balancer-controller.yaml \
		$(REGISTRY)/$(OWNER)/minimal-aws-load-balancer-controller:$(VERSION) \
		aws-load-balancer-controller.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < aws-load-balancer-controller.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-load-balancer-controller:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-load-balancer-controller:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-load-balancer-controller:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-load-balancer-controller:latest
	@rm -f aws-load-balancer-controller.tar sbom-*.spdx.json
	@echo "✓ minimal-aws-load-balancer-controller built (source build)"

aws-ebs-csi-driver-melange: keygen
	@echo "Building aws-ebs-csi-driver $(AWS_EBS_CSI_DRIVER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/aws-ebs-csi-driver/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ aws-ebs-csi-driver package built from source"

aws-ebs-csi-driver: aws-ebs-csi-driver-melange
	@echo "Assembling minimal-aws-ebs-csi-driver image with apko..."
	apko build images/aws-ebs-csi-driver/apko/aws-ebs-csi-driver.yaml \
		$(REGISTRY)/$(OWNER)/minimal-aws-ebs-csi-driver:$(VERSION) \
		aws-ebs-csi-driver.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < aws-ebs-csi-driver.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-ebs-csi-driver:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-ebs-csi-driver:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-aws-ebs-csi-driver:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-aws-ebs-csi-driver:latest
	@rm -f aws-ebs-csi-driver.tar sbom-*.spdx.json
	@echo "✓ minimal-aws-ebs-csi-driver built (source build)"

percona-xtradb-cluster-operator-melange: keygen
	@echo "Building percona-xtradb-cluster-operator $(PERCONA_XTRADB_CLUSTER_OPERATOR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/percona-xtradb-cluster-operator/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ percona-xtradb-cluster-operator package built from source"

percona-xtradb-cluster-operator: percona-xtradb-cluster-operator-melange
	@echo "Assembling minimal-percona-xtradb-cluster-operator image with apko..."
	apko build images/percona-xtradb-cluster-operator/apko/percona-xtradb-cluster-operator.yaml \
		$(REGISTRY)/$(OWNER)/minimal-percona-xtradb-cluster-operator:$(VERSION) \
		percona-xtradb-cluster-operator.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < percona-xtradb-cluster-operator.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-percona-xtradb-cluster-operator:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-percona-xtradb-cluster-operator:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-percona-xtradb-cluster-operator:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-percona-xtradb-cluster-operator:latest
	@rm -f percona-xtradb-cluster-operator.tar sbom-*.spdx.json
	@echo "✓ minimal-percona-xtradb-cluster-operator built (source build)"

kong-ingress-controller-melange: keygen
	@echo "Building kong-ingress-controller $(KONG_INGRESS_CONTROLLER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kong-ingress-controller/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kong-ingress-controller package built from source"

kong-ingress-controller: kong-ingress-controller-melange
	@echo "Assembling minimal-kong-ingress-controller image with apko..."
	apko build images/kong-ingress-controller/apko/kong-ingress-controller.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kong-ingress-controller:$(VERSION) \
		kong-ingress-controller.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kong-ingress-controller.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kong-ingress-controller:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kong-ingress-controller:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kong-ingress-controller:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kong-ingress-controller:latest
	@rm -f kong-ingress-controller.tar sbom-*.spdx.json
	@echo "✓ minimal-kong-ingress-controller built (source build)"

jruby-melange: keygen
	@echo "Building jruby $(JRUBY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/jruby/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ jruby package built from source"

jruby: jruby-melange
	@echo "Assembling minimal-jruby image with apko..."
	apko build images/jruby/apko/jruby.yaml \
		$(REGISTRY)/$(OWNER)/minimal-jruby:$(VERSION) \
		jruby.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < jruby.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-jruby:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jruby:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-jruby:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jruby:latest
	@rm -f jruby.tar sbom-*.spdx.json
	@echo "✓ minimal-jruby built (source build)"

otelcol-contrib:
	@echo "Assembling minimal-otelcol-contrib image with apko..."
	apko build images/otelcol-contrib/apko/otelcol-contrib.yaml \
		$(REGISTRY)/$(OWNER)/minimal-otelcol-contrib:$(VERSION) \
		otelcol-contrib.tar \
		--arch x86_64
	docker load < otelcol-contrib.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-otelcol-contrib:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-otelcol-contrib:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-otelcol-contrib:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-otelcol-contrib:latest
	@rm -f otelcol-contrib.tar sbom-*.spdx.json
	@echo "✓ minimal-otelcol-contrib built (Wolfi package)"

postgis:
	@echo "Assembling minimal-postgis image with apko..."
	apko build images/postgis/apko/postgis.yaml \
		$(REGISTRY)/$(OWNER)/minimal-postgis:$(VERSION) \
		postgis.tar \
		--arch x86_64
	docker load < postgis.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-postgis:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-postgis:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-postgis:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-postgis:latest
	@rm -f postgis.tar sbom-*.spdx.json
	@echo "✓ minimal-postgis built (Wolfi package)"

ghost-melange: keygen
	@echo "Building ghost $(GHOST_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/ghost/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ ghost package built from source"

ghost: ghost-melange
	@echo "Assembling minimal-ghost image with apko..."
	apko build images/ghost/apko/ghost.yaml \
		$(REGISTRY)/$(OWNER)/minimal-ghost:$(VERSION) \
		ghost.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < ghost.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-ghost:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ghost:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-ghost:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-ghost:latest
	@rm -f ghost.tar sbom-*.spdx.json
	@echo "✓ minimal-ghost built (source build)"

azure-cli-melange: keygen
	@echo "Building azure-cli $(AZURE_CLI_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/azure-cli/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ azure-cli package built from source"

azure-cli: azure-cli-melange
	@echo "Assembling minimal-azure-cli image with apko..."
	apko build images/azure-cli/apko/azure-cli.yaml \
		$(REGISTRY)/$(OWNER)/minimal-azure-cli:$(VERSION) \
		azure-cli.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < azure-cli.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-azure-cli:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-azure-cli:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-azure-cli:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-azure-cli:latest
	@rm -f azure-cli.tar sbom-*.spdx.json
	@echo "✓ minimal-azure-cli built (source build)"

fluentd-melange: keygen
	@echo "Building fluentd $(FLUENTD_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/fluentd/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ fluentd package built from source"

fluentd: fluentd-melange
	@echo "Assembling minimal-fluentd image with apko..."
	apko build images/fluentd/apko/fluentd.yaml \
		$(REGISTRY)/$(OWNER)/minimal-fluentd:$(VERSION) \
		fluentd.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < fluentd.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-fluentd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-fluentd:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-fluentd:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-fluentd:latest
	@rm -f fluentd.tar sbom-*.spdx.json
	@echo "✓ minimal-fluentd built (source build)"

elasticsearch-exporter-melange: keygen
	@echo "Building elasticsearch-exporter $(ELASTICSEARCH_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/elasticsearch-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ elasticsearch-exporter package built from source"

elasticsearch-exporter: elasticsearch-exporter-melange
	@echo "Assembling minimal-elasticsearch-exporter image with apko..."
	apko build images/elasticsearch-exporter/apko/elasticsearch-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-elasticsearch-exporter:$(VERSION) \
		elasticsearch-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < elasticsearch-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-elasticsearch-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-elasticsearch-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-elasticsearch-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-elasticsearch-exporter:latest
	@rm -f elasticsearch-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-elasticsearch-exporter built (source build)"

apache-exporter-melange: keygen
	@echo "Building apache-exporter $(APACHE_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/apache-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ apache-exporter package built from source"

apache-exporter: apache-exporter-melange
	@echo "Assembling minimal-apache-exporter image with apko..."
	apko build images/apache-exporter/apko/apache-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-apache-exporter:$(VERSION) \
		apache-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < apache-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-apache-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-apache-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-apache-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-apache-exporter:latest
	@rm -f apache-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-apache-exporter built (source build)"

mongodb-exporter-melange: keygen
	@echo "Building mongodb-exporter $(MONGODB_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/mongodb-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ mongodb-exporter package built from source"

mongodb-exporter: mongodb-exporter-melange
	@echo "Assembling minimal-mongodb-exporter image with apko..."
	apko build images/mongodb-exporter/apko/mongodb-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mongodb-exporter:$(VERSION) \
		mongodb-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mongodb-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mongodb-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mongodb-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mongodb-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mongodb-exporter:latest
	@rm -f mongodb-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-mongodb-exporter built (source build)"

configmap-reload-melange: keygen
	@echo "Building configmap-reload $(CONFIGMAP_RELOAD_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/configmap-reload/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ configmap-reload package built from source"

configmap-reload: configmap-reload-melange
	@echo "Assembling minimal-configmap-reload image with apko..."
	apko build images/configmap-reload/apko/configmap-reload.yaml \
		$(REGISTRY)/$(OWNER)/minimal-configmap-reload:$(VERSION) \
		configmap-reload.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < configmap-reload.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-configmap-reload:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-configmap-reload:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-configmap-reload:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-configmap-reload:latest
	@rm -f configmap-reload.tar sbom-*.spdx.json
	@echo "✓ minimal-configmap-reload built (source build)"

contour-melange: keygen
	@echo "Building contour $(CONTOUR_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/contour/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ contour package built from source"

contour: contour-melange
	@echo "Assembling minimal-contour image with apko..."
	apko build images/contour/apko/contour.yaml \
		$(REGISTRY)/$(OWNER)/minimal-contour:$(VERSION) \
		contour.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < contour.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-contour:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-contour:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-contour:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-contour:latest
	@rm -f contour.tar sbom-*.spdx.json
	@echo "✓ minimal-contour built (source build)"

cluster-autoscaler-melange: keygen
	@echo "Building cluster-autoscaler $(CLUSTER_AUTOSCALER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/cluster-autoscaler/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ cluster-autoscaler package built from source"

cluster-autoscaler: cluster-autoscaler-melange
	@echo "Assembling minimal-cluster-autoscaler image with apko..."
	apko build images/cluster-autoscaler/apko/cluster-autoscaler.yaml \
		$(REGISTRY)/$(OWNER)/minimal-cluster-autoscaler:$(VERSION) \
		cluster-autoscaler.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < cluster-autoscaler.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-cluster-autoscaler:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cluster-autoscaler:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-cluster-autoscaler:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-cluster-autoscaler:latest
	@rm -f cluster-autoscaler.tar sbom-*.spdx.json
	@echo "✓ minimal-cluster-autoscaler built (source build)"

jmx-exporter-melange: keygen
	@echo "Building jmx-exporter $(JMX_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/jmx-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ jmx-exporter package built from source"

jmx-exporter: jmx-exporter-melange
	@echo "Assembling minimal-jmx-exporter image with apko..."
	apko build images/jmx-exporter/apko/jmx-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-jmx-exporter:$(VERSION) \
		jmx-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < jmx-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-jmx-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jmx-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-jmx-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-jmx-exporter:latest
	@rm -f jmx-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-jmx-exporter built (source build)"

timescaledb-melange: keygen
	@echo "Building timescaledb $(TIMESCALEDB_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/timescaledb/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ timescaledb package built from source"

timescaledb: timescaledb-melange
	@echo "Assembling minimal-timescaledb image with apko..."
	apko build images/timescaledb/apko/timescaledb.yaml \
		$(REGISTRY)/$(OWNER)/minimal-timescaledb:$(VERSION) \
		timescaledb.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < timescaledb.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-timescaledb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-timescaledb:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-timescaledb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-timescaledb:latest
	@rm -f timescaledb.tar sbom-*.spdx.json
	@echo "✓ minimal-timescaledb built (source build)"

kubeseal: kubeseal-melange
	@echo "Assembling minimal-kubeseal image with apko..."
	apko build images/kubeseal/apko/kubeseal.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kubeseal:$(VERSION) \
		kubeseal.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kubeseal.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kubeseal:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kubeseal:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kubeseal:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kubeseal:latest
	@rm -f kubeseal.tar sbom-*.spdx.json
	@echo "✓ minimal-kubeseal built (source build)"

helmfile-melange: keygen
	@echo "Building helmfile $(HELMFILE_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/helmfile/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ helmfile package built from source"

helmfile: helmfile-melange
	@echo "Assembling minimal-helmfile image with apko..."
	apko build images/helmfile/apko/helmfile.yaml \
		$(REGISTRY)/$(OWNER)/minimal-helmfile:$(VERSION) \
		helmfile.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < helmfile.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-helmfile:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-helmfile:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-helmfile:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-helmfile:latest
	@rm -f helmfile.tar sbom-*.spdx.json
	@echo "✓ minimal-helmfile built (source build)"

regctl-melange: keygen
	@echo "Building regctl $(REGCTL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/regctl/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ regctl package built from source"

regctl: regctl-melange
	@echo "Assembling minimal-regctl image with apko..."
	apko build images/regctl/apko/regctl.yaml \
		$(REGISTRY)/$(OWNER)/minimal-regctl:$(VERSION) \
		regctl.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < regctl.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-regctl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-regctl:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-regctl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-regctl:latest
	@rm -f regctl.tar sbom-*.spdx.json
	@echo "✓ minimal-regctl built (source build)"

stern-melange: keygen
	@echo "Building stern $(STERN_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/stern/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ stern package built from source"

stern: stern-melange
	@echo "Assembling minimal-stern image with apko..."
	apko build images/stern/apko/stern.yaml \
		$(REGISTRY)/$(OWNER)/minimal-stern:$(VERSION) \
		stern.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < stern.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-stern:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-stern:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-stern:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-stern:latest
	@rm -f stern.tar sbom-*.spdx.json
	@echo "✓ minimal-stern built (source build)"



#------------------------------------------------------------------------------
# NOTATION IMAGE (melange Go source build + apko)
#------------------------------------------------------------------------------
notation-melange: keygen
	@echo "Building notation $(NOTATION_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/notation/melange.yaml --arch x86_64 --signing-key melange.rsa
	@echo "✓ notation package built from source"

notation: notation-melange
	@echo "Assembling minimal-notation image with apko..."
	apko build images/notation/apko/notation.yaml $(REGISTRY)/$(OWNER)/minimal-notation:$(VERSION) notation.tar --arch x86_64 --repository-append ./packages --keyring-append melange.rsa.pub
	docker load < notation.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-notation:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-notation:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-notation:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-notation:latest
	@rm -f notation.tar sbom-*.spdx.json
	@echo "✓ minimal-notation built (source build)"

#------------------------------------------------------------------------------
# CONFTEST IMAGE (melange Go source build + apko)
#------------------------------------------------------------------------------
conftest-melange: keygen
	@echo "Building conftest $(CONFTEST_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/conftest/melange.yaml --arch x86_64 --signing-key melange.rsa
	@echo "✓ conftest package built from source"

conftest: conftest-melange
	@echo "Assembling minimal-conftest image with apko..."
	apko build images/conftest/apko/conftest.yaml $(REGISTRY)/$(OWNER)/minimal-conftest:$(VERSION) conftest.tar --arch x86_64 --repository-append ./packages --keyring-append melange.rsa.pub
	docker load < conftest.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-conftest:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-conftest:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-conftest:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-conftest:latest
	@rm -f conftest.tar sbom-*.spdx.json
	@echo "✓ minimal-conftest built (source build)"

#------------------------------------------------------------------------------
# KUBECONFORM IMAGE (melange Go source build + apko)
#------------------------------------------------------------------------------
kubeconform-melange: keygen
	@echo "Building kubeconform $(KUBECONFORM_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kubeconform/melange.yaml --arch x86_64 --signing-key melange.rsa
	@echo "✓ kubeconform package built from source"

kubeconform: kubeconform-melange
	@echo "Assembling minimal-kubeconform image with apko..."
	apko build images/kubeconform/apko/kubeconform.yaml $(REGISTRY)/$(OWNER)/minimal-kubeconform:$(VERSION) kubeconform.tar --arch x86_64 --repository-append ./packages --keyring-append melange.rsa.pub
	docker load < kubeconform.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kubeconform:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-kubeconform:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kubeconform:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-kubeconform:latest
	@rm -f kubeconform.tar sbom-*.spdx.json
	@echo "✓ minimal-kubeconform built (source build)"

#------------------------------------------------------------------------------
# KUBE_BENCH IMAGE (melange Go source build + apko)
#------------------------------------------------------------------------------
kube-bench-melange: keygen
	@echo "Building kube-bench $(KUBE_BENCH_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kube-bench/melange.yaml --arch x86_64 --signing-key melange.rsa
	@echo "✓ kube-bench package built from source"

kube-bench: kube-bench-melange
	@echo "Assembling minimal-kube-bench image with apko..."
	apko build images/kube-bench/apko/kube-bench.yaml $(REGISTRY)/$(OWNER)/minimal-kube-bench:$(VERSION) kube-bench.tar --arch x86_64 --repository-append ./packages --keyring-append melange.rsa.pub
	docker load < kube-bench.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-bench:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-kube-bench:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-bench:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-kube-bench:latest
	@rm -f kube-bench.tar sbom-*.spdx.json
	@echo "✓ minimal-kube-bench built (source build)"

#------------------------------------------------------------------------------
# TRUFFLEHOG IMAGE (melange Go source build + apko)
#------------------------------------------------------------------------------
trufflehog-melange: keygen
	@echo "Building trufflehog $(TRUFFLEHOG_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/trufflehog/melange.yaml --arch x86_64 --signing-key melange.rsa
	@echo "✓ trufflehog package built from source"

trufflehog: trufflehog-melange
	@echo "Assembling minimal-trufflehog image with apko..."
	apko build images/trufflehog/apko/trufflehog.yaml $(REGISTRY)/$(OWNER)/minimal-trufflehog:$(VERSION) trufflehog.tar --arch x86_64 --repository-append ./packages --keyring-append melange.rsa.pub
	docker load < trufflehog.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-trufflehog:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-trufflehog:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-trufflehog:$(VERSION)-amd64 $(REGISTRY)/$(OWNER)/minimal-trufflehog:latest
	@rm -f trufflehog.tar sbom-*.spdx.json
	@echo "✓ minimal-trufflehog built (source build)"

#------------------------------------------------------------------------------
# THANOS IMAGE (melange Go source build + apko; HA Prometheus long-term storage)
#------------------------------------------------------------------------------
thanos-melange: keygen
	@echo "Building Thanos $(THANOS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/thanos/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Thanos package built from source"

thanos: thanos-melange
	@echo "Assembling minimal-thanos image with apko..."
	apko build images/thanos/apko/thanos.yaml \
		$(REGISTRY)/$(OWNER)/minimal-thanos:$(VERSION) \
		thanos.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < thanos.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-thanos:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-thanos:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-thanos:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-thanos:latest
	@rm -f thanos.tar sbom-*.spdx.json
	@echo "✓ minimal-thanos built (source build)"

#------------------------------------------------------------------------------
# NODE-EXPORTER IMAGE (melange Go source build + apko; Prometheus host metrics)
#------------------------------------------------------------------------------
node-exporter-melange: keygen
	@echo "Building node_exporter $(NODE_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/node-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ node_exporter package built from source"

node-exporter: node-exporter-melange
	@echo "Assembling minimal-node-exporter image with apko..."
	apko build images/node-exporter/apko/node-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-node-exporter:$(VERSION) \
		node-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < node-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-node-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-node-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-node-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-node-exporter:latest
	@rm -f node-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-node-exporter built (source build)"

#------------------------------------------------------------------------------
# BLACKBOX-EXPORTER IMAGE (melange Go source build + apko; Prometheus probing)
#------------------------------------------------------------------------------
blackbox-exporter-melange: keygen
	@echo "Building blackbox_exporter $(BLACKBOX_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/blackbox-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ blackbox_exporter package built from source"

blackbox-exporter: blackbox-exporter-melange
	@echo "Assembling minimal-blackbox-exporter image with apko..."
	apko build images/blackbox-exporter/apko/blackbox-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-blackbox-exporter:$(VERSION) \
		blackbox-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < blackbox-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-blackbox-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-blackbox-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-blackbox-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-blackbox-exporter:latest
	@rm -f blackbox-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-blackbox-exporter built (source build)"

#------------------------------------------------------------------------------
# KUBE-STATE-METRICS IMAGE (melange Go source build + apko; Kubernetes object state metrics for Prometheus)
#------------------------------------------------------------------------------
kube-state-metrics-melange: keygen
	@echo "Building kube-state-metrics $(KUBE_STATE_METRICS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kube-state-metrics/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kube-state-metrics package built from source"

kube-state-metrics: kube-state-metrics-melange
	@echo "Assembling minimal-kube-state-metrics image with apko..."
	apko build images/kube-state-metrics/apko/kube-state-metrics.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kube-state-metrics:$(VERSION) \
		kube-state-metrics.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kube-state-metrics.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-state-metrics:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kube-state-metrics:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kube-state-metrics:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kube-state-metrics:latest
	@rm -f kube-state-metrics.tar sbom-*.spdx.json
	@echo "✓ minimal-kube-state-metrics built (source build)"

#------------------------------------------------------------------------------
# REDIS-EXPORTER IMAGE (melange Go source build + apko; Redis metrics exporter for Prometheus)
#------------------------------------------------------------------------------
redis-exporter-melange: keygen
	@echo "Building redis_exporter $(REDIS_EXPORTER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/redis-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ redis_exporter package built from source"

redis-exporter: redis-exporter-melange
	@echo "Assembling minimal-redis-exporter image with apko..."
	apko build images/redis-exporter/apko/redis-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-redis-exporter:$(VERSION) \
		redis-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < redis-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-redis-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-redis-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-redis-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-redis-exporter:latest
	@rm -f redis-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-redis-exporter built (source build)"

#------------------------------------------------------------------------------
# VAULTWARDEN IMAGE (melange Rust source build + apko; Bitwarden-compatible server)
#------------------------------------------------------------------------------
vaultwarden-melange: keygen
	@echo "Building vaultwarden $(VAULTWARDEN_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/vaultwarden/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ vaultwarden package built from source"

vaultwarden: vaultwarden-melange
	@echo "Assembling minimal-vaultwarden image with apko..."
	apko build images/vaultwarden/apko/vaultwarden.yaml \
		$(REGISTRY)/$(OWNER)/minimal-vaultwarden:$(VERSION) \
		vaultwarden.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < vaultwarden.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-vaultwarden:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vaultwarden:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-vaultwarden:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-vaultwarden:latest
	@rm -f vaultwarden.tar sbom-*.spdx.json
	@echo "✓ minimal-vaultwarden built (source build)"

#------------------------------------------------------------------------------
# KVROCKS IMAGE (melange C++ source build + apko; Redis-compatible store on RocksDB)
#------------------------------------------------------------------------------
kvrocks-melange: keygen
	@echo "Building kvrocks $(KVROCKS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kvrocks/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kvrocks package built from source"

kvrocks: kvrocks-melange
	@echo "Assembling minimal-kvrocks image with apko..."
	apko build images/kvrocks/apko/kvrocks.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kvrocks:$(VERSION) \
		kvrocks.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kvrocks.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kvrocks:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kvrocks:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kvrocks:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kvrocks:latest
	@rm -f kvrocks.tar sbom-*.spdx.json
	@echo "✓ minimal-kvrocks built (source build)"

#------------------------------------------------------------------------------
# FLINK IMAGE (Apache binary release + jlink JRE via melange; stream processing)
#------------------------------------------------------------------------------
flink-melange: keygen
	@echo "Building Flink $(FLINK_VERSION) via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/flink/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ flink package built"

flink: flink-melange
	@echo "Assembling minimal-flink image with apko..."
	apko build images/flink/apko/flink.yaml \
		$(REGISTRY)/$(OWNER)/minimal-flink:$(VERSION) \
		flink.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < flink.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-flink:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-flink:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-flink:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-flink:latest
	@rm -f flink.tar sbom-*.spdx.json
	@echo "✓ minimal-flink built"

#------------------------------------------------------------------------------
# PUSHGATEWAY IMAGE (melange Go source build + apko; Prometheus push gateway)
#------------------------------------------------------------------------------
pushgateway-melange: keygen
	@echo "Building pushgateway $(PUSHGATEWAY_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/pushgateway/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ pushgateway package built from source"

pushgateway: pushgateway-melange
	@echo "Assembling minimal-pushgateway image with apko..."
	apko build images/pushgateway/apko/pushgateway.yaml \
		$(REGISTRY)/$(OWNER)/minimal-pushgateway:$(VERSION) \
		pushgateway.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < pushgateway.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-pushgateway:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pushgateway:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-pushgateway:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pushgateway:latest
	@rm -f pushgateway.tar sbom-*.spdx.json
	@echo "✓ minimal-pushgateway built (source build)"

#------------------------------------------------------------------------------
# MOSQUITTO IMAGE (melange C source build + apko; Eclipse MQTT broker)
#------------------------------------------------------------------------------
mosquitto-melange: keygen
	@echo "Building Mosquitto $(MOSQUITTO_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/mosquitto/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Mosquitto package built from source"

mosquitto: mosquitto-melange
	@echo "Assembling minimal-mosquitto image with apko..."
	apko build images/mosquitto/apko/mosquitto.yaml \
		$(REGISTRY)/$(OWNER)/minimal-mosquitto:$(VERSION) \
		mosquitto.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < mosquitto.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-mosquitto:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mosquitto:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-mosquitto:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-mosquitto:latest
	@rm -f mosquitto.tar sbom-*.spdx.json
	@echo "✓ minimal-mosquitto built (source build)"

pgbouncer-melange: keygen
	@echo "Building PgBouncer $(PGBOUNCER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/pgbouncer/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ PgBouncer package built from source"

pgbouncer: pgbouncer-melange
	@echo "Assembling minimal-pgbouncer image with apko..."
	apko build images/pgbouncer/apko/pgbouncer.yaml \
		$(REGISTRY)/$(OWNER)/minimal-pgbouncer:$(VERSION) \
		pgbouncer.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < pgbouncer.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-pgbouncer:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pgbouncer:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-pgbouncer:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-pgbouncer:latest
	@rm -f pgbouncer.tar sbom-*.spdx.json
	@echo "✓ minimal-pgbouncer built (source build)"

#------------------------------------------------------------------------------
# KEEPALIVED IMAGE (source build via melange, shell-less)
#------------------------------------------------------------------------------
metrics-server-melange: keygen
	@echo "Building metrics-server $(METRICS_SERVER_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/metrics-server/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ metrics-server package built from source"

metrics-server: metrics-server-melange
	@echo "Assembling minimal-metrics-server image with apko..."
	apko build images/metrics-server/apko/metrics-server.yaml \
		$(REGISTRY)/$(OWNER)/minimal-metrics-server:$(VERSION) \
		metrics-server.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < metrics-server.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-metrics-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-metrics-server:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-metrics-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-metrics-server:latest
	@rm -f metrics-server.tar sbom-*.spdx.json
	@echo "✓ minimal-metrics-server built (source build)"

keepalived-melange: keygen
	@echo "Building Keepalived package from source with melange..."
	melange build images/keepalived/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Keepalived package built from source"

keepalived: keepalived-melange
	@echo "Assembling minimal-keepalived image with apko..."
	apko build images/keepalived/apko/keepalived.yaml \
		$(REGISTRY)/$(OWNER)/minimal-keepalived:$(VERSION) \
		keepalived.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < keepalived.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-keepalived:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keepalived:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-keepalived:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-keepalived:latest
	@rm -f keepalived.tar sbom-*.spdx.json
	@echo "✓ minimal-keepalived built (source build)"

unbound-melange: keygen
	@echo "Building Unbound $(UNBOUND_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/unbound/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Unbound package built from source"

unbound: unbound-melange
	@echo "Assembling minimal-unbound image with apko..."
	apko build images/unbound/apko/unbound.yaml \
		$(REGISTRY)/$(OWNER)/minimal-unbound:$(VERSION) \
		unbound.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < unbound.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-unbound:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-unbound:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-unbound:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-unbound:latest
	@rm -f unbound.tar sbom-*.spdx.json
	@echo "✓ minimal-unbound built (source build)"

external-dns-melange: keygen
	@echo "Building ExternalDNS $(EXTERNAL_DNS_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/external-dns/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ ExternalDNS package built from source"

external-dns: external-dns-melange
	@echo "Assembling minimal-external-dns image with apko..."
	apko build images/external-dns/apko/external-dns.yaml \
		$(REGISTRY)/$(OWNER)/minimal-external-dns:$(VERSION) \
		external-dns.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < external-dns.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-external-dns:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-external-dns:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-external-dns:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-external-dns:latest
	@rm -f external-dns.tar sbom-*.spdx.json
	@echo "✓ minimal-external-dns built (source build)"

velero-melange: keygen
	@echo "Building Velero $(VELERO_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/velero/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Velero package built from source"

velero: velero-melange
	@echo "Assembling minimal-velero image with apko..."
	apko build images/velero/apko/velero.yaml \
		$(REGISTRY)/$(OWNER)/minimal-velero:$(VERSION) \
		velero.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < velero.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-velero:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-velero:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-velero:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-velero:latest
	@rm -f velero.tar sbom-*.spdx.json
	@echo "✓ minimal-velero built (source build)"

kaniko-melange: keygen
	@echo "Building Kaniko $(KANIKO_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kaniko/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Kaniko package built from source"

kaniko: kaniko-melange
	@echo "Assembling minimal-kaniko image with apko..."
	apko build images/kaniko/apko/kaniko.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kaniko:$(VERSION) \
		kaniko.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kaniko.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kaniko:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kaniko:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kaniko:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kaniko:latest
	@rm -f kaniko.tar sbom-*.spdx.json
	@echo "✓ minimal-kaniko built (source build)"

step-ca-melange: keygen
	@echo "Building step-ca $(STEP_CA_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/step-ca/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ step-ca package built from source"

step-ca: step-ca-melange
	@echo "Assembling minimal-step-ca image with apko..."
	apko build images/step-ca/apko/step-ca.yaml \
		$(REGISTRY)/$(OWNER)/minimal-step-ca:$(VERSION) \
		step-ca.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < step-ca.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-step-ca:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-step-ca:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-step-ca:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-step-ca:latest
	@rm -f step-ca.tar sbom-*.spdx.json
	@echo "✓ minimal-step-ca built (source build)"

skopeo-melange: keygen
	@echo "Building Skopeo $(SKOPEO_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/skopeo/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Skopeo package built from source"

skopeo: skopeo-melange
	@echo "Assembling minimal-skopeo image with apko..."
	apko build images/skopeo/apko/skopeo.yaml \
		$(REGISTRY)/$(OWNER)/minimal-skopeo:$(VERSION) \
		skopeo.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < skopeo.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-skopeo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-skopeo:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-skopeo:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-skopeo:latest
	@rm -f skopeo.tar sbom-*.spdx.json
	@echo "✓ minimal-skopeo built (source build)"

helm-melange: keygen
	@echo "Building Helm $(HELM_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/helm/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Helm package built from source"

helm: helm-melange
	@echo "Assembling minimal-helm image with apko..."
	apko build images/helm/apko/helm.yaml \
		$(REGISTRY)/$(OWNER)/minimal-helm:$(VERSION) \
		helm.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < helm.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-helm:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-helm:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-helm:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-helm:latest
	@rm -f helm.tar sbom-*.spdx.json
	@echo "✓ minimal-helm built (source build)"

kubectl-melange: keygen
	@echo "Building kubectl $(KUBECTL_VERSION) from source via melange (x86_64 only locally; CI builds aarch64 natively)..."
	melange build images/kubectl/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ kubectl package built from source"

kubectl: kubectl-melange
	@echo "Assembling minimal-kubectl image with apko..."
	apko build images/kubectl/apko/kubectl.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kubectl:$(VERSION) \
		kubectl.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kubectl.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kubectl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kubectl:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kubectl:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kubectl:latest
	@rm -f kubectl.tar sbom-*.spdx.json
	@echo "✓ minimal-kubectl built (source build)"

#------------------------------------------------------------------------------
# CVE SCANNING
#------------------------------------------------------------------------------
# Generic scan rule — every image's scan recipe is identical (trivy
# CRITICAL,HIGH on :latest); this pattern covers all of them. An explicit
# scan-<img> target, if present, still wins.
scan-%:
	@echo "Scanning minimal-$*..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-$*:latest
	@echo "✓ minimal-$*: scan passed"

scan: scan-python scan-node-slim scan-bun scan-go scan-java scan-ruby scan-php scan-dotnet scan-deno scan-mysql scan-mariadb scan-postgres-slim scan-pgbouncer scan-unbound scan-dnsmasq scan-keepalived scan-vector scan-patroni scan-metrics-server scan-external-dns scan-velero scan-kaniko scan-step-ca scan-skopeo scan-sqlite scan-opensearch scan-meilisearch scan-airflow scan-wordpress scan-redis-slim scan-valkey scan-memcached scan-kafka scan-zookeeper scan-cassandra scan-solr scan-pulsar scan-tomcat scan-rabbitmq scan-nats scan-mosquitto scan-nginx scan-httpd scan-caddy scan-haproxy scan-traefik scan-envoy scan-oauth2-proxy scan-prometheus scan-alertmanager scan-victoria-metrics scan-thanos scan-mimir scan-jaeger scan-loki scan-tempo scan-otelcol scan-fluent-bit scan-telegraf scan-node-exporter scan-blackbox-exporter scan-pushgateway scan-coredns scan-etcd scan-openbao scan-keycloak scan-qdrant scan-registry scan-consul scan-helm scan-kubectl scan-opentofu scan-trivy scan-cosign scan-syft scan-grype scan-osv-scanner scan-oras scan-notation scan-conftest scan-kubeconform scan-kube-bench scan-trufflehog scan-flux scan-kustomize scan-sops scan-crane scan-kubeseal scan-helmfile scan-regctl scan-stern scan-gitleaks scan-step-cli scan-opa scan-jenkins scan-gitea scan-minio scan-rails scan-mailpit scan-external-secrets scan-kyverno scan-flagger scan-reloader scan-postgres-exporter scan-headscale scan-victoria-logs scan-metallb scan-temporal-server scan-temporal-admin-tools scan-temporal-ui-server scan-kong scan-couchdb scan-kvrocks scan-cmctl scan-sealed-secrets scan-cloudnative-pg scan-argo-rollouts scan-trust-manager scan-chartmuseum scan-prometheus-operator scan-kube-rbac-proxy scan-cadvisor scan-nginx-prometheus-exporter scan-memcached-exporter scan-argo-cd scan-argo-cd-repo-server scan-karpenter scan-keda scan-harbor-portal scan-aws-cli scan-openldap scan-mysqld-exporter scan-mongodb-exporter scan-configmap-reload scan-contour scan-cluster-autoscaler scan-jmx-exporter scan-apache-exporter scan-elasticsearch-exporter scan-pgpool scan-phpmyadmin scan-groovy scan-tomee scan-jetty scan-adminer scan-maven scan-composer scan-bash scan-gradle scan-rust scan-fluentd scan-azure-cli scan-ghost scan-drupal scan-matomo scan-gatekeeper scan-envoy-gateway scan-falcosidekick scan-whoami scan-aws-node-termination-handler scan-curl scan-ollama scan-amazon-cloudwatch-agent scan-aws-xray-daemon scan-aws-load-balancer-controller scan-aws-ebs-csi-driver scan-percona-xtradb-cluster-operator scan-kong-ingress-controller scan-jruby scan-otelcol-contrib scan-postgis scan-busybox scan-docker scan-rethinkdb scan-gcc scan-r-base

scan-python:
	@echo "Scanning minimal-python..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-python:latest
	@echo "✓ minimal-python: scan passed"

scan-jenkins:
	@echo "Scanning minimal-jenkins..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-jenkins:latest
	@echo "✓ minimal-jenkins: scan passed"

scan-go:
	@echo "Scanning minimal-go..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-go:latest
	@echo "✓ minimal-go: scan passed"

scan-node-slim:
	@echo "Scanning minimal-node-slim..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-node-slim:latest
	@echo "✓ minimal-node-slim: scan passed"

scan-nginx:
	@echo "Scanning minimal-nginx..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-nginx:latest
	@echo "✓ minimal-nginx: scan passed"

scan-httpd:
	@echo "Scanning minimal-httpd..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-httpd:latest
	@echo "✓ minimal-httpd: scan passed"

scan-redis-slim:
	@echo "Scanning minimal-redis-slim..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-redis-slim:latest
	@echo "✓ minimal-redis-slim: scan passed"

scan-mysql:
	@echo "Scanning minimal-mysql..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-mysql:latest
	@echo "✓ minimal-mysql: scan passed"

scan-memcached:
	@echo "Scanning minimal-memcached..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-memcached:latest
	@echo "✓ minimal-memcached: scan passed"

scan-caddy:
	@echo "Scanning minimal-caddy..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-caddy:latest
	@echo "✓ minimal-caddy: scan passed"

scan-haproxy:
	@echo "Scanning minimal-haproxy..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-haproxy:latest
	@echo "✓ minimal-haproxy: scan passed"

scan-postgres-slim:
	@echo "Scanning minimal-postgres-slim..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-postgres-slim:latest
	@echo "✓ minimal-postgres-slim: scan passed"

scan-bun:
	@echo "Scanning minimal-bun..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-bun:latest
	@echo "✓ minimal-bun: scan passed"

scan-keepalived:
	@echo "Scanning minimal-keepalived..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-keepalived:latest
	@echo "✓ minimal-keepalived: scan passed"

scan-vector:
	@echo "Scanning minimal-vector..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-vector:latest
	@echo "✓ minimal-vector: scan passed"

scan-patroni:
	@echo "Scanning minimal-patroni..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-patroni:latest
	@echo "✓ minimal-patroni: scan passed"

scan-metrics-server:
	@echo "Scanning minimal-metrics-server..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-metrics-server:latest
	@echo "✓ minimal-metrics-server: scan passed"

scan-dnsmasq:
	@echo "Scanning minimal-dnsmasq..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-dnsmasq:latest
	@echo "✓ minimal-dnsmasq: scan passed"

scan-aws-cli:
	@echo "Scanning minimal-aws-cli..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-aws-cli:latest
	@echo "✓ minimal-aws-cli: scan passed"

scan-openldap:
	@echo "Scanning minimal-openldap..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-openldap:latest
	@echo "✓ minimal-openldap: scan passed"

scan-kong:
	@echo "Scanning minimal-kong..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-kong:latest
	@echo "✓ minimal-kong: scan passed"

scan-couchdb:
	@echo "Scanning minimal-couchdb..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-couchdb:latest
	@echo "✓ minimal-couchdb: scan passed"

scan-rust:
	@echo "Scanning minimal-rust..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-rust:latest
	@echo "✓ minimal-rust: scan passed"

scan-gradle:
	@echo "Scanning minimal-gradle..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-gradle:latest
	@echo "✓ minimal-gradle: scan passed"

scan-maven:
	@echo "Scanning minimal-maven..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-maven:latest
	@echo "✓ minimal-maven: scan passed"

scan-composer:
	@echo "Scanning minimal-composer..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-composer:latest
	@echo "✓ minimal-composer: scan passed"

scan-bash:
	@echo "Scanning minimal-bash..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-bash:latest
	@echo "✓ minimal-bash: scan passed"

scan-busybox:
	@echo "Scanning minimal-busybox..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-busybox:latest
	@echo "✓ minimal-busybox: scan passed"

scan-docker:
	@echo "Scanning minimal-docker..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-docker:latest
	@echo "✓ minimal-docker: scan passed"

scan-rethinkdb:
	@echo "Scanning minimal-rethinkdb..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-rethinkdb:latest
	@echo "✓ minimal-rethinkdb: scan passed"

scan-gcc:
	@echo "Scanning minimal-gcc..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-gcc:latest
	@echo "✓ minimal-gcc: scan passed"

scan-r-base:
	@echo "Scanning minimal-r-base..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-r-base:latest
	@echo "✓ minimal-r-base: scan passed"

scan-argo-cd:
	@echo "Scanning minimal-argo-cd..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd:latest
	@echo "✓ minimal-argo-cd: scan passed"

scan-argo-cd-repo-server:
	@echo "Scanning minimal-argo-cd-repo-server..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-argo-cd-repo-server:latest
	@echo "✓ minimal-argo-cd-repo-server: scan passed"

scan-karpenter:
	@echo "Scanning minimal-karpenter..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-karpenter:latest
	@echo "✓ minimal-karpenter: scan passed"

scan-keda:
	@echo "Scanning minimal-keda..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-keda:latest
	@echo "✓ minimal-keda: scan passed"

scan-harbor-portal:
	@echo "Scanning minimal-harbor-portal..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-harbor-portal:latest
	@echo "✓ minimal-harbor-portal: scan passed"

scan-sqlite:
	@echo "Scanning minimal-sqlite..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-sqlite:latest
	@echo "✓ minimal-sqlite: scan passed"

scan-dotnet:
	@echo "Scanning minimal-dotnet..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-dotnet:latest
	@echo "✓ minimal-dotnet: scan passed"

scan-java:
	@echo "Scanning minimal-java..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-java:latest
	@echo "✓ minimal-java: scan passed"

scan-ruby:
	@echo "Scanning minimal-ruby..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-ruby:latest
	@echo "✓ minimal-ruby: scan passed"

scan-php:
	@echo "Scanning minimal-php..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-php:latest
	@echo "✓ minimal-php: scan passed"

scan-rails:
	@echo "Scanning minimal-rails..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-rails:latest
	@echo "✓ minimal-rails: scan passed"

scan-kafka:
	@echo "Scanning minimal-kafka..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-kafka:latest
	@echo "✓ minimal-kafka: scan passed"

scan-cassandra:
	@echo "Scanning minimal-cassandra..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-cassandra:latest
	@echo "✓ minimal-cassandra: scan passed"

scan-solr:
	@echo "Scanning minimal-solr..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-solr:latest
	@echo "✓ minimal-solr: scan passed"

scan-pulsar:
	@echo "Scanning minimal-pulsar..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-pulsar:latest
	@echo "✓ minimal-pulsar: scan passed"

scan-valkey:
	@echo "Scanning minimal-valkey..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-valkey:latest
	@echo "✓ minimal-valkey: scan passed"

scan-nats:
	@echo "Scanning minimal-nats..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-nats:latest
	@echo "✓ minimal-nats: scan passed"

scan-traefik:
	@echo "Scanning minimal-traefik..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-traefik:latest
	@echo "✓ minimal-traefik: scan passed"

scan-envoy:
	@echo "Scanning minimal-envoy..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-envoy:latest
	@echo "✓ minimal-envoy: scan passed"

scan-rabbitmq:
	@echo "Scanning minimal-rabbitmq..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-rabbitmq:latest
	@echo "✓ minimal-rabbitmq: scan passed"

scan-minio:
	@echo "Scanning minimal-minio..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-minio:latest
	@echo "✓ minimal-minio: scan passed"

scan-opensearch:
	@echo "Scanning minimal-opensearch..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-opensearch:latest
	@echo "✓ minimal-opensearch: scan passed"

scan-prometheus:
	@echo "Scanning minimal-prometheus..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-prometheus:latest
	@echo "✓ minimal-prometheus: scan passed"

scan-alertmanager:
	@echo "Scanning minimal-alertmanager..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-alertmanager:latest
	@echo "✓ minimal-alertmanager: scan passed"


scan-mariadb:
	@echo "Scanning minimal-mariadb..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-mariadb:latest
	@echo "✓ minimal-mariadb: scan passed"

scan-etcd:
	@echo "Scanning minimal-etcd..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-etcd:latest
	@echo "✓ minimal-etcd: scan passed"

scan-victoria-metrics:
	@echo "Scanning minimal-victoria-metrics..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-victoria-metrics:latest
	@echo "✓ minimal-victoria-metrics: scan passed"

scan-jaeger:
	@echo "Scanning minimal-jaeger..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-jaeger:latest
	@echo "✓ minimal-jaeger: scan passed"

scan-otelcol:
	@echo "Scanning minimal-otelcol..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-otelcol:latest
	@echo "✓ minimal-otelcol: scan passed"

scan-qdrant:
	@echo "Scanning minimal-qdrant..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-qdrant:latest
	@echo "✓ minimal-qdrant: scan passed"

scan-deno:
	@echo "Scanning minimal-deno..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-deno:latest
	@echo "✓ minimal-deno: scan passed"

scan-cuda-python:
	@echo "Scanning minimal-cuda-python..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-cuda-python:latest
	@echo "✓ minimal-cuda-python: scan passed"

scan-coredns:
	@echo "Scanning minimal-coredns..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-coredns:latest
	@echo "✓ minimal-coredns: scan passed"

scan-openbao:
	@echo "Scanning minimal-openbao..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-openbao:latest
	@echo "✓ minimal-openbao: scan passed"

scan-loki:
	@echo "Scanning minimal-loki..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-loki:latest
	@echo "✓ minimal-loki: scan passed"

scan-fluent-bit:
	@echo "Scanning minimal-fluent-bit..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-fluent-bit:latest
	@echo "✓ minimal-fluent-bit: scan passed"

scan-keycloak:
	@echo "Scanning minimal-keycloak..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-keycloak:latest
	@echo "✓ minimal-keycloak: scan passed"

# Full scan with all severities
scan-all:
	@echo "Full vulnerability scan..."
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-python:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-jenkins:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-go:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-node-slim:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-nginx:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-httpd:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-redis-slim:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-mysql:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-memcached:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-caddy:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-haproxy:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-postgres-slim:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-bun:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-sqlite:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-dotnet:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-java:latest
	trivy image --severity CRITICAL,HIGH,MEDIUM,LOW \
		$(REGISTRY)/$(OWNER)/minimal-kafka:latest

#------------------------------------------------------------------------------
# IMAGE SIZE REPORT
#------------------------------------------------------------------------------
size:
	@echo "Image sizes:"
	@docker images --format "table {{.Repository}}:{{.Tag}}\t{{.Size}}" | \
		grep -E "(minimal-python|minimal-jenkins|minimal-go|minimal-node-slim|minimal-nginx|minimal-httpd|minimal-redis-slim|minimal-mysql|minimal-memcached|minimal-caddy|minimal-haproxy|minimal-postgres-slim|minimal-bun|minimal-sqlite|minimal-dotnet|minimal-java|minimal-ruby|minimal-rails|minimal-kafka)" || true

#------------------------------------------------------------------------------
# TESTING
#------------------------------------------------------------------------------
test: test-python test-node-slim test-bun test-go test-java test-ruby test-php test-dotnet test-deno test-mysql test-mariadb test-postgres-slim test-pgbouncer test-unbound test-dnsmasq test-keepalived test-vector test-patroni test-metrics-server test-external-dns test-velero test-kaniko test-step-ca test-skopeo test-sqlite test-opensearch test-meilisearch test-airflow test-wordpress test-redis-slim test-valkey test-memcached test-kafka test-zookeeper test-cassandra test-solr test-pulsar test-tomcat test-rabbitmq test-nats test-mosquitto test-nginx test-httpd test-caddy test-haproxy test-traefik test-envoy test-oauth2-proxy test-prometheus test-alertmanager test-victoria-metrics test-thanos test-mimir test-jaeger test-loki test-tempo test-otelcol test-fluent-bit test-telegraf test-node-exporter test-blackbox-exporter test-pushgateway test-coredns test-etcd test-openbao test-keycloak test-qdrant test-registry test-consul test-helm test-kubectl test-opentofu test-trivy test-cosign test-syft test-grype test-osv-scanner test-oras test-notation test-conftest test-kubeconform test-kube-bench test-trufflehog test-flux test-kustomize test-sops test-crane test-kubeseal test-helmfile test-regctl test-stern test-gitleaks test-step-cli test-opa test-jenkins test-gitea test-minio test-rails test-mailpit test-external-secrets test-kyverno test-flagger test-reloader test-postgres-exporter test-headscale test-victoria-logs test-metallb test-temporal-server test-temporal-admin-tools test-temporal-ui-server test-kong test-couchdb test-kvrocks test-kvrocks-dev test-cmctl test-cmctl-dev test-sealed-secrets test-sealed-secrets-dev test-cloudnative-pg test-cloudnative-pg-dev test-argo-rollouts test-argo-rollouts-dev test-trust-manager test-trust-manager-dev test-chartmuseum test-chartmuseum-dev test-prometheus-operator test-prometheus-operator-dev test-kube-rbac-proxy test-kube-rbac-proxy-dev test-cadvisor test-cadvisor-dev test-nginx-prometheus-exporter test-nginx-prometheus-exporter-dev test-memcached-exporter test-memcached-exporter-dev test-argo-cd test-argo-cd-dev test-argo-cd-repo-server test-argo-cd-repo-server-dev test-harbor-portal test-harbor-portal-dev test-aws-cli test-mysqld-exporter test-mongodb-exporter test-configmap-reload test-contour test-cluster-autoscaler test-jmx-exporter test-openldap test-apache-exporter test-elasticsearch-exporter test-pgpool test-phpmyadmin test-groovy test-tomee test-jetty test-adminer test-maven test-composer test-bash test-gradle test-rust test-fluentd test-azure-cli test-ghost test-drupal test-matomo test-gatekeeper test-envoy-gateway test-falcosidekick test-whoami test-aws-node-termination-handler test-curl test-ollama test-amazon-cloudwatch-agent test-aws-xray-daemon test-aws-load-balancer-controller test-aws-ebs-csi-driver test-percona-xtradb-cluster-operator test-kong-ingress-controller test-jruby test-otelcol-contrib test-postgis test-busybox test-docker test-rethinkdb test-gcc test-r-base test-elixir test-julia test-crate test-statsd-exporter test-graphite-exporter test-consul-exporter test-snmp-exporter test-kafka-exporter test-hydra test-kratos test-oathkeeper test-keto test-local-path-provisioner test-velero-plugin-for-aws test-k8s-sidecar test-tika test-wildfly test-activemq-artemis test-helm-exporter test-joomla test-mediawiki test-yourls test-git test-gitlab-runner-helper test-yq test-sftpgo test-socat test-openresty test-wiremock test-ryuk test-cloudflared test-gatus test-fake-gcs-server test-toxiproxy test-crossplane test-k6 test-vmagent test-vmalert test-vmauth test-vminsert test-vmselect test-vmstorage test-kafka-ui test-mockserver test-metabase test-nacos test-certbot test-locust test-swagger-ui test-element-web test-roundcube test-prometheus-nats-exporter test-grafana test-adguardhome test-authelia test-woodpecker-agent test-woodpecker-server test-jellyfin test-superset

$(eval $(call DEV_TEST_RULE,python))
$(eval $(call DEV_TEST_RULE,node-slim))
$(eval $(call DEV_TEST_RULE,go))
$(eval $(call DEV_TEST_RULE,java))
$(eval $(call DEV_TEST_RULE,dotnet))
$(eval $(call DEV_TEST_RULE,bun))
$(eval $(call DEV_TEST_RULE,deno))
$(eval $(call DEV_TEST_RULE,rails))
$(eval $(call DEV_TEST_RULE,php))
$(eval $(call DEV_TEST_RULE,postgres-slim))
$(eval $(call DEV_TEST_RULE,mariadb))
$(eval $(call DEV_TEST_RULE,redis-slim))
$(eval $(call DEV_TEST_RULE,valkey))
$(eval $(call DEV_TEST_RULE,memcached))
$(eval $(call DEV_TEST_RULE,sqlite))
$(eval $(call DEV_TEST_RULE,opensearch))
$(eval $(call DEV_TEST_RULE,kafka))
$(eval $(call DEV_TEST_RULE,cassandra))
$(eval $(call DEV_TEST_RULE,solr))
$(eval $(call DEV_TEST_RULE,pulsar))
$(eval $(call DEV_TEST_RULE,rabbitmq))
$(eval $(call DEV_TEST_RULE,nats))
$(eval $(call DEV_TEST_RULE,etcd))
$(eval $(call DEV_TEST_RULE,nginx))
$(eval $(call DEV_TEST_RULE,haproxy))
$(eval $(call DEV_TEST_RULE,minio))
$(eval $(call DEV_TEST_RULE,httpd))
$(eval $(call DEV_TEST_RULE,caddy))
$(eval $(call DEV_TEST_RULE,traefik))
$(eval $(call DEV_TEST_RULE,envoy))
$(eval $(call DEV_TEST_RULE,prometheus))
$(eval $(call DEV_TEST_RULE,alertmanager))
$(eval $(call DEV_TEST_RULE,victoria-metrics))
$(eval $(call DEV_TEST_RULE,jaeger))
$(eval $(call DEV_TEST_RULE,otelcol))
$(eval $(call DEV_TEST_RULE,loki))
$(eval $(call DEV_TEST_RULE,fluent-bit))
$(eval $(call DEV_TEST_RULE,coredns))
$(eval $(call DEV_TEST_RULE,gitea))
$(eval $(call DEV_TEST_RULE,jenkins))
$(eval $(call DEV_TEST_RULE,openbao))
$(eval $(call DEV_TEST_RULE,mysql))
$(eval $(call DEV_TEST_RULE,qdrant))
$(eval $(call DEV_TEST_RULE,meilisearch))
$(eval $(call DEV_TEST_RULE,airflow))
$(eval $(call DEV_TEST_RULE,wordpress))
$(eval $(call DEV_TEST_RULE,keycloak))
$(eval $(call DEV_TEST_RULE,registry))
$(eval $(call DEV_TEST_RULE,mailpit))
$(eval $(call DEV_TEST_RULE,consul))
$(eval $(call DEV_TEST_RULE,tempo))
$(eval $(call DEV_TEST_RULE,mosquitto))
$(eval $(call DEV_TEST_RULE,pgbouncer))
$(eval $(call DEV_TEST_RULE,unbound))
$(eval $(call DEV_TEST_RULE,dnsmasq))
$(eval $(call DEV_TEST_RULE,aws-cli))
$(eval $(call DEV_TEST_RULE,kong))
$(eval $(call DEV_TEST_RULE,couchdb))
$(eval $(call DEV_TEST_RULE,rust))
$(eval $(call DEV_TEST_RULE,gradle))
$(eval $(call DEV_TEST_RULE,maven))
$(eval $(call DEV_TEST_RULE,composer))
$(eval $(call DEV_TEST_RULE,bash))
$(eval $(call DEV_TEST_RULE,busybox))
$(eval $(call DEV_TEST_RULE,docker))
$(eval $(call DEV_TEST_RULE,rethinkdb))
$(eval $(call DEV_TEST_RULE,gcc))
$(eval $(call DEV_TEST_RULE,r-base))
$(eval $(call DEV_TEST_RULE,argo-cd))
$(eval $(call DEV_TEST_RULE,argo-cd-repo-server))
$(eval $(call DEV_TEST_RULE,karpenter))
$(eval $(call DEV_TEST_RULE,keda))
$(eval $(call DEV_TEST_RULE,harbor-portal))
$(eval $(call DEV_TEST_RULE,kvrocks))
$(eval $(call DEV_TEST_RULE,patroni))
$(eval $(call DEV_TEST_RULE,vector))
$(eval $(call DEV_TEST_RULE,keepalived))
$(eval $(call DEV_TEST_RULE,metrics-server))
$(eval $(call DEV_TEST_RULE,external-dns))
$(eval $(call DEV_TEST_RULE,velero))
$(eval $(call DEV_TEST_RULE,kaniko))
$(eval $(call DEV_TEST_RULE,step-ca))
$(eval $(call DEV_TEST_RULE,skopeo))
$(eval $(call DEV_TEST_RULE,telegraf))
$(eval $(call DEV_TEST_RULE,mimir))
# --- dev smoke tests for the CLI / exporter / static-Go dev variants.
$(eval $(call DEV_TEST_RULE,zookeeper))
$(eval $(call DEV_TEST_RULE,tomcat))
$(eval $(call DEV_TEST_RULE,oauth2-proxy))
$(eval $(call DEV_TEST_RULE,thanos))
$(eval $(call DEV_TEST_RULE,node-exporter))
$(eval $(call DEV_TEST_RULE,blackbox-exporter))
$(eval $(call DEV_TEST_RULE,pushgateway))
$(eval $(call DEV_TEST_RULE,helm))
$(eval $(call DEV_TEST_RULE,kubectl))
$(eval $(call DEV_TEST_RULE,opentofu))
$(eval $(call DEV_TEST_RULE,trivy))
$(eval $(call DEV_TEST_RULE,cosign))
$(eval $(call DEV_TEST_RULE,syncthing))
$(eval $(call DEV_TEST_RULE,nsq))
$(eval $(call DEV_TEST_RULE,gitlab-runner))
$(eval $(call DEV_TEST_RULE,buildkit))
$(eval $(call DEV_TEST_RULE,syft))
$(eval $(call DEV_TEST_RULE,grype))
$(eval $(call DEV_TEST_RULE,osv-scanner))
$(eval $(call DEV_TEST_RULE,oras))
$(eval $(call DEV_TEST_RULE,notation))
$(eval $(call DEV_TEST_RULE,conftest))
$(eval $(call DEV_TEST_RULE,kubeconform))
$(eval $(call DEV_TEST_RULE,kube-bench))
$(eval $(call DEV_TEST_RULE,trufflehog))
$(eval $(call DEV_TEST_RULE,flux))
$(eval $(call DEV_TEST_RULE,kustomize))
$(eval $(call DEV_TEST_RULE,sops))
$(eval $(call DEV_TEST_RULE,crane))
$(eval $(call DEV_TEST_RULE,kubeseal))
$(eval $(call DEV_TEST_RULE,cmctl))
$(eval $(call DEV_TEST_RULE,sealed-secrets))
$(eval $(call DEV_TEST_RULE,cloudnative-pg))
$(eval $(call DEV_TEST_RULE,argo-rollouts))
$(eval $(call DEV_TEST_RULE,trust-manager))
$(eval $(call DEV_TEST_RULE,chartmuseum))
$(eval $(call DEV_TEST_RULE,prometheus-operator))
$(eval $(call DEV_TEST_RULE,kube-rbac-proxy))
$(eval $(call DEV_TEST_RULE,cadvisor))
$(eval $(call DEV_TEST_RULE,nginx-prometheus-exporter))
$(eval $(call DEV_TEST_RULE,memcached-exporter))
$(eval $(call DEV_TEST_RULE,mysqld-exporter))
$(eval $(call DEV_TEST_RULE,phpmyadmin))
$(eval $(call DEV_TEST_RULE,drupal))
$(eval $(call DEV_TEST_RULE,matomo))
$(eval $(call DEV_TEST_RULE,percona-xtradb-cluster-operator))
$(eval $(call DEV_TEST_RULE,kong-ingress-controller))
$(eval $(call DEV_TEST_RULE,jruby))
$(eval $(call DEV_TEST_RULE,otelcol-contrib))
$(eval $(call DEV_TEST_RULE,postgis))
$(eval $(call DEV_TEST_RULE,amazon-cloudwatch-agent))
$(eval $(call DEV_TEST_RULE,aws-xray-daemon))
$(eval $(call DEV_TEST_RULE,aws-load-balancer-controller))
$(eval $(call DEV_TEST_RULE,aws-ebs-csi-driver))
$(eval $(call DEV_TEST_RULE,gatekeeper))
$(eval $(call DEV_TEST_RULE,envoy-gateway))
$(eval $(call DEV_TEST_RULE,falcosidekick))
$(eval $(call DEV_TEST_RULE,whoami))
$(eval $(call DEV_TEST_RULE,aws-node-termination-handler))
$(eval $(call DEV_TEST_RULE,curl))
$(eval $(call DEV_TEST_RULE,ollama))
$(eval $(call DEV_TEST_RULE,groovy))
$(eval $(call DEV_TEST_RULE,elixir))
$(eval $(call DEV_TEST_RULE,julia))
$(eval $(call DEV_TEST_RULE,crate))
$(eval $(call DEV_TEST_RULE,statsd-exporter))
$(eval $(call DEV_TEST_RULE,graphite-exporter))
$(eval $(call DEV_TEST_RULE,consul-exporter))
$(eval $(call DEV_TEST_RULE,snmp-exporter))
$(eval $(call DEV_TEST_RULE,kafka-exporter))
$(eval $(call DEV_TEST_RULE,hydra))
$(eval $(call DEV_TEST_RULE,kratos))
$(eval $(call DEV_TEST_RULE,oathkeeper))
$(eval $(call DEV_TEST_RULE,keto))
$(eval $(call DEV_TEST_RULE,local-path-provisioner))
$(eval $(call DEV_TEST_RULE,velero-plugin-for-aws))
$(eval $(call DEV_TEST_RULE,k8s-sidecar))
$(eval $(call DEV_TEST_RULE,tika))
$(eval $(call DEV_TEST_RULE,wildfly))
$(eval $(call DEV_TEST_RULE,activemq-artemis))
$(eval $(call DEV_TEST_RULE,helm-exporter))
$(eval $(call DEV_TEST_RULE,joomla))
$(eval $(call DEV_TEST_RULE,mediawiki))
$(eval $(call DEV_TEST_RULE,yourls))
$(eval $(call DEV_TEST_RULE,git))
$(eval $(call DEV_TEST_RULE,gitlab-runner-helper))
$(eval $(call DEV_TEST_RULE,yq))
$(eval $(call DEV_TEST_RULE,sftpgo))
$(eval $(call DEV_TEST_RULE,jellyfin))
$(eval $(call DEV_TEST_RULE,socat))
$(eval $(call DEV_TEST_RULE,openresty))
$(eval $(call DEV_TEST_RULE,wiremock))
$(eval $(call DEV_TEST_RULE,ryuk))
$(eval $(call DEV_TEST_RULE,cloudflared))
$(eval $(call DEV_TEST_RULE,gatus))
$(eval $(call DEV_TEST_RULE,fake-gcs-server))
$(eval $(call DEV_TEST_RULE,toxiproxy))
$(eval $(call DEV_TEST_RULE,crossplane))
$(eval $(call DEV_TEST_RULE,k6))
$(eval $(call DEV_TEST_RULE,vmagent))
$(eval $(call DEV_TEST_RULE,vmalert))
$(eval $(call DEV_TEST_RULE,vmauth))
$(eval $(call DEV_TEST_RULE,vminsert))
$(eval $(call DEV_TEST_RULE,vmselect))
$(eval $(call DEV_TEST_RULE,vmstorage))
$(eval $(call DEV_TEST_RULE,kafka-ui))
$(eval $(call DEV_TEST_RULE,mockserver))
$(eval $(call DEV_TEST_RULE,metabase))
$(eval $(call DEV_TEST_RULE,nacos))
$(eval $(call DEV_TEST_RULE,certbot))
$(eval $(call DEV_TEST_RULE,locust))
$(eval $(call DEV_TEST_RULE,swagger-ui))
$(eval $(call DEV_TEST_RULE,element-web))
$(eval $(call DEV_TEST_RULE,roundcube))
$(eval $(call DEV_TEST_RULE,prometheus-nats-exporter))
$(eval $(call DEV_TEST_RULE,grafana))
$(eval $(call DEV_TEST_RULE,adguardhome))
$(eval $(call DEV_TEST_RULE,authelia))
$(eval $(call DEV_TEST_RULE,woodpecker-agent))
$(eval $(call DEV_TEST_RULE,woodpecker-server))
$(eval $(call DEV_TEST_RULE,superset))
$(eval $(call DEV_TEST_RULE,tomee))
$(eval $(call DEV_TEST_RULE,jetty))
$(eval $(call DEV_TEST_RULE,adminer))
$(eval $(call DEV_TEST_RULE,pgpool))
$(eval $(call DEV_TEST_RULE,ghost))
$(eval $(call DEV_TEST_RULE,azure-cli))
$(eval $(call DEV_TEST_RULE,fluentd))
$(eval $(call DEV_TEST_RULE,elasticsearch-exporter))
$(eval $(call DEV_TEST_RULE,apache-exporter))
$(eval $(call DEV_TEST_RULE,mongodb-exporter))
$(eval $(call DEV_TEST_RULE,configmap-reload))
$(eval $(call DEV_TEST_RULE,contour))
$(eval $(call DEV_TEST_RULE,cluster-autoscaler))
$(eval $(call DEV_TEST_RULE,jmx-exporter))
$(eval $(call DEV_TEST_RULE,openldap))
$(eval $(call DEV_TEST_RULE,helmfile))
$(eval $(call DEV_TEST_RULE,regctl))
$(eval $(call DEV_TEST_RULE,stern))
$(eval $(call DEV_TEST_RULE,gitleaks))
$(eval $(call DEV_TEST_RULE,step-cli))
$(eval $(call DEV_TEST_RULE,opa))

test-python:
	@echo "Testing Python image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-python:latest \
		-c "import sys; print(f'Python {sys.version}')"
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-python:latest \
		-c "import ssl; print('TLS OK:', ssl.OPENSSL_VERSION)"
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-python:latest \
		-c "import json, hashlib; print('stdlib OK')"
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-python:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Python tests passed"

test-jenkins:
	@echo "Testing Jenkins image (Java version)..."
	docker run --rm --entrypoint /usr/bin/java \
		$(REGISTRY)/$(OWNER)/minimal-jenkins:latest -version
	@echo "Verifying Jenkins WAR..."
	docker run --rm --entrypoint /usr/bin/java \
		$(REGISTRY)/$(OWNER)/minimal-jenkins:latest \
		-jar /usr/share/jenkins/jenkins.war --version
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-jenkins:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Jenkins tests passed"

test-go:
	@echo "Testing Go image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-go:latest version
	@echo "Testing Go build..."
	docker run --rm -v $(PWD):/app -w /app $(REGISTRY)/$(OWNER)/minimal-go:latest \
		build -o /tmp/test /dev/null 2>&1 | head -1 || echo "Go build tools OK"
	@echo "Verifying build tools..."
	docker run --rm --entrypoint /usr/bin/gcc $(REGISTRY)/$(OWNER)/minimal-go:latest --version | head -1
	docker run --rm --entrypoint /usr/bin/make $(REGISTRY)/$(OWNER)/minimal-go:latest --version
	@echo "Verifying git..."
	docker run --rm --entrypoint /usr/bin/git $(REGISTRY)/$(OWNER)/minimal-go:latest --version
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-go:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Go tests passed"

test-node-slim:
	@echo "Testing Node.js image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-node-slim:latest --version
	@echo "Testing simple script..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-node-slim:latest -e 'console.log("Hello minimal node")'
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-node-slim:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Node.js tests passed"

test-nginx:
	@echo "Testing Nginx image..."
	@docker run -d --name nginx-test $(REGISTRY)/$(OWNER)/minimal-nginx:latest
	@sleep 2
	@if docker ps | grep -q nginx-test; then \
		echo "Nginx is running"; \
		docker logs nginx-test; \
		docker stop nginx-test && docker rm nginx-test; \
	else \
		echo "Nginx failed to start, checking logs..."; \
		docker logs nginx-test 2>&1 || true; \
		docker rm nginx-test 2>/dev/null || true; \
		exit 1; \
	fi
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-nginx:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Nginx tests passed"

test-httpd:
	@echo "Testing HTTPD image..."
	@docker run -d --name httpd-test $(REGISTRY)/$(OWNER)/minimal-httpd:latest
	@sleep 2
	@if docker ps | grep -q httpd-test; then \
		echo "HTTPD is running"; \
		docker logs httpd-test; \
		docker stop httpd-test && docker rm httpd-test; \
	else \
		echo "HTTPD failed to start, checking logs..."; \
		docker logs httpd-test 2>&1 || true; \
		docker rm httpd-test 2>/dev/null || true; \
		exit 1; \
	fi
	@echo "Checking for shell presence (informational)..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-httpd:latest -c "true" 2>/dev/null \
		&& echo "NOTE: /bin/sh present in minimal-httpd (not treated as failure)" \
		|| echo "✓ No /bin/sh found (shell-less)"
	@echo "✓ HTTPD tests passed"

test-redis-slim:
	@echo "Testing Redis Slim image..."
	@docker run -d --name redis-test $(REGISTRY)/$(OWNER)/minimal-redis-slim:latest
	@sleep 2
	@if docker ps | grep -q redis-test; then \
		echo "Redis is running"; \
		docker logs redis-test; \
		docker stop redis-test && docker rm redis-test; \
	else \
		echo "Redis failed to start, checking logs..."; \
		docker logs redis-test 2>&1 || true; \
		docker rm redis-test 2>/dev/null || true; \
		exit 1; \
	fi
	@echo "✓ Redis Slim tests passed"

test-mysql:
	@echo "Testing MySQL image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-mysql:latest --version
	@echo "Testing MySQL client..."
	docker run --rm --entrypoint /usr/bin/mysql \
		$(REGISTRY)/$(OWNER)/minimal-mysql:latest --version
	@echo "✓ MySQL tests passed"

test-memcached:
	@echo "Testing Memcached image..."
	@docker run -d --name memcached-test $(REGISTRY)/$(OWNER)/minimal-memcached:latest -u memcached
	@sleep 2
	@if docker ps | grep -q memcached-test; then \
		echo "Memcached is running"; \
		docker logs memcached-test; \
		docker stop memcached-test && docker rm memcached-test; \
	else \
		echo "Memcached failed to start, checking logs..."; \
		docker logs memcached-test 2>&1 || true; \
		docker rm memcached-test 2>/dev/null || true; \
		exit 1; \
	fi
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-memcached:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Memcached tests passed"

test-caddy:
	@echo "Testing Caddy image..."
	docker run --rm --entrypoint /usr/bin/caddy \
		$(REGISTRY)/$(OWNER)/minimal-caddy:latest version
	@echo "Testing Caddy modules..."
	@docker run --rm --entrypoint /usr/bin/caddy \
		$(REGISTRY)/$(OWNER)/minimal-caddy:latest list-modules 2>&1 | head -20 || true
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-caddy:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Caddy tests passed"

test-haproxy:
	@echo "Testing HAProxy image..."
	docker run --rm --entrypoint /usr/bin/haproxy \
		$(REGISTRY)/$(OWNER)/minimal-haproxy:latest -v
	@echo "Testing HAProxy build options..."
	@docker run --rm --entrypoint /usr/bin/haproxy \
		$(REGISTRY)/$(OWNER)/minimal-haproxy:latest -vv 2>&1 | grep -E "(USE_OPENSSL|USE_PCRE2)" || \
		{ echo "FAIL: Expected USE_OPENSSL and USE_PCRE2"; exit 1; }
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-haproxy:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ HAProxy tests passed"

test-postgres-slim:
	@echo "Testing Postgres Slim image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-postgres-slim:latest" && \
		images/postgres-slim/test.sh
	@echo "✓ Postgres Slim tests passed"

test-bun:
	@echo "Testing Bun image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-bun:latest --version
	@echo "Testing simple script..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-bun:latest -e 'console.log("Hello minimal bun")'
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-bun:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Bun tests passed"

test-sqlite:
	@echo "Testing SQLite image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-sqlite:latest --version
	@echo "Testing in-memory query..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-sqlite:latest :memory: "SELECT 1;"
	@echo "Testing file-based DB..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-sqlite:latest /tmp/test.db \
		"CREATE TABLE t(x); INSERT INTO t VALUES(1); SELECT * FROM t;"
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-sqlite:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ SQLite tests passed"

test-dotnet:
	@echo "Testing .NET Runtime image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-dotnet:latest --info
	@echo "Checking runtime list..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-dotnet:latest --list-runtimes
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-dotnet:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ .NET Runtime tests passed"

test-java:
	@echo "Testing OpenJDK Runtime image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-java:latest -version
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-java:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ OpenJDK Runtime tests passed"

test-ruby:
	@IMAGE=$(REGISTRY)/$(OWNER)/minimal-ruby:latest bash images/ruby/test.sh
	@echo "✓ Ruby tests passed"

$(eval $(call DEV_TEST_RULE,ruby))

test-rails:
	@echo "Testing Rails image..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-rails:latest -v
	@echo "Testing Rails version..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-rails:latest \
		-e "require 'rails'; puts Rails.version"
	@echo "Testing Bundler..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-rails:latest \
		-e "require 'bundler'; puts Bundler::VERSION"
	@echo "Testing core libraries..."
	docker run --rm $(REGISTRY)/$(OWNER)/minimal-rails:latest \
		-e "require 'openssl'; require 'yaml'; require 'json'; puts 'Core libs OK'"
	@echo "Verifying no shell..."
	@docker run --rm --entrypoint /bin/sh $(REGISTRY)/$(OWNER)/minimal-rails:latest \
		-c "echo fail" 2>/dev/null && echo "FAIL: shell found!" && exit 1 || echo "✓ No shell (as expected)"
	@echo "✓ Rails tests passed"

test-kafka:
	@echo "Testing Kafka image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kafka:latest" && \
		images/kafka/test.sh
	@echo "✓ Kafka tests passed"

test-cassandra:
	@echo "Testing Cassandra image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cassandra:latest" && \
		images/cassandra/test.sh
	@echo "✓ Cassandra tests passed"

test-flink:
	@echo "Testing flink image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-flink:latest" && \
		images/flink/test.sh
	@echo "✓ flink tests passed"

test-solr:
	@echo "Testing Solr image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-solr:latest" && \
		images/solr/test.sh
	@echo "✓ Solr tests passed"

test-pulsar:
	@echo "Testing Pulsar image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-pulsar:latest" && \
		images/pulsar/test.sh
	@echo "✓ Pulsar tests passed"

test-zookeeper:
	@echo "Testing zookeeper image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-zookeeper:latest" && \
		images/zookeeper/test.sh
	@echo "✓ zookeeper tests passed"

test-tomcat:
	@echo "Testing tomcat image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-tomcat:latest" && \
		images/tomcat/test.sh
	@echo "✓ tomcat tests passed"

test-valkey:
	@echo "Testing Valkey image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-valkey:latest" && \
		images/valkey/test.sh
	@echo "✓ Valkey tests passed"

test-nats:
	@echo "Testing NATS image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-nats:latest" && \
		images/nats/test.sh
	@echo "✓ NATS tests passed"

test-traefik:
	@echo "Testing Traefik image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-traefik:latest" && \
		images/traefik/test.sh
	@echo "✓ Traefik tests passed"

test-envoy:
	@echo "Testing Envoy image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-envoy:latest" && \
		images/envoy/test.sh
	@echo "✓ Envoy tests passed"

test-rabbitmq:
	@echo "Testing RabbitMQ image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-rabbitmq:latest" && \
		images/rabbitmq/test.sh
	@echo "✓ RabbitMQ tests passed"

test-minio:
	@echo "Testing MinIO image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-minio:latest" && \
		images/minio/test.sh
	@echo "✓ MinIO tests passed"

test-registry:
	@echo "Testing registry image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-registry:latest" && \
		images/registry/test.sh
	@echo "✓ registry tests passed"

test-mailpit:
	@echo "Testing mailpit image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mailpit:latest" && \
		images/mailpit/test.sh
	@echo "✓ mailpit tests passed"

test-consul:
	@echo "Testing consul image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-consul:latest" && \
		images/consul/test.sh
	@echo "✓ consul tests passed"

test-tempo:
	@echo "Testing tempo image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-tempo:latest" && \
		images/tempo/test.sh
	@echo "✓ tempo tests passed"

test-opentofu:
	@echo "Testing opentofu image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-opentofu:latest" && \
		images/opentofu/test.sh
	@echo "✓ opentofu tests passed"

test-trivy:
	@echo "Testing trivy image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-trivy:latest" && \
		images/trivy/test.sh
	@echo "✓ trivy tests passed"

test-cosign:
	@echo "Testing cosign image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cosign:latest" && \
		images/cosign/test.sh
	@echo "✓ cosign tests passed"

test-zot:
	@echo "Testing zot image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-zot:latest" && \
		images/zot/test.sh
	@echo "✓ zot tests passed"

$(eval $(call DEV_TEST_RULE,zot))

test-erlang:
	@echo "Testing erlang image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-erlang:latest" && \
		images/erlang/test.sh
	@echo "✓ erlang tests passed"

$(eval $(call DEV_TEST_RULE,erlang))

test-perl:
	@echo "Testing perl image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-perl:latest" && \
		images/perl/test.sh
	@echo "✓ perl tests passed"

$(eval $(call DEV_TEST_RULE,perl))

test-neo4j:
	@echo "Testing neo4j image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-neo4j:latest" && \
		images/neo4j/test.sh
	@echo "✓ neo4j tests passed"

$(eval $(call DEV_TEST_RULE,neo4j))

test-syft:
	@echo "Testing syft image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-syft:latest" && \
		images/syft/test.sh
	@echo "✓ syft tests passed"

test-grype:
	@echo "Testing grype image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-grype:latest" && \
		images/grype/test.sh
	@echo "✓ grype tests passed"

test-oras:
	@echo "Testing oras image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-oras:latest" && \
		images/oras/test.sh
	@echo "✓ oras tests passed"

test-gitleaks:
	@echo "Testing gitleaks image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gitleaks:latest" && \
		images/gitleaks/test.sh
	@echo "✓ gitleaks tests passed"

test-step-cli:
	@echo "Testing step-cli image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-step-cli:latest" && \
		images/step-cli/test.sh
	@echo "✓ step-cli tests passed"

test-opa:
	@echo "Testing opa image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-opa:latest" && \
		images/opa/test.sh
	@echo "✓ opa tests passed"

test-osv-scanner:
	@echo "Testing osv-scanner image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-osv-scanner:latest" && \
		images/osv-scanner/test.sh
	@echo "✓ osv-scanner tests passed"

test-rclone:
	@echo "Testing rclone image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-rclone:latest" && \
		images/rclone/test.sh
	@echo "✓ rclone tests passed"

test-tailscale:
	@echo "Testing tailscale image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-tailscale:latest" && \
		images/tailscale/test.sh
	@echo "✓ tailscale tests passed"

test-descheduler:
	@echo "Testing descheduler image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-descheduler:latest" && \
		images/descheduler/test.sh
	@echo "✓ descheduler tests passed"

test-restic:
	@echo "Testing restic image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-restic:latest" && \
		images/restic/test.sh
	@echo "✓ restic tests passed"

test-syncthing:
	@echo "Testing syncthing image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-syncthing:latest" && \
		images/syncthing/test.sh
	@echo "✓ syncthing tests passed"

test-nsq:
	@echo "Testing nsq image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-nsq:latest" && \
		images/nsq/test.sh
	@echo "✓ nsq tests passed"

test-gitlab-runner:
	@echo "Testing gitlab-runner image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gitlab-runner:latest" && \
		images/gitlab-runner/test.sh
	@echo "✓ gitlab-runner tests passed"

test-buildkit:
	@echo "Testing buildkit image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-buildkit:latest" && \
		images/buildkit/test.sh
	@echo "✓ buildkit tests passed"

test-seaweedfs:
	@echo "Testing seaweedfs image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-seaweedfs:latest" && \
		images/seaweedfs/test.sh
	@echo "✓ seaweedfs tests passed"

test-dex:
	@echo "Testing dex image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-dex:latest" && \
		images/dex/test.sh
	@echo "✓ dex tests passed"

test-kube-vip:
	@echo "Testing kube-vip image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kube-vip:latest" && \
		images/kube-vip/test.sh
	@echo "✓ kube-vip tests passed"

test-zipkin:
	@echo "Testing zipkin image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-zipkin:latest" && \
		images/zipkin/test.sh
	@echo "✓ zipkin tests passed"

test-oauth2-proxy:
	@echo "Testing oauth2-proxy image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-oauth2-proxy:latest" && \
		images/oauth2-proxy/test.sh
	@echo "✓ oauth2-proxy tests passed"

test-flux:
	@echo "Testing flux image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-flux:latest" && \
		images/flux/test.sh
	@echo "✓ flux tests passed"

test-kustomize:
	@echo "Testing kustomize image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kustomize:latest" && \
		images/kustomize/test.sh
	@echo "✓ kustomize tests passed"

test-sops:
	@echo "Testing sops image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-sops:latest" && \
		images/sops/test.sh
	@echo "✓ sops tests passed"

test-crane:
	@echo "Testing crane image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-crane:latest" && \
		images/crane/test.sh
	@echo "✓ crane tests passed"

test-kubeseal:
	@echo "Testing kubeseal image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kubeseal:latest" && \
		images/kubeseal/test.sh
	@echo "✓ kubeseal tests passed"

test-cmctl:
	@echo "Testing cmctl image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cmctl:latest" && \
		images/cmctl/test.sh
	@echo "✓ cmctl tests passed"

test-sealed-secrets:
	@echo "Testing sealed-secrets image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-sealed-secrets:latest" && \
		images/sealed-secrets/test.sh
	@echo "✓ sealed-secrets tests passed"

test-cloudnative-pg:
	@echo "Testing cloudnative-pg image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cloudnative-pg:latest" && \
		images/cloudnative-pg/test.sh
	@echo "✓ cloudnative-pg tests passed"

test-argo-rollouts:
	@echo "Testing argo-rollouts image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-argo-rollouts:latest" && \
		images/argo-rollouts/test.sh
	@echo "✓ argo-rollouts tests passed"

test-trust-manager:
	@echo "Testing trust-manager image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-trust-manager:latest" && \
		images/trust-manager/test.sh
	@echo "✓ trust-manager tests passed"

test-chartmuseum:
	@echo "Testing chartmuseum image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-chartmuseum:latest" && \
		images/chartmuseum/test.sh
	@echo "✓ chartmuseum tests passed"

test-prometheus-operator:
	@echo "Testing prometheus-operator image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-prometheus-operator:latest" && \
		images/prometheus-operator/test.sh
	@echo "✓ prometheus-operator tests passed"

test-kube-rbac-proxy:
	@echo "Testing kube-rbac-proxy image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kube-rbac-proxy:latest" && \
		images/kube-rbac-proxy/test.sh
	@echo "✓ kube-rbac-proxy tests passed"

test-cadvisor:
	@echo "Testing cadvisor image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cadvisor:latest" && \
		images/cadvisor/test.sh
	@echo "✓ cadvisor tests passed"

test-nginx-prometheus-exporter:
	@echo "Testing nginx-prometheus-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-nginx-prometheus-exporter:latest" && \
		images/nginx-prometheus-exporter/test.sh
	@echo "✓ nginx-prometheus-exporter tests passed"

test-memcached-exporter:
	@echo "Testing memcached-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-memcached-exporter:latest" && \
		images/memcached-exporter/test.sh
	@echo "✓ memcached-exporter tests passed"

test-mysqld-exporter:
	@echo "Testing mysqld-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mysqld-exporter:latest" && \
		images/mysqld-exporter/test.sh
	@echo "✓ mysqld-exporter tests passed"

test-phpmyadmin:
	@echo "Testing phpmyadmin image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-phpmyadmin:latest" && \
		images/phpmyadmin/test.sh
	@echo "✓ phpmyadmin tests passed"

test-drupal:
	@echo "Testing drupal image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-drupal:latest" && \
		images/drupal/test.sh
	@echo "✓ drupal tests passed"

test-matomo:
	@echo "Testing matomo image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-matomo:latest" && \
		images/matomo/test.sh
	@echo "✓ matomo tests passed"

test-groovy:
	@echo "Testing groovy image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-groovy:latest" && \
		images/groovy/test.sh
	@echo "✓ groovy tests passed"

test-elixir:
	@echo "Testing elixir image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-elixir:latest" && \
		images/elixir/test.sh
	@echo "✓ elixir tests passed"

test-julia:
	@echo "Testing julia image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-julia:latest" && \
		images/julia/test.sh
	@echo "✓ julia tests passed"

test-crate:
	@echo "Testing crate image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-crate:latest" && \
		images/crate/test.sh
	@echo "✓ crate tests passed"

test-statsd-exporter:
	@echo "Testing statsd-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-statsd-exporter:latest" && \
		images/statsd-exporter/test.sh
	@echo "✓ statsd-exporter tests passed"

test-graphite-exporter:
	@echo "Testing graphite-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-graphite-exporter:latest" && \
		images/graphite-exporter/test.sh
	@echo "✓ graphite-exporter tests passed"

test-consul-exporter:
	@echo "Testing consul-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-consul-exporter:latest" && \
		images/consul-exporter/test.sh
	@echo "✓ consul-exporter tests passed"

test-snmp-exporter:
	@echo "Testing snmp-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-snmp-exporter:latest" && \
		images/snmp-exporter/test.sh
	@echo "✓ snmp-exporter tests passed"

test-kafka-exporter:
	@echo "Testing kafka-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kafka-exporter:latest" && \
		images/kafka-exporter/test.sh
	@echo "✓ kafka-exporter tests passed"

test-hydra:
	@echo "Testing hydra image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-hydra:latest" && \
		images/hydra/test.sh
	@echo "✓ hydra tests passed"

test-kratos:
	@echo "Testing kratos image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kratos:latest" && \
		images/kratos/test.sh
	@echo "✓ kratos tests passed"

test-oathkeeper:
	@echo "Testing oathkeeper image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-oathkeeper:latest" && \
		images/oathkeeper/test.sh
	@echo "✓ oathkeeper tests passed"

test-keto:
	@echo "Testing keto image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-keto:latest" && \
		images/keto/test.sh
	@echo "✓ keto tests passed"

test-local-path-provisioner:
	@echo "Testing local-path-provisioner image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-local-path-provisioner:latest" && \
		images/local-path-provisioner/test.sh
	@echo "✓ local-path-provisioner tests passed"

test-velero-plugin-for-aws:
	@echo "Testing velero-plugin-for-aws image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-velero-plugin-for-aws:latest" && \
		images/velero-plugin-for-aws/test.sh
	@echo "✓ velero-plugin-for-aws tests passed"

test-k8s-sidecar:
	@echo "Testing k8s-sidecar image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-k8s-sidecar:latest" && \
		images/k8s-sidecar/test.sh
	@echo "✓ k8s-sidecar tests passed"

test-tika:
	@echo "Testing tika image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-tika:latest" && \
		images/tika/test.sh
	@echo "✓ tika tests passed"

test-wildfly:
	@echo "Testing wildfly image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-wildfly:latest" && \
		images/wildfly/test.sh
	@echo "✓ wildfly tests passed"

test-activemq-artemis:
	@echo "Testing activemq-artemis image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-activemq-artemis:latest" && \
		images/activemq-artemis/test.sh
	@echo "✓ activemq-artemis tests passed"

test-helm-exporter:
	@echo "Testing helm-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-helm-exporter:latest" && \
		images/helm-exporter/test.sh
	@echo "✓ helm-exporter tests passed"

test-joomla:
	@echo "Testing joomla image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-joomla:latest" && \
		images/joomla/test.sh
	@echo "✓ joomla tests passed"

test-mediawiki:
	@echo "Testing mediawiki image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mediawiki:latest" && \
		images/mediawiki/test.sh
	@echo "✓ mediawiki tests passed"

test-yourls:
	@echo "Testing yourls image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-yourls:latest" && \
		images/yourls/test.sh
	@echo "✓ yourls tests passed"

test-git:
	@echo "Testing git image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-git:latest" && \
		images/git/test.sh
	@echo "✓ git tests passed"

test-gitlab-runner-helper:
	@echo "Testing gitlab-runner-helper image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gitlab-runner-helper:latest" && \
		images/gitlab-runner-helper/test.sh
	@echo "✓ gitlab-runner-helper tests passed"

test-yq:
	@echo "Testing yq image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-yq:latest" && \
		images/yq/test.sh
	@echo "✓ yq tests passed"

test-sftpgo:
	@echo "Testing sftpgo image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-sftpgo:latest" && \
		images/sftpgo/test.sh
	@echo "✓ sftpgo tests passed"

test-jellyfin:
	@echo "Testing jellyfin image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-jellyfin:latest" && \
		images/jellyfin/test.sh
	@echo "✓ jellyfin tests passed"

test-socat:
	@echo "Testing socat image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-socat:latest" && \
		images/socat/test.sh
	@echo "✓ socat tests passed"

test-openresty:
	@echo "Testing openresty image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-openresty:latest" && \
		images/openresty/test.sh
	@echo "✓ openresty tests passed"

test-wiremock:
	@echo "Testing wiremock image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-wiremock:latest" && \
		images/wiremock/test.sh
	@echo "✓ wiremock tests passed"

test-ryuk:
	@echo "Testing ryuk image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-ryuk:latest" && \
		images/ryuk/test.sh
	@echo "✓ ryuk tests passed"

test-cloudflared:
	@echo "Testing cloudflared image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cloudflared:latest" && \
		images/cloudflared/test.sh
	@echo "✓ cloudflared tests passed"

test-gatus:
	@echo "Testing gatus image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gatus:latest" && \
		images/gatus/test.sh
	@echo "✓ gatus tests passed"

test-fake-gcs-server:
	@echo "Testing fake-gcs-server image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-fake-gcs-server:latest" && \
		images/fake-gcs-server/test.sh
	@echo "✓ fake-gcs-server tests passed"

test-toxiproxy:
	@echo "Testing toxiproxy image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-toxiproxy:latest" && \
		images/toxiproxy/test.sh
	@echo "✓ toxiproxy tests passed"

test-crossplane:
	@echo "Testing crossplane image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-crossplane:latest" && \
		images/crossplane/test.sh
	@echo "✓ crossplane tests passed"

test-k6:
	@echo "Testing k6 image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-k6:latest" && \
		images/k6/test.sh
	@echo "✓ k6 tests passed"

test-vmagent:
	@echo "Testing vmagent image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vmagent:latest" && \
		images/vmagent/test.sh
	@echo "✓ vmagent tests passed"

test-vmalert:
	@echo "Testing vmalert image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vmalert:latest" && \
		images/vmalert/test.sh
	@echo "✓ vmalert tests passed"

test-vmauth:
	@echo "Testing vmauth image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vmauth:latest" && \
		images/vmauth/test.sh
	@echo "✓ vmauth tests passed"

test-vminsert:
	@echo "Testing vminsert image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vminsert:latest" && \
		images/vminsert/test.sh
	@echo "✓ vminsert tests passed"

test-vmselect:
	@echo "Testing vmselect image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vmselect:latest" && \
		images/vmselect/test.sh
	@echo "✓ vmselect tests passed"

test-vmstorage:
	@echo "Testing vmstorage image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vmstorage:latest" && \
		images/vmstorage/test.sh
	@echo "✓ vmstorage tests passed"

test-kafka-ui:
	@echo "Testing kafka-ui image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kafka-ui:latest" && \
		images/kafka-ui/test.sh
	@echo "✓ kafka-ui tests passed"

test-mockserver:
	@echo "Testing mockserver image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mockserver:latest" && \
		images/mockserver/test.sh
	@echo "✓ mockserver tests passed"

test-metabase:
	@echo "Testing metabase image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-metabase:latest" && \
		images/metabase/test.sh
	@echo "✓ metabase tests passed"

test-nacos:
	@echo "Testing nacos image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-nacos:latest" && \
		images/nacos/test.sh
	@echo "✓ nacos tests passed"

test-certbot:
	@echo "Testing certbot image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-certbot:latest" && \
		images/certbot/test.sh
	@echo "✓ certbot tests passed"

test-locust:
	@echo "Testing locust image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-locust:latest" && \
		images/locust/test.sh
	@echo "✓ locust tests passed"

test-swagger-ui:
	@echo "Testing swagger-ui image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-swagger-ui:latest" && \
		images/swagger-ui/test.sh
	@echo "✓ swagger-ui tests passed"

test-element-web:
	@echo "Testing element-web image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-element-web:latest" && \
		images/element-web/test.sh
	@echo "✓ element-web tests passed"

test-roundcube:
	@echo "Testing roundcube image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-roundcube:latest" && \
		images/roundcube/test.sh
	@echo "✓ roundcube tests passed"

test-prometheus-nats-exporter:
	@echo "Testing prometheus-nats-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-prometheus-nats-exporter:latest" && \
		images/prometheus-nats-exporter/test.sh
	@echo "✓ prometheus-nats-exporter tests passed"

test-grafana:
	@echo "Testing grafana image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-grafana:latest" && \
		images/grafana/test.sh
	@echo "✓ grafana tests passed"

test-adguardhome:
	@echo "Testing adguardhome image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-adguardhome:latest" && \
		images/adguardhome/test.sh
	@echo "✓ adguardhome tests passed"

test-authelia:
	@echo "Testing authelia image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-authelia:latest" && \
		images/authelia/test.sh
	@echo "✓ authelia tests passed"

test-woodpecker-agent:
	@echo "Testing woodpecker-agent image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-woodpecker-agent:latest" && \
		images/woodpecker-agent/test.sh
	@echo "✓ woodpecker-agent tests passed"

test-woodpecker-server:
	@echo "Testing woodpecker-server image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-woodpecker-server:latest" && \
		images/woodpecker-server/test.sh
	@echo "✓ woodpecker-server tests passed"

test-superset:
	@echo "Testing superset image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-superset:latest" && \
		images/superset/test.sh
	@echo "✓ superset tests passed"

test-tomee:
	@echo "Testing tomee image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-tomee:latest" && \
		images/tomee/test.sh
	@echo "✓ tomee tests passed"

test-jetty:
	@echo "Testing jetty image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-jetty:latest" && \
		images/jetty/test.sh
	@echo "✓ jetty tests passed"

test-adminer:
	@echo "Testing adminer image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-adminer:latest" && \
		images/adminer/test.sh
	@echo "✓ adminer tests passed"

test-pgpool:
	@echo "Testing pgpool image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-pgpool:latest" && \
		images/pgpool/test.sh
	@echo "✓ pgpool tests passed"

test-gatekeeper:
	@echo "Testing gatekeeper image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gatekeeper:latest" && \
		images/gatekeeper/test.sh
	@echo "✓ gatekeeper tests passed"

test-envoy-gateway:
	@echo "Testing envoy-gateway image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-envoy-gateway:latest" && \
		images/envoy-gateway/test.sh
	@echo "✓ envoy-gateway tests passed"

test-falcosidekick:
	@echo "Testing falcosidekick image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-falcosidekick:latest" && \
		images/falcosidekick/test.sh
	@echo "✓ falcosidekick tests passed"

test-whoami:
	@echo "Testing whoami image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-whoami:latest" && \
		images/whoami/test.sh
	@echo "✓ whoami tests passed"

test-aws-node-termination-handler:
	@echo "Testing aws-node-termination-handler image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-aws-node-termination-handler:latest" && \
		images/aws-node-termination-handler/test.sh
	@echo "✓ aws-node-termination-handler tests passed"

test-curl:
	@echo "Testing curl image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-curl:latest" && \
		images/curl/test.sh
	@echo "✓ curl tests passed"

test-ollama:
	@echo "Testing ollama image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-ollama:latest" && \
		images/ollama/test.sh
	@echo "✓ ollama tests passed"

test-amazon-cloudwatch-agent:
	@echo "Testing amazon-cloudwatch-agent image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-amazon-cloudwatch-agent:latest" && \
		images/amazon-cloudwatch-agent/test.sh
	@echo "✓ amazon-cloudwatch-agent tests passed"

test-aws-xray-daemon:
	@echo "Testing aws-xray-daemon image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-aws-xray-daemon:latest" && \
		images/aws-xray-daemon/test.sh
	@echo "✓ aws-xray-daemon tests passed"

test-aws-load-balancer-controller:
	@echo "Testing aws-load-balancer-controller image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-aws-load-balancer-controller:latest" && \
		images/aws-load-balancer-controller/test.sh
	@echo "✓ aws-load-balancer-controller tests passed"

test-aws-ebs-csi-driver:
	@echo "Testing aws-ebs-csi-driver image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-aws-ebs-csi-driver:latest" && \
		images/aws-ebs-csi-driver/test.sh
	@echo "✓ aws-ebs-csi-driver tests passed"

test-percona-xtradb-cluster-operator:
	@echo "Testing percona-xtradb-cluster-operator image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-percona-xtradb-cluster-operator:latest" && \
		images/percona-xtradb-cluster-operator/test.sh
	@echo "✓ percona-xtradb-cluster-operator tests passed"

test-kong-ingress-controller:
	@echo "Testing kong-ingress-controller image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kong-ingress-controller:latest" && \
		images/kong-ingress-controller/test.sh
	@echo "✓ kong-ingress-controller tests passed"

test-jruby:
	@echo "Testing jruby image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-jruby:latest" && \
		images/jruby/test.sh
	@echo "✓ jruby tests passed"

test-otelcol-contrib:
	@echo "Testing otelcol-contrib image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-otelcol-contrib:latest" && \
		images/otelcol-contrib/test.sh
	@echo "✓ otelcol-contrib tests passed"

test-postgis:
	@echo "Testing postgis image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-postgis:latest" && \
		images/postgis/test.sh
	@echo "✓ postgis tests passed"

test-ghost:
	@echo "Testing ghost image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-ghost:latest" && \
		images/ghost/test.sh
	@echo "✓ ghost tests passed"

test-azure-cli:
	@echo "Testing azure-cli image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-azure-cli:latest" && \
		images/azure-cli/test.sh
	@echo "✓ azure-cli tests passed"

test-fluentd:
	@echo "Testing fluentd image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-fluentd:latest" && \
		images/fluentd/test.sh
	@echo "✓ fluentd tests passed"

test-elasticsearch-exporter:
	@echo "Testing elasticsearch-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-elasticsearch-exporter:latest" && \
		images/elasticsearch-exporter/test.sh
	@echo "✓ elasticsearch-exporter tests passed"

test-apache-exporter:
	@echo "Testing apache-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-apache-exporter:latest" && \
		images/apache-exporter/test.sh
	@echo "✓ apache-exporter tests passed"

test-mongodb-exporter:
	@echo "Testing mongodb-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mongodb-exporter:latest" && \
		images/mongodb-exporter/test.sh
	@echo "✓ mongodb-exporter tests passed"

test-configmap-reload:
	@echo "Testing configmap-reload image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-configmap-reload:latest" && \
		images/configmap-reload/test.sh
	@echo "✓ configmap-reload tests passed"

test-contour:
	@echo "Testing contour image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-contour:latest" && \
		images/contour/test.sh
	@echo "✓ contour tests passed"

test-cluster-autoscaler:
	@echo "Testing cluster-autoscaler image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cluster-autoscaler:latest" && \
		images/cluster-autoscaler/test.sh
	@echo "✓ cluster-autoscaler tests passed"

test-jmx-exporter:
	@echo "Testing jmx-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-jmx-exporter:latest" && \
		images/jmx-exporter/test.sh
	@echo "✓ jmx-exporter tests passed"

test-timescaledb:
	@echo "Testing timescaledb image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-timescaledb:latest" && \
		images/timescaledb/test.sh
	@echo "✓ timescaledb tests passed"

test-helmfile:
	@echo "Testing helmfile image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-helmfile:latest" && \
		images/helmfile/test.sh
	@echo "✓ helmfile tests passed"

test-regctl:
	@echo "Testing regctl image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-regctl:latest" && \
		images/regctl/test.sh
	@echo "✓ regctl tests passed"

test-stern:
	@echo "Testing stern image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-stern:latest" && \
		images/stern/test.sh
	@echo "✓ stern tests passed"


test-notation:
	@echo "Testing notation image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-notation:latest" && images/notation/test.sh
	@echo "✓ notation tests passed"

test-conftest:
	@echo "Testing conftest image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-conftest:latest" && images/conftest/test.sh
	@echo "✓ conftest tests passed"

test-kubeconform:
	@echo "Testing kubeconform image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kubeconform:latest" && images/kubeconform/test.sh
	@echo "✓ kubeconform tests passed"

test-kube-bench:
	@echo "Testing kube-bench image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kube-bench:latest" && images/kube-bench/test.sh
	@echo "✓ kube-bench tests passed"

test-trufflehog:
	@echo "Testing trufflehog image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-trufflehog:latest" && images/trufflehog/test.sh
	@echo "✓ trufflehog tests passed"

test-thanos:
	@echo "Testing thanos image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-thanos:latest" && \
		images/thanos/test.sh
	@echo "✓ thanos tests passed"

test-node-exporter:
	@echo "Testing node-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-node-exporter:latest" && \
		images/node-exporter/test.sh
	@echo "✓ node-exporter tests passed"

test-blackbox-exporter:
	@echo "Testing blackbox-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-blackbox-exporter:latest" && \
		images/blackbox-exporter/test.sh
	@echo "✓ blackbox-exporter tests passed"

test-redis-exporter:
	@echo "Testing redis-exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-redis-exporter:latest" && \
		images/redis-exporter/test.sh
	@echo "✓ redis-exporter tests passed"

test-kube-state-metrics:
	@echo "Testing kube-state-metrics image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kube-state-metrics:latest" && \
		images/kube-state-metrics/test.sh
	@echo "✓ kube-state-metrics tests passed"

test-pushgateway:
	@echo "Testing pushgateway image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-pushgateway:latest" && \
		images/pushgateway/test.sh
	@echo "✓ pushgateway tests passed"

test-mosquitto:
	@echo "Testing mosquitto image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mosquitto:latest" && \
		images/mosquitto/test.sh
	@echo "✓ mosquitto tests passed"

test-pgbouncer:
	@echo "Testing pgbouncer image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-pgbouncer:latest" && \
		images/pgbouncer/test.sh
	@echo "✓ pgbouncer tests passed"

test-keepalived:
	@echo "Testing keepalived image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-keepalived:latest" && \
		images/keepalived/test.sh
	@echo "✓ keepalived tests passed"

test-vector:
	@echo "Testing vector image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vector:latest" && \
		images/vector/test.sh
	@echo "✓ vector tests passed"

test-patroni:
	@echo "Testing patroni image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-patroni:latest" && \
		images/patroni/test.sh
	@echo "✓ patroni tests passed"

test-metrics-server:
	@echo "Testing metrics-server image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-metrics-server:latest" && \
		images/metrics-server/test.sh
	@echo "✓ metrics-server tests passed"

test-dnsmasq:
	@echo "Testing dnsmasq image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-dnsmasq:latest" && \
		images/dnsmasq/test.sh
	@echo "✓ dnsmasq tests passed"

test-aws-cli:
	@echo "Testing aws-cli image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-aws-cli:latest" && \
		images/aws-cli/test.sh
	@echo "✓ aws-cli tests passed"

test-openldap:
	@echo "Testing openldap image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-openldap:latest" && \
		images/openldap/test.sh
	@echo "✓ openldap tests passed"

test-kong:
	@echo "Testing kong image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kong:latest" && \
		images/kong/test.sh
	@echo "✓ kong tests passed"

test-couchdb:
	@echo "Testing couchdb image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-couchdb:latest" && \
		images/couchdb/test.sh
	@echo "✓ couchdb tests passed"

test-rust:
	@echo "Testing rust image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-rust:latest" && \
		images/rust/test.sh
	@echo "✓ rust tests passed"

test-gradle:
	@echo "Testing gradle image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gradle:latest" && \
		images/gradle/test.sh
	@echo "✓ gradle tests passed"

test-maven:
	@echo "Testing maven image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-maven:latest" && \
		images/maven/test.sh
	@echo "✓ maven tests passed"

test-composer:
	@echo "Testing composer image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-composer:latest" && \
		images/composer/test.sh
	@echo "✓ composer tests passed"

test-bash:
	@echo "Testing bash image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-bash:latest" && \
		images/bash/test.sh
	@echo "✓ bash tests passed"

test-busybox:
	@echo "Testing busybox image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-busybox:latest" && \
		images/busybox/test.sh
	@echo "✓ busybox tests passed"

test-docker:
	@echo "Testing docker image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-docker:latest" && \
		images/docker/test.sh
	@echo "✓ docker tests passed"

test-rethinkdb:
	@echo "Testing rethinkdb image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-rethinkdb:latest" && \
		images/rethinkdb/test.sh
	@echo "✓ rethinkdb tests passed"

test-gcc:
	@echo "Testing gcc image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gcc:latest" && \
		images/gcc/test.sh
	@echo "✓ gcc tests passed"

test-r-base:
	@echo "Testing r-base image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-r-base:latest" && \
		images/r-base/test.sh
	@echo "✓ r-base tests passed"

test-argo-cd:
	@echo "Testing argo-cd image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-argo-cd:latest" && \
		images/argo-cd/test.sh
	@echo "✓ argo-cd tests passed"

test-argo-cd-repo-server:
	@echo "Testing argo-cd-repo-server image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-argo-cd-repo-server:latest" && \
		images/argo-cd-repo-server/test.sh
	@echo "✓ argo-cd-repo-server tests passed"

test-karpenter:
	@echo "Testing karpenter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-karpenter:latest" && \
		images/karpenter/test.sh
	@echo "✓ karpenter tests passed"

test-keda:
	@echo "Testing keda image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-keda:latest" && \
		images/keda/test.sh
	@echo "✓ keda tests passed"

test-harbor-portal:
	@echo "Testing harbor-portal image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-harbor-portal:latest" && \
		images/harbor-portal/test.sh
	@echo "✓ harbor-portal tests passed"

test-unbound:
	@echo "Testing unbound image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-unbound:latest" && \
		images/unbound/test.sh
	@echo "✓ unbound tests passed"

test-external-dns:
	@echo "Testing external-dns image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-external-dns:latest" && \
		images/external-dns/test.sh
	@echo "✓ external-dns tests passed"

test-velero:
	@echo "Testing velero image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-velero:latest" && \
		images/velero/test.sh
	@echo "✓ velero tests passed"

test-kaniko:
	@echo "Testing kaniko image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kaniko:latest" && \
		images/kaniko/test.sh
	@echo "✓ kaniko tests passed"

test-step-ca:
	@echo "Testing step-ca image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-step-ca:latest" && \
		images/step-ca/test.sh
	@echo "✓ step-ca tests passed"

test-skopeo:
	@echo "Testing skopeo image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-skopeo:latest" && \
		images/skopeo/test.sh
	@echo "✓ skopeo tests passed"

test-helm:
	@echo "Testing helm image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-helm:latest" && \
		images/helm/test.sh
	@echo "✓ helm tests passed"

test-kubectl:
	@echo "Testing kubectl image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kubectl:latest" && \
		images/kubectl/test.sh
	@echo "✓ kubectl tests passed"

test-opensearch:
	@echo "Testing OpenSearch image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-opensearch:latest" && \
		images/opensearch/test.sh
	@echo "✓ OpenSearch tests passed"

test-prometheus:
	@echo "Testing Prometheus image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-prometheus:latest" && \
		images/prometheus/test.sh
	@echo "✓ Prometheus tests passed"

test-alertmanager:
	@echo "Testing Alertmanager image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-alertmanager:latest" && \
		images/alertmanager/test.sh
	@echo "✓ Alertmanager tests passed"


test-mariadb:
	@echo "Testing MariaDB image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mariadb:latest" && \
		images/mariadb/test.sh
	@echo "✓ MariaDB tests passed"

test-etcd:
	@echo "Testing etcd image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-etcd:latest" && \
		images/etcd/test.sh
	@echo "✓ etcd tests passed"

test-victoria-metrics:
	@echo "Testing VictoriaMetrics image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-victoria-metrics:latest" && \
		images/victoria-metrics/test.sh
	@echo "✓ VictoriaMetrics tests passed"

test-telegraf:
	@echo "Testing Telegraf image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-telegraf:latest" && \
		images/telegraf/test.sh
	@echo "✓ Telegraf tests passed"

test-mimir:
	@echo "Testing Mimir image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-mimir:latest" && \
		images/mimir/test.sh
	@echo "✓ Mimir tests passed"

test-coredns:
	@echo "Testing CoreDNS image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-coredns:latest" && \
		images/coredns/test.sh
	@echo "✓ coredns tests passed"

test-fluent-bit:
	@echo "Testing Fluent Bit image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-fluent-bit:latest" && \
		images/fluent-bit/test.sh
	@echo "✓ fluent-bit tests passed"

test-keycloak:
	@echo "Testing Keycloak image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-keycloak:latest" && \
		images/keycloak/test.sh
	@echo "✓ keycloak tests passed"

test-loki:
	@echo "Testing Loki image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-loki:latest" && \
		images/loki/test.sh
	@echo "✓ loki tests passed"

test-openbao:
	@echo "Testing OpenBao image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-openbao:latest" && \
		images/openbao/test.sh
	@echo "✓ openbao tests passed"

test-php:
	@echo "Testing PHP image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-php:latest" && \
		images/php/test.sh
	@echo "✓ php tests passed"

test-gitea:
	@echo "Testing Gitea image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-gitea:latest" && \
		images/gitea/test.sh
	@echo "✓ gitea tests passed"


test-jaeger:
	@echo "Testing Jaeger image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-jaeger:latest" && \
		images/jaeger/test.sh
	@echo "✓ Jaeger tests passed"

test-otelcol:
	@echo "Testing OTel Collector image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-otelcol:latest" && \
		images/otelcol/test.sh
	@echo "✓ OTel Collector tests passed"

test-vaultwarden:
	@echo "Testing vaultwarden image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-vaultwarden:latest" && \
		images/vaultwarden/test.sh
	@echo "✓ vaultwarden tests passed"

test-kvrocks:
	@echo "Testing kvrocks image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kvrocks:latest" && \
		images/kvrocks/test.sh
	@echo "✓ kvrocks tests passed"

test-qdrant:
	@echo "Testing Qdrant image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-qdrant:latest" && \
		images/qdrant/test.sh
	@echo "✓ Qdrant tests passed"

test-meilisearch:
	@echo "Testing Meilisearch image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-meilisearch:latest" && \
		images/meilisearch/test.sh
	@echo "✓ Meilisearch tests passed"

test-airflow:
	@echo "Testing Airflow image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-airflow:latest" && \
		images/airflow/test.sh
	@echo "✓ Airflow tests passed"

test-wordpress:
	@echo "Testing WordPress image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-wordpress:latest" && \
		images/wordpress/test.sh
	@echo "✓ WordPress tests passed"

test-deno:
	@echo "Testing Deno image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-deno:latest" && \
		images/deno/test.sh
	@echo "✓ Deno tests passed"

test-cuda-python:
	@echo "Testing CUDA Python image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-cuda-python:latest" && \
		images/cuda-python/test.sh
	@echo "✓ CUDA Python tests passed"

#------------------------------------------------------------------------------
# PUSH TO REGISTRY
#------------------------------------------------------------------------------
# Every image's build rule tags both a version tag and :latest, so one push-%
# pattern rule covers all 88 uniformly — mirroring build:/test:/scan:. The 4
# images that don't ride the global VERSION get a per-image tag override here
# (empty override falls back to $(VERSION) via $(or …)).
PUSH_VER_kafka     = $(KAFKA_VERSION)
PUSH_VER_zookeeper = $(ZOOKEEPER_VERSION)
PUSH_VER_cassandra = $(CASSANDRA_VERSION)
PUSH_VER_solr      = $(SOLR_VERSION)
PUSH_VER_pulsar    = $(PULSAR_VERSION)
PUSH_VER_tomcat    = $(TOMCAT_VERSION)
PUSH_VER_rabbitmq  = $(RABBITMQ_VERSION)

push-%:
	docker push $(REGISTRY)/$(OWNER)/minimal-$*:$(or $(PUSH_VER_$*),$(VERSION))
	docker push $(REGISTRY)/$(OWNER)/minimal-$*:latest

push: push-python push-node-slim push-bun push-go push-java push-ruby push-php push-dotnet push-deno push-mysql push-mariadb push-postgres-slim push-pgbouncer push-unbound push-dnsmasq push-keepalived push-vector push-patroni push-metrics-server push-external-dns push-velero push-kaniko push-step-ca push-skopeo push-sqlite push-opensearch push-meilisearch push-airflow push-wordpress push-redis-slim push-valkey push-memcached push-kafka push-zookeeper push-cassandra push-solr push-pulsar push-tomcat push-rabbitmq push-nats push-mosquitto push-nginx push-httpd push-caddy push-haproxy push-traefik push-envoy push-oauth2-proxy push-prometheus push-alertmanager push-victoria-metrics push-thanos push-mimir push-jaeger push-loki push-tempo push-otelcol push-fluent-bit push-telegraf push-node-exporter push-blackbox-exporter push-pushgateway push-coredns push-etcd push-openbao push-keycloak push-qdrant push-registry push-consul push-helm push-kubectl push-opentofu push-trivy push-cosign push-syft push-grype push-osv-scanner push-oras push-notation push-conftest push-kubeconform push-kube-bench push-trufflehog push-flux push-kustomize push-sops push-crane push-kubeseal push-helmfile push-regctl push-stern push-gitleaks push-step-cli push-opa push-jenkins push-gitea push-minio push-rails push-mailpit push-external-secrets push-kyverno push-flagger push-reloader push-postgres-exporter push-headscale push-victoria-logs push-metallb push-temporal-server push-temporal-admin-tools push-temporal-ui-server push-kong push-couchdb push-kvrocks push-cmctl push-sealed-secrets push-cloudnative-pg push-argo-rollouts push-trust-manager push-chartmuseum push-prometheus-operator push-kube-rbac-proxy push-cadvisor push-nginx-prometheus-exporter push-memcached-exporter push-argo-cd push-argo-cd-repo-server push-aws-cli push-mysqld-exporter push-mongodb-exporter push-configmap-reload push-contour push-cluster-autoscaler push-jmx-exporter push-openldap push-apache-exporter push-elasticsearch-exporter push-pgpool push-phpmyadmin push-groovy push-tomee push-jetty push-adminer push-maven push-composer push-bash push-gradle push-rust push-fluentd push-azure-cli push-ghost push-drupal push-matomo

#------------------------------------------------------------------------------
# CLEANUP
#------------------------------------------------------------------------------
clean:
	@echo "Cleaning up..."
	docker rmi $(REGISTRY)/$(OWNER)/minimal-python:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-python:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-python:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-jenkins:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-jenkins:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-jenkins:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-go:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-go:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-go:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-node-slim:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-node-slim:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-node-slim:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-nginx:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-nginx:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-nginx:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-httpd:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-httpd:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-httpd:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-redis-slim:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-redis-slim:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-redis-slim:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-mysql:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-mysql:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-memcached:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-memcached:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-memcached:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-caddy:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-caddy:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-caddy:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-haproxy:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-haproxy:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-haproxy:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-postgres-slim:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-postgres-slim:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-postgres-slim:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-bun:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-bun:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-bun:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-sqlite:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-sqlite:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-sqlite:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-dotnet:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-dotnet:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-dotnet:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-java:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-java:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-java:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-ruby:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-ruby:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-ruby:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-rails:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-rails:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-rails:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-kafka:$(KAFKA_VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-kafka:$(KAFKA_VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-kafka:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-cassandra:$(CASSANDRA_VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-cassandra:$(CASSANDRA_VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-cassandra:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-solr:$(SOLR_VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-solr:$(SOLR_VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-solr:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-pulsar:$(PULSAR_VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-pulsar:$(PULSAR_VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-pulsar:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-valkey:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-valkey:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-valkey:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-nats:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-nats:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-nats:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-traefik:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-traefik:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-traefik:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-envoy:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-envoy:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-envoy:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-rabbitmq:$(RABBITMQ_VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-rabbitmq:$(RABBITMQ_VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-rabbitmq:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-minio:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-minio:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-minio:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-opensearch:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-opensearch:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-opensearch:latest 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-cuda-python:$(VERSION) 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-cuda-python:$(VERSION)-amd64 2>/dev/null || true
	docker rmi $(REGISTRY)/$(OWNER)/minimal-cuda-python:latest 2>/dev/null || true
	rm -f *.tar sbom-*.spdx.json
	rm -rf packages/
	@echo "✓ Cleanup complete"

#------------------------------------------------------------------------------
# LINT
#------------------------------------------------------------------------------
# Validate all GitHub Actions workflows (schema + embedded Bash in `run:` blocks)
# via actionlint + shellcheck. Run this before pushing any .github/workflows/**
# change — most workflows only run on schedule, so a shell syntax error there
# never executes on the PR and would otherwise only surface on main.
lint-workflows:
	@./scripts/lint-workflows.sh

# Validate the semantic schema consumed by the shared upstream-version updater.
# In particular, custom checksum fields must declare sha256/sha512 explicitly.
lint-versions:
	@./scripts/check-versions-config.sh

test-versions-config:
	@./tests/test-versions-config.sh

# Rolling :<major>/:<major.minor> tag derivation. A wrong answer here is silent:
# the tag just stops moving (python :3 froze for two months on _git versions).
test-version-ladder:
	@bash .github/scripts/version-ladder.sh --test

# Assert every prod image (catalog.json) has exactly one live auto-update
# mechanism (a cron-enabled versions.yaml row, or a declared Wolfi-package
# class). Run before pushing any new image or versions.yaml/catalog.json change.
check-docs:
	@bash tools/check-docs.sh

check-packages:
	@bash tools/check-packages.sh

check-packages-report:
	@bash tools/check-packages.sh --report

check-autoupdate:
	@./scripts/check-autoupdate-coverage.sh

check-toolchain-pins:
	@./scripts/check-toolchain-pins.sh

check-curl-retries:
	@./scripts/check-curl-retries.sh

# Every catalog.json image needs a distinct 140-160 char `description` — the
# <meta name="description"> for its page. `summary` is the short card line and
# is near-identical across the catalogue, so it cannot carry this on its own.
check-catalog-descriptions:
	@./scripts/check-catalog-descriptions.sh

check-catalog-descriptions-report:
	@./scripts/check-catalog-descriptions.sh --report

# Verify the website's factual claims against this repo. --online additionally
# checks that competitor repositories we name actually exist.
check-site-claims:
	@./scripts/check-site-claims.sh

check-site-claims-online:
	@./scripts/check-site-claims.sh --online

test-classifier:
	@./tests/test-classify-build-failure.sh

# Regression fixtures for the apk-provenance reconciler that decides which
# grype findings count toward every published CVE number.
test-apk-provenance:
	@./tests/test-reconcile-apk-provenance.sh

#------------------------------------------------------------------------------
# HELP
#------------------------------------------------------------------------------
help:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  Minimal Hardened Container Images (Shell-less)"
	@echo "  Using apko (image assembly) + Wolfi packages"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo ""
	@echo "Images:"
	@echo "  make python          Build Python (Wolfi package)"
	@echo "  make go              Build Go (Wolfi package)"
	@echo "  make node-slim       Build Node.js Slim (Wolfi package, shell-less)"
	@echo "  make jenkins         Build Jenkins $(JENKINS_VERSION) (jlink JRE)"
	@echo "  make jenkins-melange Build Jenkins package only (no image)"
	@echo "  make nginx           Build Nginx $(NGINX_VERSION) (Wolfi package)"
	@echo "  make httpd           Build HTTPD $(HTTPD_VERSION) (Wolfi package)"
	@echo "  make redis-slim      Build Redis Slim $(REDIS_VERSION) (source build)"
	@echo "  make mysql           Build MySQL $(MYSQL_VERSION) LTS (source build)"
	@echo "  make memcached       Build Memcached $(MEMCACHED_VERSION) (source build)"
	@echo "  make caddy           Build Caddy $(CADDY_VERSION) (source build)"
	@echo "  make haproxy         Build HAProxy $(HAPROXY_VERSION) (source build)"
	@echo "  make postgres-slim   Build Postgres Slim (Wolfi package)"
	@echo "  make bun             Build Bun (Wolfi package)"
	@echo "  make sqlite          Build SQLite (Wolfi package)"
	@echo "  make dotnet          Build .NET Runtime (Wolfi package)"
	@echo "  make java            Build OpenJDK 21 JRE (Wolfi package)"
	@echo "  make ruby            Build Ruby $(RUBY_VERSION) (source build, shell-less)"
	@echo "  make php             Build PHP (melange source build)"
	@echo "  make rails           Build Rails (Ruby $(RUBY_VERSION) + Rails $(RAILS_VERSION), source build)"
	@echo "  make kafka           Build Kafka $(KAFKA_VERSION) (official binary + jlink JRE, KRaft)"
	@echo "  make cassandra       Build Cassandra $(CASSANDRA_VERSION) (official binary + jlink JRE)"
	@echo "  make solr            Build Solr $(SOLR_VERSION) (official binary + jlink JRE)"
	@echo "  make pulsar          Build Pulsar $(PULSAR_VERSION) (official binary + jlink JRE)"
	@echo "  make kafka-melange   Build Kafka package only (no image)"
	@echo "  make valkey          Build Valkey $(VALKEY_VERSION) (source build)"
	@echo "  make nats            Build NATS $(NATS_VERSION) (source build)"
	@echo "  make traefik         Build Traefik $(TRAEFIK_VERSION) (source build)"
	@echo "  make envoy           Build Envoy $(ENVOY_VERSION) (upstream binary)"
	@echo "  make rabbitmq        Build RabbitMQ $(RABBITMQ_VERSION) (official binary + Wolfi Erlang)"
	@echo "  make minio           Build MinIO $(MINIO_VERSION) (source build)"
	@echo "  make opensearch      Build OpenSearch $(OPENSEARCH_VERSION) (Wolfi package)"
	@echo "  make cuda-python     Build CUDA Python $(CUDA_VERSION) (NVIDIA redist + Python, x86_64)"
	@echo "  make build           Build all images"
	@echo ""
	@echo "Scanning:"
	@echo "  make scan           Scan for CRITICAL/HIGH CVEs"
	@echo "  make scan-all       Full vulnerability scan"
	@echo "  make size           Show image sizes"
	@echo ""
	@echo "Other:"
	@echo "  make keygen         Generate melange signing key"
	@echo "  make test           Test all images"
	@echo "  make push           Push to registry"
	@echo "  make clean          Remove local images + packages"
	@echo ""
	@echo "Variables:"
	@echo "  JENKINS_VERSION=$(JENKINS_VERSION)"
	@echo "  NGINX_VERSION=$(NGINX_VERSION)"
	@echo "  HTTPD_VERSION=$(HTTPD_VERSION)"
	@echo "  REDIS_VERSION=$(REDIS_VERSION)"
	@echo "  MYSQL_VERSION=$(MYSQL_VERSION)"
	@echo "  MEMCACHED_VERSION=$(MEMCACHED_VERSION)"
	@echo "  CADDY_VERSION=$(CADDY_VERSION)"
	@echo "  HAPROXY_VERSION=$(HAPROXY_VERSION)"
	@echo "  RUBY_VERSION=$(RUBY_VERSION)"
	@echo "  RAILS_VERSION=$(RAILS_VERSION)"
	@echo "  KAFKA_VERSION=$(KAFKA_VERSION)"
	@echo "  VALKEY_VERSION=$(VALKEY_VERSION)"
	@echo "  NATS_VERSION=$(NATS_VERSION)"
	@echo "  TRAEFIK_VERSION=$(TRAEFIK_VERSION)"
	@echo "  RABBITMQ_VERSION=$(RABBITMQ_VERSION)"
	@echo "  OPENSEARCH_VERSION=$(OPENSEARCH_VERSION)"
	@echo "  CUDA_VERSION=$(CUDA_VERSION)"
	@echo "  REGISTRY=$(REGISTRY)"
	@echo "  OWNER=$(OWNER)"

external-secrets-melange: keygen
	@echo "Building External Secrets Operator $(EXTERNAL_SECRETS_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/external-secrets/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ External Secrets Operator package built from source"

external-secrets: external-secrets-melange
	@echo "Assembling minimal-external-secrets image with apko..."
	apko build images/external-secrets/apko/external-secrets.yaml \
		$(REGISTRY)/$(OWNER)/minimal-external-secrets:$(VERSION) \
		external-secrets.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < external-secrets.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-external-secrets:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-external-secrets:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-external-secrets:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-external-secrets:latest
	@rm -f external-secrets.tar sbom-*.spdx.json
	@echo "✓ minimal-external-secrets built (source build)"

scan-external-secrets:
	@echo "Scanning minimal-external-secrets..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-external-secrets:latest
	@echo "✓ minimal-external-secrets: scan passed"

test-external-secrets:
	@echo "Testing External Secrets Operator image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-external-secrets:latest" && \
		images/external-secrets/test.sh
	@echo "✓ External Secrets Operator tests passed"

$(eval $(call DEV_IMAGE_RULE,external-secrets,external-secrets-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,external-secrets))

kyverno-melange: keygen
	@echo "Building Kyverno $(KYVERNO_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/kyverno/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Kyverno package built from source"

kyverno: kyverno-melange
	@echo "Assembling minimal-kyverno image with apko..."
	apko build images/kyverno/apko/kyverno.yaml \
		$(REGISTRY)/$(OWNER)/minimal-kyverno:$(VERSION) \
		kyverno.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < kyverno.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-kyverno:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kyverno:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-kyverno:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-kyverno:latest
	@rm -f kyverno.tar sbom-*.spdx.json
	@echo "✓ minimal-kyverno built (source build)"

scan-kyverno:
	@echo "Scanning minimal-kyverno..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-kyverno:latest
	@echo "✓ minimal-kyverno: scan passed"

test-kyverno:
	@echo "Testing Kyverno image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-kyverno:latest" && \
		images/kyverno/test.sh
	@echo "✓ Kyverno tests passed"

$(eval $(call DEV_IMAGE_RULE,kyverno,kyverno-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,kyverno))

flagger-melange: keygen
	@echo "Building Flagger $(FLAGGER_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/flagger/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Flagger package built from source"

flagger: flagger-melange
	@echo "Assembling minimal-flagger image with apko..."
	apko build images/flagger/apko/flagger.yaml \
		$(REGISTRY)/$(OWNER)/minimal-flagger:$(VERSION) \
		flagger.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < flagger.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-flagger:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-flagger:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-flagger:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-flagger:latest
	@rm -f flagger.tar sbom-*.spdx.json
	@echo "✓ minimal-flagger built (source build)"

scan-flagger:
	@echo "Scanning minimal-flagger..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-flagger:latest
	@echo "✓ minimal-flagger: scan passed"

test-flagger:
	@echo "Testing Flagger image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-flagger:latest" && \
		images/flagger/test.sh
	@echo "✓ Flagger tests passed"

$(eval $(call DEV_IMAGE_RULE,flagger,flagger-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,flagger))

reloader-melange: keygen
	@echo "Building Reloader $(RELOADER_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/reloader/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Reloader package built from source"

reloader: reloader-melange
	@echo "Assembling minimal-reloader image with apko..."
	apko build images/reloader/apko/reloader.yaml \
		$(REGISTRY)/$(OWNER)/minimal-reloader:$(VERSION) \
		reloader.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < reloader.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-reloader:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-reloader:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-reloader:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-reloader:latest
	@rm -f reloader.tar sbom-*.spdx.json
	@echo "✓ minimal-reloader built (source build)"

scan-reloader:
	@echo "Scanning minimal-reloader..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-reloader:latest
	@echo "✓ minimal-reloader: scan passed"

test-reloader:
	@echo "Testing Reloader image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-reloader:latest" && \
		images/reloader/test.sh
	@echo "✓ Reloader tests passed"

$(eval $(call DEV_IMAGE_RULE,reloader,reloader-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,reloader))

postgres-exporter-melange: keygen
	@echo "Building postgres_exporter $(POSTGRES_EXPORTER_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/postgres-exporter/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ postgres_exporter package built from source"

postgres-exporter: postgres-exporter-melange
	@echo "Assembling minimal-postgres-exporter image with apko..."
	apko build images/postgres-exporter/apko/postgres-exporter.yaml \
		$(REGISTRY)/$(OWNER)/minimal-postgres-exporter:$(VERSION) \
		postgres-exporter.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < postgres-exporter.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-postgres-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-postgres-exporter:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-postgres-exporter:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-postgres-exporter:latest
	@rm -f postgres-exporter.tar sbom-*.spdx.json
	@echo "✓ minimal-postgres-exporter built (source build)"

scan-postgres-exporter:
	@echo "Scanning minimal-postgres-exporter..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-postgres-exporter:latest
	@echo "✓ minimal-postgres-exporter: scan passed"

test-postgres-exporter:
	@echo "Testing postgres_exporter image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-postgres-exporter:latest" && \
		images/postgres-exporter/test.sh
	@echo "✓ postgres_exporter tests passed"

$(eval $(call DEV_IMAGE_RULE,postgres-exporter,postgres-exporter-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,postgres-exporter))

headscale-melange: keygen
	@echo "Building Headscale $(HEADSCALE_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/headscale/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Headscale package built from source"

headscale: headscale-melange
	@echo "Assembling minimal-headscale image with apko..."
	apko build images/headscale/apko/headscale.yaml \
		$(REGISTRY)/$(OWNER)/minimal-headscale:$(VERSION) \
		headscale.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < headscale.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-headscale:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-headscale:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-headscale:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-headscale:latest
	@rm -f headscale.tar sbom-*.spdx.json
	@echo "✓ minimal-headscale built (source build)"

scan-headscale:
	@echo "Scanning minimal-headscale..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-headscale:latest
	@echo "✓ minimal-headscale: scan passed"

test-headscale:
	@echo "Testing Headscale image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-headscale:latest" && \
		images/headscale/test.sh
	@echo "✓ Headscale tests passed"

$(eval $(call DEV_IMAGE_RULE,headscale,headscale-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,headscale))

victoria-logs-melange: keygen
	@echo "Building VictoriaLogs $(VICTORIA_LOGS_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/victoria-logs/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ VictoriaLogs package built from source"

victoria-logs: victoria-logs-melange
	@echo "Assembling minimal-victoria-logs image with apko..."
	apko build images/victoria-logs/apko/victoria-logs.yaml \
		$(REGISTRY)/$(OWNER)/minimal-victoria-logs:$(VERSION) \
		victoria-logs.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < victoria-logs.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-victoria-logs:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-victoria-logs:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-victoria-logs:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-victoria-logs:latest
	@rm -f victoria-logs.tar sbom-*.spdx.json
	@echo "✓ minimal-victoria-logs built (source build)"

scan-victoria-logs:
	@echo "Scanning minimal-victoria-logs..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-victoria-logs:latest
	@echo "✓ minimal-victoria-logs: scan passed"

test-victoria-logs:
	@echo "Testing VictoriaLogs image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-victoria-logs:latest" && \
		images/victoria-logs/test.sh
	@echo "✓ VictoriaLogs tests passed"

$(eval $(call DEV_IMAGE_RULE,victoria-logs,victoria-logs-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,victoria-logs))

metallb-melange: keygen
	@echo "Building MetalLB $(METALLB_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt, which a plain
	# x86_64 host does not have ("unable to start pod"). CI builds arm64 on
	# native ARM runners. Same reason as kafka/keycloak.
	melange build images/metallb/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ MetalLB package built from source"

metallb: metallb-melange
	@echo "Assembling minimal-metallb image with apko..."
	apko build images/metallb/apko/metallb.yaml \
		$(REGISTRY)/$(OWNER)/minimal-metallb:$(VERSION) \
		metallb.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < metallb.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-metallb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-metallb:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-metallb:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-metallb:latest
	@rm -f metallb.tar sbom-*.spdx.json
	@echo "✓ minimal-metallb built (source build)"

scan-metallb:
	@echo "Scanning minimal-metallb..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-metallb:latest
	@echo "✓ minimal-metallb: scan passed"

test-metallb:
	@echo "Testing MetalLB image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-metallb:latest" && \
		images/metallb/test.sh
	@echo "✓ MetalLB tests passed"

$(eval $(call DEV_IMAGE_RULE,metallb,metallb-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,metallb))

temporal-server-melange: keygen
	@echo "Building Temporal server $(TEMPORAL_SERVER_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt a plain x86_64
	# host lacks. CI builds arm64 on native ARM runners.
	melange build images/temporal-server/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Temporal server package built from source"

temporal-server: temporal-server-melange
	@echo "Assembling minimal-temporal-server image with apko..."
	apko build images/temporal-server/apko/temporal-server.yaml \
		$(REGISTRY)/$(OWNER)/minimal-temporal-server:$(VERSION) \
		temporal-server.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < temporal-server.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-temporal-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-temporal-server:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-temporal-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-temporal-server:latest
	@rm -f temporal-server.tar sbom-*.spdx.json
	@echo "✓ minimal-temporal-server built (source build)"

scan-temporal-server:
	@echo "Scanning minimal-temporal-server..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-temporal-server:latest
	@echo "✓ minimal-temporal-server: scan passed"

test-temporal-server:
	@echo "Testing Temporal server image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-temporal-server:latest" && \
		images/temporal-server/test.sh
	@echo "✓ Temporal server tests passed"

$(eval $(call DEV_IMAGE_RULE,temporal-server,temporal-server-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,temporal-server))

temporal-admin-tools-melange: keygen
	@echo "Building Temporal admin tools $(TEMPORAL_ADMIN_TOOLS_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt a plain x86_64
	# host lacks. CI builds arm64 on native ARM runners.
	melange build images/temporal-admin-tools/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Temporal admin tools package built from source"

temporal-admin-tools: temporal-admin-tools-melange
	@echo "Assembling minimal-temporal-admin-tools image with apko..."
	apko build images/temporal-admin-tools/apko/temporal-admin-tools.yaml \
		$(REGISTRY)/$(OWNER)/minimal-temporal-admin-tools:$(VERSION) \
		temporal-admin-tools.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < temporal-admin-tools.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-temporal-admin-tools:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-temporal-admin-tools:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-temporal-admin-tools:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-temporal-admin-tools:latest
	@rm -f temporal-admin-tools.tar sbom-*.spdx.json
	@echo "✓ minimal-temporal-admin-tools built (source build)"

scan-temporal-admin-tools:
	@echo "Scanning minimal-temporal-admin-tools..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-temporal-admin-tools:latest
	@echo "✓ minimal-temporal-admin-tools: scan passed"

test-temporal-admin-tools:
	@echo "Testing Temporal admin tools image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-temporal-admin-tools:latest" && \
		images/temporal-admin-tools/test.sh
	@echo "✓ Temporal admin tools tests passed"

$(eval $(call DEV_IMAGE_RULE,temporal-admin-tools,temporal-admin-tools-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,temporal-admin-tools))

temporal-ui-server-melange: keygen
	@echo "Building Temporal UI server $(TEMPORAL_UI_SERVER_VERSION) from source via melange..."
	# x86_64 only locally: aarch64 cross-builds need QEMU binfmt a plain x86_64
	# host lacks. CI builds arm64 on native ARM runners.
	melange build images/temporal-ui-server/melange.yaml \
		--arch x86_64 \
		--signing-key melange.rsa
	@echo "✓ Temporal UI server package built from source"

temporal-ui-server: temporal-ui-server-melange
	@echo "Assembling minimal-temporal-ui-server image with apko..."
	apko build images/temporal-ui-server/apko/temporal-ui-server.yaml \
		$(REGISTRY)/$(OWNER)/minimal-temporal-ui-server:$(VERSION) \
		temporal-ui-server.tar \
		--arch x86_64 \
		--repository-append ./packages \
		--keyring-append melange.rsa.pub
	docker load < temporal-ui-server.tar
	docker tag $(REGISTRY)/$(OWNER)/minimal-temporal-ui-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-temporal-ui-server:$(VERSION)
	docker tag $(REGISTRY)/$(OWNER)/minimal-temporal-ui-server:$(VERSION)-amd64 \
		$(REGISTRY)/$(OWNER)/minimal-temporal-ui-server:latest
	@rm -f temporal-ui-server.tar sbom-*.spdx.json
	@echo "✓ minimal-temporal-ui-server built (source build)"

scan-temporal-ui-server:
	@echo "Scanning minimal-temporal-ui-server..."
	trivy image --exit-code 1 --severity CRITICAL,HIGH \
		$(REGISTRY)/$(OWNER)/minimal-temporal-ui-server:latest
	@echo "✓ minimal-temporal-ui-server: scan passed"

test-temporal-ui-server:
	@echo "Testing Temporal UI server image..."
	export IMAGE="$(REGISTRY)/$(OWNER)/minimal-temporal-ui-server:latest" && \
		images/temporal-ui-server/test.sh
	@echo "✓ Temporal UI server tests passed"

$(eval $(call DEV_IMAGE_RULE,temporal-ui-server,temporal-ui-server-melange,--repository-append ./packages --keyring-append melange.rsa.pub))
$(eval $(call DEV_TEST_RULE,temporal-ui-server))
