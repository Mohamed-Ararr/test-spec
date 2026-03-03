# Data Model: Task Management Core Backend

**Branch**: `003-task-mgmt-backend` | **Date**: 2026-03-02

## Task Entity

**Source of truth**: `shared/contracts/types/task.js` (Constitution Principle III)

### Fields

| Field | Type | Required | Client-Settable | Description |
|-------|------|----------|-----------------|-------------|
| `id` | UUID string | Yes | No — system-generated | Primary key; generated via `crypto.randomUUID()` at creation |
| `title` | string | Yes | Yes (create only) | Non-empty after trimming; whitespace-only is treated as empty and rejected |
| `description` | string \| null | No | Yes (create only) | Optional; defaults to `null` if not provided |
| `status` | `"pending"` \| `"completed"` | Yes | Yes (update only) | System-set to `"pending"` at creation; only `pending → completed` allowed |
| `createdAt` | ISO 8601 timestamp string | Yes | No — system-generated | Set to `new Date().toISOString()` at creation; immutable |

### Validation Rules

| Rule | Layer | Error Code | HTTP Status |
|------|-------|------------|-------------|
| `title` must be present and non-empty after trim | Service | `TITLE_REQUIRED` | 400 |
| `status` must be `"pending"` or `"completed"` | Service | `INVALID_STATUS` | 400 |
| Transition `"completed"` → `"pending"` is forbidden | Service | `INVALID_TRANSITION` | 400 |
| Task must exist for get-by-id, update, delete | Service | `TASK_NOT_FOUND` | 404 |

### State Machine

```
           [Create]
               │
               ▼
           PENDING ──────────────────► COMPLETED
                    [PATCH /status]
                    (one-way only)
```

Only the `pending → completed` transition is permitted in V1.
Deletion removes the record entirely — there is no "deleted" status.

### In-Memory Representation

```javascript
// taskStore.js — module-level Map<id, Task>
const store = new Map();

// Example stored record:
{
  "f47ac10b-58cc-4372-a567-0e02b2c3d479": {
    id: "f47ac10b-58cc-4372-a567-0e02b2c3d479",
    title: "Buy groceries",
    description: "Milk, eggs, bread",
    status: "pending",
    createdAt: "2026-03-02T10:00:00.000Z"
  }
}
```

### List Ordering

Tasks from `GET /api/tasks` are sorted by `createdAt` descending (newest first).
Since `createdAt` is set at insertion time, a reverse of `Array.from(store.values())`
achieves the correct order without a comparator.

---

## Layer Responsibilities

| Layer | File | Responsibility |
|-------|------|----------------|
| Routes | `backend/src/routes/tasks.js` | Declare HTTP method + path; mount Controller handlers |
| Controllers | `backend/src/controllers/taskController.js` | Extract request params/body; call Service; send formatted response |
| Services | `backend/src/services/taskService.js` | All business logic: title validation, status machine, CRUD orchestration |
| Data | `backend/src/data/taskStore.js` | In-memory Map CRUD primitives; zero business logic |

**Rule**: No layer may skip its neighbour. Routes call Controllers; Controllers call
Services; Services call Data. Direct Route→Service or Controller→Data calls are violations.

---

## Error Object Shape (thrown by Service)

The Service throws plain Error objects augmented with `code` and `status` properties.
The global error middleware in `app.js` reads these to build the standard error envelope.

```javascript
// Example thrown by taskService.js
const err = new Error("Title is required and cannot be empty");
err.code = "TITLE_REQUIRED";
err.status = 400;
throw err;
```

## Error Code Reference

| Code | HTTP | Thrown When |
|------|------|-------------|
| `TITLE_REQUIRED` | 400 | `title` is missing, empty string, or whitespace-only |
| `INVALID_STATUS` | 400 | `status` value is not `"pending"` or `"completed"` |
| `INVALID_TRANSITION` | 400 | Attempting to set a `"completed"` task back to `"pending"` |
| `TASK_NOT_FOUND` | 404 | No task exists with the given UUID |
| `INTERNAL_ERROR` | 500 | Uncaught/unexpected error (caught by global error middleware) |
