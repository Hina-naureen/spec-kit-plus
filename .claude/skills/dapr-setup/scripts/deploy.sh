#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR" && cd ../../../.. && pwd)"
if [[ ! -f "$ROOT_DIR/k8s/dapr/pubsub-component.yaml" ]]; then
  ROOT_DIR="$(pwd)"
fi
DAPR_VERSION="${DAPR_VERSION:-1.13.0}"

echo "==> [dapr-setup] Installing Dapr v${DAPR_VERSION} on Minikube..."

# Add Dapr Helm repo
helm repo add dapr https://dapr.github.io/helm-charts/ 2>/dev/null || true
helm repo update

# Install Dapr control plane
echo "==> Installing Dapr control plane into dapr-system namespace..."
helm upgrade --install dapr dapr/dapr \
  --version "$DAPR_VERSION" \
  --namespace dapr-system \
  --create-namespace \
  --set global.ha.enabled=false \
  --wait --timeout 5m

echo "==> Dapr control plane installed."
kubectl get pods -n dapr-system

# Label learnflow namespace for Dapr sidecar injection
echo "==> Enabling Dapr sidecar injection on learnflow namespace..."
kubectl label namespace learnflow dapr-injection=enabled --overwrite

# Apply Dapr components
bash "$SCRIPT_DIR/apply-components.sh"

echo ""
echo "✓ Dapr setup complete."
echo "  Dashboard: kubectl port-forward svc/dapr-dashboard -n dapr-system 8080:8080"
