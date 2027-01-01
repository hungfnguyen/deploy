# 0011. Version ReplacingMergeTree rows by Kafka offset

- Status: Accepted
- Date: 2027-01-01
- Deciders: hungfnguyen

## Context

`ReplacingMergeTree(version, is_deleted)` keeps the row with the highest version for each key. A version that goes backwards leaves wrong data in ClickHouse without any error.

An application-managed `row_version` column was the first proposal. Tests on ClickHouse 25.8 showed that it fails:

- A Debezium delete event carries the last row image, so it has the **same** version as the last update. If that update is delivered again after the delete, the row comes back.
- A row inserted again after a delete starts at version 1, so the old delete hides it.

The test is in [evidence/0011-rmt-version.sql](evidence/0011-rmt-version.sql).

## Decision

Use the Kafka offset of the change event as the version.

- The row's primary key is the message key, so all changes to a row are in one partition, in order.
- The sink adds the offset with the `InsertField` transform.
- Debezium rewrites deletes as rows with a `__deleted` flag, which maps to `is_deleted`.

## Consequences

- Updates, deletes, re-inserts and repeated delivery by the sink give the correct result in the test.
- The version does not depend on MySQL binlog positions, which differ between members.
- The partition count of a topic must not change, because a key could move to a partition with lower offsets.
- The bytes of a message key must not change for the same reason, so keys are plain JSON ([ADR 0009](0009-protobuf-and-schema-registry.md)).
- If a topic is recreated, its offsets restart. The matching ClickHouse table must be rebuilt as well.
- Deletes missed because binlogs were purged stay invisible. Reconciliation has to find them.

## Alternatives considered

- **`row_version` column:** fails the two cases above.
- **Binlog file and position:** differ between members, so they can go backwards after failover.
- **GTID sequence number:** members allocate from separate blocks, so numbers go backwards. This was [observed in a failover test](evidence/0006-innodb-cluster-failover.md).
- **`source.ts_ms`:** two changes in the same millisecond get the same version.

## Validation

The full path through Debezium, Kafka and the sink gives the same result as the SQL test. See [the test results](evidence/0008-binlog-through-router.md). The sink turns the text `__deleted` into a boolean with the `Cast` transform, which fits the `UInt8` column.

## Open questions

- When Debezium restarts and sends older events again, they get new, higher offsets. Is the temporary step back acceptable to readers?
