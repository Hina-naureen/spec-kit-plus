# Reference: learnflow-frontend

## Frontend Architecture
```
Browser
  │
  ▼
Next.js App (port 3000)
  │
  ├── /                    → Learning home, message input
  ├── /learn/[topic]       → Concept page with Monaco Editor
  └── /api/triage          → Server-side proxy → triage-service:8001
  └── /api/concepts/[t]    → Server-side proxy → concepts-service:8002
  │
  ▼
┌─────────────────────────────────────┐
│  Components                         │
│  - <MonacoEditor>   code display    │
│  - <ConceptCard>    AI explanation  │
│  - <LearningChat>   message input   │
│  - <ProgressBar>    topic progress  │
└─────────────────────────────────────┘
```

## Monaco Editor Integration
```typescript
// Monaco renders AI-generated code_example.code
import Editor from '@monaco-editor/react'

<Editor
  height="300px"
  language={concept.code_example.language}
  value={concept.code_example.code}
  options={{ readOnly: false, minimap: { enabled: false } }}
  theme="vs-dark"
/>
```

## API Routes (Next.js server-side)
```
POST /api/triage
  → fetch(TRIAGE_SERVICE_URL + '/triage', { body: req.body })

GET /api/concepts/[topic]
  → fetch(CONCEPTS_SERVICE_URL + '/concepts/' + topic)
```

## Environment Variables
| Variable | Value in K8s | Description |
|---|---|---|
| TRIAGE_SERVICE_URL | http://triage-service.learnflow.svc.cluster.local:8001 | Internal K8s DNS |
| CONCEPTS_SERVICE_URL | http://concepts-service.learnflow.svc.cluster.local:8002 | Internal K8s DNS |
| NEXT_PUBLIC_APP_NAME | LearnFlow | Displayed in UI |

## Docker Build
```dockerfile
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:20-alpine
WORKDIR /app
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
EXPOSE 3000
CMD ["node", "server.js"]
```

## Accessing from Windows (Minikube)
```powershell
# Get service URL
minikube service frontend -n learnflow --url

# Or port-forward
kubectl port-forward -n learnflow svc/frontend 3000:3000
# Open: http://localhost:3000
```
