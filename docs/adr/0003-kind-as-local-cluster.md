# 0003. Use kind as the local cluster

- Status: Accepted
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

The lab must run on Apple Silicon Macs and on Linux, and should behave like standard Kubernetes. It needs several nodes to practise draining and anti-affinity.

## Decision

Use kind with one control-plane node and three workers. Pin the kind version and the node image. Install ingress and metrics-server explicitly.

## Consequences

- Upstream Kubernetes, created the same way on both platforms.
- More components to install than with k3s, and higher memory use.
- Default volumes are node-local. A pod with a volume cannot move when its node is drained.
- NetworkPolicy enforcement must be checked on the pinned version. Calico is the fallback.

## Alternatives considered

- **k3d (k3s):** lighter and includes ingress and metrics, but differs more from upstream.
- **Managed cloud cluster:** closest to production, but costs money and cannot be run by simply cloning the repository.
