# 0010. Load ClickHouse at least once into idempotent tables

- Status: Proposed
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

Connectors retry and restart, so events can arrive more than once. The final state in ClickHouse must still be correct.

## Decision

Use the ClickHouse Kafka Connect sink with at-least-once delivery. Make the target tables idempotent, as described in [ADR 0011](0011-replacingmergetree-version-and-deletes.md). Send records that cannot be processed to a dead letter queue.

## Consequences

- Duplicate delivery does not change the final state.
- Queries must use `FINAL` or equivalent logic, because rows are merged in the background.
- A record in the dead letter queue is missing from ClickHouse, so the queue needs an alert.

## Alternatives considered

- **Exactly-once mode of the sink:** available, but needs extra state in ClickHouse and conflicts with buffering. Kept as a later experiment.
- **Kafka table engine:** a good way to learn ClickHouse, but error handling is harder. Kept as a comparison on one table.
