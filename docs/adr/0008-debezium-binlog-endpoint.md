# 0008. Choose the endpoint Debezium reads the binlog from

- Status: Accepted
- Date: 2027-01-01
- Deciders: hungfnguyen

## Context

Debezium should not add load to the primary, and must resume after a member fails. GTIDs let it resume on another member, but only if it can reach one that still has the required binlogs.

## Decision

Read through the Router read-only port. Check the connection every 10 seconds, and let the connector fail after 30 attempts to reconnect.

## Consequences

- With Router, reconnecting to a healthy member needs no configuration change.
- A member that dies is noticed within 20 seconds. With the defaults it took about 100 seconds, while the connector reported that it was running.
- After a failover Debezium may be reading from the new primary, because Router does not move open connections. Restarting the connector moves it to a secondary.
- Replication lag on the chosen secondary adds to end-to-end latency.

## Alternatives considered

- **Read from the primary:** lowest latency, but adds load to the most critical member.
- **Connect directly to one secondary:** no Router in between, but losing that member stops the connector until its host is changed.

## Validation

The binlog protocol works through Router. Killing the member being read, and killing the primary during writes, both ended with identical data in MySQL and ClickHouse. See [the test results](evidence/0008-binlog-through-router.md).
