# 0001. Record architecture decisions

- Status: Accepted
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

The project spans three repositories and many components. Code shows what the system does, not why it was built that way.

## Decision

Record each significant decision as an ADR in this directory. One decision per file, numbered in order.

- Write an ADR when a choice is hard to reverse, affects several components, or is likely to be questioned later.
- An accepted ADR is not rewritten. A new ADR supersedes it, and both link to each other.
- Decisions local to one repository live in that repository's `docs/adr/`.

## Consequences

- The reasoning survives after the details are forgotten.
- Every significant change carries a small writing cost.

## Alternatives considered

- **Wiki or chat history:** drifts away from the code and is not reviewed with it.
- **One large design document:** hides when and why individual choices changed.
