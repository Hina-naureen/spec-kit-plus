# Skill: learnflow-frontend

## Purpose
Build the Next.js LearnFlow frontend Docker image and deploy it to Minikube. The frontend provides a Monaco Editor-powered learning interface that connects to triage-service and concepts-service.

## Prerequisites
- Minikube running with Docker env set
- `learnflow` namespace created
- `triage-service` skill completed
- `concepts-service` skill completed

## Usage
```bash
# Build image + deploy to K8s
bash .claude/skills/learnflow-frontend/scripts/deploy.sh

# Build image only
bash .claude/skills/learnflow-frontend/scripts/build.sh

# Open in browser
bash .claude/skills/learnflow-frontend/scripts/open.sh

# Teardown
bash .claude/skills/learnflow-frontend/scripts/teardown.sh
```

## What This Skill Does
1. Points Docker to Minikube internal registry
2. Builds `learnflow/frontend:latest` from `frontend/`
3. Applies `infrastructure/deployments/frontend.yaml`
4. Waits for Deployment rollout
5. Runs `minikube service frontend -n learnflow --url` to get access URL

## Key Features
- Monaco Editor — VS Code in the browser for code examples
- Real-time concept loading from concepts-service
- Learning intent triage via triage-service
- Kafka event streaming for live progress updates

## Environment Variables Injected
| Variable | Value | Description |
|---|---|---|
| TRIAGE_SERVICE_URL | http://triage-service.learnflow.svc.cluster.local:8001 | Triage API |
| CONCEPTS_SERVICE_URL | http://concepts-service.learnflow.svc.cluster.local:8002 | Concepts API |
| NEXT_PUBLIC_APP_NAME | LearnFlow | App display name |

## Accessing the App
```bash
# Get URL (NodePort via Minikube)
minikube service frontend -n learnflow --url

# Or port-forward
kubectl port-forward -n learnflow svc/frontend 3000:3000
# Open http://localhost:3000
```

## Verification
```bash
kubectl get pods -n learnflow | grep frontend
# frontend-xxxxx   1/1   Running

curl http://localhost:3000
# Returns HTML
```

## Parameters
| Variable | Default | Description |
|---|---|---|
| IMAGE_TAG | latest | Docker image tag |
| REPLICAS | 2 | Pod replicas |
| NODE_ENV | production | Next.js environment |

## Dependencies
- `triage-service` deployed and healthy
- `concepts-service` deployed and healthy

## Notes
- Next.js runs in standalone output mode for smaller Docker image
- Monaco Editor loaded from CDN in development, bundled in production
- CORS handled by FastAPI services (allow_origins=["*"] in dev)
