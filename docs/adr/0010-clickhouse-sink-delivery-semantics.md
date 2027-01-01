# 0010. Load ClickHouse at least once into idempotent tables

- Status: Accepted
- Date: 2027-01-01
- Deciders: hungfnguyen

## Context

Connectors retry and restart, so events can arrive more than once. The final state in ClickHouse must still be correct.

## Decision

Use the ClickHouse Kafka Connect sink with at-least-once delivery. Make the target tables idempotent, as described in [ADR 0011](0011-replacingmergetree-version-and-deletes.md). Stop the connector when a record cannot be written, instead of skipping it.

## Consequences

- Duplicate delivery does not change the final state.
- Queries must use `FINAL` or equivalent logic, because rows are merged in the background.
- One bad record stops its table until someone fixes the cause, so a failed connector needs an alert. Late data can be caught up; silently missing data is hard to find.
- Kafka must keep events longer than the longest outage of the sink. Topics keep 7 days, like the MySQL binlog.

## Alternatives considered

- **Exactly-once mode of the sink:** available, but needs extra state in ClickHouse and conflicts with buffering. Kept as a later experiment.
- **Dead letter queue:** keeps the pipeline moving, but the sink moves the whole failed batch there, so good rows go missing together with the bad one.
- **Kafka table engine:** a good way to learn ClickHouse, but error handling is harder. Kept as a comparison on one table.

## Validation

Delivering every record again left the data unchanged. See [the test results](evidence/0008-binlog-through-router.md).
