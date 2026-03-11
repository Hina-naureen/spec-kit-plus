# Skill: dapr-setup

## Purpose
Install Dapr runtime on Minikube and configure the `learnflow-pubsub` Kafka component used by triage-service and concepts-service.

## Prerequisites
- Minikube running
- Kafka deployed and topics created (`kafka-k8s-setup` skill completed)
- Helm installed
- kubectl configured

## Usage
```bash
# Install Dapr + configure components
bash .claude/skills/dapr-setup/scripts/deploy.sh

# Apply Dapr components only (Dapr already installed)
bash .claude/skills/dapr-setup/scripts/apply-components.sh

# Teardown
bash .claude/skills/dapr-setup/scripts/teardown.sh
```

## What This Skill Does
1. Adds `dapr` Helm repo and installs Dapr control plane into `dapr-system` namespace
2. Waits for Dapr operator, placement, sentry, and dashboard pods to be Ready
3. Applies `k8s/dapr/pubsub-component.yaml` — Kafka pubsub binding named `learnflow-pubsub`
4. Applies `k8s/dapr/statestore-component.yaml` — PostgreSQL state store (optional, for session state)

## Dapr Components Created
| Component | Type | Broker/Store |
|---|---|---|
| learnflow-pubsub | pubsub.kafka | kafka:9092 |
| learnflow-state | state.postgresql | postgres:5432 |

## Verification
```bash
kubectl get pods -n dapr-system
# dapr-operator, dapr-placement-server, dapr-sentry, dapr-dashboard all Running

kubectl get components.dapr.io -n learnflow
# learnflow-pubsub, learnflow-state
```

## Parameters
| Variable | Default | Description |
|---|---|---|
| DAPR_VERSION | 1.13.0 | Dapr Helm chart version |
| DAPR_NAMESPACE | dapr-system | Dapr control plane namespace |
| APP_NAMESPACE | learnflow | Application namespace for components |

## Dependencies
- `kafka-k8s-setup` must be completed first
- `postgres-setup` required for state store component

## Notes
- Dapr sidecars are injected via pod annotations: `dapr.io/enabled: "true"`
- Services communicate via `http://localhost:3500` (Dapr sidecar on same pod)
- Pub/sub topic names must match between publisher and subscriber
