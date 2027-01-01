# Evidence for ADR 0009: do Debezium and the ClickHouse sink work with Protobuf and Apicurio?

Tested on 2027-01-01 on a single kind node on arm64, with one MySQL member: Debezium 3.8.0, Confluent Protobuf converter 8.4.2, Apicurio Registry 3.4.1, Kafka 4.4.0, ClickHouse sink 1.7.0 and ClickHouse 25.8.33.6.

## Values

These arrived unchanged: `NULL`, `0` and an empty string as three different values; `NULL` in `TINYINT`, `DECIMAL` and `DATE` columns that have a default; `9999999999999999.99` in a `DECIMAL(18, 2)`; Vietnamese text; times with microseconds.

## Changes to a table

| Change | Result |
|---|---|
| Add columns at the end | New schema version, rows arrive |
| Add a column that ClickHouse does not have | Rows arrive without it |
| Add a column in the middle | Refused, the source stops |
| Drop a column, in the middle or at the end | Refused, the source stops |
| Set the rule of the schema to `NONE`, restart the source | Continues with the change that was refused |
| Set it back to `BACKWARD`, drop another column | Refused again |

Renaming a column, changing its type and making it nullable were tested against the registry only. It refuses all three.

MySQL fills a new column with its default in existing rows without writing them to the binlog. Those rows keep `NULL` in ClickHouse until they change.

## Failures

| Test | Result |
|---|---|
| Deliver every message again, written with several schema versions | Row count and checksum identical to MySQL |
| Stop the registry while the connectors run | Rows keep arriving |
| Restart the source while the registry is down | It waits, then catches up without help |
| Replace the registry pod | All schemas are still there |

## Settings that turned out to be needed

- `enhanced.protobuf.schema.support`: without it, the schema name loses its package. Debezium's `ExtractNewRecordState` then ignores the event, and the sink stops because it finds no columns.
- `value.subject.name.strategy`: the default of the converter calls an API that Apicurio does not have.
- Removing the override of a rule through the compatible API has no effect. Set `BACKWARD` instead.

## Why Apicurio 3.4.1

With 3.3.7, a task of the sink once waited 60 seconds for an answer of the registry. Six clients then sent requests for 20 seconds per path, with a timeout of 3 seconds:

| Path | 3.3.7 | 3.4.1 |
|---|---|---|
| One that does not exist (404) | 42 of 10,473 timed out | 0 of 393,848 |
| `/subjects` | 13 of 372,970 timed out | 0 of 437,342 |
