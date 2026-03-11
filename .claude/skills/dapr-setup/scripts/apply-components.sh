#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR" && cd ../../../.. && pwd)"
if [[ ! -f "$ROOT_DIR/k8s/dapr/pubsub-component.yaml" ]]; then
  ROOT_DIR="$(pwd)"
fi

echo "==> [dapr-setup] Applying Dapr components to learnflow namespace..."

kubectl apply -f "$ROOT_DIR/k8s/dapr/pubsub-component.yaml"
kubectl apply -f "$ROOT_DIR/k8s/dapr/statestore-component.yaml"

echo "==> Components applied:"
kubectl get components.dapr.io -n learnflow
