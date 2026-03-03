# Feature Specification: Task Management Core Backend

**Feature Branch**: `003-task-mgmt-backend`
**Created**: 2026-03-02
**Status**: Draft
**Input**: User description: "Implement the core backend domain logic for task management
in Trackit — Task CRUD with layered architecture and in-memory storage."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create and List Tasks (Priority: P1)

A developer integrating with the Trackit backend needs to create tasks and retrieve
them. They send a request with a task title (and optional description), receive back
a complete Task record with a system-assigned identifier and timestamp, then request
the full task list and see the newly created task at the top (newest first).

Without this story no other story is meaningful — it is the foundation of the entire
task management system.

**Why this priority**: Creation and listing together form the minimal viable task
management surface. A system that can store tasks and retrieve them delivers immediate,
demonstrable value.

**Independent Test**: POST a task to the creation endpoint; confirm the response
contains a UUID, `status: "pending"`, and `createdAt`. Then GET the task list; confirm
the created task appears first.

**Acceptance Scenarios**:

1. **Given** the backend is running, **When** a client sends a create request with a
   valid title, **Then** the response contains the new task with a system-generated UUID,
   `status` set to `"pending"`, and `createdAt` set to the current time.
2. **Given** a valid title and an optional description are provided, **When** the task
   is created, **Then** the response includes the description field as provided.
3. **Given** a create request is sent with an empty or missing title, **When** the
   request is processed, **Then** the response is a structured error indicating the
   title is required — no task is created.
4. **Given** multiple tasks have been created, **When** a client requests the full task
   list, **Then** tasks are returned sorted by creation date with the most recently
   created task appearing first.
5. **Given** no tasks have been created, **When** a client requests the task list,
   **Then** the response is an empty list (not an error).

---

### User Story 2 - Get Single Task (Priority: P2)

A client needs to look up a specific task by its unique identifier to display its
full details or check its current state before performing an operation on it.

**Why this priority**: Targeted single-task access is required before status updates
or deletion can be performed reliably. It is also the basis for any task detail view.

**Independent Test**: Create a task, capture its ID from the response, then fetch that
task by ID — confirm the full task record is returned with all fields matching the
creation response.

**Acceptance Scenarios**:

1. **Given** a task has been created, **When** a client requests that task by its ID,
   **Then** the full task record is returned with all original fields intact.
2. **Given** a valid ID that does not correspond to any existing task, **When** a client
   requests that task, **Then** the response is a structured error indicating the task
   was not found (not an empty success response).

---

### User Story 3 - Update Task Status (Priority: P3)

A user has completed a task and wants to mark it as done. They send a status update
request for that task. The system enforces the `pending → completed` constraint and
rejects any attempt to move a task backward or to an invalid state.

**Why this priority**: Status management is the core business logic of a task management
system. It encodes the only permitted state transition (per the project constitution)
and must be enforced server-side.

**Independent Test**: Create a task (status: pending); update its status to "completed";
verify the response shows the updated task. Attempt to update it to "pending" again;
verify the response is a structured error.

**Acceptance Scenarios**:

1. **Given** a task with `status: "pending"`, **When** a client sends a status update
   to `"completed"`, **Then** the task is updated and the response contains the task
   with `status: "completed"`.
2. **Given** a task with `status: "completed"`, **When** a client attempts to update
   status back to `"pending"`, **Then** the response is a structured error — the task
   remains `"completed"`.
3. **Given** a status update request with an invalid value (anything other than
   `"pending"` or `"completed"`), **When** processed, **Then** the response is a
   structured error describing the valid values — no update occurs.
4. **Given** a status update request for a task ID that does not exist, **When**
   processed, **Then** the response is a structured error indicating the task was
   not found.

---

### User Story 4 - Delete Task (Priority: P4)

A user wants to permanently remove a task they no longer need. After deletion, the
task must not appear in any subsequent list or single-task requests.

**Why this priority**: Deletion is important for data hygiene but does not block any
higher-priority story. It is the final CRUD operation.

**Independent Test**: Create a task; delete it by ID; confirm the deletion response
indicates success; then GET the task list and confirm the deleted task is absent.
Attempt to GET the deleted task by ID; confirm a "not found" error is returned.

**Acceptance Scenarios**:

1. **Given** an existing task, **When** a client sends a delete request for its ID,
   **Then** the response confirms deletion and the task no longer appears in the task
   list.
2. **Given** a task has been deleted, **When** a client attempts to fetch that task
   by its former ID, **Then** the response is a structured error indicating the task
   was not found.
3. **Given** a delete request for a task ID that does not exist, **When** processed,
   **Then** the response is a structured error indicating the task was not found.

---

### Edge Cases

- What happens when a title is provided but contains only whitespace?
  The system MUST treat whitespace-only titles as empty and reject the request.
- What happens when additional unexpected fields are included in a create request?
  The system MUST ignore unrecognized fields and process only the known ones.
- What HTTP status codes does the API return?
  201 for task creation, 200 for reads and updates, 204 or 200 for deletion,
  400 for validation errors, 404 for not-found errors.
- What happens when the server restarts?
  In V1 (in-memory storage), all tasks are lost on restart — this is expected and
  documented. Persistence is a future feature.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST allow creating a task with a required non-empty `title`
  and an optional `description`.
- **FR-002**: The system MUST assign a unique UUID `id` to each task at the moment
  of creation.
- **FR-003**: The system MUST automatically set `status` to `"pending"` and `createdAt`
  to the current timestamp at creation — these fields MUST NOT be settable by the client.
- **FR-004**: The system MUST reject a create request if `title` is absent, empty, or
  contains only whitespace, and MUST return a structured error response.
- **FR-005**: The system MUST return all tasks sorted by `createdAt` descending
  (newest first); an empty list MUST be returned (not an error) when no tasks exist.
- **FR-006**: The system MUST return a single task by its UUID; if no task matches,
  it MUST return a structured not-found error.
- **FR-007**: The system MUST only accept `"pending"` or `"completed"` as valid status
  values; any other value MUST be rejected with a structured error.
- **FR-008**: The system MUST only allow the status transition `pending → completed`;
  attempting to set a `"completed"` task back to `"pending"` MUST be rejected with a
  structured error.
- **FR-009**: The system MUST delete a task by UUID; after deletion the task MUST NOT
  appear in any list or single-task response.
- **FR-010**: If a delete or status-update request targets a non-existent task ID, the
  system MUST return a structured not-found error.
- **FR-011**: All business logic validation (title required, status transition rules)
  MUST be enforced in the Service layer — never in the Route or Controller layer.
- **FR-012**: All responses MUST use the standard envelope format:
  success: `{ "success": true, "data": <payload> }` /
  error: `{ "success": false, "error": "<code>", "message": "<human text>" }`.
- **FR-013**: The architecture MUST follow the layered pattern:
  Routes → Controllers → Services → Data Layer, with no layer skipping.
- **FR-014**: V1 data storage MUST use an in-memory structure (no database dependency);
  the data layer MUST be abstracted so a database can be substituted in a future feature
  without changing service logic.

### Key Entities

- **Task**: Represents a unit of work with a unique identifier, title, optional
  description, a lifecycle status (`pending` or `completed`), and a creation timestamp.
  Conforms to the canonical contract in `shared/contracts/types/task.js`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A client can create a task in a single request and receive back a complete
  Task record — including system-generated `id`, `status: "pending"`, and `createdAt`
  — without any additional setup.
- **SC-002**: A client can retrieve the complete task list in a single request, with
  tasks ordered newest-first; the response is always a list (never null or an error when
  the list is empty).
- **SC-003**: All five operations (create, list, get by ID, update status, delete)
  respond with the standard `{ success, data }` or `{ success, error, message }` envelope.
- **SC-004**: A status update that violates the `pending → completed` constraint (e.g.,
  reverting to "pending" or using an invalid value) is rejected with an error response
  in 100% of cases — no invalid state is persisted.
- **SC-005**: The backend starts from a clean state with all five endpoints active and
  accepting requests immediately after running the server start command.
- **SC-006**: A deleted task never appears in the task list or single-task response
  after deletion, for the duration of the server session.

## Assumptions

- Data is stored in-memory for V1; all tasks are lost on server restart. This is
  expected behavior documented in the quickstart.
- No authentication is implemented in V1 (per constitution V1 Scope Boundaries).
- The Task entity contract from `shared/contracts/types/task.js` is the source of
  truth for field names and valid status values.
- The API runs on the base URL defined in the project constitution:
  `http://localhost:3000/api`.
- HTTP status codes follow standard REST conventions: 201 for creation, 200 for
  successful reads/updates, 404 for not-found, 400 for validation errors.
- Logging follows the format defined in the constitution: `timestamp | service | level | message`.
