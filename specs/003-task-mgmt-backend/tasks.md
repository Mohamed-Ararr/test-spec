# Tasks: Task Management Core Backend

**Input**: Design documents from `/specs/003-task-mgmt-backend/`
**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/tasks-api.md ✅

**Tests**: None — not required for V1 (per constitution Testing Strategy and spec.md)

**Organization**: Tasks are grouped by user story to enable independent implementation and
testing of each story. Service layer and controller layer tasks within a story are
sequential (controller calls service).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies on incomplete tasks)
- **[Story]**: Which user story this task belongs to (US1–US4)

## Path Conventions

Web application — `backend/src/` for all source code.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Wire the Express application entry point with the tasks router and global
error-handling middleware. All user stories depend on this.

- [x] T001 Update `backend/src/app.js` — add `require('./routes/tasks')` mounted at `/api`, and register a global error-handling middleware (4-argument `(err, req, res, next)`) at the end of the file that reads `err.code` and `err.status` to produce `{ success: false, error: err.code || 'INTERNAL_ERROR', message: err.message }` with the correct HTTP status code

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Create the four new source files that every user story depends on. Must be
completed before any user story work can begin. Files are created in dependency order:
Data → Service → Controller → Routes.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

- [x] T002 Create `backend/src/data/taskStore.js` — module-level `const store = new Map()`; export five functions: `create(task)` (store.set, return task), `findAll()` (return Array.from(store.values())), `findById(id)` (return store.get(id) or undefined), `update(id, changes)` (merge changes into existing record, return updated task), `remove(id)` (store.delete, return true)
- [x] T003 Create `backend/src/services/taskService.js` — require `TaskStatus` from `../../../../shared/contracts/types/task.js` and `taskStore` from `../data/taskStore`; define `createServiceError(code, message, status)` helper that returns an Error with `.code` and `.status` properties; export stub functions for `createTask`, `listTasks`, `getTask`, `updateTaskStatus`, `deleteTask` (each stub throws `createServiceError('NOT_IMPLEMENTED', 'Not yet implemented', 501)`)
- [x] T004 Create `backend/src/controllers/taskController.js` — require `taskService` from `../services/taskService`; export five async handler stubs: `createTask`, `listTasks`, `getTask`, `updateTaskStatus`, `deleteTask` — each calls `next(new Error('not implemented'))` until implemented in user story phases
- [x] T005 Create `backend/src/routes/tasks.js` — create Express `Router()`; wire all five routes: `POST /` → `taskController.createTask`, `GET /` → `taskController.listTasks`, `GET /:id` → `taskController.getTask`, `PATCH /:id` → `taskController.updateTaskStatus`, `DELETE /:id` → `taskController.deleteTask`; export router (this is the router mounted at `/api/tasks` in T001)

**Checkpoint**: Server starts without errors (`npm start` from `backend/`). All 5 routes respond (stubs return 501). Foundation ready for user story implementation.

---

## Phase 3: User Story 1 — Create and List Tasks (Priority: P1) 🎯 MVP

**Goal**: Clients can create tasks (POST) and retrieve the full list sorted newest-first (GET).
This is the minimum viable surface — no other story is meaningful without it.

**Independent Test**: `POST /api/tasks` with `{"title":"Test"}` → confirm response has UUID,
`status:"pending"`, `createdAt`. Then `GET /api/tasks` → confirm task appears first in array.
Empty store → `GET /api/tasks` returns `{"success":true,"data":[]}`.

### Implementation for User Story 1

- [x] T006 [US1] Implement `createTask(title, description)` in `backend/src/services/taskService.js` — trim title, throw `TITLE_REQUIRED` (400) if empty or missing; build task: `{ id: crypto.randomUUID(), title: trimmedTitle, description: description ?? null, status: TaskStatus.PENDING, createdAt: new Date().toISOString() }`; call `taskStore.create(task)`; log `${new Date().toISOString()} | tasks | INFO | Task created: ${task.id}`; return task
- [x] T007 [US1] Implement `listTasks()` in `backend/src/services/taskService.js` — call `taskStore.findAll()`; sort by `createdAt` descending (`b.createdAt.localeCompare(a.createdAt)`); return array (empty array is valid)
- [x] T008 [US1] Implement `createTask` handler in `backend/src/controllers/taskController.js` — extract `title` and `description` from `req.body`; call `await taskService.createTask(title, description)`; respond `res.status(201).json({ success: true, data: task })`
- [x] T009 [US1] Implement `listTasks` handler in `backend/src/controllers/taskController.js` — call `await taskService.listTasks()`; respond `res.status(200).json({ success: true, data: tasks })`

**Checkpoint**: US1 fully functional. POST creates tasks with UUID + pending status. GET returns
sorted list. Empty list returns `[]`. Invalid title returns `400 TITLE_REQUIRED`. ✓

---

## Phase 4: User Story 2 — Get Single Task (Priority: P2)

**Goal**: Clients can retrieve a specific task by its UUID. Returns the full Task record or
a structured 404 error if the ID does not exist.

**Independent Test**: Create a task via POST; capture its `id`; `GET /api/tasks/:id` →
confirm full task record returned with all fields matching the creation response.
`GET /api/tasks/nonexistent-id` → confirm `404 TASK_NOT_FOUND`.

### Implementation for User Story 2

- [x] T010 [US2] Implement `getTask(id)` in `backend/src/services/taskService.js` — call `taskStore.findById(id)`; if undefined throw `TASK_NOT_FOUND` (404) with message `"Task not found"`; return task
- [x] T011 [US2] Implement `getTask` handler in `backend/src/controllers/taskController.js` — extract `req.params.id`; call `await taskService.getTask(id)`; respond `res.status(200).json({ success: true, data: task })`

**Checkpoint**: US2 fully functional. GET /:id returns task. Non-existent ID returns
`404 TASK_NOT_FOUND`. ✓

---

## Phase 5: User Story 3 — Update Task Status (Priority: P3)

**Goal**: Clients can mark a pending task as completed. The system enforces the
`pending → completed` one-way transition and rejects all invalid status values or
backward transitions.

**Independent Test**: Create task (pending); `PATCH /api/tasks/:id {"status":"completed"}` →
confirm task updated with status "completed". Then `PATCH` again with `{"status":"pending"}`
→ confirm `400 INVALID_TRANSITION`. Try `{"status":"done"}` → confirm `400 INVALID_STATUS`.

### Implementation for User Story 3

- [x] T012 [US3] Implement `updateTaskStatus(id, status)` in `backend/src/services/taskService.js` — validate status value: throw `INVALID_STATUS` (400) if not `TaskStatus.PENDING` or `TaskStatus.COMPLETED`; call `getTask(id)` (propagates `TASK_NOT_FOUND`); throw `INVALID_TRANSITION` (400) with message `"Task is already completed and cannot be reverted to pending"` if task.status is `"completed"` and new status is `"pending"`; call `taskStore.update(id, { status })`; log `${new Date().toISOString()} | tasks | INFO | Task status updated: ${id} → ${status}`; return updated task
- [x] T013 [US3] Implement `updateTaskStatus` handler in `backend/src/controllers/taskController.js` — extract `req.params.id` and `req.body.status`; call `await taskService.updateTaskStatus(id, status)`; respond `res.status(200).json({ success: true, data: task })`

**Checkpoint**: US3 fully functional. `pending → completed` succeeds. `completed → pending`
rejected with 400. Invalid status value rejected with 400. Non-existent ID gives 404. ✓

---

## Phase 6: User Story 4 — Delete Task (Priority: P4)

**Goal**: Clients can permanently remove a task by UUID. After deletion, the task does
not appear in any list or single-task response.

**Independent Test**: Create task; `DELETE /api/tasks/:id` → confirm `{"success":true,"data":{"id":"..."}}`.
`GET /api/tasks` → task absent. `GET /api/tasks/:id` → `404 TASK_NOT_FOUND`.
`DELETE /api/tasks/nonexistent-id` → `404 TASK_NOT_FOUND`.

### Implementation for User Story 4

- [x] T014 [US4] Implement `deleteTask(id)` in `backend/src/services/taskService.js` — call `getTask(id)` (propagates `TASK_NOT_FOUND`); call `taskStore.remove(id)`; log `${new Date().toISOString()} | tasks | INFO | Task deleted: ${id}`; return `{ id }`
- [x] T015 [US4] Implement `deleteTask` handler in `backend/src/controllers/taskController.js` — extract `req.params.id`; call `await taskService.deleteTask(id)`; respond `res.status(200).json({ success: true, data: result })`

**Checkpoint**: US4 fully functional. Delete removes task permanently. Subsequent GET or
PATCH for deleted ID returns 404. Deleting non-existent ID returns 404. ✓

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Verify cross-cutting concerns — logging consistency, error middleware
correctness, and end-to-end validation.

- [x] T016 [P] Audit all log calls in `backend/src/services/taskService.js` — confirm every service operation (create, update, delete) logs exactly in the format `timestamp | tasks | LEVEL | message` where timestamp is `new Date().toISOString()`, level is `INFO` for normal operations and `ERROR` for unexpected failures; add any missing log statements
- [x] T017 [P] Validate global error middleware in `backend/src/app.js` — confirm it handles all known error codes (`TITLE_REQUIRED`, `INVALID_STATUS`, `INVALID_TRANSITION`, `TASK_NOT_FOUND`) with their correct HTTP status codes; confirm unknown errors fall back to `500 INTERNAL_ERROR`; confirm raw stack traces are never sent to the client
- [x] T018 End-to-end validation using `specs/003-task-mgmt-backend/quickstart.md` scenarios — start server (`npm start` from `backend/`); execute all curl examples from quickstart.md; verify correct HTTP status codes (201, 200, 400, 404) and envelope format for all 5 operations including edge cases (empty title, invalid status, completed→pending reversion, non-existent ID)

---

## Dependencies & Execution Order

### Phase Dependencies

```
Phase 1: Setup       → no dependencies (start immediately)
Phase 2: Foundational → depends on Phase 1 — BLOCKS all user stories
Phase 3: US1         → depends on Phase 2
Phase 4: US2         → depends on Phase 2 (and US1 to create tasks for testing)
Phase 5: US3         → depends on Phase 2 (and US1 to create tasks for testing)
Phase 6: US4         → depends on Phase 2 (and US1 to create tasks for testing)
Phase 7: Polish      → depends on all user story phases complete
```

### Within Phase 2 (sequential chain)

```
T002 (taskStore) → T003 (taskService) → T004 (taskController) → T005 (routes)
```

### Within Each User Story Phase (sequential)

```
Service function → Controller handler
(controller calls service, so service must be implemented first)
```

### User Story Dependencies

- **US1 (P1)**: Only depends on Phase 2. Fully independent.
- **US2 (P2)**: Depends on Phase 2. Can be tested independently by POSTing a task first (US1 endpoint needed at runtime, but implementation is independent).
- **US3 (P3)**: Depends on Phase 2. Same as US2 — independent implementation; uses US1 endpoint at test time.
- **US4 (P4)**: Depends on Phase 2. Same as US2 and US3.

### Parallel Opportunities

- **Phase 7 only**: T016 and T017 are marked [P] — different files (`taskService.js` vs `app.js`), no mutual dependency.
- **Cross-story**: Once Phase 2 is complete, a team with multiple developers can work US1–US4 in parallel (different story scopes). Single-executor: work in priority order P1→P2→P3→P4.
- **Within story**: Service and controller tasks touch the same files as prior story tasks — keep sequential for single executor.

---

## Parallel Example: Polish Phase

```bash
# T016 and T017 can run concurrently — different files, no shared state:
Agent A: "Audit log format in backend/src/services/taskService.js"
Agent B: "Validate error middleware in backend/src/app.js"
# Then T018 (end-to-end validation) after both complete
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001)
2. Complete Phase 2: Foundational (T002–T005) — **CRITICAL: blocks everything**
3. Complete Phase 3: User Story 1 (T006–T009)
4. **STOP and VALIDATE**: `POST /api/tasks` creates tasks; `GET /api/tasks` returns sorted list; empty list works; invalid title rejected
5. Demo-ready MVP: task creation and listing fully functional

### Incremental Delivery

```
Setup + Foundational  →  Foundation wired, all routes return 501
+ US1 (T006–T009)     →  Create and List working  ← MVP demo point
+ US2 (T010–T011)     →  Get by ID working
+ US3 (T012–T013)     →  Status updates working
+ US4 (T014–T015)     →  Delete working
+ Polish (T016–T018)  →  Production-quality V1
```

### Parallel Team Strategy (if multiple developers)

1. Both developers complete Phase 1 + Phase 2 together (4 files + 1 update)
2. Once Phase 2 checkpoint passes:
   - Developer A: US1 (T006–T009) + US2 (T010–T011) — working on taskService + controller
   - Developer B: US3 (T012–T013) + US4 (T014–T015) — working on taskService + controller
   - Note: both modify same files — coordinate to avoid conflicts (use feature branches per story)

---

## Notes

- No tests required for V1 — per constitution Testing Strategy section
- `[P]` tasks = different files, no mutual dependencies
- `[Story]` label maps each task to its user story for traceability
- Each user story is independently completable and testable after Phase 2
- The `shared/contracts/types/task.js` file already exists — import `TaskStatus` from it (do not redefine status constants)
- Express v5 propagates async errors automatically — no try/catch needed in controllers if service throws plain Error objects with `.code` and `.status`
- Stop at any checkpoint to validate the story independently before proceeding
