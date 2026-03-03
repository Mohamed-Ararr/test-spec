'use strict';

/**
 * Task routes — declares all five /api/tasks endpoints.
 * Delegates entirely to taskController; no logic here.
 *
 * Mounted at /api in app.js, so paths here are relative:
 *   POST   /       → POST   /api/tasks
 *   GET    /       → GET    /api/tasks
 *   GET    /:id    → GET    /api/tasks/:id
 *   PATCH  /:id    → PATCH  /api/tasks/:id
 *   DELETE /:id    → DELETE /api/tasks/:id
 */

const { Router } = require('express');
const taskController = require('../controllers/taskController');

const router = Router();

router.post('/', taskController.createTask);
router.get('/', taskController.listTasks);
router.get('/:id', taskController.getTask);
router.patch('/:id', taskController.updateTaskStatus);
router.delete('/:id', taskController.deleteTask);

module.exports = router;
