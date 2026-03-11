# Reference: kafka-k8s-setup

## Architecture
```
┌─────────────────────────────────────────┐
│  Minikube Node                          │
│  ┌──────────────────────────────────┐   │
│  │  Pod: kafka-0                    │   │
│  │  Image: apache/kafka:3.7.0       │   │
│  │  Roles: broker + controller      │   │
│  │  Mode: KRaft (no Zookeeper)      │   │
│  │  Port 9092 (clients)             │   │
│  │  Port 9093 (controller)          │   │
│  └──────────────────────────────────┘   │
│  Service: kafka (headless, ClusterIP)   │
└─────────────────────────────────────────┘
```

## KRaft Mode Environment Variables
| Variable | Value | Purpose |
|---|---|---|
| KAFKA_NODE_ID | 1 | Unique node ID |
| KAFKA_PROCESS_ROLES | broker,controller | Combined mode |
| KAFKA_LISTENERS | PLAINTEXT://:9092,CONTROLLER://:9093 | Listener bindings |
| KAFKA_ADVERTISED_LISTENERS | PLAINTEXT://kafka.default.svc.cluster.local:9092 | External address |
| KAFKA_CONTROLLER_QUORUM_VOTERS | 1@localhost:9093 | Controller quorum |
| CLUSTER_ID | MkU3OEVBNTcwNTJENDM2Qk | Stable cluster ID |

## LearnFlow Topics
| Topic | Partitions | Producers | Consumers |
|---|---|---|---|
| learnflow.requests | 3 | triage-service | concepts-service |
| learnflow.concepts | 3 | concepts-service | frontend (SSE) |
| learnflow.progress | 3 | concepts-service | postgres-writer |
| learnflow.code.executions | 3 | frontend | concepts-service |
| learnflow.errors | 1 | all services | monitoring |

## Kafka CLI Quick Reference
```bash
# List topics
MSYS_NO_PATHCONV=1 kubectl exec kafka-0 -- /opt/kafka/bin/kafka-topics.sh \
  --bootstrap-server localhost:9092 --list

# Describe topic
MSYS_NO_PATHCONV=1 kubectl exec kafka-0 -- /opt/kafka/bin/kafka-topics.sh \
  --bootstrap-server localhost:9092 --describe --topic learnflow.requests

# Produce test message
MSYS_NO_PATHCONV=1 kubectl exec -i kafka-0 -- /opt/kafka/bin/kafka-console-producer.sh \
  --bootstrap-server localhost:9092 --topic learnflow.requests

# Consume from beginning
MSYS_NO_PATHCONV=1 kubectl exec kafka-0 -- /opt/kafka/bin/kafka-console-consumer.sh \
  --bootstrap-server localhost:9092 --topic learnflow.requests --from-beginning
```

## Bootstrap Server (in-cluster)
```
kafka.default.svc.cluster.local:9092
```

## Common Issues
| Problem | Cause | Fix |
|---|---|---|
| `manifest unknown` on pull | Wrong/missing image tag | Use `apache/kafka:3.7.0` not `bitnami/kafka` |
| `stat C:/Program Files/Git/...` | Git Bash path conversion | Prefix with `MSYS_NO_PATHCONV=1` |
| Bitnami image not found | Bitnami paid since Aug 2025 | Use `apache/kafka` (free, official ASF) |
| Topic not found | Topics not created yet | Run `create-topics.sh` |
