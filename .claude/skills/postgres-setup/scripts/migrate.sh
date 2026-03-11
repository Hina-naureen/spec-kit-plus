#!/usr/bin/env bash
set -euo pipefail
export MSYS_NO_PATHCONV=1

echo "==> [postgres-setup] Running database migrations..."

kubectl exec -n learnflow postgres-0 -- psql -U learnflow -d learnflow -c "
CREATE TABLE IF NOT EXISTS concepts (
  topic       TEXT PRIMARY KEY,
  content     JSONB NOT NULL,
  difficulty  TEXT DEFAULT 'beginner',
  cached_at   TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sessions (
  session_id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  metadata    JSONB DEFAULT '{}'
);

CREATE TABLE IF NOT EXISTS progress (
  id          SERIAL PRIMARY KEY,
  session_id  UUID REFERENCES sessions(session_id),
  topic       TEXT NOT NULL,
  event_type  TEXT NOT NULL,
  payload     JSONB DEFAULT '{}',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_progress_session ON progress(session_id);
CREATE INDEX IF NOT EXISTS idx_progress_topic   ON progress(topic);
CREATE INDEX IF NOT EXISTS idx_concepts_cached  ON concepts(cached_at);
"

echo "✓ Migrations complete."
kubectl exec -n learnflow postgres-0 -- psql -U learnflow -d learnflow -c "\dt"
