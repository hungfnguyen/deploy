# 0002. Split the project into deploy, charts and apps

- Status: Accepted
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

Application code, Helm templates and deployment configuration change at different rates and for different reasons. Keeping them together makes it unclear which commit caused a deployment.

## Decision

Use three repositories:

- `deploy`: desired state of the cluster. Chart versions, image tags, values, Argo CD applications and project-wide docs.
- `charts`: Helm chart sources, published as OCI artifacts.
- `apps`: service source code and Dockerfiles, published as container images.

Only a change in `deploy` changes the cluster. Services in `apps` share a repository but build, version and release independently.

## Consequences

- The Git history of `deploy` is the deployment history.
- Users only need to clone `deploy`, because images and charts are published.
- A change that touches code and configuration needs two pull requests.
- CI in `apps` must filter by path, and services must not import each other.

## Alternatives considered

- **Single repository:** simplest to run, but mixes code and deployment history.
- **One repository per service:** strongest isolation, but repeats CI and permissions for four small services. A directory in `apps` can be split out later.
