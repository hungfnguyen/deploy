# Versions

Candidate versions, chosen by the policy in [ADR 0014](adr/0014-version-selection-policy.md). Nothing is deployed yet.

| Component | Version | Checked |
|---|---|---|
| MySQL Operator | 26.10.0-2.3.2 | Images exist for amd64 and arm64 |
| MySQL Server | 8.4.13 | Images exist for amd64 and arm64 |
| MySQL Router | 26.10.0 | Images exist for amd64 and arm64; not tested with Server 8.4 |
| Strimzi | 1.x | Exact version to be chosen |
| Kafka | 4.x | Must be supported by the chosen Strimzi version |
| Debezium | 3.4 or later | Exact version to be chosen |
| ClickHouse | 25.8 | Used for the ADR 0011 test |
| Kubernetes (kind node) | To be chosen | Must be in the range tested by Strimzi |
