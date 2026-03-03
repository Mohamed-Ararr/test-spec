# Implementation Plan: Task Management Core Backend

**Branch**: `003-task-mgmt-backend` | **Date**: 2026-03-02 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/003-task-mgmt-backend/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Implement the complete Task CRUD backend for Trackit using a strict layered architecture
(Routes → Controllers → Services → Data Layer). V1 uses an in-memory `Map<string, Task>`
as the data store with no database dependency. All five REST endpoints are implemented
with mandatory success/error response envelopes, business logic confined exclusively to
the Service layer, and the `pending → completed` status transition enforced server-side.

## Technical Context

**Language/Version**: Node.js 18+ LTS, JavaScript (CommonJS modules)
**Primary Dependencies**: Express.js ^5.2.1, cors ^2.8.6, dotenv ^17.3.1; `crypto.randomUUID()` built-in (Node 18+)
**Storage**: In-memory (`Map<string, Task>` module-level singleton in `data/taskStore.js`) — abstracted so a database can replace it without touching Service logic
**Testing**: None required for V1 (per constitution Testing Strategy)
**Target Platform**: Local Node.js server on port 3000
**Project Type**: web-service (REST API backend)
**Performance Goals**: Local development only — no specific latency targets for V1
**Constraints**: In-memory only (data lost on restart — expected V1 behavior); no authentication; no external database
**Scale/Scope**: V1 MVP — 5 REST endpoints, local environment only

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Principle | Check | Status |
|---|-----------|-------|--------|
| I | Specification-First Development | `spec.md` exists and approved before implementation begins | ✅ PASS |
| II | Layered Architecture | Routes → Controllers → Services → Data Layer enforced; Controllers thin; all business logic in Services only | ✅ PASS |
| III | Shared Contracts & Data Consistency | `shared/contracts/types/task.js` is the source of truth; backend imports `TaskStatus` from it | ✅ PASS |
| IV | Task Entity Integrity | Exactly 5 fields (id, title, description, status, createdAt); only `pending → completed` transition permitted | ✅ PASS |
| V | REST API Standards | All 5 required endpoints defined; success/error envelope mandatory; base URL `http://localhost:3000/api` | ✅ PASS |
| VI | Feature-First Mobile Structure | N/A — this feature is backend only | ✅ N/A |

**Post-Phase 1 Re-check**: All gates remain PASS after design. No violations detected.

## Project Structure

### Documentation (this feature)

```text
specs/003-task-mgmt-backend/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
│   └── tasks-api.md
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)

```text
backend/
├── src/
│   ├── app.js                    # Express bootstrap (update: mount /api/tasks router + error middleware)
│   ├── routes/
│   │   └── tasks.js              # Route definitions — delegates to Controller
│   ├── controllers/
│   │   └── taskController.js     # Thin HTTP adapters — extract request data, call Service, send response
│   ├── services/
│   │   └── taskService.js        # All business logic: validation, state machine, CRUD orchestration
│   └── data/
│       └── taskStore.js          # In-memory Map CRUD primitives — no business logic
├── package.json
└── .env
```

**Structure Decision**: Single-project backend structure. The existing scaffold (`controllers/`,
`routes/`, `services/`, `data/`) maps directly to the constitution's required layered pattern.
No new top-level directories are introduced. A global error-handling middleware is registered
inline in `app.js` — no separate `middleware/` directory is needed for V1.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

*No violations — table not applicable for this feature.*
