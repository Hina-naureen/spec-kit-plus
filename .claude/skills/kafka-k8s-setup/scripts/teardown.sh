#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"

echo "==> [kafka-k8s-setup] Removing Kafka from Minikube..."
kubectl delete -f "$ROOT_DIR/k8s/kafka-topics/kafka.yaml" --ignore-not-found
echo "✓ Kafka removed."
