# 0012. Generate secrets at bootstrap

- Status: Accepted
- Date: 2026-12-30
- Deciders: hungfnguyen

## Context

The repositories are public, so credentials must never be committed in plain text. The local cluster is deleted and recreated often, and each user has their own.

## Decision

Bootstrap creates Kubernetes Secrets with random passwords, and keeps the ones that already exist. Git only holds the names of the secrets.

## Consequences

- No shared or default passwords, and no key to manage or lose.
- Secrets are the one part of the cluster that is not described in Git.
- Deleting the cluster deletes its passwords together with its data.
- A long-lived environment needs another approach, and a new ADR.

## Alternatives considered

- **SOPS with age:** keeps encrypted secrets in Git, but other users cannot decrypt them, and Argo CD needs a plugin. The first choice for a long-lived environment.
- **Sealed Secrets:** tied to a key inside the cluster, which is lost whenever the cluster is recreated.
- **External secret manager:** adds a cloud dependency.
