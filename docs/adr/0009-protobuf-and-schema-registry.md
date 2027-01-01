# 0009. Send Protobuf and keep schemas in Apicurio Registry

- Status: Accepted
- Date: 2027-01-01
- Deciders: hungfnguyen

## Context

Source tables change while the pipeline runs. Messages need a compact format that keeps types, and a change that breaks consumers must be noticed before it reaches Kafka.

## Decision

- Change events are Protobuf. The Confluent converter derives the schema from the table and registers it, so nobody writes `.proto` files.
- Apicurio Registry stores the schemas, in a Kafka topic. The converter uses its Confluent-compatible API.
- The registry checks every new version with the rule `BACKWARD`. If it refuses one, the source connector stops before it sends anything.
- Message keys are plain JSON, such as `{"id":1}`.

## Consequences

- New columns at the end of a table flow through without work in Kafka.
- Dropping, renaming or retyping a column, making it nullable, or adding one in the middle stops the source until someone allows it. The converter numbers fields by column position, so these changes give old numbers a new meaning.
- That is safe for the ClickHouse sink, which reads each message with the schema it was written with. Consumers with generated code must be updated first.
- The registry is needed when a connector starts or meets a new schema. Running connectors keep schemas in memory and continue without it.
- The topic `schema-registry-journal` holds every schema. Without it, no message can be read.
- Messages are not readable without the registry.

## Alternatives considered

- **Avro:** fields are matched by name, so dropping a column is easier. Protobuf was chosen to learn its rules for field numbers and because it generates code for many languages.
- **JSON with embedded schemas:** used at first. Self-contained, but repeats the schema in every message and checks nothing.
- **Protobuf keys:** the key bytes would contain a schema ID. A new key schema would move rows to other partitions, which breaks [ADR 0011](0011-replacingmergetree-version-and-deletes.md).
- **The converter of Apicurio:** turns `NULL` into the default of the column and does not accept `DECIMAL`, according to its source code. Not tested.
- **The rule `validity`:** refuses every schema of the Confluent converter, which uses an option without importing its definition.
- **PostgreSQL as storage:** one more database to run and back up, while Kafka is already there.

## Validation

See [the test results](evidence/0009-protobuf-through-apicurio.md).
