# Versions

Versions chosen by the policy in [ADR 0014](adr/0014-version-selection-policy.md). All are pinned in the configuration, except Apicurio Registry, which is a candidate.

| Component | Version | Checked |
|---|---|---|
| MySQL Operator | 26.10.0-2.3.2 | Images exist for amd64 and arm64 |
| MySQL Server | 8.4.13 | Images exist for amd64 and arm64 |
| MySQL Router | 26.10.0 | Images exist for amd64 and arm64; tested with Server 8.4.13 |
| Strimzi | 1.4.0 | Supports Kubernetes 1.32 to 1.37; tested on kind |
| Kafka | 4.4.0 | Default of Strimzi 1.4.0 |
| Debezium | 3.8.0 | Built with Kafka 4.4.0; tested with MySQL 8.4.13 through Router |
| ClickHouse Kafka Connect sink | 1.7.0 | Writes defaults instead of NULL for some types; the Connect image works around it |
| Apicurio Registry | 3.3.7 | Not tested yet |
| Altinity operator for ClickHouse | 0.28.2 | |
| ClickHouse | 25.8.33.6 | LTS; tested with the sink |
| dbmate | 2.39.0 | Runs the migrations of MySQL and ClickHouse |
| Kubernetes (kind node) | 1.36.4 | In the range supported by Strimzi 1.4.0 |
| Argo CD | 3.6.7 (chart 10.20.15) | |
