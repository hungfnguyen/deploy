# 0007. Run Debezium on Kafka Connect

- Status: Proposed
- Date: 2026-12-28
- Deciders: hungfnguyen

## Context

Debezium can run as Kafka Connect connectors or as the standalone Debezium Server. The pipeline already includes Kafka, and the ClickHouse sink is a Kafka Connect connector.

## Decision

Run Debezium and the ClickHouse sink on Kafka Connect, managed by Strimzi. Declare connectors as `KafkaConnector` resources, and build one Connect image with all required plugins.

## Consequences

- Source and sink share one runtime, one image and one set of metrics.
- Connector configuration is reviewed and deployed through Git.
- Changing a plugin means rebuilding the image and restarting every connector.
- Strimzi 1.x only accepts the `v1` API, so many published examples need converting.

## Alternatives considered

- **Debezium Server:** simpler for a single source, but the sink would still need Kafka Connect.
- **Separate Connect clusters for source and sink:** better isolation, at a higher memory cost.
