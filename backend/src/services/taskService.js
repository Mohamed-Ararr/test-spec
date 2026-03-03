'use strict';

const { TaskStatus } = require('../../../shared/contracts/types/task.js');
const taskStore = require('../data/taskStore');

// ---------------------------------------------------------------------------
// Error helper
// ---------------------------------------------------------------------------

/**
 * Build a service-layer Error with structured metadata.
 * The global error middleware in app.js reads `.code` and `.status`.
 *
 * @param {string} code   - Machine-readable error code (e.g. 'TITLE_REQUIRED')
 * @param {string} message - Human-readable message
 * @param {number} status  - HTTP status code
 * @returns {Error}
 */
function createServiceError(code, message, status) {
  const err = new Error(message);
  err.code = code;
  err.status = status;
  return err;
}

// ---------------------------------------------------------------------------
// US1 — Create and List Tasks
// ---------------------------------------------------------------------------

/**
 * Create a new task.
 * Validates title, assigns UUID + timestamps, persists via store.
 *
 * @param {string} title
 * @param {string|undefined} description
 * @returns {Object} Created task
 */
function createTask(title, description) {
  const trimmed = (title ?? '').trim();
  if (!trimmed) {
    throw createServiceError('TITLE_REQUIRED', 'Title is required and cannot be empty', 400);
  }

  const task = {
    id: crypto.randomUUID(),
    title: trimmed,
    description: description ?? null,
    status: TaskStatus.PENDING,
    createdAt: new Date().toISOString(),
  };

  taskStore.create(task);
  console.log(`${new Date().toISOString()} | tasks | INFO | Task created: ${task.id}`);
  return task;
}

/**
 * Return all tasks sorted by createdAt descending (newest first).
 * Empty array when store is empty — never an error.
 *
 * @returns {Object[]}
 */
function listTasks() {
  const tasks = taskStore.findAll();
  return tasks.sort((a, b) => b.createdAt.localeCompare(a.createdAt));
}

// ---------------------------------------------------------------------------
// US2 — Get Single Task
// ---------------------------------------------------------------------------

/**
 * Retrieve a single task by UUID.
 * Throws TASK_NOT_FOUND (404) if the ID does not exist.
 *
 * @param {string} id
 * @returns {Object} Task
 */
function getTask(id) {
  const task = taskStore.findById(id);
  if (!task) {
    throw createServiceError('TASK_NOT_FOUND', 'Task not found', 404);
  }
  return task;
}

// ---------------------------------------------------------------------------
// US3 — Update Task Status
// ---------------------------------------------------------------------------

/**
 * Update a task's status, enforcing the pending → completed state machine.
 *
 * Validation order (per spec FR-007, FR-008, FR-010):
 *   1. Reject invalid status values (INVALID_STATUS 400)
 *   2. Reject non-existent task IDs (TASK_NOT_FOUND 404)
 *   3. Reject backward transitions completed → pending (INVALID_TRANSITION 400)
 *
 * @param {string} id
 * @param {string} status
 * @returns {Object} Updated task
 */
function updateTaskStatus(id, status) {
  if (status !== TaskStatus.PENDING && status !== TaskStatus.COMPLETED) {
    throw createServiceError(
      'INVALID_STATUS',
      "Status must be 'pending' or 'completed'",
      400,
    );
  }

  const task = getTask(id); // propagates TASK_NOT_FOUND

  if (task.status === TaskStatus.COMPLETED && status === TaskStatus.PENDING) {
    throw createServiceError(
      'INVALID_TRANSITION',
      'Task is already completed and cannot be reverted to pending',
      400,
    );
  }

  const updated = taskStore.update(id, { status });
  console.log(`${new Date().toISOString()} | tasks | INFO | Task status updated: ${id} → ${status}`);
  return updated;
}

// ---------------------------------------------------------------------------
// US4 — Delete Task
// ---------------------------------------------------------------------------

/**
 * Permanently remove a task by UUID.
 * Throws TASK_NOT_FOUND (404) if the ID does not exist.
 *
 * @param {string} id
 * @returns {{ id: string }}
 */
function deleteTask(id) {
  getTask(id); // propagates TASK_NOT_FOUND
  taskStore.remove(id);
  console.log(`${new Date().toISOString()} | tasks | INFO | Task deleted: ${id}`);
  return { id };
}

module.exports = { createTask, listTasks, getTask, updateTaskStatus, deleteTask };
