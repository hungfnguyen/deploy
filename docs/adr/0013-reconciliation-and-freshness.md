# 0013. Define correctness by reconciliation and freshness

- Status: Proposed
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

Healthy pods and running connectors do not prove that the data is right. The project needs a measurable definition of correct.

## Decision

Measure two things for each table and export them as metrics:

- **Correctness:** row counts and checksums match between MySQL and ClickHouse for the same key ranges, reading ClickHouse with `FINAL`.
- **Freshness:** the time from the commit of a heartbeat row in MySQL until it is visible in ClickHouse.

Compare only rows that have been stable for longer than the current lag, and retry a mismatch before reporting it. Every failure exercise must end with zero mismatches.

## Consequences

- Silent data loss becomes visible.
- Full comparisons add load, so they run on key ranges and on a schedule.
- Types must be converted to the same form on both sides before hashing.
- An idle source does not look stale, because the heartbeat keeps moving.

## Alternatives considered

- **Connector status and lag only:** cheap, but cannot detect missing or wrong rows.
- **Row counts only:** cannot detect wrong values.

## Open questions

- Which freshness target is realistic on a laptop? Set it after measuring a baseline.
