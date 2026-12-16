---
title: "Redis 8.12 cluster nodes refuse to start without TLS on the cluster bus"
seoTitle: "Redis 8.12 cluster-bus-port-protected-mode error: cause and fix"
description: "Redis 8.12 flipped cluster-bus-port-protected-mode to yes, so a cluster node with no TLS on its bus exits at startup. Why, where it came from, and the two ways to fix it."
published: "2026-12-16"
tags: ["upgrades-and-migrations"]
---

We were checking that `minimal-redis` could stand in for `bitnami/redis-cluster`,
which means forming a three-node cluster from the image and nothing else. The
first node exited before it accepted a single connection:

```
*** FATAL CONFIG FILE ERROR (Redis 8.12.2) ***
cluster-bus-port-protected-mode is enabled but tls-cluster is disabled, which
leaves the cluster bus port of this node unauthenticated: any host able to reach
the port can join the cluster and speak the cluster protocol, and threaten the
whole cluster. Either set 'tls-cluster yes', which makes every cluster bus peer
present a certificate verified against your CA, or set
'cluster-bus-port-protected-mode no' to acknowledge that the cluster bus port is
reachable by trusted hosts only, for instance because a firewall blocks it.
```

Nothing in our config mentioned the option. It is a new default, and if you run
Redis Cluster without TLS, the first 8.12 node you restart will do the same.

## What changed, and when

Every cluster node opens a second port, the cluster bus (the client port plus
10000 by default, so 16379), which nodes use to gossip, vote on failovers and
hand slots around. `requirepass` and ACLs protect the client port only. The bus
has no authentication of its own: unless `tls-cluster` is on, any host that can
reach 16379 can join the cluster.

Redis addressed that in [#15722](https://github.com/redis/redis/pull/15722), in two
steps:

| Release | Date | `cluster-bus-port-protected-mode` default | Behaviour on an unauthenticated bus |
|---|---|---|---|
| 8.2.10, 8.4.7, 8.6.7, 8.8.3, 8.10.2 | 2026-09-17 | `no` | Starts, logs a warning |
| 8.12.0 | 2026-11-22 | `yes` | Refuses to start |

The September patch releases added the option, listed under *Security fixes*,
and left it off. 8.12.0 turned it on: the default in `src/config.c` changes from
`0` at the 8.10.2 tag to `1` at 8.12.0. The 8.12.0 release notes do not mention
the change. The documentation for it is the comment above the directive in
`redis.conf`, which now ends "The default is 'yes'."

The option has no effect outside cluster mode. Standalone Redis and Sentinel are
unaffected, because neither opens a bus port.

## Fix one: authenticate the bus with TLS

This is the fix the option exists to push you towards. With `tls-cluster yes`,
every bus peer must present a certificate signed by your CA, and the protected
mode check is satisfied with the default left alone:

```
tls-port 6379
port 0
tls-cert-file /tls/redis.crt
tls-key-file /tls/redis.key
tls-ca-cert-file /tls/ca.crt
tls-cluster yes
tls-replication yes
```

We formed a three-node cluster this way from `minimal-redis` with
`cluster-bus-port-protected-mode` still `yes`. One thing caught us on the client
side: `redis-cli` checked the server certificate's name against the host it
connected to and refused a certificate without a matching Subject Alternative
Name. Either issue certificates for the names your clients use, or pass
`--tls-expected-peer-name` to `redis-cli` with the name the certificate does carry.

Remember that `redis-cli --cluster create` and every client now need `--tls` and
a CA, and that a CA shared with other services lets any certificate it signed
join the cluster. Use a CA dedicated to the cluster.

## Fix two: state that the bus port is trusted

If the bus is already unreachable from anything but other nodes, waive the check:

```
cluster-bus-port-protected-mode no
```

or `--cluster-bus-port-protected-mode no` on the command line. The node logs a
warning and starts.

This is an acknowledgement, not a fix, so make it true before you set it. On
Kubernetes, that means a NetworkPolicy allowing the bus port only from the
cluster's own pods. Without a policy, every pod in the cluster can reach 16379.

## If you are upgrading an existing cluster

Nothing breaks until a node restarts on the new version, so a rolling upgrade
fails on the first pod and stops there, with the error above in its log. Set
the option (or enable TLS) in the config before rolling, not after the first
node is stuck in a crash loop.

`CONFIG SET` will not let you turn the protection on while `tls-cluster` is
off, or turn TLS off while the protection is on, so a running node cannot be
switched into the broken state live. It only appears on restart.

## How we run it

`minimal-redis` runs cluster mode from the same image as standalone Redis. Our
smoke test forms a three-node cluster and reads a key back from a different node
on every build, so the image cannot ship without cluster mode working. The
commands, and what replaces Bitnami's `REDIS_CLUSTER_*` variables, are on the
[bitnami/redis-cluster migration page](/compare/bitnami/redis-cluster/).
