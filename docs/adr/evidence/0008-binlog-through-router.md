# Evidence for ADR 0008, 0010 and 0011: does ClickHouse stay correct when things fail?

Tested on 2027-01-01 on a single kind node on arm64, with the releases in `infras/data/local`: MySQL 8.4.13 with three members, Router 26.10.0, Debezium 3.8.0, Kafka 4.4.0, ClickHouse sink 1.7.0 and ClickHouse 25.8.33.6.

A client inserted, updated and deleted rows in `shop.orders` through Router. After each test, the row count and a checksum over id, customer, status, amount and update time were compared between MySQL and ClickHouse, reading ClickHouse with `FINAL`.

| Test | Result |
|---|---|
| Kill the secondary that Debezium reads, default settings | Identical. Streaming stopped for about 100 seconds, while the connector reported `RUNNING` |
| The same with `connect.keep.alive.interval.ms: 10000` | Identical. Streaming resumed on the other secondary after 14 seconds |
| Kill the primary during writes | Identical. Statements failed until a new primary was elected |
| Deliver every record to the sink again, by resetting its offsets | Identical |
| Take a new snapshot of tables that hold data | Identical |
| Insert, update, delete, and insert again with the same key | Correct |

The pods were deleted with `--force --grace-period=0`. A member that disappears like this does not close its connections, so Debezium only notices when no binlog event or heartbeat arrives.

After the primary was killed, the member that Debezium was reading became the new primary. Router does not move an open connection, so Debezium kept reading from the primary.

## NULL in a column with a default

`marketing_opt_in TINYINT NULL DEFAULT 0` held `NULL` in MySQL and in Kafka, but arrived in ClickHouse as `0`. The sink reads `INT8`, `DECIMAL` and date types with `Struct.get()`, which returns the default of the schema for a missing value. The `RemoveDefaults` transform in the Connect image removes the defaults first; with it, `NULL` arrives as `NULL`.

This test used JSON messages. The Protobuf messages that replaced them ([ADR 0009](../0009-protobuf-and-schema-registry.md)) do not carry defaults, so the transform was removed.
