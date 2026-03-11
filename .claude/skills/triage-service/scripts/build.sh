#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
IMAGE_TAG="${IMAGE_TAG:-latest}"

echo "==> [triage-service] Building Docker image..."
eval "$(minikube docker-env)"
docker build -t "learnflow/triage-service:$IMAGE_TAG" "$ROOT_DIR/services/triage-service"
echo "✓ Built: learnflow/triage-service:$IMAGE_TAG"
