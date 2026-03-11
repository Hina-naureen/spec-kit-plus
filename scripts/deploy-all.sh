#!/usr/bin/env bash
# LearnFlow — Full platform deploy script
# Usage: export ANTHROPIC_API_KEY=sk-ant-... && bash scripts/deploy-all.sh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -z "${ANTHROPIC_API_KEY:-}" ]]; then
  echo "ERROR: Set ANTHROPIC_API_KEY before running."
  echo "  export ANTHROPIC_API_KEY=sk-ant-..."
  exit 1
fi

echo "======================================"
echo "  LearnFlow — Full Platform Deploy"
echo "======================================"

echo ""
echo "[1/6] Kafka..."
bash "$ROOT_DIR/.claude/skills/kafka-k8s-setup/scripts/deploy.sh"

echo ""
echo "[2/6] PostgreSQL..."
bash "$ROOT_DIR/.claude/skills/postgres-setup/scripts/deploy.sh"

echo ""
echo "[3/6] Dapr..."
bash "$ROOT_DIR/.claude/skills/dapr-setup/scripts/deploy.sh"

echo ""
echo "[4/6] Triage Service..."
bash "$ROOT_DIR/.claude/skills/triage-service/scripts/deploy.sh"

echo ""
echo "[5/6] Concepts Service..."
bash "$ROOT_DIR/.claude/skills/concepts-service/scripts/deploy.sh"

echo ""
echo "[6/6] Frontend..."
bash "$ROOT_DIR/.claude/skills/learnflow-frontend/scripts/deploy.sh"

echo ""
echo "======================================"
echo "  LearnFlow is LIVE"
echo "======================================"
kubectl get pods -n learnflow
kubectl get pods | grep kafka
