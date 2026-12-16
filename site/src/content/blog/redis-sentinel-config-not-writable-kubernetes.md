---
title: "Redis Sentinel on Kubernetes: three errors between a ConfigMap and a running Sentinel"
seoTitle: "Sentinel config file is not writable: Redis Sentinel on Kubernetes"
description: "Sentinel exits if its config is read-only, rejects hostnames by default, and can report an empty master address on Kubernetes DNS. What each looks like and the manifest that avoids all three."
published: "2026-12-16"
tags: ["non-root-and-shell-less"]
---

Moving off `bitnami/redis-sentinel` means losing the entrypoint scripts that
turned `REDIS_SENTINEL_*` environment variables into a config file. Without them
you write `sentinel.conf` yourself, put it in a ConfigMap, and mount it. We did
exactly that while testing `minimal-redis` as the replacement, on Redis 8.12.2,
and hit three problems in a row. Two are fatal errors with clear messages. The
third is silent.

## 1. "Sentinel config file is not writable"

```
# Sentinel config file /config/sentinel.conf is not writable: Permission denied. Exiting...
```

The pod goes straight to `CrashLoopBackOff`. Sentinel is not just reading its
config file: it rewrites it as it learns the topology (replicas it has
discovered, other Sentinels, the current epoch after a failover), so that a
restarted Sentinel remembers what it knew. A ConfigMap volume is mounted
read-only, so Sentinel refuses to start rather than run with state it cannot save.

Leaving the file out does not help either:

```
# Sentinel needs config file on disk to save state. Exiting...
```

The fix is to treat the ConfigMap as a template and copy it into a writable
volume before Sentinel starts. That needs `cp`, which a shell-less image does not
have. The `-dev` tag of the same image does, and runs as the same UID, so it
works as the init container:

```yaml
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 65532
    fsGroup: 65532          # makes the emptyDir writable by the Sentinel user
  initContainers:
    - name: copy-config
      image: ghcr.io/rtvkiz/minimal-redis-slim:latest-dev
      command: ["cp", "/config/sentinel.conf", "/data/sentinel.conf"]
      volumeMounts:
        - {name: config, mountPath: /config}
        - {name: data, mountPath: /data}
  containers:
    - name: sentinel
      image: ghcr.io/rtvkiz/minimal-redis-slim:latest
      args: ["/data/sentinel.conf", "--sentinel"]
      volumeMounts:
        - {name: data, mountPath: /data}
  volumes:
    - {name: config, configMap: {name: sentinel-config}}
    - {name: data, emptyDir: {}}
```

An `emptyDir` is wiped when the pod is rescheduled, which resets what Sentinel
learned to the ConfigMap's contents. Sentinel rediscovers replicas and the other
Sentinels through the master it monitors, so that is usually fine. If you would rather keep the state, use a
StatefulSet with a PersistentVolumeClaim and copy the file only when it does not
already exist.

## 2. "Can't resolve instance hostname"

With a writable file, the next start fails at parse time:

```
*** FATAL CONFIG FILE ERROR (Redis 8.12.2) ***
Reading the configuration file, at line 2
>>> 'sentinel monitor mymaster redis-primary 6379 1'
Can't resolve instance hostname.
```

By default `sentinel monitor` takes an IP address, which is useless on
Kubernetes, where IPs change on every reschedule. Hostname support exists but is
off. Turn it on above the `monitor` line:

```
sentinel resolve-hostnames yes
```

## 3. The silent one: an empty master address

With `resolve-hostnames yes` and the Service's short name, Sentinel starts and
reports the master as healthy, with no address:

```
master0:name=mymaster,status=ok,address=:6379,slaves=0,sentinels=1
```

`SENTINEL get-master-addr-by-name` returns an empty host and the port. Nothing
fails until a client asks Sentinel where the master is and gets an empty string
back. The same short name produced a correct IP under plain Docker. On our
Kubernetes test cluster it did not, and two changes each fixed it:

| `sentinel monitor` target | Reported address |
|---|---|
| `redis-primary` | `:6379` (empty) |
| `redis-primary.default.svc.cluster.local` | `10.104.139.231:6379` |
| `redis-primary` with `sentinel announce-hostnames yes` | `redis-primary:6379` |

Use the fully qualified name. Add `announce-hostnames yes` as well if your
clients should be handed names rather than IPs, which is what you want when pod
IPs move.

## The config that works

```
port 26379
sentinel resolve-hostnames yes
sentinel announce-hostnames yes
sentinel monitor mymaster redis-0.redis.default.svc.cluster.local 6379 2
```

Two notes on that `monitor` line. It points at a pod's stable name from a
StatefulSet and its headless Service, not at a load-balancing Service: Sentinel
needs to address one specific Redis, and after a failover the master is a
different pod. And the quorum of 2 assumes at least three Sentinels.

## Why not keep the Bitnami image

`bitnami/redis-sentinel` stopped receiving free updates when Bitnami moved its
free images to `bitnamilegacy`. `minimal-redis` runs Sentinel from the same image
as Redis itself (`redis-server --sentinel`), and our smoke test brings up a
Sentinel and checks it reports a healthy master on every build. The run commands,
and where Bitnami's variables went, are on the
[bitnami/redis-sentinel migration page](/compare/bitnami/redis-sentinel/).
