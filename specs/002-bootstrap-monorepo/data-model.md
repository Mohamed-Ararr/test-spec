# Data Model: Bootstrap Monorepo Project

**Feature**: 002-bootstrap-monorepo
**Phase**: 1 — Design
**Date**: 2026-03-02

> This feature does not introduce a runtime data store. The "data model" here
> describes the **file system layout** — the entities are directories and files
> that the bootstrap process creates.

---

## Entity: Department

A Department is a self-contained project unit within the Trackit monorepo.

| Attribute | Value |
|-----------|-------|
| Root path | `<name>/` at repository root |
| Instances | `backend/`, `frontend/`, `mobile/` |
| Isolation | Each department has its own dependency manifest and entry point |
| Ownership | No department may contain files belonging to another department |

### Department: Backend

```
backend/
├── package.json          # Node.js project manifest (npm init -y)
├── .env                  # Local environment variables (gitignored)
└── src/
    ├── app.js            # Express application entry point
    ├── routes/           # Layer 1 — thin route definitions
    ├── controllers/      # Layer 2 — thin controllers (delegate to services)
    ├── services/         # Layer 3 — all business logic
    └── data/             # Layer 4 — data access / repository
```

**Validation rules**:
- `src/app.js` MUST load dotenv, configure cors, and start the HTTP server.
- All four layer directories MUST be present before any feature work begins.
- No business logic MUST appear in `routes/` or `controllers/`.

### Department: Frontend

```
frontend/                 # Vite React project (npm create vite@latest)
├── package.json
├── vite.config.js
├── index.html
└── src/
    ├── main.jsx          # React entry point
    ├── App.jsx           # Root component
    └── assets/
```

**Validation rules**:
- `src/main.jsx` MUST mount the React root.
- `vite.config.js` MUST be present and valid for the build to succeed.
- No API communication logic MUST appear directly in `App.jsx`; it belongs in
  per-feature service files (added per feature, not at bootstrap).

### Department: Mobile

```
mobile/                   # Flutter project (flutter create mobile)
├── pubspec.yaml          # Flutter dependency manifest
├── lib/
│   ├── main.dart         # Flutter entry point
│   └── features/
│       └── tasks/        # Placeholder for task feature (feature-first structure)
│           ├── screens/  # UI screens
│           └── services/ # Business logic (separated from UI)
├── android/
├── ios/
└── test/
```

**Validation rules**:
- `lib/features/` MUST exist to establish the feature-first convention.
- `lib/features/tasks/screens/` and `lib/features/tasks/services/` MUST be
  separate directories (constitution Principle VI).
- No business logic MUST appear directly in screen files.

---

## Entity: Core Config

Centralized project-level configuration. Not a runnable project.

```
core-config/
├── .env.example          # Canonical environment variable reference
└── README.md             # Explains purpose and usage
```

**Validation rules**:
- `core-config/` MUST contain at minimum `.env.example`.
- No department-specific runtime code MUST appear in `core-config/`.
- Developers MUST reference `core-config/.env.example` when creating department
  `.env` files.

---

## Entity: Shared Contracts

Canonical type contracts shared across all clients.

```
shared/
└── contracts/
    └── types/
        └── task.js       # Canonical Task type definition
```

**Validation rules**:
- `shared/contracts/types/` MUST exist at bootstrap time (constitution Principle III).
- `task.js` MUST export the canonical `TaskStatus` enum.
- All clients MUST reference this contract rather than redefining task types locally.

---

## Entity: Specs

The specification directory for the spec-driven development workflow.

```
specs/                    # Created empty; managed by /speckit.specify
```

**Validation rules**:
- Created as an empty directory if it does not exist.
- Not managed by the bootstrap script beyond creation; population is the responsibility
  of the spec workflow.

---

## Bootstrap Script

The bootstrap orchestrator itself is an entity.

```
bootstrap.sh              # At repository root
```

**Attributes**:

| Attribute | Value |
|-----------|-------|
| Location | Repository root (not inside any department) |
| Language | Bash |
| Executable | `chmod +x bootstrap.sh` |
| Idempotent | Yes — safe to run multiple times |
| Exit codes | `0` = success, `1` = validation error or initialization failure |

**State machine**:

```
START
  └─► Validate tools (node, npm, npx, flutter, git)
        ├─ FAIL: print all missing tools → EXIT 1
        └─ PASS
              └─► For each target directory:
                    ├─ EXISTS: skip + log
                    └─ NOT EXISTS: create + initialize
                          └─► All done: log summary → EXIT 0
```

---

## Directory Layout Summary

Complete expected layout after successful bootstrap:

```
(repository root)
├── bootstrap.sh
├── backend/
│   ├── package.json
│   ├── .env
│   └── src/
│       ├── app.js
│       ├── routes/
│       ├── controllers/
│       ├── services/
│       └── data/
├── frontend/
│   ├── package.json
│   ├── vite.config.js
│   ├── index.html
│   └── src/
│       ├── main.jsx
│       ├── App.jsx
│       └── assets/
├── mobile/
│   ├── pubspec.yaml
│   ├── lib/
│   │   ├── main.dart
│   │   └── features/
│   │       └── tasks/
│   │           ├── screens/
│   │           └── services/
│   ├── android/
│   ├── ios/
│   └── test/
├── shared/
│   └── contracts/
│       └── types/
│           └── task.js
├── specs/
└── core-config/
    ├── .env.example
    └── README.md
```
