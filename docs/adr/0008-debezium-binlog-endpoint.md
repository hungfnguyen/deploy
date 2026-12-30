# 0008. Choose the endpoint Debezium reads the binlog from

- Status: Proposed
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

Debezium should not add load to the primary, and must resume after a member fails. GTIDs let it resume on another member, but only if it can reach one that still has the required binlogs.

## Decision

Start with the Router read-only port. If replication connections through Router prove unreliable, connect directly to a secondary through its stable DNS name.

## Consequences

- With Router, reconnecting to a healthy member needs no configuration change.
- With a direct connection, losing that member stops the connector until its host is changed.
- Replication lag on the chosen secondary adds to end-to-end latency.

## Alternatives considered

- **Read from the primary:** lowest latency, but adds load to the most critical member.

## Open questions

- Does the binlog protocol work reliably through Router? No documentation confirming it was found.
- After the member being read is killed, does the connector resume without losing events?
