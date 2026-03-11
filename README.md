# Spec-Kit Plus

> **Reusable Claude Code Skills for Cloud-Native Infrastructure**
>
> Hackathon III — Reusable Intelligence and Cloud-Native Mastery

[![Claude Code](https://img.shields.io/badge/Claude%20Code-Skills-6366f1?style=flat-square)](https://claude.ai)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.35-326CE5?style=flat-square&logo=kubernetes)](https://kubernetes.io)
[![Helm](https://img.shields.io/badge/Helm-3.x-0F1689?style=flat-square&logo=helm)](https://helm.sh)

---

## What is Spec-Kit Plus?

Spec-Kit Plus is a collection of **executable Claude Code skills** that autonomously deploy production-grade cloud-native infrastructure on Kubernetes.

Instead of writing deployment scripts manually, you give Claude Code a skill and it handles everything — from Kafka topic creation to Dapr sidecar injection to PostgreSQL schema migration — with a single command.

### The Problem It Solves

Setting up a full cloud-native stack (Kafka + Dapr + PostgreSQL + microservices) on Kubernetes normally takes days of configuration. Spec-Kit Plus reduces this to **one command per service**, with:

- Self-healing path resolution (works on Windows, Linux, macOS)
- Dependency-ordered deployment
- Built-in verification after each step
- Teardown scripts for clean resets

---

## Skills Included

| Skill | What It Does |
|---|---|
| `kafka-k8s-setup` | Deploys Apache Kafka in KRaft mode + creates event topics |
| `postgres-setup` | Deploys PostgreSQL + creates Kubernetes secrets + runs migrations |
| `dapr-setup` | Installs Dapr control plane + configures pub/sub and state store components |
| `triage-service` | Builds Docker image + deploys FastAPI triage microservice with Dapr sidecar |
| `concepts-service` | Builds Docker image + deploys FastAPI concepts microservice with Dapr sidecar |
| `learnflow-frontend` | Builds Docker image + deploys Next.js frontend to Kubernetes |

---

## Quick Start

### Prerequisites

- Minikube v1.32+
- kubectl
- Helm 3
- Docker Desktop (Linux container mode)
- Git Bash or WSL (Windows)

### Install

```bash
git clone https://github.com/YOUR_USERNAME/spec-kit-plus.git
cd spec-kit-plus
```

### Run a Skill

```bash
# Always run from the repo root
export ANTHROPIC_API_KEY=sk-ant-...

# Deploy Kafka and create all event topics
bash .claude/skills/kafka-k8s-setup/scripts/deploy.sh

# Deploy PostgreSQL + run schema migrations
bash .claude/skills/postgres-setup/scripts/deploy.sh

# Install Dapr and configure components
bash .claude/skills/dapr-setup/scripts/deploy.sh
```

### Deploy the Full LearnFlow Stack

```bash
export ANTHROPIC_API_KEY=sk-ant-...
bash scripts/deploy-all.sh
```

---

## Skill Structure

Every skill follows this exact layout:

```
.claude/skills/<skill-name>/
├── SKILL.md        ← What the skill does, prerequisites, parameters
├── REFERENCE.md    ← Architecture diagrams, API reference, troubleshooting
└── scripts/
    ├── deploy.sh   ← Full deployment logic (helm, kubectl, docker)
    ├── teardown.sh ← Clean removal from cluster
    └── (extra)     ← e.g. create-topics.sh, migrate.sh, apply-components.sh
```

### SKILL.md Format

Each `SKILL.md` defines:
- **Purpose** — one sentence
- **Prerequisites** — what must exist before this skill runs
- **Usage** — exact commands
- **What This Skill Does** — numbered steps
- **Verification** — how to confirm success
- **Parameters** — env vars and defaults
- **Dependencies** — other skills that must run first

---

## Architecture

```
Spec-Kit Plus Skill Execution Flow
────────────────────────────────────────────────────────────

  Claude Code reads SKILL.md
          │
          ▼
  Executes scripts/deploy.sh
          │
     ┌────┴─────────────────────────────────┐
     │                                      │
     ▼                                      ▼
  kubectl apply                         helm install
  (K8s manifests)                       (Helm charts)
     │                                      │
     └────────────────┬─────────────────────┘
                      │
                      ▼
              kubectl wait --for=condition=Ready
                      │
                      ▼
              Verification command
              (health check / topic list / table list)
                      │
                      ▼
                   ✓ Done
```

---

## Skills Dependency Order

```
kafka-k8s-setup          ← no dependencies (deploy first)
     │
     ▼
postgres-setup           ← no dependencies (deploy second)
     │
     ▼
dapr-setup               ← requires kafka + postgres
     │
     ▼
triage-service           ← requires dapr + secrets
concepts-service         ← requires dapr + postgres + secrets
     │
     ▼
learnflow-frontend       ← requires triage + concepts running
```

---

## Kafka Topics Created

| Topic | Partitions | Purpose |
|---|---|---|
| `learnflow.requests` | 3 | Triage → Concepts events |
| `learnflow.concepts` | 3 | Generated concept events |
| `learnflow.progress` | 3 | User learning progress |
| `learnflow.code.executions` | 3 | Code run results |
| `learnflow.errors` | 1 | Dead-letter / error events |

---

## Windows Notes

All scripts include automatic Windows Git Bash compatibility:

```bash
export MSYS_NO_PATHCONV=1   # Prevents Git Bash path conversion
```

Root path resolution uses a fallback:

```bash
ROOT_DIR="$(cd "$SCRIPT_DIR" && cd ../../../.. && pwd)"
if [[ ! -f "$ROOT_DIR/k8s/..." ]]; then
  ROOT_DIR="$(pwd)"   # fallback to CWD when run from repo root
fi
```

---

## Technologies

| Technology | Version | Role |
|---|---|---|
| Apache Kafka | 3.7.0 | Event streaming (KRaft mode, no Zookeeper) |
| Dapr | 1.17.1 | Service mesh, pub/sub, state store |
| PostgreSQL | 16-alpine | Relational database |
| Kubernetes | 1.35 | Container orchestration |
| Helm | 3.x | Kubernetes package manager |
| Minikube | 1.38 | Local Kubernetes cluster |
| Docker | 24.x | Container runtime |

---

## Project Structure

```
spec-kit-plus/
├── .claude/
│   └── skills/
│       ├── kafka-k8s-setup/
│       │   ├── SKILL.md
│       │   ├── REFERENCE.md
│       │   └── scripts/
│       │       ├── deploy.sh
│       │       ├── create-topics.sh
│       │       └── teardown.sh
│       ├── postgres-setup/
│       │   ├── SKILL.md
│       │   ├── REFERENCE.md
│       │   └── scripts/
│       │       ├── deploy.sh
│       │       ├── migrate.sh
│       │       └── teardown.sh
│       ├── dapr-setup/
│       │   ├── SKILL.md
│       │   ├── REFERENCE.md
│       │   └── scripts/
│       │       ├── deploy.sh
│       │       ├── apply-components.sh
│       │       └── teardown.sh
│       ├── triage-service/
│       ├── concepts-service/
│       └── learnflow-frontend/
├── k8s/
│   ├── kafka-topics/kafka.yaml
│   ├── postgres/deployment.yaml
│   └── dapr/
│       ├── pubsub-component.yaml
│       └── statestore-component.yaml
├── scripts/
│   └── deploy-all.sh
└── docs/
    └── architecture.md
```

---

## Demo

See [DEMO_SCRIPT.md](./docs/DEMO_SCRIPT.md) for the full video demo walkthrough.

---

*Spec-Kit Plus — Hackathon III | Built with Claude Code*
