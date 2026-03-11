# Skill: postgres-setup

## Purpose
Deploy PostgreSQL on Minikube and initialize the LearnFlow database schema (concepts cache, user sessions, learning progress).

## Prerequisites
- Minikube running
- `learnflow` namespace created
- kubectl configured

## Usage
```bash
# Full deploy + schema init
bash .claude/skills/postgres-setup/scripts/deploy.sh

# Run migrations only
bash .claude/skills/postgres-setup/scripts/migrate.sh

# Teardown
bash .claude/skills/postgres-setup/scripts/teardown.sh
```

## What This Skill Does
1. Creates `learnflow-secrets` K8s Secret with DB credentials and Anthropic API key
2. Applies `k8s/postgres/deployment.yaml` (StatefulSet + Service)
3. Waits for `postgres-0` to reach Running state
4. Runs `migrate.sh` to create tables:
   - `concepts` — cached AI-generated concept explanations
   - `sessions` — learner session tracking
   - `progress` — learning progress per topic

## Schema
```sql
CREATE TABLE concepts (
  topic       TEXT PRIMARY KEY,
  content     JSONB NOT NULL,
  difficulty  TEXT DEFAULT 'beginner',
  cached_at   TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE sessions (
  session_id  UUID PRIMARY KEY,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  metadata    JSONB DEFAULT '{}'
);

CREATE TABLE progress (
  id          SERIAL PRIMARY KEY,
  session_id  UUID REFERENCES sessions(session_id),
  topic       TEXT NOT NULL,
  event_type  TEXT NOT NULL,
  payload     JSONB DEFAULT '{}',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);
```

## Verification
```bash
kubectl get pods -n learnflow | grep postgres
# postgres-0   1/1   Running

kubectl exec -n learnflow postgres-0 -- psql -U learnflow -c "\dt"
# concepts, sessions, progress tables
```

## Parameters
| Variable | Default | Description |
|---|---|---|
| POSTGRES_DB | learnflow | Database name |
| POSTGRES_USER | learnflow | Database user |
| POSTGRES_PASSWORD | learnflow | Database password (change in prod) |
| ANTHROPIC_API_KEY | (required) | Set via env before running |

## Dependencies
- `learnflow` namespace must exist (created by namespace manifest)

## Notes
- Uses `postgres:16-alpine` (official free image)
- Credentials stored in `learnflow-secrets` K8s Secret
- concepts-service uses `DATABASE_URL` env var pointing to this service
