/**
 * Canonical Task contract — shared across backend, frontend, and mobile.
 * All clients MUST conform to this schema (no local redefinitions).
 *
 * @see Constitution Principle III: Shared Contracts & Data Consistency
 *
 * Task {
 *   id:          UUID         (required, system-generated)
 *   title:       string       (required, non-empty)
 *   description: string|null  (optional)
 *   status:      "pending" | "completed"
 *   createdAt:   timestamp    (required, system-generated)
 * }
 */

const TaskStatus = {
  PENDING: 'pending',
  COMPLETED: 'completed',
};

module.exports = { TaskStatus };
