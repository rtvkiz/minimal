# Image Roadmap — the road to 100 (demand-ranked)

**Status: 124 images — the 100 target is met.** This is the source-of-truth plan for
growing the catalog. The tier tables below stay useful as the demand-ranked backlog;
the "road to 100" batch section near the end is kept as a build log of how the first
100 were reached, not as remaining work.
It supersedes the batch order from earlier sessions, which was ordered by *build ease* and
*GitHub popularity*. This version is ordered by **actual container demand first**, then
build effort.

## Why demand, not stars

For a hardened-**container** catalog, the metric that matters is "how often is this run as a
container," not GitHub stars. They diverge sharply:

| Image | ⭐ stars | 🐳 Docker pulls | Reality |
|---|---:|---:|---|
| dive | 54k | 1.7M | laptop image-inspector — rarely containerized |
| k9s | 34k | 169k | terminal UI run locally — almost never a prod container |
| oauth2-proxy | 15k | 97M | auth sidecar — run as a container everywhere |
| pomerium | 5k | 1.6B\* | identity-aware proxy — massive container use |

So popular-but-local tools (k9s, stern, dive, age) are **deprioritized**, and high-pull
proxies/apps (oauth2-proxy, pomerium, …) are **promoted**.

\* Docker pull counts are noisy — cumulative since inception, inflated by CI/bot pulls, and
some namespaces (bitnami/\*) are being deprecated. Treat as order-of-magnitude, not precise.

**License lens:** 🟢 permissive (MIT/BSD/Apache/MPL/ISC) add freely · 🟡 AGPL/GPL ok
(precedent: loki/tempo/mimir/minio/trufflehog) · 🔴 SSPL/BUSL/EULA avoid or fork.

**Build effort:** Go single-binary = the proven Batch-B crank (fast). C/Rust/C++ = heavier.
Node/frontend = the bwrap frontend quagmire (defer, own effort). Controllers = multi-image,
run in-cluster (high demand, more work).

---

## Tier 1 — high demand × easy Go build (do next)

Single static Go binaries **and** genuinely run as containers. Best impact-per-effort.

| ✓ | Image | Upstream | License | 🐳 pulls | ⭐ | Notes |
|---|---|---|---|---:|---:|---|
| [x] | oauth2-proxy | oauth2-proxy/oauth2-proxy | 🟢 MIT | 97M | 15k | k8s auth sidecar, ubiquitous, CG-gated (#393) |
| [x] | flux (CLI) | fluxcd/flux2 | 🟢 Apache-2.0 | 3.8M | 8k | GitOps, CG-gated — embeds install manifests (kustomize bundle at build) |
| [x] | kustomize | kubernetes-sigs/kustomize | 🟢 Apache-2.0 | 12M | 12k | CI/CD standard, CG-gated — monorepo, `kustomize/vX` tag |
| [x] | sops | getsops/sops | 🟢 MPL-2.0 | — | 22k | secrets in CI, CG-gated |
| [x] | crane | google/go-containerregistry | 🟢 Apache-2.0 | — | 4k | registry ops, heavy CI use |
| [x] | kubeseal | bitnami/sealed-secrets | 🟢 Apache-2.0 | — | 9k | sealed-secrets CLI (canonical repo, not bitnami-labs 301) |
| [x] | cmctl | cert-manager/cmctl | 🟢 Apache-2.0 | — | 1k | cert-manager CLI — the "klone build" note below was wrong: `go_cmctl_main_dir := .` builds the repo root directly with four plain `-X` ldflags (`make/00_mod.mk`); klone only vendors cert-manager's own shared Makefile tooling, it is not a build dependency. Generated API-conversion code ships pre-committed. |

**Reclassified out of Tier 1 (not clean Go single-binaries — moved to "deferred"):**
- **pomerium** — huge demand (1.6B pulls) but `//go:embed`s an arch-specific **Envoy** binary as its data plane → Tier-3-complexity build, own effort.

## Tier 2 — solid demand, easy Go CLIs

| ✓ | Image | Upstream | License | 🐳 pulls | ⭐ | Notes |
|---|---|---|---|---:|---:|---|
| [x] | helmfile | helmfile/helmfile | 🟢 MIT | — | 5k | declarative Helm, CD pipelines |
| [x] | regctl | regclient/regclient | 🟢 Apache-2.0 | — | 2k | registry client, CI |
| [x] | stern | stern/stern | 🟢 Apache-2.0 | — | 5k | multi-pod log tail (borderline: often local) |
| [x] | kube-vip | kube-vip/kube-vip | 🟢 Apache-2.0 | — | 3k | control-plane VIP + LB for bare metal — shipped; runs as root (NET_ADMIN/NET_RAW for netlink+ARP) |

## Tier 3 — high demand, heavier builds (deliberate; fills thin DB/proxy/app categories)

Real container demand, but C/Rust/C++/Node — each is its own effort, not a crank. Sequence
by effort. Fills the catalog's thinnest categories (databases, proxies, apps).

| ✓ | Image | Upstream | License | Build | 🐳 pulls | ⭐ | Notes |
|---|---|---|---|---|---:|---:|---|
| [x] | pgbouncer | pgbouncer/pgbouncer | 🟢 ISC | C | 20M | 4k | Postgres pooler (thin DB cat) — shipped; underscore tags (tag-rewrite) |
| [x] | unbound | NLnetLabs/unbound | 🟢 BSD | C | 12M | 5k | DNS resolver — shipped; `--sbindir=/usr/bin`, builtin evloop, local-data smoke test |
| [ ] | ~~varnish~~ | varnishcache/varnish-cache | 🟢 BSD | C | 21M | 4k | **Deferred → see below.** varnishd compiles VCL with `cc` at runtime → needs gcc+binutils+headers in prod (breaks the shell-less/minimal thesis). |
| [ ] | apisix | apache/apisix | 🟢 Apache-2.0 | C/Lua/OpenResty | 37M | 17k | API gateway (harder: OpenResty) |
| [x] | vaultwarden | dani-garcia/vaultwarden | 🟡 AGPL-3.0 | Rust | 304M | 64k | self-hosted Bitwarden — shipped |
| [x] | kvrocks | apache/kvrocks | 🟢 Apache-2.0 | C++ | 3.5M | 4k | Redis-on-RocksDB — shipped |
| [x] | patroni | patroni/patroni | 🟢 MIT | Python | — | 9k | Postgres HA — shipped; first Python-daemon pattern |
| [ ] | ~~woodpecker~~ | woodpecker-ci/woodpecker | 🟢 Apache-2.0 | Go+frontend | 2.7M | 7k | **Blocked → see below.** |
| [x] | zipkin | openzipkin/zipkin | 🟢 Apache-2.0 | JVM-jlink | 60M | 17k | distributed tracing — shipped; Spring Boot fat jar EXPLODED so its 157 bundled jars are scannable/patchable |
| [x] | timescaledb | timescale/timescaledb | 🟢 Apache-2.0 (APACHE_ONLY=1) | C/CMake (Postgres ext) | 123M | 19k | time-series Postgres extension — shipped 2026-10-15, see below for why it needed its own image instead of folding into postgres-slim |

## Deferred / heavier efforts (own project, not a batch)

| Image | Reason |
|---|---|
| varnish | varnishd compiles VCL → C → `.so` by invoking `cc` at runtime (`VCC_CC="exec cc … -fpic -shared -o %o %s"`), on every config load. A working prod image must therefore ship gcc + binutils + C headers + varnish's headers — a permanent compiler/attack-surface that breaks the "no compiler, minimum packages" thesis (Chainguard ships the toolchain for the same reason). Revisit only as a deliberate, documented exception, or pick a compiler-free HTTP-cache alternative. |
| kubescape | Go, but a large build — needs ~40 G local disk freed (stale `/tmp/bubblewrap-guest-*`). Recipe already generated in batch-b; onboard once disk allows. |
| pomerium | 1.6B pulls but `//go:embed`s an arch-specific Envoy binary (data plane). Needs an Envoy-fetch step + cross-arch handling — Envoy-image-class effort, not a clean crank. |
| cert-manager (core) | Multi-image (controller + webhook + cainjector + startupapicheck + acmesolver). High demand, in-cluster. Mirror the upstream image split — own effort after Tier 1. |
| flux (controllers) | source/kustomize/helm/notification-controller, separate repos. Multi-image, in-cluster. Own effort. |
| uptime-kuma | 166M pulls (MIT) but Node/yarn frontend → the bwrap frontend quagmire (see grafana). Backend-from-source + prebuilt frontend assets, own effort. |
| pgadmin4 | **Blocked — frontend-in-bwrap, verified 2026-10-14.** Upstream's own `Dockerfile` builds `web/` with `yarn install --immutable && yarn run bundle` in a Node stage; no prebuilt JS bundle is committed to the repo and no sdist/wheel ships one either. Same shape as alloy/authelia. argocd was in this same bucket from-source (embeds a yarn-built React UI) but shipped anyway via Wolfi's pre-built package instead — see Tier W2 below, same resolution as kong/couchdb avoiding their own from-source build problems. |
| apisix | **Blocked, verified 2026-10-16.** Wolfi packages `apisix-ingress-controller` (the Kubernetes controller, Go) but not bare `apisix` itself (the OpenResty/Lua data plane) — confirmed against the live APKINDEX, no `apisix`/`apisix-N.N` package of any kind exists. Building apisix from source means building the full OpenResty+LuaJIT stack ourselves, the same class of runtime-config-compile concern that keeps varnish deferred (apisix's routes/plugins are Lua evaluated at request time, not compiled upfront, so this needs its own licensing/attack-surface read before attempting — not a quick crank). Revisit only as a deliberate, documented exception like varnish, or wait for Wolfi to package it. |
| woodpecker (server) | **Blocked — frontend-in-bwrap, verified 2026-10-15.** `web/` is source-only (`src/`, `package.json`, `pnpm-lock.yaml`, no `dist/`), and `web/web.go`'s `//go:embed all:dist/*` (the default, non-`external_web`-tagged build) hard-requires that directory at compile time. Upstream's own `make build-server` depends on `build-ui` (pnpm). Confirmed via `make build-agent`/`make build-cli`: **those two targets never touch `web/` at all** (plain `CGO_ENABLED=0 go build ./cmd/agent`\|`./cmd/cli`, no frontend dependency) — but the agent/cli alone don't serve the "self-hosted CI server" demand this item tracks (nobody runs just an agent with no server to connect to), so not shipped as a consolation. Revisit only if there's standalone demand for the agent/cli, or the frontend-in-bwrap pattern gets solved generally. |

## Deprioritized — popular but low container demand (laptop / CLI / embedded)

`k9s` (terminal UI) · `dive` (image inspector) · `age` (local crypto CLI) · `duckdb`
(embedded lib, not a server) · `zig`/`erlang`/`lua` (languages — official base images exist).
Add later only on explicit demand.

## Avoided — non-OSS licenses (🔴)

MongoDB / Elasticsearch (SSPL) · CockroachDB / Dragonfly (BSL). Use permissive forks if a
real need appears (e.g. `kvrocks`/`valkey` cover the Redis/BSL gap).

## Existing 🔴 exposures to resolve (pre-existing, tracked separately)

- `redis-slim` declares SSPL-1.0 but 8.x is tri-licensed → re-declare AGPL-3.0-only.
- `consul` 2.0.0 = BUSL-1.1 (no OSS fork) → keep-vs-drop decision pending.

---

## Road to 100 — remaining batches (F–K), policy × usage × license

Ordered by our **proven build templates first** (fastest impact-per-effort), then demand.
Policy filter = buildable under the shell-less/minimal thesis: ✅ static-Go binary · clean
C daemon (no *runtime* compiler — the varnish lesson) · JVM-jlink · interpreter ·
binary-repackage. Excluded from the 100-path: frontend-in-bwrap (grafana/argocd/uptime-kuma),
runtime-compiler (varnish), tangled force-bump graphs, huge-disk C++ (clickhouse), and
🔴 SSPL/BUSL/EULA. This section is a completed build log — the 100 target was reached and
the catalog now stands at 108.

### Batch F — static Go (the crank) → 88   [DONE]
| Image | Upstream | License | Build notes |
|---|---|---|---|
| external-dns | kubernetes-sigs/external-dns v0.21.0 | 🟢 Apache | main `.`, CGO=0, `-X …/pkg/apis/externaldns.Version` |
| velero | vmware-tanzu/velero v1.18.2 | 🟢 Apache | main `./cmd/velero`, CGO=0, `…/pkg/buildinfo.Version` |
| kaniko | GoogleContainerTools/kaniko v1.24.0 | 🟢 Apache | main `./cmd/executor` (binary `executor` → /kaniko/executor), `…/pkg/version.version` |
| step-ca | smallstep/certificates v0.30.2 | 🟢 Apache | main `./cmd/step-ca`, CGO=0 (drops pkcs11 KMS), `-X main.Version`; server |
| skopeo | containers/skopeo v1.23.0 | 🟢 Apache | module `go.podman.io/skopeo`; CGO=0 + `-tags containers_image_openpgp` drops libgpgme/btrfs |

### Batch G — clean C daemon (pgbouncer/unbound template) → 93   [DONE]
| Image | Upstream | License | Build notes |
|---|---|---|---|
| dnsmasq | Wolfi `dnsmasq` 2.93 | 🟡 GPL-2.0-or-later | **apko-only** — Wolfi packages it, so no melange recipe and no `versions.yaml` row (classified `wolfi-rolling`). Flag-driven: the package ships no config and apko cannot author file contents, so `--conf-file=` disables config lookup and `--log-facility=-` moves logs off syslog. |
| keepalived | acassen/keepalived 2.4.3 | 🟡 GPL-2.0-or-later | source-built; `--disable-dbus --disable-snmp --with-init=none`, `--sbindir=/usr/bin` (usrmerge). Needs CAP_NET_ADMIN/NET_RAW/NET_BROADCAST at runtime — still runs as nonroot 65532. `github-tags` needs `strip-prefix: 'v'`, **not** `strip-v` (that key is only read by other source types). |

Fills thin **Infrastructure**.

### Batch H — JVM-jlink (kafka/zookeeper template)
cassandra (🟢 wide-column DB, Java-17 + jamm agent) · solr (🟢 search, Java-21) ·
pulsar (🟢 messaging, Java-21) · flink (🟢 stream processing, Java-21) — **all DONE**.
All Apache. Fills thin DB/search/messaging.

### Batch I — Rust (qdrant/vector precedent, own effort each)
vector (🟢 MPL-2.0, observability pipeline) · vaultwarden (🟡 AGPL-3.0, Bitwarden
server; ~304M pulls) — **both DONE**.

### Batch J — Erlang / Python
patroni (🟢 MIT, Postgres HA — new Python-daemon pattern) — **DONE**.
couchdb (🟢 Apache, Erlang — rabbitmq precedent) remaining.

### Batch K — own-effort revisit
cmctl shipped 2026-10-14 (the klone build was never a real blocker — see Tier 1 note).
Remaining: one of {cert-manager core (multi-image) / pomerium (Envoy fetch) / apisix (OpenResty)}.

Batches H–K name more candidates than the 4 slots left to 100; the last slots go to
whichever land first.

**Beyond the 100-path (deliberate exceptions, not scheduled):** varnish (runtime cc), grafana/argocd/uptime-kuma
(frontend-in-bwrap), clickhouse/kubescape (disk-cap). See the deferred table above.

## Wave 2 — beyond 108 (demand-ranked, re-surveyed 2026-08-30)

Candidate survey after the 100 target was met. Same lens as above (license ·
container demand · use case), with one new input: **many of these already have a
Wolfi package**, which moves them from "own effort" into the cheapest bucket we
have (apko-only, `dnsmasq`/`vector` precedent — no melange recipe, no
`versions.yaml` row, just an `autoupdate-coverage.yaml` classification).

Pull counts are Docker Hub `pull_count` read on 2026-08-30; treat as
order-of-magnitude (cumulative, CI/bot-inflated).

### Tier W1 — apko-only from an existing Wolfi package (cheapest crank)

Verified present in the Wolfi `x86_64` APKINDEX on 2026-08-30. `(v)` = versioned
package ⇒ `wolfi-versioned`; `(r)` = unversioned/rolling ⇒ `wolfi-rolling`.

| ✓ | Image | Wolfi package | License | 🐳 pulls | Category | Notes |
|---|---|---|---|---:|---|---|
| [ ] | wordpress | `wordpress` (r) + `wordpress-oci-entrypoint` | 🟡 GPL-2.0-or-later | 1.5B | Apps | Largest single demand number in the survey. Pairs with our `php`/`httpd`; Wolfi ships the OCI entrypoint too. Fills the thinnest category (Apps, 6). Note: shipped separately as our own `wordpress` (php-fpm, not this Wolfi package) — see W3 note below on why sonarqube/nextcloud didn't follow the same cheap path. |
| moved → W3 | sonarqube | `sonarqube` (r) | 🟡 LGPL-3.0 | 1.2B | K8s, CI & IaC | **Reclassified 2026-09-28: not W1.** See Tier W3. |
| moved → W3 | nextcloud | `nextcloud-server-33` (v) | 🟡 AGPL-3.0 | 1.0B | Apps | **Reclassified 2026-09-28: not W1.** See Tier W3. |
| [x] | maven | `maven-3.10` (v) + `openjdk-27-default-jdk` | 🟢 Apache-2.0 | 767M | Languages & Runtimes | **Shipped (batch 5c).** Full JDK (javac), not our `java` JRE. `/usr/bin/mvn` is a `#!/bin/sh` launcher, so it carries `busybox` only (couchdb-style exception). The JDK pin moves with the java image's OpenJDK PR, so a new JDK is CI-tested on maven before it lands. |
| [x] | kong | `kong` (r) + coreutils + busybox | 🟢 Apache-2.0 | 359M | Web Servers & Proxies | **Shipped 2026-09-28.** Not `kong-entrypoint` (needs bash for KONG_* env translation that CLI/env overrides already do). Two real gaps found in the Wolfi package: LuaJIT's shared lib isn't on the default loader path (needs `LD_LIBRARY_PATH`), and `kong start` shells out `ulimit -n` internally — carries `busybox` only (never bash) for that one call, same exception shape as the postgres family. |
| [x] | neo4j | `neo4j-2025.12` (v) | 🟡 GPL-3.0 | 322M | Databases | **Shipped** (source-built, ahead of this survey). |
| [x] | gradle | `gradle-9` (v) + `openjdk-27-default-jdk` | 🟢 Apache-2.0 | 300M | Languages & Runtimes | **Shipped (batch 5c).** Same shape as maven (busybox launcher exception, JDK moves with the java image). Not on the `default-jdk` virtual: Gradle often refuses a JDK newer than it supports, so a JDK major must arrive as a tested PR. |
| [x] | perl | `perl` (r) | 🟡 Artistic-1.0 / GPL-1.0+ | 255M | Languages & Runtimes | **Shipped** (source-built, ahead of this survey). |
| [x] | couchdb | `couchdb-3.3` (v) + busybox | 🟢 Apache-2.0 | 205M | Databases | **Shipped 2026-09-28.** `/usr/bin/couchdb` is itself a `#!/bin/sh` launcher script that builds the `erlexec` command line — no way to start it without a shell, so it carries `busybox` only (never bash), same exception shape as the postgres family. No admin account ships by default (CouchDB refuses to boot without one) — mount your own `local.ini`. |
| [x] | argo-cd | `argo-cd-3.4` + `-repo-server` (v) | 🟢 Apache-2.0 | 148M | K8s, CI & IaC | **Shipped 2026-10-16, as two images.** Wolfi packaging removes the yarn-frontend build entirely - `argo-cd-3.4` is a pure static Go binary, no `D:` deps at all, genuinely shell-less. `argo-cd-3.4-repo-server` carries real runtime deps (git/git-lfs/gnupg/helm~3/kustomize/openssh/tzdata) as apk dependencies, and its own packaged entrypoint (`uid_entrypoint.sh`) needs a shell to patch `/etc/passwd` for an arbitrary runtime UID - bypassed entirely by setting `run-as: 65532` directly and execing `/usr/local/bin/argocd-repo-server` (the `-compat` package's symlink set) as the entrypoint, so this image is shell-less too despite the tooling. Verified for real, not assumed: built and smoke-tested locally (prod+dev, both images, x86_64) - repo-server actually boots and opens its gRPC port on :8081 with no shell present. |
| [x] | rust | `rust-1.99` (v) + gcc/binutils/glibc-dev | 🟢 MIT OR Apache-2.0 | 143M | Languages & Runtimes | **Shipped (batch 5c).** Builder-shaped like `go`, and shell-less: rustc execs `cc` directly. `rust-1.N` bumps auto-merge like Go. |
| [x] | erlang | `erlang-28` (v) | 🟢 Apache-2.0 | 65M | Languages & Runtimes | **Shipped** (source-built, ahead of this survey). |
| [x] | meilisearch | source-built | 🟢 MIT | 51M | Databases | Wolfi lagged seven releases, so v1.53.2 was built from source using the established Rust pattern. |
| [x] | temporal | source-built (temporal-server/-admin-tools/-ui-server) | 🟢 MIT | 47M | Apps | **Shipped** (source-built, three images, ahead of this survey — not the single apko-only `temporal` package this row originally named). |

**Also packaged in Wolfi, parked deliberately:** `argo-workflows` (🟢 Apache — take
with argo-cd or not at all), `mattermost-11.4` (⚠️ mixed AGPL + Mattermost Source
Available License in the same tree — needs a license read before onboarding),
`apisix-ingress-controller` (🟢 Apache — note Wolfi packages the *controller*,
not apisix itself, so the Tier-3 apisix entry above is unchanged).

**Harbor — partially shipped, 2026-10-24.** `harbor-2.14-portal` (UI + nginx
reverse proxy) shipped as `harbor-portal`: cheap to build and smoke-test, same
shape as our other nginx-fronted apko images. The rest of the stack
(`harbor-2.14` core, `harbor-2.14-jobservice`, `harbor-2.14-registryctl` +
`harbor-registry`) remains deliberately deferred: none of those binaries has a
graceful `--version`/`--help` exit — every invocation falls straight into full
startup, which reads `conf/app.conf`/`config.yml` and then needs live
Postgres **and** Redis to get anywhere. A real smoke test for those three means
a 3-container compose plus hand-authored config, not a `make test-<name>`
one-liner — genuinely the "own effort like cert-manager" scope the original
entry called out, confirmed empirically (binaries extracted and run directly)
rather than assumed from the packaging.

### Wave 3 survey — verified 2026-09-07

Re-checked every W1/W2 candidate against the **live** Wolfi APKINDEX (120,016
packages) and a Chainguard free-tier probe, after the W1 table was found wrong
twice: it listed a `gitlab-runner-18.11` package that was actually
`gitlab-agent-*` (a different product), and a bare-name APKINDEX grep misses
versioned packages entirely. Method that actually works — check three things,
not one:

```
grep -x  "P:<name>"        APKINDEX   # exact package name
grep -E  "^P:<name>-[0-9]"  APKINDEX   # versioned package (gitlab-runner-19.3)
grep -E  "^p:(.* )?<name>=" APKINDEX   # a DIFFERENT package that provides the name
```

The Chainguard probe (validated against known-free nginx/python/static, which
all return 200) is an anonymous pull-token request against
`cgr.dev/v2/chainguard/<name>/manifests/latest`.

**Already free from Chainguard — dropped from the plan.** These were the
roadmap's "near-zero effort, very high demand" picks, and there is no reason to
publish a second free hardened build of something already free elsewhere:

| Image | 🐳 pulls | Why dropped |
|---|---:|---|
| wordpress | 1.5B | `cgr.dev/chainguard/wordpress` returns 200 anonymously |
| maven | 767M | free |
| gradle | 300M | free |
| rust | 143M | free |

**Gated on Chainguard and packaged in Wolfi** — the cheap, high-demand bucket.
Pull counts read from Docker Hub on 2026-09-07:

| Image | 🐳 pulls | License | Category | Note |
|---|---:|---|---|---|
| sonarqube | 1.3B | 🟡 LGPL-3.0 | K8s, CI & IaC | Heavier than the packaging suggests: bundles Elasticsearch, needs an external Postgres |
| nextcloud | 1.1B | 🟡 AGPL-3.0 | Apps | `nextcloud-server-33` (+ `-apache2-config`). PHP-FPM |
| kong | 360M | 🟢 Apache-2.0 | Web Servers & Proxies | The Wolfi package removes the OpenResty/Lua build that keeps apisix deferred |
| neo4j | 323M | 🟡 GPL-3.0 | Databases | Graph DB — a category with zero coverage today |
| perl | 255M | 🟡 Artistic/GPL | Languages & Runtimes | Trivial; the last mainstream scripting runtime missing |
| couchdb | 205M | 🟢 Apache-2.0 | Databases | |
| erlang | 66M | 🟢 Apache-2.0 | Languages & Runtimes | Companion to rabbitmq |
| meilisearch | 52M | 🟢 MIT | Databases | **Shipped source-built** because Wolfi lagged seven upstream releases. |
| temporal | 48M | 🟢 MIT | Apps | Durable execution; fills the thinnest category |
| cert-manager · keda · karpenter · harbor · zot | — | 🟢 Apache-2.0 | K8s, CI & IaC | All in Wolfi, all gated on Chainguard. **No pull counts exist** — they publish to quay/ghcr/registry.k8s.io, so demand cannot be ranked the way the rest of this table is. (argo-cd was in this row too — **shipped 2026-10-16**, see Tier W2. keda and zot shipped since; harbor's portal component shipped 2026-10-24, core/jobservice/registryctl still deferred — see the Harbor note above.) |

**The finding that shapes the next wave:** the source-built well has run dry at
the top of the demand curve. Every remaining high-demand candidate is either
Wolfi-packaged (so apko-only), blocked by a frontend build (alloy, authelia,
woodpecker), or already free from Chainguard. What is left to build from source
is genuinely hard and much lower demand: influxdb (1.2B, but that number is
v1/v2 — current upstream is a Rust rewrite), apisix (37M, OpenResty), emqx
(Erlang, licence read needed), fluentd (Ruby). kvrocks and timescaledb (split
licence, shipped 2026-10-15 via upstream's own `-DAPACHE_ONLY=1` flag) are
done; pgadmin4 and woodpecker (both frontend-in-bwrap) are blocked, see above.

So Wave 3 is a **decision**, not a queue: continue insisting on source builds
and accept far lower demand per unit of effort, or take the apko-only route for
things Chainguard gates. Note that apko-only is not a weaker product here — the
Wolfi package is free, Chainguard's *image* is not, so a hardened signed
SBOM-attested rebuild of a gated image is exactly the gap this catalogue
exists to fill. It also keeps full auto-update coverage via
`autoupdate-coverage.yaml`, which `check-autoupdate` enforces.

### Tier W2 — source-built Go (the proven crank; no Wolfi package)

| ✓ | Image | Upstream | License | 🐳 pulls | Category | Notes |
|---|---|---|---|---:|---|---|
| [x] | gitlab-runner | gitlab-org/gitlab-runner | 🟢 MIT | 3.6B | K8s, CI & IaC | **Shipped** — source-built. Wolfi *does* ship it as the versioned `gitlab-runner-19.3`, which `p:`-provides the bare name, so `provider-priority: 100` was mandatory; without it apko silently installed Wolfi's binary over ours. versions.yaml uses `type: json` against the GitLab tags API. |
| [x] | buildkit | moby/buildkit | 🟢 Apache-2.0 | 1.8B | K8s, CI & IaC | **Shipped** — source-built. `provider-priority: 100` needed too (Wolfi's `buildkitd` provides `buildkit`). buildkitd is the only CGO_ENABLED=1 build in the catalogue, to keep upstream's `seccomp` tag; `libseccomp-static` keeps it static. Runs as **root** — it refuses unprivileged uids, and the rootless path needs setuid newuidmap Wolfi does not ship setuid. |
| [ ] | ~~alloy~~ | grafana/alloy | 🟢 Apache-2.0 | 388M | Observability | **Blocked — frontend-in-bwrap, verified 2026-09-06.** `internal/web/ui/dist` is NOT committed; `assets_builtin.go` is behind `//go:build embedalloyui` whose `go:generate` runs `npm ci && npm run build`, and the `!embedalloyui` fallback serves from a runtime filesystem path that will not exist in the image. So there is no UI-bearing build without npm in the sandbox. Demand is real (inherits EOL promtail 2.8B + grafana-agent 470M) — reconsider if we ever take on a frontend build pattern. |
| [ ] | ~~authelia~~ | authelia/authelia | 🟢 Apache-2.0 | 81M | Web Servers & Proxies | **Blocked — frontend-in-bwrap, verified 2026-09-06.** `internal/server/public_html` contains only 3 files (index.html + the openapi pair); the React bundle is built from `web/` by pnpm and is not in the tarball. Same blocker as alloy. |
| [x] | syncthing | syncthing/syncthing | 🟢 MPL-2.0 | 346M (two repos) | Infrastructure | **Shipped** — confirmed the easiest build in this table. `CGO_ENABLED=0` picks the pure-Go `modernc.org/sqlite` driver v2.x needs; the web GUI is `.gitignore`'d upstream and regenerated by `script/genassets.go`, which is plain Go — no npm step. Built `-tags noupgrade` like upstream's own container. |
| [x] | nsq | nsqio/nsq | 🟢 MIT | 63M | Caches, Queues & Messaging | **Shipped** — was indeed about an hour. Ships all nine upstream binaries for drop-in parity with `nsqio/nsq`; nsqadmin's web assets are committed pre-built and pulled in via `go:embed`. Note upstream is quiet (v1.3.0, Dec 2023), so its auto-update loop will be idle by design. |

### Tier W3 — heavier / needs a decision

| Image | Why it's not W1/W2 |
|---|---|
| influxdb | 1.1B pulls on `library/influxdb`, but that number is v1/v2 (Go, MIT); current upstream is **InfluxDB 3 Core in Rust** (🟢 Apache-2.0), no Wolfi package, and our time-series slot is already served by prometheus/mimir/victoria-metrics/thanos. Worth it only if we want line-protocol coverage. |
| emqx | 47M pulls, but the repo is `NOASSERTION` (Apache core + BSL-ish enterprise pieces) and it's a large Erlang build. License read required first. |
| pgadmin4 | **Blocked — frontend-in-bwrap, verified 2026-10-14.** 444M pulls (🟢 PostgreSQL license), but there is no prebuilt frontend: upstream's own `Dockerfile` builds `web/` from source with `yarn install --immutable && yarn run bundle`. Moved to the deferred table above. |
| nextcloud | **Reclassified from W1, verified 2026-09-28.** `nextcloud-server-33` (307MB) bundles the full upstream Docker entrypoint model: Apache + PHP-FPM + cron + `docker-entrypoint-hooks.d` + `su-exec`, designed to boot as **root**, fix ownership, then `su -p "$user"` to a www-data-equivalent account for the actual server process — except that account does not exist in this package's `/etc/passwd`. That's an architecture mismatch with our nonroot-by-default model, not a config tweak: needs either a real user added at the apko layer plus reworking the entrypoint's privilege-drop assumptions, or accepting a root-then-drop exception like the postgres family but scoped to a much bigger, more stateful app (occ install flow, external DB requirement, persistent config/data volumes). Own effort, like harbor/argo-cd. |
| sonarqube | **Reclassified from W1, verified 2026-09-28.** `sonarqube-10` (874MB) hard-depends on `bash`, `systemd-dev`, `zstd-dev`, and its own `sonarqube-startup` wrapper package — heavier packaging than a plain Java web app suggests. Bundles Elasticsearch internally and needs an external Postgres to run at all, so a meaningful smoke test is a multi-container compose, not a single `docker run`. Own effort, like harbor/argo-cd. |

### Confirmed avoid (🔴 non-OSS) — checked in this survey

`terraform` (492M) · `vault` (554M) · `nomad` · `boundary` · `waypoint` — all
BUSL-1.1; already covered by our `opentofu` and `openbao`. `elasticsearch` /
`kibana` / `logstash` — Elastic License; covered by `opensearch`. `redpanda`
(35M) — BSL. `n8n` — Sustainable Use License. No change to the policy.

### Suggested first PR out of this survey

Six images, all W1, no new build template, spanning four categories:
**gitlab-runner · wordpress · maven · gradle · kong · perl** — the two largest
demand numbers we're missing, the two cheapest Languages entries, and the first
addition to Web Servers & Proxies since oauth2-proxy.

**2026-09-28 batch:** kong + couchdb shipped (PR #779). sonarqube and nextcloud
were pulled from this wave after inspection showed they need real design work
(see the Tier W3 entries above), not a quick apko-only crank — don't onboard
either from this table's original notes without re-reading the W3 entry first.

## Wave 4 — the road to 150 (2026-10-28)

**Finding that reshaped this wave: much of public Wolfi is frozen.** A large set
of packages stopped receiving builds around 2026-06-03..05, and their recipes
were removed from `wolfi-dev/os` in one bulk commit (`bfd2fb34`, 2026-06-11).
Every candidate below still has a Wolfi package, but each one is 1-5 minors
behind upstream with a last build in early June — while actively maintained
packages (`nginx-mainline`, `bun`, `openjdk-21`, `sqlite`) still rebuild weekly.
An apko-only image on a frozen package passes `check-autoupdate`
(`wolfi-rolling`) yet never receives another update or CVE fix, so **all ten
are source-built** (meilisearch precedent). Before any future apko-only
onboarding, check the package's `t:` build timestamp in the live APKINDEX and
compare its version with upstream's latest release.

| Batch | Image | Upstream | Version | Category |
|---|---|---|---|---|
| 150a | prometheus-operator | prometheus-operator/prometheus-operator | 0.94.2 | K8s, CI & IaC |
| 150a | kube-rbac-proxy | brancz/kube-rbac-proxy | 0.23.1 | K8s, CI & IaC |
| 150a | cadvisor | google/cadvisor | 0.60.6 | Observability |
| 150a | nginx-prometheus-exporter | nginx/nginx-prometheus-exporter | 1.5.3 | Observability |
| 150a | memcached-exporter | prometheus/memcached_exporter | 0.18.0 | Observability |
| 150b | sealed-secrets (controller) | bitnami/sealed-secrets | 0.41.2 | K8s, CI & IaC |
| 150b | cloudnative-pg | cloudnative-pg/cloudnative-pg | 1.30.1 | Databases |
| 150b | argo-rollouts (controller) | argoproj/argo-rollouts | 1.10.1 | K8s, CI & IaC |
| 150b | trust-manager | cert-manager/trust-manager | 0.26.0 | K8s, CI & IaC |
| 150b | chartmuseum | helm/chartmuseum | 0.16.6 | Infrastructure |

All Apache-2.0, none free on `cgr.dev/chainguard`. Skipped: `atlantis` (Wolfi
package depends on BUSL `terraform`), the flux controllers (kustomize-controller
needs busybox + git + gnupg at runtime — do the four together as their own set),
cert-manager core (multi-image split, see Deferred).

**Existing images on frozen Wolfi packages — migrated to source builds
(2026-10-31, #1037–#1040):**

| Image | Frozen Wolfi | Source-built | PR | Build notes |
|---|---|---|---|---|
| keda | 2.19.0 | 2.21.0 | #1037 | Go, CGO off; generated code is committed upstream |
| karpenter | 1.12.1 | 1.15.1 | #1037 | Go, `aws/karpenter-provider-aws ./cmd/controller` |
| argo-cd | 3.4.3 | 3.5.6 | #1038 | web UI built with pnpm + webpack and `go:embed`'ed; melange fails if it is not embedded |
| argo-cd-repo-server | 3.4.3 | 3.5.6 | #1038 | same binary without the UI; toolchain from maintained Wolfi (`helm-4`, not the frozen `helm-3`) |
| harbor-portal | 2.14.2 | 2.14.6 | #1038 | Angular via `npm install` (npm 12 rejects upstream's lockfile for `npm ci`); `python-3.11` for node-gyp on aarch64 |
| kong | 3.9.2 | 3.9.4 | #1040 | upstream Bazel build; Wolfi's OpenSSL patch inlined; Bazel output root under `/tmp` (melange cannot scan its root-owned server dir) |
| vector | 0.56.0 | 0.61.0 | #1039 | Rust, default features, system OpenSSL, thin LTO / 16 CGU to fit a 4-core runner; needs `git` for `build.rs` |

Two lessons from this batch that apply to every future source build:
- **`openssl-dev` resolves to OpenSSL 4.0** — `openssl-4.0-dev` provides
  `openssl-dev` at a higher version than the real 3.6 package. C code written
  for OpenSSL 3 (nginx 1.25 in OpenResty, curl 8.17) fails on the now-opaque
  ASN1 types. kong and vector pin `openssl-dev<4`. 18 other images still ask
  for bare `openssl-dev`; at least haproxy and ruby build fine against 4.0, the
  rest are unverified until they next rebuild.
- **Any `build.yml` job-logic change triggers a full rebuild**, and the full
  melange matrix (2 arches × 135+ images) is over GitHub's 256-job matrix limit,
  so the job is silently never created. Keep image PRs' `build.yml` diffs to the
  image lists only.

## Batch 5 — Bitnami gaps, demand-ranked (2026-11-10)

Source: the Bitnami images we do not cover (`site/src/data/bitnami-map.json`
gaps), ranked by Docker Hub pulls. Filtered out: SSPL/BSL (mongodb,
elasticsearch), images free on Chainguard (git), and deployment modes of
databases we already ship (redis-cluster/sentinel, postgresql-repmgr — patroni
covers Postgres HA). Wolfi's packages for all of these are frozen or absent, so
every one is a source build.

| Batch | Image | Pulls | License | Build | Status |
|---|---|---|---|---|---|
| 5b | apache-exporter | 19M | MIT | Go | PR #1112 |
| 5b | elasticsearch-exporter | 16M | Apache-2.0 | Go | PR #1112 |
| 5b | pgpool | 38M | HPND | C, autotools from the git tag | PR #1112 |
| 5b | phpmyadmin | 77M | GPL-2.0-only | PHP-FPM on PHP 8.3 | PR #1112 |
| 5c | azure-cli | 208M | MIT | Python, pip from source | batch 5c |
| 5c | ghost | 131M | MIT | Node app | batch 5c |
| 5c | fluentd | 62M | Apache-2.0 | Ruby gem | batch 5c |
| — | grafana | 72M | AGPL-3.0 | Go + frontend | needs a call on AGPL + a heavy build |

Lessons from 5c (shipped with maven, gradle and rust):
- **azure-cli's requirements file is a closure, not a constraint set.** It pins
  `portalocker 3.2.0` while `azure-cli-telemetry 1.1.0`'s PyPI metadata says
  `<3`, so resolving against it fails (`ResolutionImpossible`). Upstream's
  `install_full.sh` installs everything `--no-deps`; the recipe does the same.
- **Ghost needs `--legacy-peer-deps`.** `bookshelf@1.2.0` still declares a
  `knex <0.22` peer next to Ghost's `knex 3.x`; ghost-cli installs with yarn v1,
  which never enforced it. The npm package ships the built admin, so no
  frontend toolchain is needed.
- **apko (v1.1.6, local and CI) does not apply the sticky bit.** Every image's
  `/tmp` is declared `0o1777` but lands as `0777` (checked on maven and
  fluentd), and Ruby's `Dir.tmpdir` rejects a world-writable
  dir without it — fluentd's worker died with "could not find a temporary
  directory". fluentd sets `TMPDIR` to a private 0700 dir. Other images that
  call `Dir.tmpdir` / `mkstemp`-style checks may hit the same thing.
- **A source build on a toolchain line needs a guard, not a special case.**
  ghost pins `nodejs-24`, which `bump-toolchain-pins.sh` moves fleet-wide; its
  smoke test asserts the runtime satisfies Ghost's `engines.node`, so a bump to
  an unsupported Node fails the probe and the repair step holds it back.

Lessons from 5b:
- **Wolfi php-8.3 loads `mysqlnd` before `openssl`** (`10-mysqlnd.ini` sorts
  first) and its `mysqlnd.so` is not linked to libcrypto, so mysqli silently
  fails to load. phpmyadmin sets `PHP_INI_SCAN_DIR` to an ordered list it ships.
- **`postgresql-18-dev` pulls OpenSSL 4 headers**, so a C build that needs it
  cannot also pin `openssl-dev<4` (the two -dev packages collide). pgpool
  builds against OpenSSL 4.
- **pgpool.net no longer serves release tarballs**; build from the GitHub tag
  (needs autotools, bison, flex). The updater gained `{version_underscored}` for
  its `V4_7_3` tags.

## Batch 6 — Docker Hub official-image gaps (2026-11-17)

Source: Docker Hub's `library/` images ranked by pulls, minus OS bases, images
we ship under another name (mosquitto, java, go) and non-OSS licenses (mongo
SSPL, vault BSL, elasticsearch/kibana/logstash, sentry, couchbase).

| Batch | Image | Pulls | License | Build | Status |
|---|---|---|---|---|---|
| 6a | bash | 594M | GPL-3.0-or-later | Wolfi package (busybox utilities) | batch 6a |
| 6a | adminer | 412M | Apache-2.0 OR GPL-2.0-only | single PHP file on Wolfi PHP 8.5 | batch 6a |
| 6a | composer | 253M | MIT | Wolfi package on PHP 8.5 | batch 6a |
| 6a | groovy | 79M | Apache-2.0 | ASF binary on OpenJDK 25 JRE | batch 6a |
| 6a | jetty | 47M | EPL-2.0 OR Apache-2.0 | jetty-home on OpenJDK 25 JRE | batch 6a |
| 6a | tomee | 27M | Apache-2.0 | ASF webprofile on OpenJDK 25 JRE | batch 6a |
| 6b | mongo-express | 278M | MIT | Node app (ghost pattern) | deferred: no stable release since 1.0.2 (2023) |
| 6b | drupal | 211M | GPL-2.0-or-later | drupal.org tarball on Wolfi PHP 8.4 FPM | batch 6b |
| 6b | matomo | 141M | GPL-3.0-or-later | builds.matomo.org tarball on Wolfi PHP 8.4 FPM | batch 6b |
| 6c | busybox | 13.1B | GPL-2.0-only | Wolfi `busybox` (fresh, 1.38.0-r4 built 2026-11-23). Originally skipped as an OS base; added 2026-11-25. Not source-built: BusyBox releases every year or two and CVE fixes arrive as patches Wolfi carries, which `versions.yaml` (release-tracking) would never pick up. Wolfi's default build already omits the network applets (wget/nc/telnet are `busybox-full`). No entrypoint, `CMD /bin/sh` — the Docker Hub shape | batch 6c |
| — | influxdb | 1.1B | MIT / Apache-2.0 | Rust, own effort | not scheduled |

Lessons from 6a:
- **Composer cannot run shell-less.** It launches git and package scripts through
  Symfony Process, which goes through `/bin/sh`; `composer --version` works,
  `composer validate` dies with "Unable to launch a new process". busybox only,
  like maven. A version-only test would have shipped it broken.
- **Wolfi's PHP is fresh, our source-built `php` is too lean for apps.** Our
  php has no phar/ctype/zip; composer and adminer run on Wolfi's `php-8.5-*`
  packages, as phpmyadmin runs on 8.3. php-8.5's mysqlnd links libcrypto, so
  phpmyadmin's extension-order workaround is not needed on 8.5.
- **JVM servers can be shell-less** by writing the launcher's java command line
  into the entrypoint. TomEE's `catalina.sh` adds six `--add-opens`, the OpenEJB
  javaagent and JULI logging properties; JDK 25 additionally wants
  `--enable-native-access=ALL-UNNAMED` for Tomcat's JNI loader. Tests fail on
  any startup WARNING, which is how the missing `conf/conf.d` and Jetty
  `environments/` dirs were found.

Lessons from 6b:
- **mongo-express is deferred, not dropped.** Upstream's only current line is
  `1.1.0-rc-4`; the last stable release is 1.0.2 from 2023, which Docker's own
  image still ships. `check-upstream.sh` accepts only `N.N.N`, so an rc build
  could not have the live auto-update row every image needs, and 1.0.2 would
  ship three years of npm dependency CVEs. Revisit when 1.1.0 is tagged — the
  ghost pattern and a `github-releases-latest` row then apply unchanged.
- **Drupal and Matomo both run with read-only code and no shell entrypoint.**
  Drupal takes its database from an env-driven `settings.php`; a non-interactive
  `install_drupal()` with no database form completes against it with the file
  read-only, which `test-dev.sh` proves end to end on SQLite. Matomo's own
  `bootstrap.php` hook sets `PIWIK_USER_PATH`, which moves `config/`, `tmp/` and
  `misc/user/` to `/var/lib/matomo` for the UI, the tracker and `console` alike.
- **Wolfi's `pdo_mysql` needs `php-8.4-mysqlnd` listed explicitly.** Without it
  the extension fails with `undefined symbol: mysqlnd_get_client_info`, which
  php-fpm reports only as a startup warning. Both tests fail on any warning in
  `php-fpm -m`, because a missing-module check alone reads it as "not loaded".
- **Drupal renders PHP notices into the page, not the FPM log.** A FastCGI probe
  without `HTTP_USER_AGENT` triggered one before the session started and broke
  the next installer step; the test now fails on PHP error markup in the page.

## Wave 5 — Docker Hub demand beyond library/ (2026-11-21)

Source: Docker Hub pull counts for ~100 vendor namespaces (prom, grafana,
amazon, calico, portainer, selenium, otel, …), minus everything we ship, OS
bases, and the non-OSS set. Wolfi freshness checked against the live APKINDEX:
packages last built in June 2026 are frozen, so those candidates are source
builds even where Wolfi has a package.

| Batch | Image | Pulls | License | Build | Status |
|---|---|---:|---|---|---|
| 7a | curl | 6.8B | curl | Wolfi `curl` (fresh) | batch 7a |
| 7a | gatekeeper | 3.2B | Apache-2.0 | Go; Wolfi `gatekeeper-3.22` frozen | batch 7a |
| 7a | ollama | 204M | MIT | Wolfi `ollama` + `ollama-cpu` (fresh), CPU only | batch 7a |
| 7a | envoy-gateway | 74M | Apache-2.0 | Go; Wolfi frozen | batch 7a |
| 7a | whoami | 48M | Apache-2.0 | Go; not in Wolfi | batch 7a |
| 7a | falcosidekick | 38M | Apache-2.0 | Go; Wolfi frozen | batch 7a |
| 7a | aws-node-termination-handler | 175M | Apache-2.0 | Go; Wolfi frozen | batch 7a |
| 7b | amazon-cloudwatch-agent | 2.2B | MIT | Go; Wolfi frozen | batch 7b |
| 7b | aws-xray-daemon | 1.6B | Apache-2.0 | Go; Wolfi frozen | batch 7b |
| — | aws-efs-csi-driver | 1.3B | Apache-2.0 | Go; Wolfi frozen. Deferred from 7b: needs AWS's Python efs-utils + stunnel + nfs-utils at runtime, and `releases/latest` is a Helm-chart tag (needs a `github-tags` pattern) | own effort |
| 7b | aws-load-balancer-controller | 165M | Apache-2.0 | Go; Wolfi frozen | batch 7b |
| 7b | aws-ebs-csi-driver | 53M | Apache-2.0 | Go; Wolfi frozen; ships util-linux/e2fsprogs/xfsprogs/nvme-cli (bash comes with the -extra packages — declared exception) | batch 7b |
| 7c | otelcol-contrib | 1.4B | Apache-2.0 | Wolfi `opentelemetry-collector-contrib` (fresh, ahead of upstream) + `-compat`; no source build needed | batch 7c |
| 7c | percona-xtradb-cluster-operator | 2.7B | Apache-2.0 | Go; the image is also the init-container toolbox, so bash + busybox ship in prod (declared) | batch 7c |
| 7c | kong-ingress-controller | 403M | Apache-2.0 | Go; pairs with our kong | batch 7c |
| 7c | jruby | 52M | EPL-2.0/GPL/LGPL | jruby-dist on OpenJDK 25 (Wolfi's jruby-10.1 lags); shell-less java entrypoint | batch 7c |
| 7d | harbor (core, jobservice, registryctl, exporter + registry, trivy-adapter) | 30M+ each | Apache-2.0 | Go, one repo (src/) plus the distribution and trivy-adapter forks (Wolfi frozen); completes harbor-portal; needs a multi-container test | moved to 9f |
| 7c | postgis | 351M | GPL-2.0 | Wolfi `postgis-18` on the postgres-slim base; moves in lockstep with the postgres family; carries perl (postgis-18 dependency) | batch 7c |
| — | calico (node, cni, kube-controllers, typha) | 1.7B / 1.3B / 700M | Apache-2.0 | Go + BPF/iptables, multi-image | own effort |
| — | jenkins inbound-agent | 522M | MIT | JAR on JRE; agents need a shell + git (dev-shaped prod) | needs a call |
| — | selenium standalone-chrome | 528M | Apache-2.0 | Java + Chromium; Wolfi chromium frozen since June 2026 | blocked |
| — | falco | 88M | Apache-2.0 | C++ + kernel driver/eBPF | own effort |
| — | mediawiki / odoo / owncloud | 50–60M | GPL / LGPL / AGPL | PHP/Python apps (drupal/matomo pattern) | later |

Skipped: watchtower (repo archived 2025-12), kubernetes dashboard (archived),
portainer (frontend-in-bwrap), renovate (Node, heavy), n8n (Sustainable Use
License 🔴), cockroach/confluent cp-*/redpanda/arangodb/directus (BSL or
community licenses 🔴), dynamodb-local/filebeat (proprietary/Elastic 🔴).

## Wave 6 — Docker Hub official-image gaps, re-ranked (2026-11-26)

Source: all 141 `library/` images from docker-library/official-images, with live
Docker Hub pull counts (2026-11-26), minus what we ship (including renames:
golang, node, postgres, redis, openjdk/temurin/corretto, eclipse-mosquitto),
OS bases, and non-OSS licenses. Wolfi freshness from the live APKINDEX (a
package last built in June 2026 counts as frozen); upstream activity from the
GitHub API.

| Batch | Image | Pulls | License | Build | Status |
|---|---|---:|---|---|---|
| 8a | docker | 3.69B | Apache-2.0 | Wolfi `docker-cli` + buildx + compose (fresh). Prod is the non-root CLI; **dev is Docker-in-Docker** (`docker-29` + `dockerd-oci-entrypoint-29`, root + `--privileged`, a declared deviation from the dev-variant conventions) | batch 8a |
| 8a | rethinkdb | 78M | Apache-2.0 | Wolfi `rethinkdb` (rebuilt 2026-11-17; upstream releases are slow, last v2.4.4 in 2023-12) | batch 8a |
| 8a | gcc | 33M | GPL-3.0-or-later WITH GCC-exception-3.1 | Wolfi `gcc` + binutils + glibc-dev + make + pkgconf; builder-shaped like go/rust, shell-less | batch 8a |
| 8a | r-base | 12M | GPL-2.0-only OR GPL-3.0-only | Wolfi `R` + `R-dev`. Carries busybox (declared: `/usr/bin/R` is a `#!/bin/sh` launcher) and gcc/gfortran (R's own deps, so `install.packages()` builds from source) | batch 8a |
| 8b | joomla | 89M | GPL-2.0-or-later | joomla-cms release tarball on our PHP-FPM (drupal pattern) | moved to 9e |
| 8b | elixir | 69M | Apache-2.0 | precompiled release on our erlang image | batch 8b-1 |
| 8b | mediawiki | 50M | GPL-2.0-or-later | release tarball on our PHP-FPM; releases ship from Wikimedia's Gerrit, not GitHub releases | moved to 9e |
| 8b | yourls | 24M | MIT | release tarball on our PHP-FPM | moved to 9e |
| 8b | crate | 21M | Apache-2.0 | release tarball on our JRE (jetty/groovy pattern) | batch 8b-1 |
| 8b | julia | 17M | MIT | official binary release (glibc) | batch 8b-1 |

Not scheduled from this survey: pypy, percona-server and influxdb's `influx`
(Wolfi frozen since June 2026); aerospike and monica (AGPL — same call as
grafana); redmine (full Rails app); clojure (launcher scripts need bash);
xwiki, swift, haskell (heavy); varnish (needs a C compiler at runtime, see
above); mongo-express (no stable release); hello-world (a test stub). nextcloud
and sonarqube stay out of the cheap tier per the 2026-09-28 reclassification.

## Wave 7 — 25 images, ecosystem gaps (2026-11-28)

Source: live Docker Hub pull counts (2026-11-28) for exporter, identity, storage,
JVM and CMS namespaces, minus what we ship and the non-OSS set. Upstream
license, archive state and last release from the GitHub API; Wolfi freshness
from the live APKINDEX. Every candidate is either absent from Wolfi or frozen
since June 2026, so all 25 are source or release builds.

| Batch | Image | Pulls | License | Build | Status |
|---|---|---:|---|---|---|
| 9a | statsd-exporter | 125M | Apache-2.0 | Go, CGO off (memcached-exporter template); not in Wolfi | batch 9a |
| 9a | graphite-exporter | 114M | Apache-2.0 | Go, CGO off; not in Wolfi | batch 9a |
| 9a | kafka-exporter | 59M | Apache-2.0 | Go, CGO off (danielqsj); not in Wolfi | batch 9a |
| 9a | consul-exporter | 29M | Apache-2.0 | Go, CGO off; not in Wolfi | batch 9a |
| 9a | snmp-exporter | 23M | Apache-2.0 | Go, CGO off, ships upstream's generated `snmp.yml`; not in Wolfi | batch 9a |
| 9b | hydra | 432M | Apache-2.0 | Go, CGO + sqlite as upstream (gitea pattern); Wolfi frozen | batch 9b |
| 9b | kratos | 118M | Apache-2.0 | Go, CGO + sqlite; Wolfi frozen (and pre-CalVer 2.9.2) | batch 9b |
| 9b | oathkeeper | 92M | Apache-2.0 | Go, CGO off; not in Wolfi | batch 9b |
| 9b | keto | 52M | Apache-2.0 | Go, CGO + sqlite; not in Wolfi | batch 9b |
| 9c | k8s-sidecar | 1.46B | MIT | Python venv (azure-cli pattern); Wolfi frozen (2.7.3 vs 2.14.3) | batch 9c |
| 9c | local-path-provisioner | 247M | Apache-2.0 | Go, vendored; Wolfi frozen | batch 9c |
| 9c | velero-plugin-for-aws | 55M | Apache-2.0 | Go plugin + `cp-plugin` init entrypoint; Wolfi frozen | batch 9c |
| 9d | tika | 79M | Apache-2.0 | `tika-server-standard` jar on our JRE (jetty pattern); not in Wolfi | batch 9d |
| 9d | activemq-artemis | 8.5M | Apache-2.0 | `apache-artemis` bin tarball on our JRE; broker instance created at first start; not in Wolfi | batch 9d |
| 9d | wildfly | 15M | Apache-2.0 | release tarball on our JRE; Wolfi frozen (40 vs 42) | batch 9d |
| 9d | helm-exporter | 82M | Apache-2.0 | Go, CGO off (sstarcher); not in Wolfi. Added when the survey count came to 24 | batch 9d |
| 9e | joomla | 89M | GPL-2.0-or-later | release tarball on our PHP-FPM (drupal pattern); config from env | batch 9e |
| 9e | mediawiki | 50M | GPL-2.0-or-later | releases.wikimedia.org tarball on PHP-FPM; version from the GitHub mirror's tags | batch 9e |
| 9e | yourls | 24M | MIT | GitHub source archive (vendor/ committed) on PHP-FPM; MySQL only | batch 9e |
| 9f | harbor-core, harbor-jobservice, harbor-registryctl, harbor-exporter | 6–32M each | Apache-2.0 | Go, one repo (`src/`); completes harbor-portal | next (was 7d) |
| 9f | harbor-registry, harbor-trivy-adapter | 30M / 12M | Apache-2.0 | Go, goharbor's distribution and harbor-scanner-trivy forks | next (was 7d) |

Dropped during the survey: kubernetes-event-exporter (no release since
2024-02), act_runner (releases live on gitea.com, which versions.yaml cannot
follow), consul-template (BUSL 🔴), drone (non-OSS enterprise split), gotenberg
(needs Chromium, frozen in Wolfi), promtail (EOL with Loki 3.x), nginx-unprivileged
(our nginx is already non-root), trino (860 MB server tarball — needs a
connector-set decision before it fits a minimal image, own effort), superset/alloy/filebrowser/semaphore (frontend
builds, own effort each).

## Wave 8 — 31 images, CI/dev tooling and JVM/Python gaps (2026-12-03)

Source: live Docker Hub pull counts (2026-12-03) across ~140 candidates, minus
what we ship, the non-OSS set and earlier deferrals. Upstream license, archive
state and last release from the GitHub API; Wolfi freshness from the live
APKINDEX. Harbor (9f) is still open from Wave 7 and is its own effort.

| Batch | Image | Pulls | License | Build | Status |
|---|---|---:|---|---|---|
| 10a | git | 525M | GPL-2.0 | Wolfi `git` + openssh-client; busybox sh (git's run-command needs it) | merged #1314 |
| 10a | gitlab-runner-helper | 298M | MIT | Go, from gitlab-runner's own tarball; shares its versions row (lockstep) | merged #1314 |
| 10a | yq | 152M | MIT | Wolfi `yq` (rolling) | merged #1314 |
| 10a | socat | 95M | GPL-2.0 | C from source: Wolfi's package depends on bash for helper scripts | merged #1314 |
| 10a | openresty | 85M | BSD-2-Clause | C from source: Wolfi's package pulls perl, gd, libxslt | merged #1314 |
| 10a | wiremock | 81M | Apache-2.0 | release jar on our JRE: Wolfi's pins openjdk-11 | merged #1314 |
| 10a | sftpgo | 42M | AGPL-3.0 | Wolfi `sftpgo` (rolling) | merged #1314 |
| 10b | ryuk (testcontainers/ryuk) | 878M | MIT | Go, CGO off; not in Wolfi; root (Docker socket) | merged #1326 |
| 10b | cloudflared | 275M | Apache-2.0 | Go; Wolfi frozen since June | merged #1326 |
| 10b | gatus | 63M | Apache-2.0 | Go; Wolfi frozen since June | merged #1326 |
| 10b | fake-gcs-server | 62M | BSD-2-Clause | Go; not in Wolfi | merged #1326 |
| 10b | toxiproxy | 59M | MIT | Go; not in Wolfi | merged #1326 |
| 10b | crossplane | 52M | Apache-2.0 | Go; Wolfi frozen since June | merged #1326 |
| 10b | k6 | 37M | AGPL-3.0 | Go; Wolfi stuck at 2.0.0 (upstream 2.4) | merged #1326 |
| 10c | vmagent, vmalert, vmauth | 133M / 32M / 6M | Apache-2.0 | Go, same tarball as victoria-metrics (single-node build only today) | merged #1327 |
| 10c | vminsert, vmselect, vmstorage | 23M / 23M / 26M | Apache-2.0 | Go, the `-cluster` tag of the same repo | merged #1327 |
| 10d | jenkins-inbound-agent | 524M | MIT | `agent.jar` + launcher on our JRE | **deferred** — remoting does not read `JENKINS_*` env itself (upstream's bash `jenkins-agent` maps them; the Kubernetes plugin depends on it) and agents run `sh` steps, so prod needs a shell exception; remoting versions (`3398.v6017b_7079644`) also need a versions.yaml mapping to an apk version |
| 10d | kafka-ui (kafbat) | 450M* | Apache-2.0 | release jar with the UI built in; *pulls are the abandoned provectus original | batch 10d |
| 10d | metabase | 282M | AGPL-3.0 | OSS jar with the UI built in; `pin-major: 0` keeps it off the v1.x enterprise (commercial) line | batch 10d |
| 10d | mockserver | 133M | Apache-2.0 | release jar | batch 10d |
| 10d | nacos | 37M | Apache-2.0 | release tarball; upstream's env names appended to the shipped config; RocksDB needs libstdc++ | batch 10d |
| 10e | certbot | 339M | Apache-2.0 | Python venv from the tag, constrained by upstream's `tools/requirements.txt`; core authenticators only; hooks need the -dev shell | batch 10e |
| 10e | locust | 285M | MIT | Python venv; web UI ships in the wheel; closure pinned from the tag's `uv.lock` | batch 10e |
| 10e | swagger-ui | 104M | Apache-2.0 | prebuilt `swagger-ui-dist` on our nginx; mounted `/app/swagger.json` or `swagger-config.json` replaces upstream's env configurator (no njs in Wolfi) | batch 10e |
| 10e | element-web | 15M | AGPL-3.0 | prebuilt release tarball on nginx; :8080 (upstream 80); /modules auto-loader not carried over | batch 10e |
| 10e | roundcube | 24M | GPL-3.0 | "complete" release tarball on PHP-FPM 8.4 (drupal pattern); env-driven config.inc.php; SQLite self-initialises, MySQL/PostgreSQL need a one-shot `bin/initdb.sh` | batch 10e |

Each needs its own decision, so not in this wave: atmoz/sftp (1B; OpenSSH
chroot needs root — sftpgo covers the use case), nginx-proxy (553M; needs the
Docker socket and a shell-script supervisor), clickhouse (378M; huge C++ build,
Wolfi frozen), postgrest (70M; Haskell, no from-source precedent), redmine
(76M; Rails), synapse (70M; Rust extension), hazelcast and weaviate (license
metadata unresolved), percona-server (Wolfi frozen a year; mysql/mariadb cover it).

## Wave 9 — the frontend unlock (2026-12-16)

Source: live Docker Hub pull counts (2026-12-16) for every remaining high-demand
candidate, upstream license/archive state/latest release from the GitHub API,
Wolfi freshness from the live APKINDEX.

**The "frontend-in-bwrap" blocker is stale.** It kept grafana, alloy,
uptime-kuma, portainer, authelia, pgadmin4 and superset off every wave since
Batch F. Two things have changed:

- `harbor-portal` and `argo-cd` already build their Angular/React frontends
  with npm *inside* melange (#989, #1038). A JS build in the sandbox is solved.
- superset and pgadmin4 never needed one: their PyPI wheels carry the built
  frontend (superset `static/assets`, 248 JS chunks; pgadmin4
  `static/js/generated/app.bundle.js`), verified by unpacking 6.1.0 and 9.20.

| Batch | Image | Pulls | License | Build | Status |
|---|---|---:|---|---|---|
| 11a | superset | 611M | Apache-2.0 | PyPI wheel (frontend built in) in a py3.12 venv, constrained by the tag's requirements/base.txt; psycopg2 from source against Wolfi libpq | this PR |
| 11a | jellyfin | 493M | GPL-2.0-only | Wolfi `jellyfin` + `jellyfin-web` (rolling, matches upstream v12.4) | this PR |
| 11a | prometheus-nats-exporter | 49M | Apache-2.0 | Go, CGO off; not in Wolfi | this PR |
| 11b | grafana | 5.4B | AGPL-3.0 | Go backend (CGO off, upstream distroless layout) + pnpm/rspack frontend from source (argo-cd pattern); not in Wolfi | pilot — this PR |
| 11b | portainer | 1.6B | Zlib | Go + frontend from source; not in Wolfi | |
| 11b | alloy | 549M | Apache-2.0 | Go with `embedalloyui` + npm UI build; not in Wolfi | |
| 11b | uptime-kuma | 218M | MIT | Node; vite frontend build | |
| 11b | adguardhome | 215M | GPL-3.0 | Go + npm frontend | batch 11b1 |
| 11b | authelia | 90M | Apache-2.0 | Go + pnpm frontend | batch 11b1 |
| 11b | woodpecker (server, agent) | 4M + 5M | Apache-2.0 | Go + pnpm frontend | batch 11b1 |
| 11c | pgadmin4 | 461M | PostgreSQL | PyPI wheel (frontend built in); its 235-line entrypoint.sh (≈20 `PGADMIN_*` features) needs a Python port, and the wheel's deps are ranges, not a lock | own effort |
| 11c | synapse | 71M | AGPL-3.0 | PyPI abi3 wheel; config generation without upstream's start.py | |
| 11c | pomerium | 1.6B | Apache-2.0 | Go embedding Envoy; build against our envoy | own effort |

Dropped from this survey: filebrowser (archived 2026-07), envoy-ratelimit (no
release since 2020; images are commit-tagged, versions.yaml cannot track),
kubernetes-event-exporter (moved repos, last release 2024-02), http-echo (last
release 2023-10). Already covered: curl, tomcat, kong, zookeeper, solr, neo4j,
matomo, zipkin, statsd-exporter, flink, joomla, mediawiki, whoami.

## Execution model

- **One PR per tier group (~6–8 images).** Each image: 10 registration points
  (see `docs/onboarding.md`) incl. a validated `cron-enabled` `versions.yaml` row — the
  `check-autoupdate` gate blocks the PR otherwise.
- Build **and** prod+dev smoke-test every image locally before push (`make <img>`,
  `make test-<img>`, and assemble+test the `-dev` variant). Never push a failing image.
- Registration inserts use **Python (newline-safe)**, not bash `$(...)` (which strips
  newlines and glues YAML lines — same failure family as the batch-b dropped paren).
