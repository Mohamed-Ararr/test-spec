# Research: Task Management Core Backend

**Branch**: `003-task-mgmt-backend` | **Date**: 2026-03-02

## Decision Log

### D-001: UUID Generation Strategy

**Decision**: Use `crypto.randomUUID()` from Node.js built-in `crypto` module.

**Rationale**: Node.js 18+ (the project's minimum runtime) includes `crypto.randomUUID()`
natively. It generates RFC 4122 v4 UUIDs without any external package dependency,
keeping the backend's dependency footprint minimal.

**Alternatives considered**:
- `uuid` npm package — adds a dependency for functionality already built into Node 18+; rejected.
- `nanoid` — shorter IDs but not UUID format; incompatible with the constitution's explicit
  UUID requirement for `id`; rejected.

---

### D-002: In-Memory Store Implementation

**Decision**: Use a JavaScript `Map<string, Task>` stored as a module-level singleton
in `data/taskStore.js`.

**Rationale**:
- `Map` provides O(1) lookup by UUID key — efficient for all get/update/delete operations.
- CommonJS module caching ensures exactly one store instance for the process lifetime.
- Wrapping it behind a function interface (`create`, `findAll`, `findById`, `update`, `remove`)
  means the Service layer never touches storage primitives directly. Swapping for a real
  database later only requires updating `taskStore.js` — no Service changes needed (FR-014).

**Alternatives considered**:
- Plain array — O(n) lookup by ID via `Array.find()`; acceptable for V1 scale but unnecessarily
  slow and less idiomatic; rejected in favour of Map.
- Class-based singleton store — adds boilerplate without benefit for V1; rejected.
- SQLite (file-based, no server) — technically "no external server" but still introduces a
  database dependency; violates FR-014 ("no database dependency for V1"); rejected.

---

### D-003: Express v5 Async Error Handling

**Decision**: Throw errors from Service functions; rely on Express v5's automatic async
error propagation; handle all errors in a single global error middleware registered last
in `app.js`.

**Rationale**: Express v5 automatically catches errors thrown in async route handlers
and forwards them to error-handling middleware — eliminating the need for `try/catch`
wrappers in controllers. The global error middleware reads an `error.code` and `error.status`
from the thrown object to produce the standard error envelope.

**Alternatives considered**:
- Manual `try/catch` in every controller — verbose, error-prone, and redundant in Express v5;
  rejected.
- `express-async-errors` npm package — a v4 polyfill for this feature; unnecessary with v5;
  rejected.

---

### D-004: Validation Location

**Decision**: All validation (title required/non-empty, status value validity, status
transition guard) is performed exclusively in `taskService.js`.

**Rationale**: Constitution Principle II and FR-011 explicitly mandate that business
logic belongs in the Service layer. Controllers are HTTP adapters only — they parse request
data and pass it to the Service. The Service throws structured errors (with `code`, `status`,
and `message` properties) that the global error middleware formats into the standard
error envelope without any controller involvement.

**Alternatives considered**:
- `express-validator` middleware — adds an external dependency and places validation in
  the Route/middleware layer, violating the constitution; rejected.
- Validation in Controllers — directly violates FR-011; rejected.

---

### D-005: Logging Format

**Decision**: Use `console.log`/`console.error` formatted as
`timestamp | service | level | message` (per constitution Logging & Error Handling).

**Rationale**: The constitution mandates this exact format. For V1, Node.js built-in
`console` methods are sufficient — no logging library is needed.

Example output: `2026-03-02T10:00:00.000Z | tasks | INFO | Task created: abc-123`

**Alternatives considered**:
- `winston` / `pino` — production-grade logging libraries; add dependencies and configuration
  overhead; appropriate for post-V1; deferred.

---

## Resolved Clarifications

All NEEDS CLARIFICATION items were resolved without blocking questions:

| Item | Resolution |
|------|------------|
| UUID package | Built-in `crypto.randomUUID()` — no package needed (Node 18+) |
| In-memory structure | `Map<string, Task>` singleton in `data/taskStore.js` |
| Express v5 error handling | Async errors auto-forwarded; single global error middleware |
| Validation location | Service layer only (taskService.js) per FR-011 |
| Logging | `console.log` with `timestamp | service | level | message` format |
