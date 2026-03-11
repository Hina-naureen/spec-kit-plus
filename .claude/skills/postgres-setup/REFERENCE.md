# Reference: postgres-setup

## Database Schema
```sql
-- Cached AI concept explanations (24h TTL enforced in app)
CREATE TABLE concepts (
  topic       TEXT PRIMARY KEY,
  content     JSONB NOT NULL,
  difficulty  TEXT DEFAULT 'beginner',
  cached_at   TIMESTAMPTZ DEFAULT NOW()
);

-- Learner sessions
CREATE TABLE sessions (
  session_id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  metadata    JSONB DEFAULT '{}'
);

-- Learning progress events (append-only log)
CREATE TABLE progress (
  id          SERIAL PRIMARY KEY,
  session_id  UUID REFERENCES sessions(session_id),
  topic       TEXT NOT NULL,
  event_type  TEXT NOT NULL,   -- viewed|practiced|quizzed|error
  payload     JSONB DEFAULT '{}',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_progress_session ON progress(session_id);
CREATE INDEX idx_progress_topic ON progress(topic);
CREATE INDEX idx_concepts_cached ON concepts(cached_at);
```

## Connection Details
| Parameter | Value |
|---|---|
| Host (in-cluster) | postgres.learnflow.svc.cluster.local |
| Port | 5432 |
| Database | learnflow |
| User | learnflow |
| Password | learnflow (dev only) |
| DATABASE_URL | postgresql://learnflow:learnflow@postgres.learnflow.svc.cluster.local:5432/learnflow |

## K8s Secret: learnflow-secrets
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: learnflow-secrets
  namespace: learnflow
type: Opaque
stringData:
  postgres-password: "learnflow"
  database-url: "postgresql://learnflow:learnflow@postgres.learnflow.svc.cluster.local:5432/learnflow"
  anthropic-api-key: "<YOUR_KEY>"
```

## CLI Quick Reference
```bash
# Connect to postgres pod
kubectl exec -it -n learnflow postgres-0 -- psql -U learnflow -d learnflow

# List tables
\dt

# Check cached concepts
SELECT topic, difficulty, cached_at FROM concepts ORDER BY cached_at DESC LIMIT 10;

# Check recent progress
SELECT topic, event_type, created_at FROM progress ORDER BY created_at DESC LIMIT 20;

# Clear concept cache
DELETE FROM concepts WHERE cached_at < NOW() - INTERVAL '24 hours';
```

## Common Issues
| Problem | Fix |
|---|---|
| `FATAL: password authentication failed` | Check learnflow-secrets has correct password |
| `relation does not exist` | Run `migrate.sh` to create tables |
| Connection timeout | Check postgres pod is Running, service name correct |
| asyncpg connection pool error | DATABASE_URL env var missing or wrong |
