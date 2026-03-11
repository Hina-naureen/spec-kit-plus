#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"

echo "==> [postgres-setup] Removing PostgreSQL..."
kubectl delete -f "$ROOT_DIR/k8s/postgres/deployment.yaml" --ignore-not-found -n learnflow
kubectl delete secret learnflow-secrets -n learnflow --ignore-not-found
echo "✓ PostgreSQL removed."
