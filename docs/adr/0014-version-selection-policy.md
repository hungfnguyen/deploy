# 0014. Choose versions by support status and compatibility

- Status: Proposed
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

Components release independently, and support windows change. During planning, one operator series that had looked safe turned out to be discontinued.

## Decision

- Databases: use an LTS release.
- Operators and connectors: use a release line that is still maintained.
- Choose a combination that the most restrictive component is tested with.
- Pin exact versions of images and charts. Never use `latest`.
- Require support for both amd64 and arm64.

Current versions are listed in [versions.md](../versions.md), which changes without a new ADR.

## Consequences

- Builds are reproducible, and upgrades are deliberate.
- Someone has to review the list regularly.
- The newest release is sometimes skipped.

## Alternatives considered

- **Always use the newest release:** more breakage between components.
- **Pin once and never upgrade:** ends on unsupported software.
