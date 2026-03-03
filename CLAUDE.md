# test Development Guidelines

Auto-generated from all feature plans. Last updated: 2026-03-02

## Active Technologies
- Node.js 18+ LTS, JavaScript (CommonJS modules) + Express.js ^5.2.1, cors ^2.8.6, dotenv ^17.3.1; `crypto.randomUUID()` built-in (Node 18+) (003-task-mgmt-backend)
- In-memory (`Map<string, Task>` module-level singleton in `data/taskStore.js`) — abstracted so a database can replace it without touching Service logic (003-task-mgmt-backend)

- Bash (bootstrap script); Node.js LTS 18+ (backend); JavaScript/React (frontend); Dart/Flutter 3.x (mobile) + Express.js + cors + dotenv (backend); Vite + React (frontend); Flutter SDK (mobile) (002-bootstrap-monorepo)

## Project Structure

```text
src/
tests/
```

## Commands

npm test && npm run lint

## Code Style

Bash (bootstrap script); Node.js LTS 18+ (backend); JavaScript/React (frontend); Dart/Flutter 3.x (mobile): Follow standard conventions

## Recent Changes
- 003-task-mgmt-backend: Added Node.js 18+ LTS, JavaScript (CommonJS modules) + Express.js ^5.2.1, cors ^2.8.6, dotenv ^17.3.1; `crypto.randomUUID()` built-in (Node 18+)

- 002-bootstrap-monorepo: Added Bash (bootstrap script); Node.js LTS 18+ (backend); JavaScript/React (frontend); Dart/Flutter 3.x (mobile) + Express.js + cors + dotenv (backend); Vite + React (frontend); Flutter SDK (mobile)

<!-- MANUAL ADDITIONS START -->
<!-- MANUAL ADDITIONS END -->
