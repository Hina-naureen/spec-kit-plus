#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
IMAGE_TAG="${IMAGE_TAG:-latest}"

echo "==> [learnflow-frontend] Building Docker image..."
eval "$(minikube docker-env)"
docker build -t "learnflow/frontend:$IMAGE_TAG" "$ROOT_DIR/frontend"
echo "✓ Built: learnflow/frontend:$IMAGE_TAG"
