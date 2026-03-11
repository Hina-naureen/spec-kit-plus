#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

TOPICS=(
  "learnflow.requests:3:1"
  "learnflow.concepts:3:1"
  "learnflow.progress:3:1"
  "learnflow.code.executions:3:1"
  "learnflow.errors:1:1"
)

echo "==> [kafka-k8s-setup] Creating LearnFlow Kafka topics..."

for entry in "${TOPICS[@]}"; do
  TOPIC=$(echo "$entry" | cut -d: -f1)
  PARTITIONS=$(echo "$entry" | cut -d: -f2)
  REPLICATION=$(echo "$entry" | cut -d: -f3)

  echo "  Creating topic: $TOPIC (partitions=$PARTITIONS, replication=$REPLICATION)"
  kubectl exec kafka-0 -- /opt/kafka/bin/kafka-topics.sh \
    --bootstrap-server localhost:9092 \
    --create \
    --if-not-exists \
    --topic "$TOPIC" \
    --partitions "$PARTITIONS" \
    --replication-factor "$REPLICATION" 2>&1 || true
done

echo ""
echo "==> Listing all LearnFlow topics:"
kubectl exec kafka-0 -- /opt/kafka/bin/kafka-topics.sh \
  --bootstrap-server localhost:9092 \
  --list | grep learnflow

echo "✓ Topics created."
