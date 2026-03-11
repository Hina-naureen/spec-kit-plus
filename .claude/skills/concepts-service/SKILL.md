# Skill: concepts-service

## Purpose
Build the Docker image for the LearnFlow Concepts Service and deploy it to Minikube. This service generates structured AI-powered concept explanations using Claude, caches them in PostgreSQL, and subscribes to Kafka events via Dapr.

## Prerequisites
- Minikube running with Docker env set
- `learnflow` namespace created
- `dapr-setup` skill completed
- `postgres-setup` skill completed
- `kafka-k8s-setup` skill completed

## Usage
```bash
# Build image + deploy to K8s
bash .claude/skills/concepts-service/scripts/deploy.sh

# Build image only
bash .claude/skills/concepts-service/scripts/build.sh

# Teardown
bash .claude/skills/concepts-service/scripts/teardown.sh
```

## What This Skill Does
1. Points Docker to Minikube internal registry
2. Builds `learnflow/concepts-service:latest` from `services/concepts-service/`
3. Applies `infrastructure/deployments/concepts-service.yaml`
4. Waits for Deployment rollout
5. Verifies `/health` endpoint

## API Endpoints
| Method | Path | Description |
|---|---|---|
| GET | /health | Health check |
| GET | /concepts/{topic} | Get concept (cached or generated) |
| POST | /concepts | Generate concept explanation |
| GET | /dapr/subscribe | Dapr subscription config |
| POST | /handle-request | Dapr event handler |

## Request / Response
```json
// POST /concepts
{ "topic": "Python decorators", "difficulty": "intermediate", "context": "web dev background" }

// Response
{
  "topic": "Python decorators",
  "definition": "Decorators are functions that wrap other functions...",
  "analogy": "Like a gift wrapper that adds functionality...",
  "code_example": {
    "language": "python",
    "code": "@timer\ndef slow_function(): ...",
    "explanation": "The @timer decorator measures execution time..."
  },
  "common_mistakes": ["Forgetting to use functools.wraps", "..."],
  "next_steps": ["Context managers", "Metaclasses"],
  "cached": false
}
```

## Kafka Subscription
- Listens on topic: `learnflow.requests` (via Dapr)
- Route: `POST /handle-request`
- Auto-generates concept when triage event arrives

## Verification
```bash
kubectl get pods -n learnflow | grep concepts
# concepts-service-xxxxx   2/2   Running

kubectl logs -n learnflow deploy/concepts-service -c concepts-service
```

## Parameters
| Variable | Default | Description |
|---|---|---|
| IMAGE_TAG | latest | Docker image tag |
| REPLICAS | 2 | Pod replicas |
| DATABASE_URL | from secret | PostgreSQL connection string |

## Dependencies
- `dapr-setup`, `postgres-setup`, `kafka-k8s-setup` all completed
- `triage-service` for upstream events (optional, can call API directly)

## Notes
- Concepts cached for 24 hours in PostgreSQL (saves Claude API calls)
- Uses `claude-haiku-4-5-20251001` for concept generation
- Cache key is topic name (case-sensitive)
