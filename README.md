# CDC Lab: deploy

Desired state of the CDC Lab cluster. Argo CD reads this repository and applies what it finds.

The lab streams changes from MySQL through Debezium and Kafka into ClickHouse, to practise running databases, change data capture and Kubernetes the way production teams do. Monitoring, a load generator and reconciliation are still to come. The design is described in the [architecture decisions](docs/adr/README.md).

## Quick start

You need Docker with at least 10 GB of memory (8 GB is not enough), kind 0.33 or later, kubectl and Helm. [k9s](https://k9scli.io) is recommended. Works on Apple Silicon and is designed for amd64 Linux as well, which is not tested yet.

```bash
bootstrap/install.sh                                    # once per cluster
k9s --kubeconfig .kube/local --command applications     # ready when all are Healthy
```

Bootstrap writes its own kubeconfig to `.kube/local` and does not change your default context. Always pass that file, so commands cannot reach another cluster.

## Common tasks

Open the Argo CD UI at https://localhost:8080 as user `admin`:

```bash
export KUBECONFIG=$PWD/.kube/local
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 --decode
kubectl -n argocd port-forward svc/argocd-server 8080:443
```

Change a row in MySQL and see it in ClickHouse:

```bash
kubectl -n src-mysql exec -it mysql-0 -c mysql -- sh -c 'mysql --default-character-set=utf8mb4 -h mysql -P 6446 -u root -p shop'
# INSERT INTO customers (email, full_name) VALUES ('an@example.com', 'Nguyễn An');
kubectl -n clickhouse exec -it chi-analytics-main-0-0-0 -- clickhouse-client --user admin --ask-password --database shop
# SELECT * FROM customers FINAL;
```

The passwords are in the secrets `mysql-root` (namespace `src-mysql`) and `clickhouse-admin` (namespace `clickhouse`). In k9s, select a secret and press `x` to decode it.

Browse the schemas of the messages at http://localhost:8888. The page loads them from port 8081, so keep both commands running:

```bash
kubectl -n kafka port-forward svc/schema-registry 8081:8080 &
kubectl -n kafka port-forward svc/schema-registry-ui 8888:8080
```

Delete the cluster and all its data:

```bash
kind delete cluster --name cdc-lab --kubeconfig .kube/local
```

## Changing what runs

Every file `infras/data/<environment>/<component>/<release>.yaml` becomes one Argo CD application. It names the chart and holds its values. A `general.yaml` next to it holds values shared by the component.

1. Add or edit a release file. For a new component, also list its namespace and chart repository in `argocd/values.yaml`.
2. Open a pull request and merge it.
3. Argo CD applies the change within a few minutes.

Removing a file stops Argo CD from managing the release, but leaves its resources running, so a database is never deleted by accident. Delete them by hand when that is what you want.

### Adding a table

Add these in one pull request, all under `infras/data/<environment>/`:

1. `schemas/shop-mysql.yaml`: a migration that creates the source table. It needs a primary key.
2. `schemas/shop-clickhouse.yaml`: a migration that creates the target table, with the columns `__offset` and `__deleted`.
3. `kafka/events.yaml`: a topic named `mysql.<database>.<table>`.
4. `kafka/connect.yaml`: the table in `table.include.list`, and its topic in `topics` and `topic2TableMap`.

Debezium reads the changes of a new table from then on. Rows that were there before need a new snapshot.

### Changing a table

Add the column to ClickHouse first, then to MySQL, both with a new migration. Put it at the end of the MySQL table. Rows that exist keep `NULL` in ClickHouse until they change, even if the column has a default.

Any other change, such as dropping a column, stops the connector `mysql-source`, because it breaks the schema of the topic ([ADR 0009](docs/adr/0009-protobuf-and-schema-registry.md)). To allow it, with the port-forward to 8081 running:

```bash
rule() { curl -X PUT -H 'Content-Type: application/json' -d "{\"compatibility\":\"$1\"}" \
  http://localhost:8081/apis/ccompat/v7/config/mysql.shop.customers-value; }
rule NONE
kubectl -n kafka annotate kafkaconnector mysql-source strimzi.io/restart=true
# Change a row, and check that it arrives in ClickHouse. Then protect the schema again:
rule BACKWARD
```

To run your own version, fork the repository and bootstrap from your fork. Argo CD follows the `origin` of your clone.

## Layout

| Path | Contents |
|---|---|
| `bootstrap/` | Creates a cluster, once |
| `argocd/` | Turns release files into applications |
| `infras/` | Releases and their values |
| `docs/` | Decisions and versions |
