# Architecture decision records

Why the CDC Lab is built the way it is. See [ADR 0001](0001-record-architecture-decisions.md) for how these records work, and copy [template.md](template.md) to add one.

| ADR | Decision | Status |
|---|---|---|
| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |
| [0002](0002-split-deploy-charts-apps.md) | Split the project into deploy, charts and apps | Accepted |
| [0003](0003-kind-as-local-cluster.md) | Use kind as the local cluster | Accepted |
| [0004](0004-argocd-pull-based-delivery.md) | Deliver with Argo CD in pull mode | Accepted |
| [0005](0005-sources-as-optional-packages.md) | Package each source database as an optional unit | Superseded by 0015 |
| [0006](0006-mysql-innodb-cluster-with-mysql-operator.md) | Run MySQL as an InnoDB Cluster with MySQL Operator | Accepted |
| [0007](0007-debezium-on-kafka-connect.md) | Run Debezium on Kafka Connect | Accepted |
| [0008](0008-debezium-binlog-endpoint.md) | Choose the endpoint Debezium reads the binlog from | Accepted |
| [0009](0009-protobuf-and-schema-registry.md) | Send Protobuf and keep schemas in Apicurio Registry | Accepted |
| [0010](0010-clickhouse-sink-delivery-semantics.md) | Load ClickHouse at least once into idempotent tables | Accepted |
| [0011](0011-replacingmergetree-version-and-deletes.md) | Version ReplacingMergeTree rows by Kafka offset | Accepted |
| [0012](0012-generate-secrets-at-bootstrap.md) | Generate secrets at bootstrap | Accepted |
| [0013](0013-reconciliation-and-freshness.md) | Define correctness by reconciliation and freshness | Proposed |
| [0014](0014-version-selection-policy.md) | Choose versions by support status and compatibility | Proposed |
| [0015](0015-declare-releases-in-git.md) | Declare what runs in Git | Accepted |

**Statuses:** `Proposed` is still open to change. `Accepted` is in force. `Superseded by NNNN` has been replaced. `Rejected` was considered and declined.
