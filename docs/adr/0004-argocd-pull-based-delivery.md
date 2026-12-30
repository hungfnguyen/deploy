# 0004. Deliver with Argo CD in pull mode

- Status: Accepted
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

The cluster runs on a developer machine that hosted CI runners cannot reach. Deployments still have to be traceable to Git.

## Decision

Argo CD runs in the cluster and syncs from `deploy`.

- CI in `apps` publishes an image, then opens a pull request in `deploy` that updates its tag.
- A bootstrap script creates the cluster, installs Argo CD and applies the root application. Everything after that goes through Git.
- Terraform is not used, because there is no cloud infrastructure to manage.

## Consequences

- CI needs no cluster credentials.
- Local changes must be pushed to a branch or fork before Argo CD sees them.
- The bot that opens pull requests needs a token limited to `deploy`.
- Argo CD needs custom health checks for operator resources, so that ordering works.

## Alternatives considered

- **CI pushes to the cluster:** needs a self-hosted runner with network access.
- **Terraform manages Helm releases:** two tools would own the same resources.
