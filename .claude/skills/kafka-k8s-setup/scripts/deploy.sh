#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR" && cd ../../../.. && pwd)"
if [[ ! -f "$ROOT_DIR/k8s/kafka-topics/kafka.yaml" ]]; then
  ROOT_DIR="$(pwd)"
fi

echo "==> [kafka-k8s-setup] Deploying Kafka to Minikube..."

# Check minikube is running
if ! minikube status | grep -q "Running"; then
  echo "ERROR: Minikube is not running. Run: minikube start --driver=docker --memory=11000 --cpus=2"
  exit 1
fi

# Apply Kafka manifest
echo "==> Applying Kafka StatefulSet..."
kubectl apply -f "$ROOT_DIR/k8s/kafka-topics/kafka.yaml"

# Wait for pod to be Running
echo "==> Waiting for kafka-0 to be Running (up to 3 min)..."
kubectl wait pod/kafka-0 --for=condition=Ready --timeout=180s

echo "==> Kafka pod is Running."

# Create LearnFlow topics
bash "$SCRIPT_DIR/create-topics.sh"

echo ""
echo "✓ Kafka deployed successfully."
echo "  Bootstrap server (in-cluster): kafka.default.svc.cluster.local:9092"
