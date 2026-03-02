# Implementation Plan: Bootstrap Monorepo Project

**Branch**: `002-bootstrap-monorepo` | **Date**: 2026-03-02 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/002-bootstrap-monorepo/spec.md`

## Summary

Initialize the Trackit monorepo with a single Bash bootstrap script (`bootstrap.sh`)
that creates all department directories (`backend/`, `frontend/`, `mobile/`), the
centralized configuration layer (`core-config/`), the shared contracts directory
(`shared/contracts/types/`), and the specs directory. Each department is initialized
as an independent, runnable starter project using its canonical toolchain. The script
validates all required tools upfront, is idempotent on repeated runs, and fails
atomically without partial state.

## Technical Context

**Language/Version**: Bash (bootstrap script); Node.js LTS 18+ (backend); JavaScript/React (frontend); Dart/Flutter 3.x (mobile)
**Primary Dependencies**: Express.js + cors + dotenv (backend); Vite + React (frontend); Flutter SDK (mobile)
**Storage**: N/A — bootstrap creates file system structure only; no runtime data store
**Testing**: N/A — V1, testing not required per constitution Testing Strategy section
**Target Platform**: macOS/Linux developer workstation
**Project Type**: Scaffolding/setup script producing a multi-department monorepo
**Performance Goals**: Script completes in < 5 minutes on a standard broadband connection (npm + Flutter download times dominate)
**Constraints**: Idempotent; atomic on failure; all tool validation before any file creation; no shared dependencies between departments
**Scale/Scope**: 3 departments + 3 utility directories; single bootstrap execution

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Specification-First Development | ✅ PASS | `spec.md` approved; this plan follows the spec-driven workflow |
| II. Layered Architecture | ✅ PASS | Backend scaffold creates `routes/`, `controllers/`, `services/`, `data/` per constitution; frontend uses React Context (no external state libs); mobile uses feature-first layout |
| III. Shared Contracts & Data Consistency | ⚠️ SCOPE GAP | Spec FR-002 omits `shared/contracts/types/`; constitution mandates it. **Resolution**: bootstrap MUST create `shared/contracts/types/task.js`. Spec will be noted for amendment. |
| IV. Task Entity Integrity | ✅ N/A | No Task CRUD in this feature |
| V. REST API Standards | ✅ N/A | No endpoints in this feature |
| VI. Feature-First Mobile Structure | ✅ PASS | `flutter create` output is post-processed to add `lib/features/tasks/{screens,services}/` |

**Gate result**: PASS with one scope addition (Principle III gap). No blocking violations.

## Project Structure

### Documentation (this feature)

```text
specs/002-bootstrap-monorepo/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/
│   └── bootstrap-script.md   # Phase 1 output
└── tasks.md             # Phase 2 output (/speckit.tasks — NOT created here)
```

### Source Code (repository root)

```text
bootstrap.sh                       # Bash bootstrap orchestrator

backend/
├── package.json                   # npm init -y output
├── .env                           # Environment variables (gitignored)
└── src/
    ├── app.js                     # Express entry point
    ├── routes/                    # Layer 1: route definitions
    ├── controllers/               # Layer 2: thin controllers
    ├── services/                  # Layer 3: business logic
    └── data/                      # Layer 4: data access

frontend/                          # npm create vite@latest --template react
├── package.json
├── vite.config.js
├── index.html
└── src/
    ├── main.jsx
    ├── App.jsx
    └── assets/

mobile/                            # flutter create mobile + post-processing
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   └── features/
│       └── tasks/
│           ├── screens/
│           └── services/
├── android/
├── ios/
└── test/

shared/
└── contracts/
    └── types/
        └── task.js                # Canonical Task type (constitution Principle III)

specs/                             # Empty; managed by spec workflow

core-config/
├── .env.example                   # Project-wide env variable template
└── README.md                      # Usage instructions
```

**Structure Decision**: Multi-department monorepo (Option 2 extended with mobile).
Backend, frontend, and mobile are top-level peer directories at the repository root.
No workspace hoisting; each department manages its own dependencies independently.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| `shared/` not in spec FR-002 | Constitution Principle III mandates `shared/contracts/types/`; bootstrap is the only opportunity to create the project structure | Deferring to a later feature would leave the project in a constitution-non-compliant state; better to fix now |

## Phase 0: Research Summary

All unknowns resolved. See [research.md](research.md) for full decision log.

| Decision | Outcome |
|----------|---------|
| Bootstrap mechanism | `bootstrap.sh` Bash script at repo root |
| Idempotency | Directory-existence check; skip + log |
| Tool validation | `command -v` upfront; report all missing; exit clean |
| Backend scaffold | `npm init -y` + constitution-compliant layered directory tree |
| Frontend scaffold | `npm create vite@latest --template react` (no additional structure at bootstrap) |
| Mobile scaffold | `flutter create mobile` + post-process `lib/features/tasks/{screens,services}/` |
| core-config | `.env.example` + `README.md` |
| shared/contracts | `shared/contracts/types/task.js` with `TaskStatus` enum |

## Phase 1: Design Summary

All design artifacts complete.

| Artifact | Path | Status |
|----------|------|--------|
| File system layout | [data-model.md](data-model.md) | ✅ Complete |
| Bootstrap script contract | [contracts/bootstrap-script.md](contracts/bootstrap-script.md) | ✅ Complete |
| Developer quickstart | [quickstart.md](quickstart.md) | ✅ Complete |

**Constitution Check (post-design re-evaluation)**: PASS — all design decisions
align with constitution v1.1.0. The Principle III scope gap is addressed by adding
`shared/contracts/types/task.js` to the bootstrap output.

## Implementation Notes

### bootstrap.sh Structure

```
1. Print header
2. Validate required tools (node, npm, npx, flutter, git)
   → Fail fast with all missing tools listed; exit 1; no files created
3. Initialize backend (if backend/ missing)
   a. mkdir -p backend/src/{routes,controllers,services,data}
   b. cd backend && npm init -y
   c. npm install express cors dotenv
   d. Write src/app.js from template
   e. Write .env from template
4. Initialize frontend (if frontend/ missing)
   a. npm create vite@latest frontend -- --template react
5. Initialize mobile (if mobile/ missing)
   a. flutter create mobile
   b. mkdir -p mobile/lib/features/tasks/{screens,services}
6. Initialize shared (if shared/ missing)
   a. mkdir -p shared/contracts/types
   b. Write shared/contracts/types/task.js from template
7. Initialize specs (if specs/ missing)
   a. mkdir specs
8. Initialize core-config (if core-config/ missing)
   a. mkdir core-config
   b. Write core-config/.env.example from template
   c. Write core-config/README.md from template
9. Print success summary
```

### Key Implementation Rules

- Each step MUST check for directory existence before running its tool commands.
- All `npm install` and `flutter create` commands MUST run with their output
  piped to a log file (not suppressed), available if the developer needs to debug.
- The `--dry-run` flag MUST print each action without executing it.
- Exit code MUST be `0` on success or full-skip; `1` on any error.
