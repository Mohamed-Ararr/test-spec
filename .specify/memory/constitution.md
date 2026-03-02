<!--
SYNC IMPACT REPORT
==================
Version:           1.0.0 → 1.1.0

Bump Rationale:    MINOR — one new principle added (Shared Contracts & Data Consistency),
                   two new sections added (Logging & Error Handling, Testing Strategy),
                   one principle renamed with expanded content (REST API Contract →
                   REST API Standards), V1 Scope Boundaries expanded. No principles
                   removed; no backward-incompatible governance changes.

Principles Modified:
  - IV. REST API Contract → V. REST API Standards
      (renamed; added mandatory response/error envelope format + explicit endpoint list)

Principles Added:
  - III. Shared Contracts & Data Consistency (new)

Sections Added:
  - Logging & Error Handling
  - Testing Strategy
  - Version History

Sections Removed:  none

Principle Renumbering:
  - I.   Specification-First Development  (unchanged)
  - II.  Layered Architecture             (unchanged)
  - III. Shared Contracts & Data Consistency  ← NEW
  - IV.  Task Entity Integrity            (was III)
  - V.   REST API Standards               (was IV — renamed)
  - VI.  Feature-First Mobile Structure   (was V)

Templates Reviewed:
  - .specify/templates/plan-template.md      ✅ compatible (Constitution Check is
                                                 format-agnostic; no changes required)
  - .specify/templates/spec-template.md      ✅ compatible (no constitution-specific
                                                 references; no changes required)
  - .specify/templates/tasks-template.md     ✅ compatible (logging already appears in
                                                 Polish phase; no structural changes
                                                 required)
  - .specify/templates/agent-file-template.md ✅ compatible (generic template; no
                                                 changes required)

Deferred TODOs:    none
-->

# Trackit Constitution

## Core Principles

### I. Specification-First Development

Every feature MUST have an approved specification before any implementation begins.
All specifications MUST follow the spec-driven workflow defined in `.specify/`:
specify → clarify → plan → tasks → implement.
Constitution amendments MUST be reviewed and approved by the team before adoption.
No informal practices or verbal agreements MAY override this constitution.
Experimental work MAY be conducted in isolated research branches but MUST NOT affect
production architecture or be merged without a formal specification.

**Rationale**: Prevents scope creep and ensures every implementation decision is
traceable to an explicit, reviewed requirement.

### II. Layered Architecture

The backend MUST follow a strict layered pattern: Routes → Controllers → Services →
Data Layer — in that order, with no layer skipping.
Controllers MUST remain thin; all business logic belongs exclusively in Services.
Each feature MUST be self-contained within its own module (one feature per module).

Frontend architecture:
- Components MUST be reusable and composable.
- API communication MUST be separated from UI rendering logic.
- State management in V1 MUST use React Context; no external state management libraries
  are permitted without a constitution amendment.

Mobile architecture:
- Directory structure MUST be feature-first.
- Service classes MUST be separated from UI widgets and screens.

**Rationale**: Enforces separation of concerns, making each layer independently
testable and replaceable as the project evolves.

### III. Shared Contracts & Data Consistency

All clients (web, mobile) MUST consume and produce data according to shared type
contracts.
Shared contracts MUST be maintained in `shared/contracts/types/`.
No client MAY deviate from the canonical contract without a formal amendment.

Canonical Task contract:

```
Task {
  id:          UUID
  title:       string (required, non-empty)
  description: string (optional)
  status:      "pending" | "completed"
  createdAt:   timestamp
}
```

**Rationale**: A single source of truth for shared types prevents schema drift across
the backend, frontend, and mobile clients.

### IV. Task Entity Integrity

Every Task record MUST contain exactly these fields:
- `id` — UUID, primary key, system-generated
- `title` — varchar, required, MUST NOT be empty
- `description` — text, optional (nullable)
- `status` — enum constrained to `pending` or `completed`
- `createdAt` — timestamp, system-generated at creation

The only permitted status transition is `pending → completed`.
No other status transitions are allowed in V1.
The database schema MUST map 1-to-1:

```sql
tasks(
  id          uuid PRIMARY KEY,
  title       varchar NOT NULL,
  description text,
  status      varchar,
  created_at  timestamp
)
```

**Rationale**: Maintains system data integrity and guarantees consistent behavior
across all clients.

### V. REST API Standards

All client–server communication MUST use REST over HTTP with JSON request and
response bodies.
The base API URL for local development is `http://localhost:3000/api`.
Business logic MUST remain in backend Services; clients MUST NOT replicate it.

Required endpoints for V1:
- `POST   /api/tasks`        — Create task
- `GET    /api/tasks`        — Get all tasks
- `GET    /api/tasks/:id`    — Get task by ID
- `PATCH  /api/tasks/:id`    — Update task status
- `DELETE /api/tasks/:id`    — Delete task

All successful responses MUST use the envelope:

```json
{ "success": true, "data": {} }
```

All error responses MUST use the envelope:

```json
{ "success": false, "error": "error_code", "message": "Human readable message" }
```

**Rationale**: A uniform API contract and response format decouple frontend and mobile
development, enabling parallel team work and predictable error handling.

### VI. Feature-First Mobile Structure

The Flutter mobile client MUST follow a feature-first directory structure.
Service classes MUST be separated from UI widgets and screens.
V1 MUST implement exactly three screens: Task List, Add Task, and Task Completion Toggle.
No additional screens or flows are permitted in V1 without an approved specification.

**Rationale**: Feature-first structure scales naturally and keeps UI and business
logic independently maintainable as the mobile codebase grows.

## Technology Stack

### Backend
- Runtime: Node.js
- Framework: Express.js
- Database: PostgreSQL

### Frontend
- Framework: React
- Build Tool: Vite
- State Management: React Context (V1 only)

### Mobile
- Framework: Flutter
- Language: Dart

### Infrastructure
- Development: Local environment
- Production (Future): Docker + CI/CD pipelines

## Logging & Error Handling

The system MUST implement basic logging on the backend.

Backend log entries MUST follow the format:

```
timestamp | service | level | message
```

Error responses MUST conform to the envelope defined in Principle V (REST API Standards).
Unhandled exceptions MUST be caught, logged, and returned as structured error responses
— never as raw stack traces exposed to clients.

## Testing Strategy

Automated testing is NOT required for V1 delivery.

Future goals (post-V1):
- Unit tests for service-layer business logic
- API contract tests for all endpoints
- UI integration tests for critical user flows

Any feature specification that explicitly requires testing MUST include test tasks in
the corresponding `tasks.md`.

## V1 Scope Boundaries

The following capabilities are explicitly deferred to post-V1:

- **Authentication**: Not implemented in V1. Will be introduced in a future version
  with a formal specification.
- **Notifications**: Push or in-app notifications are not in V1 scope.
- **Real-time Updates**: WebSocket or polling-based live updates are deferred to post-V1.
- **Automated Testing**: Unit, API, and UI testing are future goals; not required for
  V1 delivery.
- **Production Deployment**: Docker containerization and CI/CD pipelines are planned
  for a future phase.

Any work touching these areas MUST NOT begin without a formal constitution amendment
and an approved specification.

**Rationale**: Explicit scope boundaries prevent scope creep during the MVP/learning
phase and keep the team focused on delivering core task management value.

## Governance

This constitution supersedes all informal practices and verbal agreements.

**Amendment Procedure**:
1. Any team member MAY propose an amendment by creating a written proposal documenting
   the change and its rationale.
2. All active team members MUST review and approve the proposal before it takes effect.
3. The amended constitution MUST be committed with an updated `Last Amended` date and
   an incremented `Version` following the versioning policy below.
4. Any dependent templates affected by the amendment MUST be updated in the same commit.

**Versioning Policy**:
- **MAJOR**: Backward-incompatible changes — principle removals, redefinitions that
  invalidate existing work, or governance restructuring.
- **MINOR**: New principle or section added, or material expansion of existing guidance.
- **PATCH**: Clarifications, wording improvements, or typo fixes with no semantic change.

**Compliance**:
- All pull requests MUST be reviewed for constitution compliance before merge.
- Any architectural deviation MUST be justified and documented in the Complexity
  Tracking table of the relevant `plan.md`.
- Simpler alternatives MUST be documented as considered and rejected.
- Architecture rules MUST be followed strictly; no exceptions without team approval.

## Version History

| Version | Date       | Summary                                                        |
|---------|------------|----------------------------------------------------------------|
| 1.0.0   | 2026-03-02 | Initial ratification                                           |
| 1.1.0   | 2026-03-02 | Added Shared Contracts principle; REST API Standards expanded; |
|         |            | Logging & Error Handling and Testing Strategy sections added;  |
|         |            | V1 Scope Boundaries expanded (Notifications, Real-time)        |

**Version**: 1.1.0 | **Ratified**: 2026-03-02 | **Last Amended**: 2026-03-02
