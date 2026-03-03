'use strict';

/**
 * Task Controller — thin HTTP adapter layer.
 * Extracts request data, delegates to taskService, formats responses.
 * Zero business logic here (per constitution Principle II).
 *
 * Express v5 automatically propagates thrown errors from async handlers
 * to the global error middleware — no try/catch needed.
 */

const taskService = require('../services/taskService');

// ---------------------------------------------------------------------------
// US1 — Create and List Tasks
// ---------------------------------------------------------------------------

async function createTask(req, res) {
  const { title, description } = req.body;
  const task = await taskService.createTask(title, description);
  res.status(201).json({ success: true, data: task });
}

async function listTasks(req, res) {
  const tasks = await taskService.listTasks();
  res.status(200).json({ success: true, data: tasks });
}

// ---------------------------------------------------------------------------
// US2 — Get Single Task
// ---------------------------------------------------------------------------

async function getTask(req, res) {
  const { id } = req.params;
  const task = await taskService.getTask(id);
  res.status(200).json({ success: true, data: task });
}

// ---------------------------------------------------------------------------
// US3 — Update Task Status
// ---------------------------------------------------------------------------

async function updateTaskStatus(req, res) {
  const { id } = req.params;
  const { status } = req.body;
  const task = await taskService.updateTaskStatus(id, status);
  res.status(200).json({ success: true, data: task });
}

// ---------------------------------------------------------------------------
// US4 — Delete Task
// ---------------------------------------------------------------------------

async function deleteTask(req, res) {
  const { id } = req.params;
  const result = await taskService.deleteTask(id);
  res.status(200).json({ success: true, data: result });
}

module.exports = { createTask, listTasks, getTask, updateTaskStatus, deleteTask };
