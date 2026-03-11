# Reference: triage-service

## Service Flow
```
User Message
     │
     ▼
POST /triage
     │
     ▼
Claude Haiku (claude-haiku-4-5-20251001)
     │  TRIAGE_PROMPT → JSON response
     ▼
TriageResponse { intent, topic, difficulty, context, session_id }
     │
     ├──▶ HTTP Response to caller
     │
     └──▶ Dapr Publish → learnflow.requests topic
               │
               ▼
         concepts-service (subscriber)
```

## Intent Classification
| Intent | When Used | Routes To |
|---|---|---|
| `learn_concept` | "explain X to me" | concepts-service |
| `practice` | "give me exercises for X" | practice-service (future) |
| `quiz` | "test me on X" | quiz-service (future) |
| `explain_error` | "why is my code broken" | debug-service (future) |
| `get_resources` | "resources for learning X" | concepts-service |

## API Contract
```
POST /triage
Content-Type: application/json

Request:
{
  "message": string,        // learner's natural language input
  "session_id": string?     // optional, UUID generated if omitted
}

Response 200:
{
  "intent": "learn_concept" | "practice" | "quiz" | "explain_error" | "get_resources",
  "topic": string,          // extracted topic (e.g., "Python async/await")
  "difficulty": "beginner" | "intermediate" | "advanced",
  "context": string,        // 1-sentence summary
  "session_id": string      // UUID
}

Response 422: Claude JSON parse error
Response 502: Claude API error
```

## Claude Model Used
- Model: `claude-haiku-4-5-20251001`
- Max tokens: 256
- Purpose: Fast, cheap intent classification (not generation)

## Environment Variables
| Variable | Source | Required |
|---|---|---|
| ANTHROPIC_API_KEY | learnflow-secrets | Yes |
| DAPR_HTTP_PORT | injected by Dapr | Auto (3500) |

## Kubernetes Resource Limits
```yaml
resources:
  requests: { cpu: 100m, memory: 128Mi }
  limits:   { cpu: 500m, memory: 512Mi }
```

## Logs
```bash
kubectl logs -n learnflow deploy/triage-service -c triage-service -f
# Shows: session_id, truncated message, classification result
```
