# API Contract: Tasks

**Service**: Trackit Backend
**Base URL**: `http://localhost:3000/api`
**Date**: 2026-03-02
**Branch**: `003-task-mgmt-backend`

## Response Envelope (All Endpoints)

**Success**:
```json
{ "success": true, "data": <payload> }
```

**Error**:
```json
{ "success": false, "error": "<error_code>", "message": "<human readable message>" }
```

---

## POST /api/tasks — Create Task

**Request**:
```
POST /api/tasks
Content-Type: application/json
```

**Request Body**:
```json
{
  "title": "string (required, non-empty)",
  "description": "string (optional)"
}
```

**Success Response** — `201 Created`:
```json
{
  "success": true,
  "data": {
    "id": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
    "title": "Buy groceries",
    "description": "Milk, eggs, bread",
    "status": "pending",
    "createdAt": "2026-03-02T10:00:00.000Z"
  }
}
```

**Error Responses**:

| Condition | HTTP | Error Code | Message |
|-----------|------|------------|---------|
| Title missing or empty | 400 | `TITLE_REQUIRED` | "Title is required and cannot be empty" |

**Notes**:
- `id`, `status`, and `createdAt` are system-generated; client-provided values for these fields are silently ignored
- Unrecognized fields in the request body are ignored
- Whitespace-only titles (e.g. `"   "`) are treated as empty and rejected with `TITLE_REQUIRED`

---

## GET /api/tasks — List All Tasks

**Request**:
```
GET /api/tasks
```

**Success Response** — `200 OK`:
```json
{
  "success": true,
  "data": [
    {
      "id": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
      "title": "Buy groceries",
      "description": "Milk, eggs, bread",
      "status": "completed",
      "createdAt": "2026-03-02T10:00:00.000Z"
    }
  ]
}
```

**Notes**:
- Returns `[]` (empty array wrapped in envelope) when no tasks exist — never a 404 or error
- Tasks are sorted by `createdAt` descending (newest first)

---

## GET /api/tasks/:id — Get Task by ID

**Request**:
```
GET /api/tasks/:id
```

**Path Parameters**:

| Parameter | Type | Description |
|-----------|------|-------------|
| `id` | UUID string | The task's system-generated UUID |

**Success Response** — `200 OK`:
```json
{
  "success": true,
  "data": {
    "id": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
    "title": "Buy groceries",
    "description": null,
    "status": "pending",
    "createdAt": "2026-03-02T10:00:00.000Z"
  }
}
```

**Error Responses**:

| Condition | HTTP | Error Code | Message |
|-----------|------|------------|---------|
| ID not found | 404 | `TASK_NOT_FOUND` | "Task not found" |

---

## PATCH /api/tasks/:id — Update Task Status

**Request**:
```
PATCH /api/tasks/:id
Content-Type: application/json
```

**Path Parameters**:

| Parameter | Type | Description |
|-----------|------|-------------|
| `id` | UUID string | The task's system-generated UUID |

**Request Body**:
```json
{
  "status": "completed"
}
```

**Success Response** — `200 OK`:
```json
{
  "success": true,
  "data": {
    "id": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
    "title": "Buy groceries",
    "description": null,
    "status": "completed",
    "createdAt": "2026-03-02T10:00:00.000Z"
  }
}
```

**Error Responses**:

| Condition | HTTP | Error Code | Message |
|-----------|------|------------|---------|
| ID not found | 404 | `TASK_NOT_FOUND` | "Task not found" |
| Invalid status value | 400 | `INVALID_STATUS` | "Status must be 'pending' or 'completed'" |
| Invalid transition (completed → pending) | 400 | `INVALID_TRANSITION` | "Task is already completed and cannot be reverted to pending" |

**Notes**:
- The only accepted transition is `pending → completed`
- Sending `status: "pending"` for a task that is already `"completed"` returns `INVALID_TRANSITION`
- Sending any value other than `"pending"` or `"completed"` returns `INVALID_STATUS`

---

## DELETE /api/tasks/:id — Delete Task

**Request**:
```
DELETE /api/tasks/:id
```

**Path Parameters**:

| Parameter | Type | Description |
|-----------|------|-------------|
| `id` | UUID string | The task's system-generated UUID |

**Success Response** — `200 OK`:
```json
{
  "success": true,
  "data": { "id": "f47ac10b-58cc-4372-a567-0e02b2c3d479" }
}
```

**Error Responses**:

| Condition | HTTP | Error Code | Message |
|-----------|------|------------|---------|
| ID not found | 404 | `TASK_NOT_FOUND` | "Task not found" |

**Notes**:
- After a successful delete, any subsequent GET or PATCH for the same ID returns `TASK_NOT_FOUND`
- The deleted task does not appear in `GET /api/tasks` responses

---

## Error Code Reference

| Code | HTTP | Meaning |
|------|------|---------|
| `TITLE_REQUIRED` | 400 | Title field missing, empty string, or whitespace-only |
| `INVALID_STATUS` | 400 | Status value is not `"pending"` or `"completed"` |
| `INVALID_TRANSITION` | 400 | Attempted to revert a `"completed"` task back to `"pending"` |
| `TASK_NOT_FOUND` | 404 | No task with the given UUID exists in the store |
| `INTERNAL_ERROR` | 500 | Unexpected server error; details logged server-side, not exposed to client |
