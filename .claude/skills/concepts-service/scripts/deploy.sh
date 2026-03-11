#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR" && cd ../../../.. && pwd)"
if [[ ! -f "$ROOT_DIR/infrastructure/deployments/concepts-service.yaml" ]]; then
  ROOT_DIR="$(pwd)"
fi
IMAGE_TAG="${IMAGE_TAG:-latest}"

echo "==> [concepts-service] Building and deploying to Minikube..."

# Point Docker to Minikube's internal registry
eval "$(minikube docker-env)"

# Build Docker image
echo "==> Building learnflow/concepts-service:$IMAGE_TAG..."
docker build \
  -t "learnflow/concepts-service:$IMAGE_TAG" \
  "$ROOT_DIR/services/concepts-service"

echo "==> Image built."

# Deploy to Kubernetes
echo "==> Applying concepts-service deployment..."
kubectl apply -f "$ROOT_DIR/infrastructure/deployments/concepts-service.yaml"
kubectl apply -f "$ROOT_DIR/infrastructure/services/services.yaml"

# Wait for rollout
echo "==> Waiting for rollout..."
kubectl rollout status deployment/concepts-service -n learnflow --timeout=120s

# Verify health
echo "==> Verifying health endpoint..."
kubectl exec -n learnflow \
  "$(kubectl get pod -n learnflow -l app=concepts-service -o jsonpath='{.items[0].metadata.name}')" \
  -c concepts-service \
  -- wget -qO- http://localhost:8002/health

echo ""
echo "✓ concepts-service deployed."
echo "  GET  /concepts/{topic} — fetch/generate concept"
echo "  POST /concepts         — generate concept"
