# Reference: concepts-service

## Service Flow
```
[Direct API call]              [Kafka Event via Dapr]
POST /concepts                 learnflow.requests topic
       │                              │
       └──────────┬───────────────────┘
                  ▼
         Check PostgreSQL cache
         (topic, < 24h old)
                  │
          ┌───────┴────────┐
        HIT                MISS
          │                │
          ▼                ▼
     Return cached    Claude Haiku
     ConceptResponse  CONCEPT_PROMPT
                           │
                           ▼
                    Parse JSON response
                           │
                      ┌────┴────┐
                      │ Cache   │
                      │ in PG   │
                      └────┬────┘
                           ▼
                    Return ConceptResponse
```

## ConceptResponse Schema
```json
{
  "topic": "Python decorators",
  "definition": "2-3 sentence clear definition",
  "analogy": "Real-world analogy",
  "code_example": {
    "language": "python",
    "code": "# 10-20 line working example",
    "explanation": "Line-by-line walkthrough"
  },
  "common_mistakes": ["mistake 1", "mistake 2", "mistake 3"],
  "next_steps": ["related topic 1", "related topic 2"],
  "difficulty": "beginner|intermediate|advanced",
  "cached": true
}
```

## Dapr Subscription Config
```json
GET /dapr/subscribe →
[{
  "pubsubname": "learnflow-pubsub",
  "topic": "learnflow.requests",
  "route": "/handle-request"
}]
```

## Caching Strategy
- Cache key: `topic` (exact match, case-sensitive)
- TTL: 24 hours (enforced via SQL `WHERE cached_at > NOW() - INTERVAL '24 hours'`)
- On cache hit: `cached: true` in response, no Claude API call
- Cache invalidation: manual via `DELETE FROM concepts WHERE topic = $1`

## Claude Model Used
- Model: `claude-haiku-4-5-20251001`
- Max tokens: 1024
- Purpose: Structured concept generation

## Environment Variables
| Variable | Source | Required |
|---|---|---|
| ANTHROPIC_API_KEY | learnflow-secrets | Yes |
| DATABASE_URL | learnflow-secrets | Yes |
| DAPR_HTTP_PORT | injected by Dapr | Auto (3500) |

## Logs
```bash
kubectl logs -n learnflow deploy/concepts-service -c concepts-service -f
# Shows: topic requests, cache hits/misses, DB write results
```
