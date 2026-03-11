# Reference: dapr-setup

## Dapr Architecture in LearnFlow
```
┌────────────────────────────────────────────────────────┐
│  Pod: triage-service                                   │
│  ┌────────────────┐    ┌─────────────────────────────┐ │
│  │ triage-service │───▶│ daprd sidecar :3500         │ │
│  │ :8001          │    │ POST /v1.0/publish/          │ │
│  └────────────────┘    │   learnflow-pubsub/          │ │
│                        │   learnflow.requests         │ │
│                        └─────────────┬───────────────┘ │
└──────────────────────────────────────│─────────────────┘
                                       │ Kafka publish
                              ┌────────▼────────┐
                              │  kafka:9092      │
                              │  topic:          │
                              │  learnflow.      │
                              │  requests        │
                              └────────┬─────────┘
                                       │ Kafka consume
┌──────────────────────────────────────│─────────────────┐
│  Pod: concepts-service               │                  │
│  ┌────────────────┐    ┌─────────────▼───────────────┐ │
│  │ concepts-      │◀───│ daprd sidecar :3500         │ │
│  │ service :8002  │    │ GET /dapr/subscribe          │ │
│  └────────────────┘    │ POST /handle-request         │ │
│                        └─────────────────────────────┘ │
└────────────────────────────────────────────────────────┘
```

## Dapr Component: learnflow-pubsub
```yaml
apiVersion: dapr.io/v1alpha1
kind: Component
metadata:
  name: learnflow-pubsub
  namespace: learnflow
spec:
  type: pubsub.kafka
  version: v1
  metadata:
    - name: brokers
      value: "kafka.default.svc.cluster.local:9092"
    - name: consumerGroup
      value: "learnflow-consumers"
    - name: authRequired
      value: "false"
```

## Dapr HTTP API (sidecar on port 3500)
```bash
# Publish event
POST http://localhost:3500/v1.0/publish/learnflow-pubsub/learnflow.requests
Body: { "topic": "Python decorators", "difficulty": "beginner" }

# Get state
GET http://localhost:3500/v1.0/state/learnflow-state/my-key

# Save state
POST http://localhost:3500/v1.0/state/learnflow-state
Body: [{ "key": "my-key", "value": { ... } }]
```

## Pod Annotations Required
```yaml
annotations:
  dapr.io/enabled: "true"
  dapr.io/app-id: "triage-service"   # unique per service
  dapr.io/app-port: "8001"           # your app's HTTP port
```

## Dapr Control Plane Pods
| Pod | Role |
|---|---|
| dapr-operator | Manages Dapr CRDs and components |
| dapr-placement-server | Actor placement service |
| dapr-sentry | mTLS certificate authority |
| dapr-dashboard | Web UI at port 8080 |

## Common Issues
| Problem | Fix |
|---|---|
| Sidecar not injected | Check namespace label: `dapr-injection: enabled` |
| Publish 404 | Check pubsubname matches component name exactly |
| Consumer not receiving | Check `/dapr/subscribe` returns correct topic name |
| Kafka connection refused | Kafka not ready, check `kafka-k8s-setup` |
