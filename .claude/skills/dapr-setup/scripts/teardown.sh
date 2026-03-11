#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"

echo "==> [dapr-setup] Removing Dapr..."
kubectl delete -f "$ROOT_DIR/k8s/dapr/" --ignore-not-found -n learnflow
helm uninstall dapr -n dapr-system --ignore-not-found
kubectl delete namespace dapr-system --ignore-not-found
echo "✓ Dapr removed."
