# Quickstart: Task Management Core Backend

**Branch**: `003-task-mgmt-backend` | **Date**: 2026-03-02

## Prerequisites

- Node.js 18+ installed (`node --version` should show v18 or higher)
- Backend dependencies installed:
  ```bash
  cd backend && npm install
  ```

## Start the Server

```bash
cd backend
npm start
# → 2026-03-02T10:00:00.000Z | server | INFO | Running on port 3000
```

Or from the repo root:
```bash
node backend/src/app.js
```

## Available Endpoints

| Method | URL | Description |
|--------|-----|-------------|
| `POST` | `http://localhost:3000/api/tasks` | Create a task |
| `GET` | `http://localhost:3000/api/tasks` | List all tasks (newest first) |
| `GET` | `http://localhost:3000/api/tasks/:id` | Get a single task by UUID |
| `PATCH` | `http://localhost:3000/api/tasks/:id` | Update task status |
| `DELETE` | `http://localhost:3000/api/tasks/:id` | Delete a task |

## Quick Test (curl + jq)

```bash
# 1. Create a task
curl -s -X POST http://localhost:3000/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"Buy groceries","description":"Milk and eggs"}' | jq

# → { "success": true, "data": { "id": "...", "status": "pending", ... } }

# 2. List all tasks
curl -s http://localhost:3000/api/tasks | jq

# 3. Get a task by ID (replace <id> with the UUID from step 1)
curl -s http://localhost:3000/api/tasks/<id> | jq

# 4. Complete a task
curl -s -X PATCH http://localhost:3000/api/tasks/<id> \
  -H "Content-Type: application/json" \
  -d '{"status":"completed"}' | jq

# → { "success": true, "data": { ..., "status": "completed" } }

# 5. Delete a task
curl -s -X DELETE http://localhost:3000/api/tasks/<id> | jq

# → { "success": true, "data": { "id": "..." } }
```

## Validation Examples

```bash
# Empty title → 400 TITLE_REQUIRED
curl -s -X POST http://localhost:3000/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"   "}' | jq
# → { "success": false, "error": "TITLE_REQUIRED", "message": "..." }

# Invalid status → 400 INVALID_STATUS
curl -s -X PATCH http://localhost:3000/api/tasks/<id> \
  -H "Content-Type: application/json" \
  -d '{"status":"done"}' | jq
# → { "success": false, "error": "INVALID_STATUS", "message": "..." }

# Revert completed → pending → 400 INVALID_TRANSITION
# (first complete the task, then try to revert it)
curl -s -X PATCH http://localhost:3000/api/tasks/<id> \
  -H "Content-Type: application/json" \
  -d '{"status":"pending"}' | jq
# → { "success": false, "error": "INVALID_TRANSITION", "message": "..." }
```

## Important V1 Notes

- **Data is in-memory**: All tasks are lost when the server restarts. This is expected
  V1 behaviour. Persistence is a future feature.
- **No authentication**: All endpoints are open (per constitution V1 Scope Boundaries).
- **Port**: The server listens on port 3000, configurable via `backend/.env` → `PORT`.

## Logging

The server logs to stdout in the format:

```
timestamp | service | level | message
```

Example:
```
2026-03-02T10:00:00.000Z | tasks | INFO | Task created: f47ac10b-58cc-4372-a567-0e02b2c3d479
2026-03-02T10:01:00.000Z | tasks | INFO | Task completed: f47ac10b-58cc-4372-a567-0e02b2c3d479
2026-03-02T10:02:00.000Z | tasks | INFO | Task deleted: f47ac10b-58cc-4372-a567-0e02b2c3d479
```

## Environment Variables

Configured in `backend/.env`:

```
PORT=3000
NODE_ENV=development
```
