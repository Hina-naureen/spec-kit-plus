# Spec-Kit Plus — YouTube Demo Script

**Target length**: 2–3 minutes
**What to show**: Reusable Claude Code skills deploying a full cloud-native stack

---

## SETUP (before recording)

```bash
# Reset to clean state (optional — shows deployment live)
bash .claude/skills/kafka-k8s-setup/scripts/teardown.sh
bash .claude/skills/postgres-setup/scripts/teardown.sh

# OR — have a clean Minikube ready with nothing deployed:
minikube delete && minikube start --driver=docker --memory=11000 --cpus=2
```

---

## SCRIPT

---

### [0:00 – 0:15] HOOK

> **Say**: "Deploying Kafka, PostgreSQL, Dapr, and a full microservice stack
> on Kubernetes normally takes a day of YAML writing. With Spec-Kit Plus, it's
> one command per service. Let me show you."

**Do**: Show the `.claude/skills/` directory in VS Code. Six skill folders visible.

---

### [0:15 – 0:40] SHOW A SKILL FILE

**Do**: Open `.claude/skills/kafka-k8s-setup/SKILL.md` in the editor.

> **Say**: "Every skill has three parts — a SKILL.md that describes what it
> does, prerequisites, and parameters. A REFERENCE.md with architecture
> diagrams and troubleshooting. And scripts that do the actual work — helm
> install, kubectl apply, verification."

**Do**: Briefly scroll through SKILL.md. Then open `scripts/deploy.sh`.

---

### [0:40 – 1:30] LIVE DEPLOYMENT — Kafka

**Do**: Open terminal. Run:

```bash
export ANTHROPIC_API_KEY=sk-ant-...
bash .claude/skills/kafka-k8s-setup/scripts/deploy.sh
```

> **Say**: "This skill deploys Apache Kafka in KRaft mode — no Zookeeper
> needed — and then creates all five LearnFlow event topics automatically.
> It uses the official Apache Kafka image, not Bitnami, because Bitnami
> made their images paid in August 2025."

**Do**: Let it run. Show the output — pod becomes Running, topics created.

```bash
# Show topics created
MSYS_NO_PATHCONV=1 kubectl exec kafka-0 -- \
  /opt/kafka/bin/kafka-topics.sh \
  --bootstrap-server localhost:9092 --list
```

> **Say**: "Five topics — requests, concepts, progress, code executions, errors.
> All created in under 2 minutes."

---

### [1:30 – 2:00] POSTGRES SKILL

**Do**: Run:
```bash
bash .claude/skills/postgres-setup/scripts/deploy.sh
```

> **Say**: "The postgres skill creates a Kubernetes secret with the API key
> and database credentials, deploys PostgreSQL, waits for it to be ready, then
> runs database migrations — all automatically."

**Do**: Show the migration output — tables created.

---

### [2:00 – 2:30] SHOW THE PATTERN — SKILL.md as specification

**Do**: Open `.claude/skills/dapr-setup/SKILL.md`

> **Say**: "This is the key insight of Spec-Kit Plus. Each skill is a
> self-contained specification that Claude Code can read and execute. The
> SKILL.md tells Claude what the skill does, what to check before running it,
> and how to verify it worked. Claude Code becomes the infrastructure engineer."

**Do**: Show `REFERENCE.md` for dapr-setup — the architecture diagram section.

---

### [2:30 – 2:50] CLOSE

> **Say**: "Spec-Kit Plus turns complex Kubernetes deployments into reusable,
> readable skills. Kafka, Dapr, PostgreSQL, microservices — all deployed
> consistently, on any machine, with automatic verification. Built for
> Hackathon III's Reusable Intelligence theme."

**Do**: Show the full skills directory structure one more time.

---

## TIPS

- Terminal font size 16+ for readability
- Use `clear` between commands
- Record the full deployment without cuts — judges want to see it's real
