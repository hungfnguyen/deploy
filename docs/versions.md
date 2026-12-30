# Versions

Versions chosen by the policy in [ADR 0014](adr/0014-version-selection-policy.md). MySQL, Argo CD and Kubernetes are pinned in the configuration; the rest are candidates.

| Component | Version | Checked |
|---|---|---|
| MySQL Operator | 26.10.0-2.3.2 | Images exist for amd64 and arm64 |
| MySQL Server | 8.4.13 | Images exist for amd64 and arm64 |
| MySQL Router | 26.10.0 | Images exist for amd64 and arm64; tested with Server 8.4.13 |
| Strimzi | 1.x | Exact version to be chosen |
| Kafka | 4.x | Must be supported by the chosen Strimzi version |
| Debezium | 3.4 or later | Exact version to be chosen |
| ClickHouse | 25.8 | Used for the ADR 0011 test |
| Kubernetes (kind node) | 1.36.4 | Newest version in the range Strimzi 1.0 was tested on; recheck when choosing Strimzi |
| Argo CD | 3.6.7 (chart 10.20.15) | |
