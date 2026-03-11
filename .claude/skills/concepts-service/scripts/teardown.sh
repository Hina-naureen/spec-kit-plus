#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

echo "==> [concepts-service] Removing from Kubernetes..."
kubectl delete deployment concepts-service -n learnflow --ignore-not-found
kubectl delete service concepts-service -n learnflow --ignore-not-found
echo "✓ concepts-service removed."
