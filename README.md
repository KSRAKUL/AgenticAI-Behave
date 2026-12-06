# Behave — Governed Agentic AI Incident Resolution & Autonomous Remediation Platform

> **Governed Agentic AI incident resolution & SRE platform built on Azure AI Foundry, FastAPI, and React 19 — featuring 14 specialist agents, 13 read-only tools, 4 human-in-the-loop gates, and a Zero-Trust Tool Gateway for verified recovery.**

[![Python 3.12+](https://img.shields.io/badge/Python-3.12%E2%80%933.14-3776AB?style=for-the-badge&logo=python&logoColor=white)](backend/requirements.txt)
[![FastAPI](https://img.shields.io/badge/FastAPI-REST_%2Fapi%2Fv1-009688?style=for-the-badge&logo=fastapi&logoColor=white)](backend/app.py)
[![React 19](https://img.shields.io/badge/React_19-TypeScript_%2B_Vite-61DAFB?style=for-the-badge&logo=react&logoColor=black)](package.json)
[![Azure AI Foundry](https://img.shields.io/badge/Azure_AI_Foundry-14_Versioned_Agents-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](backend/foundry_agents.py)
[![Zero-Trust Gateway](https://img.shields.io/badge/Execution-Zero--Trust_Tool_Gateway-16A34A?style=for-the-badge)](backend/tool_gateway.py)
[![Tests](https://img.shields.io/badge/Test_Suite-206_Automated_Tests-1192E8?style=for-the-badge)](#testing--verification)
[![License](https://img.shields.io/badge/License-All_Rights_Reserved-B91C1C?style=for-the-badge)](LICENSE)

**Behave** is an end-to-end **Application Managed Services (AMS) & Site Reliability Engineering (SRE)** platform designed and built by **K S Rakul ([@KSRAKUL](https://github.com/KSRAKUL))**.

It bridges the operational gap between **alert detection** and **verified production recovery**. Rather than relying on unconstrained chat assistants that hallucinate fixes or brittle static runbooks, Behave orchestrates **14 specialized AI agents** across **four human-in-the-loop (HITL) governance gates**—isolating AI reasoning (strictly read-only, sandboxed, schema-validated) from state-mutating execution (enforced by a cryptographic **Tool Gateway** with **Separation of Duties**).

| Engineering Dimension | Architecture & Measured Capabilities |
|---|---|
| **Multi-Agent Architecture** | **14 versioned agents** (`behave-<role>`) across 1 Orchestrator Hub + 4 lifecycle squads, routed across **two model tiers** (6 advanced reasoning, 8 fast) |
| **Read-Only Tooling** | **13 least-privilege investigation tools** (`ROLE_TOOLS` allow-lists, bounded call budget, automatic secret redaction, immutable tool-call trail) |
| **Governance & Zero-Trust** | **4 mandatory human gates** · **Separation of Duties** (`requestedById != approvedById`) · **SHA-256 payload fingerprinting** · **Once-per-approval** Tool Gateway |
| **Measured Recovery Proof** | Live Payment API concurrency benchmark (`QueuePool` exhaustion): **10% → 0% HTTP 500s** under **50 concurrent requests** in **80 seconds** report-to-recovery |
| **Data & Archive Safety** | In-memory ZIP inspection (zero disk extraction; zip-bomb/symlink/traversal defense) · Classification gate (`Public`/`Internal`/`Confidential` vs blocked `Restricted`) |
| **Observability & Memory** | **OpenTelemetry GenAI** (`gen_ai.*`) spans exported to Application Insights · **Azure AI Search** organizational memory (`BM25` + service tag boost) |
| **Frontend & Quality** | React 19 + TypeScript + XY Flow topology + Recharts · **206 automated tests** (185 backend, 8 Payment API, 13 Playwright E2E) · **100/100/96/100** Lighthouse (Desktop & Mobile) |

![Command Centre Workspace](docs/images/command-centre.jpg)
*Figure 1 — Command Centre Workspace: real-time incident queues, service health aggregation, SLO telemetry, and mission control surface.*

---

## 1. Architectural Problem Statement & Design Philosophy

During production incidents, diagnostic context is fragmented across six disconnected planes: alerts, unstructured logs, distributed traces/metrics, repository commits, deployment records, and historical tickets. Existing solutions fail enterprise reliability requirements for three structural reasons:

| Approach | Primary Strength | Structural Limitation | Behave Solution |
|---|---|---|---|
| **Monitoring / AIOps** | Alert ingestion & correlation | Cannot inspect application source code, synthesize diffs, or verify recovery | Stack-to-source frame mapping + file-checked diff generation + live workload verification |
| **LLM Chat Assistants** | Natural-language log explanation | No least-privilege tool boundaries, no approval state machine, prone to unverified code edits | 13 read-only tools + exact line-matched `build_patch()` + Pydantic strict JSON contracts |
| **Static Runbooks** | Repeatable known procedures | Fails on novel regressions and lacks causal reasoning or post-fix learning | Dynamic squad selection per incident + Azure AI Search fingerprint recall |

Behave enforces a hard **trust boundary** between **AI Reasoning** (`Perceive → Reason → Plan`) and **System Execution** (`Act → Measure → Learn`):
1. **Agents can read everything authorized, and mutate nothing.**
2. **Every AI response is untrusted output** until validated against strict Pydantic schemas (`extra="forbid"`) and verified against live repository files.
3. **Every external mutation routes exclusively through `ToolGateway.execute()`**, which independently re-reads persisted database state to verify approval, approver identity, payload hash, and single-execution guarantees.

---

## 2. End-to-End System Architecture

```
Operators & Approvers (Microsoft Entra ID JWT / RBAC Demo Personas)
   │
   ▼
Single-Container Control Plane (FastAPI + React 19 SPA)
   ├── Web Client (src/) ───────────────► React 19, TypeScript, TanStack Query, XY Flow Topology, Recharts
   ├── REST API (/api/v1, backend/app.py) ► Pydantic v2 StrictModels, CSRF/Rate-limit, RBAC (8 Roles)
   ├── Mission Engine (backend/mission.py)► 4 HITL Gates, Up to 3 Iterations, Carry-Forward Learnings
   │     │
   │     ├── Tier 1: Azure AI Foundry Agent Service (14 behave-* agents, Entra ID auth)
   │     ├── Tier 2: Direct Azure OpenAI Deployment Fallback
   │     └── Tier 3: SimulatedBrain (Deterministic, Offline, Explicitly Labelled)
   │
   ├── Read-Only Investigation Plane (backend/investigation_tools.py)
   │     └── 13 Tools (Logs, Error Groups, Service Status, Repo Files, Knowledge) · Redacted · Max 10 Calls
   │
   ├── Zero-Trust Execution Plane (backend/tool_gateway.py)
   │     ├── sandbox.apply_configuration  ──► Isolated Payment API Sandbox (v3.8.1 pool_size 5 → 20)
   │     ├── sandbox.run_workload         ──► 50-Thread Barrier Concurrency Benchmark
   │     └── github.open_pull_request     ──► Opt-in Repo Branch behave/<inc>-<msn> (Never Auto-Merged)
   │
   └── Memory, Storage & Telemetry
         ├── Store (backend/store.py) ────────► SQLAlchemy JSON Tables (SQLite Local / PostgreSQL Prod)
         ├── KnowledgeIndex (knowledge_search)► Azure AI Search (BM25 + service-boost, Entra ID)
         ├── Telemetry (backend/telemetry.py) ► OpenTelemetry GenAI Spans → Azure Application Insights
         └── Reports (mission_report.py) ─────► ReportLab PDF Audit & Investigation Dossiers
```

---

## 3. Deep Technical Walkthrough of Core Subsystems

### 3.1 Fourteen-Agent Workforce & Two-Tier Model Routing
Defined in [`backend/foundry_agents.py`](backend/foundry_agents.py) and [`backend/model_tiers.py`](backend/model_tiers.py), Behave partitions incident lifecycle responsibilities across **1 Orchestrator Hub** and **4 Execution Squads**:

| Squad / Phase | Agent (`behave-<role>`) | Model Tier | Allowed Read-Only Tools (`ROLE_TOOLS`) | Core Responsibility |
|---|---|---|---|---|
| **Hub** | `orchestrator` | **Advanced** | *None (pure planner/judge)* | Analyzes ticket/evidence, selects lean specialist squad with inclusion/exclusion justifications, executes 5-point final validation |
| **1. Investigate** | `intake` | Fast | Common + `get_error_groups`, `get_service_status` | Normalizes ticket metadata, impact scope, and missing telemetry |
| **1. Investigate** | `logs` | Fast | Common + `get_error_groups`, `list_log_files`, `read_log`, `search_logs` | Clusters exception types, temporal bursts, and trace/request IDs |
| **1. Investigate** | `observability` | Fast | Common + Logs + `get_service_status` | Correlates p95 latency, connection pool saturation, and dependency degradation |
| **1. Investigate** | `repository` | Fast | Common + Code (`list_changes`, `list_repo_files`, `read_repo_file`, `search_repo`) + `get_error_groups` | Inspects configs, diffs, and recent commits for regression triggers |
| **2. Diagnose** | `knowledge` | Fast | `get_ticket`, `list_evidence`, `read_evidence`, `search_knowledge` | Queries approved runbooks and past fingerprinted resolutions |
| **2. Diagnose** | `root-cause` | **Advanced** | Common + Code + Logs + `get_service_status` | Causal inference citing exact file/function/setting, evidence IDs, and calibrated confidence (`0.0–1.0`) |
| **3. Remediate & Validate** | `remediation` | **Advanced** | Common + Code + `get_error_groups`, `get_service_status`, `search_logs` | Synthesizes exact `{path, find, replace}` patch edits + rollback & verification steps |
| **3. Remediate & Validate** | `testing` | Fast | Common + Code + `get_service_status` | Defines regression/concurrency test cases aligned to the root cause |
| **3. Remediate & Validate** | `security` | **Advanced** | Common + Code + `search_logs`, `get_error_groups` | Audits patch and evidence for missing auth checks, exposed secrets, or unsafe configs |
| **3. Remediate & Validate** | `validation` | **Advanced** | Common + `get_service_status`, `search_logs`, `get_error_groups`, `list_changes` | Verifies measurable acceptance criteria and release readiness |
| **4. Govern & Release** | `risk` | **Advanced** | Common + Code + `get_service_status` | Assesses blast radius (`Low`/`Medium`/`High`) and rollback completeness |
| **4. Govern & Release** | `release` | Fast | Common + `list_changes`, `get_service_status` | Produces rollout sequence and automated rollback triggers |
| **4. Govern & Release** | `summary` | Fast | Common + `list_changes`, `get_error_groups` | Authors post-incident review and drafts organizational memory record |

- **Two-Tier Cost & Reasoning Optimization** (`model_tiers.py`): Only the **6 decision-making roles** (`orchestrator`, `root-cause`, `remediation`, `security`, `validation`, `risk`) route to `AZURE_AI_MODEL_DEPLOYMENT_ADVANCED` (automatically applying `reasoning_effort="low"` and `+2000` output token headroom for GPT-5+/o-series reasoning tokens). The remaining **8 roles** use `AZURE_AI_MODEL_DEPLOYMENT`. Raw model deployment names are scrubbed from public UI text via `public_text()`.
- **Parallel Specialist Execution & Multi-Round Tool Loop**: Inside [`backend/foundry_brain.py`](backend/foundry_brain.py) and [`backend/foundry_runtime.py`](backend/foundry_runtime.py), specialists within a squad execute concurrently via `ThreadPoolExecutor`. Each agent iterates up to `MAX_TOOL_ROUNDS = 6` tool-calling turns via Foundry `Responses` / `AIProjectClient` before returning a strict JSON payload validated by Pydantic (`TeamPlan`, `Finding`, `FixProposal`, `Outcome`).
- **Spend & Cache Guardrails** (`backend/ai_client.py`): `AIBudget` enforces `AGENTICA_AI_DAILY_CALL_LIMIT` (default `40`), caps output tokens, and caches identical prompt payloads by SHA-256 digest so duplicate calls are never billed twice.

---

### 3.2 Mission State Machine & Four Human-in-the-Loop Gates
Implemented in [`backend/mission.py`](backend/mission.py) alongside [`backend/workflow.py`](backend/workflow.py):

1. **Gate 1 — Team Approval (`team`)**: Orchestrator inspects the ticket and proposes a minimal specialist team with explicit justification for every included and excluded agent. Humans can `approve`, `reject`, or mutate the roster (`addRoles` / `removeRoles`).
2. **Gate 2 — Root Cause Approval (`root-cause`)**: Investigation and Diagnostics specialists run read-only tools. Any diagnosis with `confidence < MIN_CAUSE_CONFIDENCE (0.6)` is flagged as insufficient and blocked from advancing into remediation without explicit human override/re-iteration.
3. **Gate 3 — Fix Approval with Separation of Duties (`fix`)**:
   - Patch proposals are passed to `build_patch()` ([`backend/fix_delivery.py`](backend/fix_delivery.py)), which checks up to `MAX_EDITS = 8` across `MAX_FILES = 5`, verifies every `find` block appears **uniquely once** in the real target file (ignoring line-ending/trailing-space noise), and produces a unified diff.
   - **Separation of Duties**: The backend rejects any approval where `approver.id == mission.requestedById` or `approver.name == mission.requestedBy`. A second role (e.g., `Change Approver`) must approve.
   - Approval records a canonical SHA-256 `approvedHash` of the exact change payload.
4. **Gate 4 — Outcome Confirmation (`resolution`)**:
   - The Orchestrator runs a 5-point `ValidationReport` (`technical_correctness`, `completeness`, `cross_agent_consistency`, `security_and_risk_acceptable`, `human_approval_satisfied`).
   - **Honest Closure Semantics**: An incident may transition to `Resolved` **only** when a fix was executed and verified via post-change telemetry (e.g., Payment API sandbox). For external/uploaded codebases where no execution runner ran the patch, the mission ends strictly as `Solution ready` (`handoff`), never falsely claiming `Resolved`.
   - Up to `MAX_ITERATIONS = 3` iterations are supported, carrying structured learnings forward before mandatory human escalation.

![AI War Room Lifecycle](docs/images/war-room-lifecycle.jpg)
*Figure 2 — AI War Room Lifecycle: Gate 1 squad rationale, parallel specialist tool execution feed, Gate 2 root-cause verification, and 5-point outcome validation.*

![Gate 3 Fix Approval with Separation of Duties](docs/images/fix-approval.jpg)
*Figure 3 — Gate 3 Fix Approval: unified diff verified against real repository files (`Checked against the current files`), enforcing Separation of Duties before Tool Gateway admission.*

---

### 3.3 Zero-Trust Tool Gateway (`backend/tool_gateway.py`)
AI agents never hold write credentials or network mutation tools. Every external side effect passes through `ToolGateway.execute()`, which enforces five invariants inside `_admit()`:
1. **Strict Action Allow-List (`ACTIONS`)**: Only `sandbox.apply_configuration`, `sandbox.run_workload`, and `github.open_pull_request` exist.
2. **Authoritative Re-Validation**: Re-reads the mission and incident directly from `Store` rather than trusting caller parameters, confirming `mission["status"] == "Working"`.
3. **Separation of Duties + Cryptographic Hash Match**: Confirms a `fix` approval exists in the current iteration from a distinct user (`byId != requestedById`) and that `approval["approvedHash"] == fingerprint(payload)`.
4. **Target Policy Enforcement**: Sandbox actions are locked strictly to `service == "payment-api"` and `environment == "Sandbox"`. GitHub PRs push only to a new `behave/<incident>-<mission>` branch on opt-in projects (`"pull_requests": true`), never writing to the base branch, never touching `.env`/`.github`/`vendor/`, and never auto-merging.
5. **Once-Per-Approval Idempotency**: Rejects any replay if `(missionId, iteration, action)` already has a `RUNNING` or `SUCCEEDED` gateway record.

---

### 3.4 Error Intelligence, Source Correlation & In-Memory Archive Safety
- **Log Parsing & Fingerprinting** ([`backend/error_intel.py`](backend/error_intel.py)): Parses plain-text logs, JSONL streams, Python tracebacks, Java stack traces, and Node.js/JavaScript stack traces (up to `MAX_EVENTS = 2000`, `MAX_FRAMES = 12`). Volatile tokens (numbers, hex IDs, quoted literals) are normalized before SHA-based fingerprinting so recurring crashes collapse into unified issues.
- **Stack-to-Code Correlation**: `correlate()` resolves parsed stack frames directly against connected GitHub snapshots, local repositories, or uploaded ZIPs, returning exact file paths, line numbers, and surrounding source context.
- **Zero-Extraction ZIP Inspection** ([`backend/task_inputs.py`](backend/task_inputs.py)): `inspect_zip()` reads uploaded archives strictly in memory—never unpacking to disk—and rejects:
  - Absolute paths, Windows drive letters, null bytes, and `..` path traversal
  - Symbolic links (`0o120000`) and password-protected entries
  - Archives exceeding `MAX_ZIP_ENTRIES = 5000`, `MAX_UNPACKED_BYTES = 80 MB`, or zip-bomb compression ratios (`> 200:1`)
  - `profile_project()` automatically infers languages, manifests, frameworks, entry points, and test runners.

---

### 3.5 Data Governance, Secret Redaction & Security Boundaries
- **Pattern & Key Redaction** ([`backend/domain.py`](backend/domain.py)): `redact()` recursively masks sensitive dict keys (`password`, `secret`, `token`, `authorization`, `api_key`, `private_key`, `cookie`) and scrubs regex matches for PEM private keys, Bearer tokens, `ghp_`/`github_pat_`/`sk-`/`AKIA` tokens, JWTs, and embedded URL credentials before DB persistence, tool returns, or LLM egress.
- **Classification Enforcement** ([`backend/data_governance.py`](backend/data_governance.py)): `authorize_model_context()` evaluates the highest sensitivity across the incident and all attached evidence (`Public < Internal < Confidential < Restricted`), unconditionally blocking `Restricted` records and enforcing `AGENTICA_AI_ALLOWED_CLASSIFICATIONS`.
- **Prompt Injection Defense**: System contracts (`SAFETY`, `JSON_CONTRACT`) instruct all 14 agents to treat tickets, log excerpts, and repository files strictly as untrusted data.
- **Auth & RBAC**: 8 distinct roles (`Viewer`, `Developer`, `QA Engineer`, `SRE / Operator`, `Security Analyst`, `Incident Manager`, `Change Approver`, `Administrator`) with granular permission sets (`ROLE_PERMISSIONS`). Production mode (`AGENTICA_MODE=production`) enforces **PostgreSQL** and **Microsoft Entra ID JWT validation** (`AZURE_TENANT_ID`, `AGENTICA_AUTH_AUDIENCE`), disabling demo sign-in.

---

### 3.6 Isolated Payment API Sandbox & Measured Recovery (`payment_api/`)
To prove recovery empirically rather than synthetically, the repository ships a standalone FastAPI service ([`payment_api/app.py`](payment_api/app.py)) backed by a bounded SQLAlchemy `QueuePool` (`max_overflow=0`, `pool_timeout=2s`, `hold_seconds=0.3s`):
- **Failure Mode (`v3.8.1`, `pool_size=5`)**: Running the 50-thread barrier-synchronized load generator ([`payment_api/workload.py`](payment_api/workload.py)) against `GET /payments/summary` triggers genuine connection-pool exhaustion (~10% HTTP 500 failures).
- **Governed Remediation (`pool_size=20`)**: After Gate 3 approval, `ToolGateway` applies `pool_size=20` via [`backend/payment_local.py`](backend/payment_local.py) (local subprocess mode) or [`backend/payment_sandbox.py`](backend/payment_sandbox.py) (Podman/Docker Compose + PostgreSQL), verifies active `/control/config`, and re-runs the 50-request workload—dropping HTTP failures from **10% → 0%**.

---

### 3.7 Organizational Memory (`Azure AI Search`) & OpenTelemetry
- **Organizational Memory** ([`backend/knowledge_search.py`](backend/knowledge_search.py)): Completed missions draft post-incident resolution records that require **separate human review** (`POST /api/v1/knowledge/{record_id}/review`) before indexing into Azure AI Search (`API_VERSION=2024-07-01`, keyless Entra ID bearer auth, `service-boost` scoring profile weighting `title` 3× and boosting matching `services` tags). Falls back cleanly to deterministic local keyword scoring when Azure Search is unconfigured.
- **GenAI Telemetry** ([`backend/telemetry.py`](backend/telemetry.py)): Exports OpenTelemetry spans using `gen_ai.operation.name`, `gen_ai.agent.name`, `gen_ai.tool.name`, and `gen_ai.usage.*` attributes to Azure Monitor / Application Insights—recording operational metadata only, never raw prompts, code, or logs.

---

## 4. Repository Structure

| Path | Description |
|---|---|
| `backend/app.py` | FastAPI application factory, lifespan recovery, RBAC/Entra auth middleware, 40+ `/api/v1` endpoints, static SPA serving |
| `backend/mission.py` | Mission state machine, 4 HITL gates, multi-iteration learning loop, `SimulatedBrain` |
| `backend/foundry_agents.py` | Definitions, system prompts, execution boundaries, and squad mappings for all 14 agents |
| `backend/foundry_brain.py` | Orchestrator/specialist execution engine, strict Pydantic schemas, parallel `ThreadPoolExecutor` dispatch |
| `backend/foundry_runtime.py` | `AIProjectClient` provisioning (`behave-*`), tool-calling loop (`MAX_TOOL_ROUNDS=6`), Entra error mapping |
| `backend/tool_gateway.py` | Zero-Trust outbound execution gateway (`_admit`, SHA-256 `fingerprint`, `ROLE_TOOLS` least-privilege map) |
| `backend/investigation_tools.py` | 13 read-only, budget-capped, redacted investigation tools with audit `trail` |
| `backend/fix_delivery.py` | Line-verified patch builder (`build_patch`), unified diff generator, and PR branch delivery |
| `backend/error_intel.py` | Multi-language log parser, error fingerprinting, and stack-frame-to-source correlation |
| `backend/task_inputs.py` | In-memory ZIP security validator, project profiler, and task source storage |
| `backend/data_governance.py` | Classification policy enforcement and SHA-256 evidence provenance tracking |
| `backend/knowledge_search.py` | Keyless Azure AI Search REST indexer/retriever + local keyword fallback |
| `backend/payment_local.py` / `payment_sandbox.py` | Local process and Compose adapters for the Payment API sandbox |
| `backend/mission_report.py` / `pdf_generator.py` | ReportLab PDF generators for mission audit dossiers and repo security reports |
| `payment_api/` | Standalone FastAPI Payment service (`QueuePool`) and 50-thread concurrency workload runner |
| `src/` | React 19 + TypeScript frontend (14 operational pages, AI War Room XY Flow canvas, live API Reference) |
| `deploy/` | Containerfile (`deploy/app.Containerfile`), idempotent Azure Container Apps script (`deploy.sh`), GitHub OIDC setup (`github-oidc.sh`) |
| `samples/blog-incident/` | Real Node.js Express/Mongoose sample ZIP and crash log for local verification |
| `sample_services/` | Synthetic multi-service logs & Java/Spring fixtures (`checkout-svc`, `inventory-svc`, `payment-svc`) |
| `vendor/wheels/` | Cross-platform Python wheels (Windows/macOS/Linux) for offline execution via `start.bat` / `start.sh` |

---

## 5. Quick Start

### Option A — Offline Portable Bundle (Zero External Downloads)
Requires only **Python 3.12, 3.13, or 3.14** (dependencies are pre-bundled in `vendor/wheels/`):

```powershell
# Windows
.\start.bat
```
```bash
# macOS / Linux
bash start.sh
```
Starts Uvicorn on `http://127.0.0.1:8000` using the offline `SimulatedBrain` planner.

### Option B — Full Developer Mode (Frontend HMR + Backend)
Requires **Node.js 20+** and **Python 3.12+**:

```bash
# 1. Install dependencies
npm ci
python3 -m venv .venv
.venv/bin/python -m pip install -r backend/requirements.txt
# Windows: .venv\Scripts\python.exe -m pip install -r backend\requirements.txt

# 2. Configure environment (optional; never commit .env)
cp .env.example .env

# 3. Run backend & Vite dev server
.venv/bin/python -m uvicorn backend.app:app --host 127.0.0.1 --port 8000
npm run dev -- --host 127.0.0.1 --port 5173
```

Open `http://127.0.0.1:5173` (interactive OpenAPI docs at `http://127.0.0.1:8000/api/docs`).

### Option C — Connect Live Azure AI Foundry Agents
Set your project endpoint and model tiers in `.env` (git-ignored), authenticate via Entra ID, and provision the 14 agents idempotently:

```bash
# .env
# AZURE_AI_PROJECT_ENDPOINT=https://<resource>.services.ai.azure.com/api/projects/<project>
# AZURE_AI_MODEL_DEPLOYMENT=<fast-model-deployment>
# AZURE_AI_MODEL_DEPLOYMENT_ADVANCED=<advanced-reasoning-deployment>

az login                                        # Requires "Azure AI User" RBAC role
.venv/bin/python -m backend.foundry_provision   # Creates/updates all 14 behave-* agents
```

---

## 6. Testing & Verification

The test suite runs completely offline using in-memory SQLite, simulated planners, and live local Payment API subprocess verification:

```bash
npm run typecheck
npm run lint
DATABASE_URL=sqlite:///:memory: AGENTICA_MODE=demo .venv/bin/python -m pytest backend/tests payment_api/tests -q
npm run test:e2e
```

To execute a live end-to-end mission test against provisioned Azure AI Foundry agents:
```bash
RUN_LIVE_FOUNDRY=1 .venv/bin/python -m pytest backend/tests/test_live_foundry.py -s
```

---

## 7. Cloud Deployment & CI/CD

- **Infrastructure (`deploy/azure/deploy.sh`)**: Idempotently provisions Azure Container Registry (`AcrPull`), User-Assigned Managed Identity (`Azure AI User` on Foundry), Log Analytics, Storage Account + Azure Files share for persistent SQLite state, and Azure Container Apps.
- **Passwordless CI/CD (`.github/workflows/deploy.yml` + `deploy/azure/github-oidc.sh`)**: Runs `pytest`, `oxlint`, and `tsc/vite build` on every PR/push; authenticates via **GitHub Actions OIDC** (`id-token: write`, zero stored Azure secrets) on `main` to build in ACR, roll out a Container App revision, and verify `/api/v1/health`.

---

## 8. Systems Architect & Lead Developer

**K S Rakul** ([@KSRAKUL](https://github.com/KSRAKUL) · `ksrakul@gmail.com`)  
*Principal Systems Architect & Full-Stack AI Engineer*

Solely architected and engineered across the full stack:
- **Multi-Agent Orchestration & AI Runtime**: 14-agent Azure AI Foundry architecture, two-tier model routing, strict Pydantic JSON contracts, and deterministic `SimulatedBrain` fallback.
- **Zero-Trust Security & Governance Engine**: 4-gate HITL state machine, Separation of Duties, SHA-256 Tool Gateway admission control, secret redaction, and in-memory ZIP safety controls.
- **Backend & Cloud Infrastructure**: FastAPI REST control plane (`/api/v1`), SQLAlchemy persistence, Azure AI Search RAG indexing, OpenTelemetry GenAI spans, and passwordless GitHub OIDC + Azure Container Apps deployment.
- **Frontend Command Plane**: React 19 + TypeScript SPA, XY Flow service topology, Recharts observability views, and ReportLab PDF reporting.

---

## 9. Copyright, License & Access

**Copyright © 2026 K S Rakul ([@KSRAKUL](https://github.com/KSRAKUL)). All Rights Reserved.**

This repository is published under a **Proprietary / Source-Available** notice (see [`LICENSE`](LICENSE)):
- Public visibility is provided for **technical review, architectural exploration, and portfolio demonstration**.
- **Copying, redistribution, commercial deployment, or derivative production use is not permitted** without prior written permission from the copyright holder.

### Want Access or Collaboration?
If you would like **access to run, evaluate, integrate, or collaborate on this project**, connect with me directly to share access and discuss permissions:
- **GitHub:** [@KSRAKUL](https://github.com/KSRAKUL)
- **Email:** `ksrakul@gmail.com`

---

## 10. Topics & Technical Keywords

### Agentic AI & Multi-Agent Architecture
- `agentic-ai` · `ai-agents` · `multi-agent` · `agent-orchestration` · `agentic-workflow` · `autonomous-agents` · `human-in-the-loop`

### Azure AI, Memory & Governance
- `azure-ai-foundry` · `azure-openai` · `rag` · `ai-governance` · `zero-trust`

### Incident Resolution, SRE & Observability
- `incident-management` · `root-cause-analysis` · `aiops` · `sre` · `self-healing` · `opentelemetry`

### Core Stack
- `fastapi` · `react`
