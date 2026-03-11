#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR" && cd ../../../.. && pwd)"
if [[ ! -f "$ROOT_DIR/infrastructure/deployments/triage-service.yaml" ]]; then
  ROOT_DIR="$(pwd)"
fi
IMAGE_TAG="${IMAGE_TAG:-latest}"

echo "==> [triage-service] Building and deploying to Minikube..."

# Point Docker to Minikube's internal registry
echo "==> Configuring Docker to use Minikube's daemon..."
eval "$(minikube docker-env)"

# Build Docker image
echo "==> Building learnflow/triage-service:$IMAGE_TAG..."
docker build \
  -t "learnflow/triage-service:$IMAGE_TAG" \
  "$ROOT_DIR/services/triage-service"

echo "==> Image built."

# Deploy to Kubernetes
echo "==> Applying triage-service deployment..."
kubectl apply -f "$ROOT_DIR/infrastructure/deployments/triage-service.yaml"
kubectl apply -f "$ROOT_DIR/infrastructure/services/services.yaml"

# Wait for rollout
echo "==> Waiting for rollout to complete..."
kubectl rollout status deployment/triage-service -n learnflow --timeout=120s

# Verify health
echo "==> Verifying health endpoint..."
kubectl exec -n learnflow \
  "$(kubectl get pod -n learnflow -l app=triage-service -o jsonpath='{.items[0].metadata.name}')" \
  -c triage-service \
  -- wget -qO- http://localhost:8001/health

echo ""
echo "✓ triage-service deployed."
echo "  POST /triage — classify learner messages"
