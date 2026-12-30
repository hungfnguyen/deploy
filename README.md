# CDC Lab: deploy

Desired state of the CDC Lab cluster. Argo CD reads this repository and applies what it finds.

The lab streams changes from MySQL through Debezium and Kafka into ClickHouse, to practise running databases, change data capture and Kubernetes the way production teams do. **So far it deploys the MySQL cluster.** The rest is described in the [architecture decisions](docs/adr/README.md).

## Quick start

You need Docker with at least 8 GB of memory (10 recommended), kind 0.33 or later, kubectl and Helm. [k9s](https://k9scli.io) is recommended. Works on Apple Silicon and is designed for amd64 Linux as well, which is not tested yet.

```bash
bootstrap/install.sh                                    # once per cluster
k9s --kubeconfig .kube/local --command applications     # MySQL is ready when it is Healthy
```

Bootstrap writes its own kubeconfig to `.kube/local` and does not change your default context. Always pass that file, so commands cannot reach another cluster.

## Common tasks

Open the Argo CD UI at https://localhost:8080 as user `admin`:

```bash
export KUBECONFIG=$PWD/.kube/local
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 --decode
kubectl -n argocd port-forward svc/argocd-server 8080:443
```

The MySQL root password is in the secret `mysql-root` in the namespace `src-mysql`. In k9s, select a secret and press `x` to decode it.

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

To run your own version, fork the repository and bootstrap from your fork. Argo CD follows the `origin` of your clone.

## Layout

| Path | Contents |
|---|---|
| `bootstrap/` | Creates a cluster, once |
| `argocd/` | Turns release files into applications |
| `infras/` | Releases and their values |
| `docs/` | Decisions and versions |
