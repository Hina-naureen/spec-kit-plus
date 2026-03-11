# Skill: kafka-k8s-setup

## Purpose
Deploy Apache Kafka on Minikube using KRaft mode (no Zookeeper) and create all LearnFlow event topics.

## Prerequisites
- Minikube running (`minikube status`)
- kubectl configured
- MSYS_NO_PATHCONV=1 set (Windows Git Bash)

## Usage
```bash
# Full deploy + topic setup
bash .claude/skills/kafka-k8s-setup/scripts/deploy.sh

# Create topics only (Kafka already running)
bash .claude/skills/kafka-k8s-setup/scripts/create-topics.sh

# Teardown
bash .claude/skills/kafka-k8s-setup/scripts/teardown.sh
```

## What This Skill Does
1. Applies `k8s/kafka-topics/kafka.yaml` (StatefulSet + headless Service)
2. Waits for `kafka-0` pod to reach Running state
3. Creates 5 LearnFlow Kafka topics:
   - `learnflow.requests`        — triage input events
   - `learnflow.concepts`        — concept generation events
   - `learnflow.progress`        — user learning progress
   - `learnflow.code.executions` — code execution results
   - `learnflow.errors`          — error/dead-letter events

## Verification
```bash
MSYS_NO_PATHCONV=1 kubectl exec kafka-0 -- /opt/kafka/bin/kafka-topics.sh \
  --bootstrap-server localhost:9092 --list
# Expected: 5 learnflow.* topics
```

## Parameters
| Variable | Default | Description |
|---|---|---|
| KAFKA_NAMESPACE | default | K8s namespace |
| KAFKA_IMAGE | apache/kafka:3.7.0 | Kafka container image |
| KAFKA_REPLICAS | 1 | Number of replicas (dev=1) |

## Dependencies
- None (first service to deploy)

## Notes
- Uses `apache/kafka:3.7.0` (free, official ASF image — NOT Bitnami which is paywalled since Aug 2025)
- KRaft mode: controller + broker in single process, no Zookeeper needed
- `MSYS_NO_PATHCONV=1` required on Windows Git Bash for all `kubectl exec` path arguments
