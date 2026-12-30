# 0005. Package each source database as an optional unit

- Status: Superseded by [0015](0015-declare-releases-in-git.md)
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

MySQL is the first source. PostgreSQL, MongoDB and Oracle may follow, but a laptop cannot run them all at once.

## Decision

Treat each source as one package: database, connector, target tables and workload. Select packages at start-up:

```bash
make up SOURCES=mysql
```

Package contents live in Git. The selection is a parameter of the root application in each cluster. Only MySQL is implemented for now.

## Consequences

- Adding a source means adding a package with the same shape.
- The set of enabled sources is local state and is not visible in Git.
- Removing a connector does not remove its offsets, topics or target tables. Removal needs an explicit purge option.

## Alternatives considered

- **Commit the selection to Git:** fully declarative, but every user would need a fork just to choose a database.
- **Always run every source:** exceeds the memory of a typical laptop.
