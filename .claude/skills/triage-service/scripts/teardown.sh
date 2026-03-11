#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

echo "==> [triage-service] Removing from Kubernetes..."
kubectl delete deployment triage-service -n learnflow --ignore-not-found
kubectl delete service triage-service -n learnflow --ignore-not-found
echo "✓ triage-service removed."
