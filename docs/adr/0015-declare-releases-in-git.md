# 0015. Declare what runs in Git

- Status: Accepted
- Date: 2026-12-30
- Deciders: hungfnguyen
- Supersedes: [0005](0005-sources-as-optional-packages.md)

## Context

ADR 0005 selected source databases with a command-line option, `make up SOURCES=mysql`. The set of running components was then local state: not reviewed, not recorded, and lost with the cluster.

## Decision

A component runs because its release file exists in `deploy`.

- Each file `infras/data/<environment>/<component>/<release>.yaml` becomes one Argo CD application, created by an ApplicationSet.
- Bootstrap runs once per cluster and does not choose components.
- Sources are still separate packages with the same shape. Only MySQL is enabled.
- Automatic pruning is off, and removing a release file keeps its resources.

## Consequences

- Enabling a component is a reviewed change, and a rebuilt cluster returns to the declared state.
- Running a different set of components requires a fork.
- Removing a component takes two steps: remove the file, then delete its resources by hand.
- Resources dropped from a chart stay in the cluster until someone deletes them.

## Alternatives considered

- **Command-line selection (ADR 0005):** convenient, but hides state outside Git.
- **Automatic pruning:** keeps the cluster tidy, but one mistaken commit could delete a database.
