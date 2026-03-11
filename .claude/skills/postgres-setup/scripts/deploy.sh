#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# ROOT_DIR = repo root (works whether script is called with relative or absolute path)
ROOT_DIR="$(cd "$SCRIPT_DIR" && cd ../../../.. && pwd)"
# Fallback: if ROOT_DIR doesn't contain expected structure, use CWD (run from repo root)
if [[ ! -f "$ROOT_DIR/infrastructure/namespaces/learnflow.yaml" ]]; then
  ROOT_DIR="$(pwd)"
fi

echo "==> [postgres-setup] Deploying PostgreSQL to Minikube..."

# Ensure ANTHROPIC_API_KEY is set
if [[ -z "${ANTHROPIC_API_KEY:-}" ]]; then
  echo "ERROR: ANTHROPIC_API_KEY environment variable is required."
  echo "  Set it with: export ANTHROPIC_API_KEY=sk-ant-..."
  exit 1
fi

# Create namespace
echo "==> Creating learnflow namespace..."
kubectl apply -f "$ROOT_DIR/infrastructure/namespaces/learnflow.yaml"

# Create secrets
echo "==> Creating learnflow-secrets..."
kubectl create secret generic learnflow-secrets \
  --namespace learnflow \
  --from-literal=postgres-password=learnflow \
  --from-literal=database-url="postgresql://learnflow:learnflow@postgres.learnflow.svc.cluster.local:5432/learnflow" \
  --from-literal=anthropic-api-key="$ANTHROPIC_API_KEY" \
  --dry-run=client -o yaml | kubectl apply -f -

# Deploy PostgreSQL
echo "==> Applying PostgreSQL StatefulSet..."
kubectl apply -f "$ROOT_DIR/k8s/postgres/deployment.yaml"

# Wait for pod
echo "==> Waiting for postgres-0 to be Ready (up to 2 min)..."
kubectl wait pod/postgres-0 \
  --namespace learnflow \
  --for=condition=Ready \
  --timeout=120s

echo "==> PostgreSQL is Running."

# Run migrations
bash "$SCRIPT_DIR/migrate.sh"

echo ""
echo "✓ PostgreSQL deployed and schema initialized."
echo "  Connection (in-cluster): postgres.learnflow.svc.cluster.local:5432"
