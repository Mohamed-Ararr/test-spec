'use strict';

/**
 * In-memory Task store.
 * Data Layer — no business logic. Pure CRUD over a module-level Map.
 * Swap this file for a database adapter in a future feature without
 * changing any Service logic.
 */

const store = new Map();

/**
 * Persist a new task record.
 * @param {Object} task - Fully-constructed Task object.
 * @returns {Object} The same task object.
 */
function create(task) {
  store.set(task.id, task);
  return task;
}

/**
 * Return all task records as an array (insertion order).
 * @returns {Object[]}
 */
function findAll() {
  return Array.from(store.values());
}

/**
 * Look up a single task by its UUID.
 * @param {string} id
 * @returns {Object|undefined}
 */
function findById(id) {
  return store.get(id);
}

/**
 * Merge `changes` into an existing task record and persist.
 * @param {string} id
 * @param {Object} changes - Partial fields to merge.
 * @returns {Object} The updated task.
 */
function update(id, changes) {
  const existing = store.get(id);
  const updated = { ...existing, ...changes };
  store.set(id, updated);
  return updated;
}

/**
 * Delete a task by UUID.
 * @param {string} id
 * @returns {boolean} true if deleted, false if not found.
 */
function remove(id) {
  return store.delete(id);
}

module.exports = { create, findAll, findById, update, remove };
