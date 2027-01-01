#!/usr/bin/env bash
# Create a cluster and hand it over to Argo CD. Run once per cluster; safe to re-run.
# Everything after this goes through Git.
#
# Usage: bootstrap/install.sh [environment]
#   REPO_URL  repository Argo CD reads from (default: this clone's origin)
#   REVISION  branch Argo CD follows        (default: main)
set -euo pipefail

ENVIRONMENT="${1:-local}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_DIR="$ROOT/bootstrap/$ENVIRONMENT"
[ -f "$ENV_DIR/cluster.env" ] || { echo "Unknown environment: $ENVIRONMENT" >&2; exit 1; }
# shellcheck source=bootstrap/local/cluster.env
. "$ENV_DIR/cluster.env"

REVISION="${REVISION:-main}"
REPO_URL="${REPO_URL:-$(git -C "$ROOT" remote get-url origin)}"
case "$REPO_URL" in
  git@github.com:*) REPO_URL="https://github.com/${REPO_URL#git@github.com:}" ;;
esac

# A separate kubeconfig, so this never touches the clusters you use for work.
export KUBECONFIG="$ROOT/.kube/$ENVIRONMENT"
mkdir -p "$ROOT/.kube"

step() { printf '\n==> %s\n' "$*"; }

check_tools() {
  local tool
  for tool in docker kind kubectl helm git openssl; do
    command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
  done
  docker info >/dev/null 2>&1 || { echo "Docker is not running" >&2; exit 1; }
  if [ "$(docker info --format '{{.MemTotal}}')" -lt 10000000000 ]; then
    echo "Warning: Docker has less than 10 GB of memory. The full pipeline needs more: with 8 GB it overloads the machine."
  fi
}

check_repository() {
  git ls-remote --exit-code "$REPO_URL" "refs/heads/$REVISION" >/dev/null || {
    echo "Branch $REVISION not found in $REPO_URL. Push it first." >&2
    exit 1
  }
}

create_cluster() {
  if grep -qx "$CLUSTER_NAME" <<<"$(kind get clusters 2>/dev/null)"; then
    kind export kubeconfig --name "$CLUSTER_NAME" --kubeconfig "$KUBECONFIG"
  else
    kind create cluster --name "$CLUSTER_NAME" --image "$NODE_IMAGE" \
      --config "$ENV_DIR/kind.yaml" --kubeconfig "$KUBECONFIG" --wait 120s
  fi
  chmod 600 "$KUBECONFIG"
}

load_images() {
  local arch suffix="" workers archive source tag target
  arch="$(docker info --format '{{.Architecture}}')"
  case "$arch" in
    aarch64 | arm64) arch=arm64 suffix="-aarch64" ;;
    x86_64 | amd64) arch=amd64 ;;
    *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
  esac
  workers="$(kind get nodes --name "$CLUSTER_NAME" | grep -v control-plane | paste -sd, -)"
  archive="$(mktemp)"
  while read -r source tag target; do
    case "$source" in "" | \#*) continue ;; esac
    echo "$target:$tag"
    docker image inspect "$source:$tag$suffix" >/dev/null 2>&1 ||
      docker pull --quiet --platform "linux/$arch" "$source:$tag$suffix" </dev/null
    docker tag "$source:$tag$suffix" "$target:$tag"
    docker save --platform "linux/$arch" --output "$archive" "$target:$tag"
    kind load image-archive "$archive" --name "$CLUSTER_NAME" --nodes "$workers" </dev/null
  done <"$ENV_DIR/images.txt"
  rm -f "$archive"
}

# create_secret <name> <password key> <namespaces> [key=value]...
# Every namespace gets the same password. One that exists already is kept.
create_secret() {
  local name="$1" key="$2" namespaces="$3" namespace password="" literal
  local literals=()
  shift 3
  for literal in "$@"; do literals+=("--from-literal=$literal"); done
  for namespace in $namespaces; do
    [ -n "$password" ] || password="$(kubectl -n "$namespace" get secret "$name" \
      --ignore-not-found -o jsonpath="{.data.$key}" | openssl base64 -d -A)"
  done
  if [ -n "$password" ]; then
    echo "$name exists, keeping its password"
  else
    password="$(openssl rand -hex 24)"
  fi
  for namespace in $namespaces; do
    # The password goes through a file descriptor, so it never shows up in the process list.
    kubectl -n "$namespace" create secret generic "$name" --dry-run=client -o yaml \
      "${literals[@]}" --from-file="$key"=<(printf %s "$password") | kubectl apply -f -
  done
}

create_secrets() {
  local namespace
  for namespace in src-mysql kafka clickhouse; do
    kubectl create namespace "$namespace" --dry-run=client -o yaml | kubectl apply -f -
  done
  create_secret mysql-root rootPassword src-mysql rootUser=root rootHost=%
  create_secret mysql-debezium password "src-mysql kafka" username=debezium
  create_secret clickhouse-admin password clickhouse username=admin
  create_secret clickhouse-sink password "clickhouse kafka" username=sink
  create_secret clickhouse-operator password clickhouse username=clickhouse_operator
}

install_argocd() {
  helm upgrade --install argocd argo-cd \
    --repo https://argoproj.github.io/argo-helm --version "$ARGOCD_CHART_VERSION" \
    --namespace argocd --create-namespace \
    --values "$ROOT/bootstrap/argocd-values.yaml" --wait --timeout 8m >/dev/null
}

apply_root_application() {
  kubectl apply -f - <<YAML
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: root
  namespace: argocd
spec:
  project: default
  source:
    repoURL: $REPO_URL
    targetRevision: $REVISION
    path: argocd
    helm:
      valuesObject:
        environment: $ENVIRONMENT
        repoURL: $REPO_URL
        revision: $REVISION
  destination:
    server: https://kubernetes.default.svc
    namespace: argocd
  syncPolicy:
    automated:
      selfHeal: true
YAML
}

step "Checking tools and repository"; check_tools; check_repository
step "Creating cluster $CLUSTER_NAME"; create_cluster
step "Loading images"; load_images
step "Creating secrets"; create_secrets
step "Installing Argo CD"; install_argocd
step "Handing over to Argo CD ($REPO_URL, $REVISION)"; apply_root_application

echo
echo "Argo CD now deploys everything declared in Git. Watch it with:"
echo "  k9s --kubeconfig $KUBECONFIG --command applications"
