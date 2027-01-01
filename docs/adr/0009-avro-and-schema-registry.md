# 0009. Use Avro with a schema registry

- Status: Proposed
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

Source schemas will change while the pipeline runs. Consumers need to detect incompatible changes instead of silently misreading data.

## Decision

Serialize events as Avro and store schemas in a registry. Try Apicurio Registry 3 first, through its Confluent-compatible API. Fall back to Confluent Schema Registry if the converters do not work with it.

Until the registry is deployed, messages are JSON with embedded schemas, compressed with lz4. This keeps the types, and replacing it only changes the converters. Messages already in Kafka stay in the old format, so the switch must wait until the sink has read them.

## Consequences

- Schema changes are versioned and can be checked for compatibility.
- Messages are compact but not readable without the registry.
- The registry becomes a runtime dependency of source and sink.
- The registry does not alter ClickHouse tables. Target migrations stay a separate step.

## Alternatives considered

- **JSON without schemas:** easy to debug, but loses type information.
- **JSON with embedded schemas:** self-contained, but repeats the schema in every message.

## Open questions

- Do Debezium and the ClickHouse sink both work with Apicurio 3 through the compatible API?
- How should 256-bit integers be represented from MySQL to ClickHouse without losing precision?
