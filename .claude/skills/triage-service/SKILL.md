# Skill: triage-service

## Purpose
Build the Docker image for the LearnFlow Triage Service and deploy it to Minikube with Dapr sidecar injection. This service classifies learner intent using Claude and publishes events to Kafka via Dapr.

## Prerequisites
- Minikube running with Docker env set (`minikube docker-env | Invoke-Expression`)
- `learnflow` namespace created
- `dapr-setup` skill completed
- `learnflow-secrets` K8s Secret created (`postgres-setup` skill)

## Usage
```bash
# Build image + deploy to K8s
bash .claude/skills/triage-service/scripts/deploy.sh

# Build image only
bash .claude/skills/triage-service/scripts/build.sh

# Teardown
bash .claude/skills/triage-service/scripts/teardown.sh
```

## What This Skill Does
1. Runs `minikube docker-env` to point Docker daemon to Minikube's internal registry
2. Builds `learnflow/triage-service:latest` from `services/triage-service/`
3. Applies `infrastructure/deployments/triage-service.yaml`
4. Waits for Deployment rollout to complete
5. Verifies `/health` endpoint responds

## API Endpoints
| Method | Path | Description |
|---|---|---|
| GET | /health | Health check |
| POST | /triage | Classify learner message |

## Request / Response
```json
// POST /triage
{ "message": "explain Python async/await to me", "session_id": "optional-uuid" }

// Response
{
  "intent": "learn_concept",
  "topic": "Python async/await",
  "difficulty": "intermediate",
  "context": "Learner wants conceptual explanation of async programming",
  "session_id": "uuid"
}
```

## Kafka Event Published
Topic: `learnflow.requests`
Payload: TriageResponse JSON (same as API response)

## Verification
```bash
kubectl get pods -n learnflow | grep triage
# triage-service-xxxxx   2/2   Running  (2/2 = app + dapr sidecar)

kubectl logs -n learnflow deploy/triage-service -c triage-service
```

## Parameters
| Variable | Default | Description |
|---|---|---|
| IMAGE_TAG | latest | Docker image tag |
| REPLICAS | 2 | Pod replicas |
| ANTHROPIC_API_KEY | from secret | Set in learnflow-secrets |

## Dependencies
- `dapr-setup` completed
- `postgres-setup` completed (for secrets)
- `kafka-k8s-setup` completed (for event publishing)

## Notes
- Pod runs 2 containers: `triage-service` + `daprd` sidecar
- Dapr sidecar listens on port 3500 for pub/sub publish calls
- Uses `claude-haiku-4-5-20251001` for fast, cost-efficient classification
