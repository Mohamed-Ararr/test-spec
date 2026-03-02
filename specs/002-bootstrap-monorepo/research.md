# Research: Bootstrap Monorepo Project

**Feature**: 002-bootstrap-monorepo
**Phase**: 0 — Outline & Research
**Date**: 2026-03-02

---

## Research Question 1: Bootstrap Script Approach

**Question**: What mechanism should orchestrate the multi-department bootstrap —
a Bash script, a Makefile, or a package.json script?

**Decision**: Single Bash script (`bootstrap.sh`) at the repository root.

**Rationale**:
- Bash is universally available on macOS and Linux (the development platform per the
  constitution's Infrastructure section).
- A root-level `npm init` or Makefile would add a dependency/tool requirement that
  doesn't belong to any single department.
- A Bash script can validate all tools upfront, output colored status, and be made
  executable (`chmod +x`) for direct invocation.
- A single file is simpler to maintain than a Makefile with multiple targets.

**Alternatives considered**:
- **Makefile**: Rejected — requires `make` to be installed; less readable for
  developers unfamiliar with Make syntax.
- **Root package.json scripts**: Rejected — creates a root Node.js project that
  blurs the department boundary and implies a workspace/hoisting model not needed for V1.
- **Python script**: Rejected — Python version fragmentation (2 vs 3) adds setup
  friction; Bash has no such dependency issue.

---

## Research Question 2: Idempotency Strategy

**Question**: How should the bootstrap handle repeated runs (existing directories)?

**Decision**: Directory-existence check before each step; skip + log on existing;
no destructive operations.

**Pattern**:

```bash
if [ ! -d "backend" ]; then
  # initialize backend
else
  echo "[SKIP] backend/ already exists"
fi
```

**Rationale**:
- FR-010 requires non-destructive behavior on existing directories.
- Logging skipped directories gives the developer clear feedback on what was and
  wasn't changed, satisfying SC-005 (clean exit with actionable output).

**Alternatives considered**:
- **Force-reinitialize**: Rejected — destructive; risks data loss on partial runs.
- **Error and exit**: Rejected — too aggressive; a developer may have intentionally
  pre-created a directory.

---

## Research Question 3: Upfront Tool Validation

**Question**: How should missing toolchains be detected before any initialization begins?

**Decision**: Check each required binary with `command -v` before any directory
creation. Collect all missing tools, report them together, then exit without side
effects.

**Required tools to validate**:
- `node` and `npm` — backend + Vite frontend initialization
- `npx` — for `npm create vite@latest`
- `flutter` — mobile project initialization
- `git` — repository must be initialized (FR-001 guard)

**Pattern**:

```bash
MISSING=()
command -v node  >/dev/null 2>&1 || MISSING+=("node")
command -v npm   >/dev/null 2>&1 || MISSING+=("npm")
command -v npx   >/dev/null 2>&1 || MISSING+=("npx")
command -v flutter >/dev/null 2>&1 || MISSING+=("flutter")

if [ ${#MISSING[@]} -gt 0 ]; then
  echo "ERROR: Missing required tools: ${MISSING[*]}"
  echo "Please install the missing tools and re-run bootstrap.sh"
  exit 1
fi
```

**Rationale**: FR-009 mandates upfront validation with no partial state. Collecting
all missing tools at once (not stopping at the first missing one) gives the developer
a complete picture of what needs to be installed.

---

## Research Question 4: Backend Scaffold Structure

**Question**: What directory structure should the backend starter project have?

**Decision**: Constitution-compliant layered structure created alongside `npm init`.

**Structure**:

```
backend/
├── package.json         (npm init -y output)
├── .env                 (environment variables)
└── src/
    ├── app.js           (Express entry point, middleware setup)
    ├── routes/          (Route layer — thin route definitions)
    ├── controllers/     (Controller layer — thin, delegates to services)
    ├── services/        (Service layer — all business logic lives here)
    └── data/            (Data layer — DB access / repository pattern)
```

**Rationale**: Constitution Principle II mandates Routes → Controllers → Services →
Data Layer. Creating these directories during bootstrap means every developer starts
with the correct structure and doesn't need to create it per-feature.

**`app.js` starter content** (placed by bootstrap):

```javascript
require('dotenv').config();
const express = require('express');
const cors = require('cors');

const app = express();

app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`[server] Running on port ${PORT}`);
});

module.exports = app;
```

**`.env` starter content**:

```
PORT=3000
NODE_ENV=development
```

---

## Research Question 5: Frontend Scaffold

**Question**: What does `npm create vite@latest frontend -- --template react` produce,
and what additional structure is needed?

**Decision**: Use the Vite React template as-is; it satisfies the spec immediately.
No additional structural additions needed at bootstrap stage — feature-level
components, pages, and services will be added per-feature.

**Vite React template produces**:

```
frontend/
├── package.json
├── vite.config.js
├── index.html
└── src/
    ├── main.jsx         (entry point)
    ├── App.jsx          (root component)
    └── assets/
```

**Rationale**: The Vite template is minimal and correct. The constitution says
reusable components and API/UI separation — these are conventions that will be
enforced per-feature, not scaffolding decisions.

---

## Research Question 6: Mobile Scaffold

**Question**: What does `flutter create mobile` produce, and what additional structure
is needed to satisfy the constitution's feature-first requirement?

**Decision**: Run `flutter create mobile`, then post-process `lib/` to add a
feature-first directory skeleton.

**Flutter create produces**:

```
mobile/
├── pubspec.yaml
├── lib/
│   └── main.dart
├── android/
├── ios/
└── test/
```

**Post-processing** (added by bootstrap after `flutter create`):

```
mobile/lib/
├── main.dart                (Flutter entry point — kept as-is)
└── features/
    └── tasks/               (placeholder for task feature)
        ├── screens/         (UI screens)
        └── services/        (business logic, separated from UI)
```

**Rationale**: Constitution Principle VI mandates feature-first directory structure
and services separated from UI. Adding the placeholder skeleton at bootstrap time
makes the convention visible to every developer from day one.

---

## Research Question 7: core-config Contents

**Question**: What should `core-config/` contain at bootstrap time?

**Decision**: A single `.env.example` file documenting all project-level environment
variables, plus a `README.md` explaining its purpose.

**Content**:

```
core-config/
├── .env.example     (project-wide environment variable template)
└── README.md        (explains that this is the centralized config location)
```

**`.env.example` content**:

```
# Trackit Project Configuration
# Copy relevant sections to each department's .env file

# Backend
PORT=3000
NODE_ENV=development
DATABASE_URL=postgresql://localhost:5432/trackit

# API
API_BASE_URL=http://localhost:3000/api
```

**Rationale**: FR-008 mandates centralized project-level configuration in
`core-config/`. An `.env.example` provides a canonical reference without committing
secrets. Department `.env` files pull from this template.

---

## Research Question 8: shared/contracts/types/ Gap

**Question**: Constitution Principle III mandates `shared/contracts/types/`. Should
the bootstrap create this directory?

**Decision**: YES — add `shared/contracts/types/` to bootstrap scope.

**Rationale**: The spec's FR-002 lists five directories but omits `shared/`. However,
the constitution (Principle III) explicitly mandates this path for all shared type
contracts. Since bootstrap is the one opportunity to create the project structure,
`shared/contracts/types/` must be created here.

**Gap**: FR-002 in spec.md should be updated to include `shared/contracts/types/`
(recommend updating the spec via a spec amendment or noting as a plan-driven scope
addition confirmed against the constitution).

**Files placed by bootstrap**:

```
shared/
└── contracts/
    └── types/
        └── task.js          (canonical Task type contract — placeholder)
```

**`task.js` content**:

```javascript
/**
 * Canonical Task contract — shared across backend, frontend, and mobile.
 * All clients MUST conform to this schema.
 * @see Constitution Principle III: Shared Contracts & Data Consistency
 */

const TaskStatus = {
  PENDING: 'pending',
  COMPLETED: 'completed',
};

module.exports = { TaskStatus };
```

---

## Summary of Decisions

| Question | Decision |
|----------|----------|
| Bootstrap mechanism | Single `bootstrap.sh` Bash script at repo root |
| Idempotency | Directory-existence check; skip + log; no destructive ops |
| Tool validation | `command -v` for all tools upfront; report all missing; exit clean |
| Backend structure | `npm init -y` + layered scaffold per constitution (routes/controllers/services/data) |
| Frontend structure | `npm create vite@latest --template react`; no additional scaffold at bootstrap |
| Mobile structure | `flutter create mobile` + post-process `lib/features/tasks/{screens,services}/` |
| core-config | `.env.example` + README.md |
| shared/contracts | Create `shared/contracts/types/task.js`; flag spec gap for FR-002 amendment |
