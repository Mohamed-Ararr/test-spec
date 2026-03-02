---

description: "Task list for 002-bootstrap-monorepo implementation"
---

# Tasks: Bootstrap Monorepo Project

**Input**: Design documents from `/specs/002-bootstrap-monorepo/`
**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/ ✅

**Tests**: Not requested in spec — no test tasks included.

**Organization**: Tasks are grouped by user story. US1 (Full Bootstrap) is the MVP
increment. US2 (Isolation/Idempotency) and US3 (Centralized Config) build on it.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to ([US1], [US2], [US3])
- Include exact file paths in every description

## Path Conventions

```
bootstrap.sh                    ← Bash bootstrap script (repo root)
backend/src/{routes,controllers,services,data}/
frontend/                       ← Vite React project
mobile/lib/features/tasks/{screens,services}/
shared/contracts/types/task.js
core-config/{.env.example,README.md}
specs/                          ← Created empty
```

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create the bootstrap script skeleton that all subsequent tasks will fill in.

- [x] T001 Create `bootstrap.sh` at repository root with shebang (`#!/usr/bin/env bash`), strict mode (`set -euo pipefail`), and empty section stubs for: argument parsing, output helpers, validators, init functions, and main()
- [x] T002 Make `bootstrap.sh` executable: `chmod +x bootstrap.sh`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that ALL user story implementations depend on.
The validators and output helpers must exist before any init function can be written.

**⚠️ CRITICAL**: No user story implementation can begin until this phase is complete.

- [x] T003 Implement output helper functions in `bootstrap.sh`: `log_create()`, `log_ok()`, `log_skip()`, `log_error()` — each prints a prefixed, colored line (e.g., `[CREATE]`, `[OK]`, `[SKIP]`, `[ERROR]`) to stdout
- [x] T004 Implement `validate_root_dir()` in `bootstrap.sh`: check that `.git/` exists in the current working directory; if not, call `log_error` with message "bootstrap.sh must be run from the repository root" and `exit 1`
- [x] T005 Implement `validate_tools()` in `bootstrap.sh`: use `command -v` to check for `node`, `npm`, `npx`, `flutter`, and `git`; collect ALL missing tools into an array; if array is non-empty, print all missing tools with install hints and `exit 1` — do not stop at first missing tool
- [x] T006 Implement argument parsing in `bootstrap.sh`: loop over `"$@"`, recognize `--help` (print usage string, `exit 0`), `--dry-run` (set `DRY_RUN=true`), `--skip-mobile` (set `SKIP_MOBILE=true`); reject unknown flags with `log_error` and `exit 1`

**Checkpoint**: Foundation ready — T003–T006 complete. User story implementation can now proceed.

---

## Phase 3: User Story 1 - Full Monorepo Bootstrap (Priority: P1) 🎯 MVP

**Goal**: Running `./bootstrap.sh` from the repository root initializes all departments,
the shared contracts directory, and the specs directory — and each department is
immediately runnable.

**Independent Test**: Run `./bootstrap.sh` on a clean repo; then verify:
- `cd backend && node src/app.js` starts without errors
- `cd frontend && npm install && npm run dev` builds successfully
- `cd mobile && flutter build apk --debug` compiles without errors
- `shared/contracts/types/task.js` exists with `TaskStatus` export
- `specs/` directory exists

### Implementation for User Story 1

- [x] T007 [US1] Implement `init_backend()` in `bootstrap.sh`: create `backend/src/routes/`, `backend/src/controllers/`, `backend/src/services/`, `backend/src/data/`; run `npm init -y` in `backend/`; run `npm install express cors dotenv` in `backend/`; write `backend/src/app.js` via heredoc (require dotenv, express, cors; configure middleware; listen on `process.env.PORT \|\| 3000`; export `app`); write `backend/.env` via heredoc (`PORT=3000`, `NODE_ENV=development`); write `backend/.gitignore` via heredoc (entries: `node_modules/`, `.env`)
- [x] T008 [US1] Implement `init_frontend()` in `bootstrap.sh`: run `npm create vite@latest frontend -- --template react` (use `--` to pass args to create command); pipe output to log
- [x] T009 [US1] Implement `init_mobile()` in `bootstrap.sh`: run `flutter create mobile`; after creation, run `mkdir -p mobile/lib/features/tasks/screens mobile/lib/features/tasks/services` to establish the feature-first structure per constitution Principle VI
- [x] T010 [US1] Implement `init_shared()` in `bootstrap.sh`: run `mkdir -p shared/contracts/types`; write `shared/contracts/types/task.js` via heredoc containing a JSDoc contract comment, `TaskStatus` enum (`{ PENDING: 'pending', COMPLETED: 'completed' }`), and `module.exports = { TaskStatus }`
- [x] T011 [US1] Implement `init_specs()` in `bootstrap.sh`: run `mkdir -p specs`
- [x] T012 [US1] Implement `main()` function in `bootstrap.sh`: call `parse_args "$@"`, `validate_root_dir`, `validate_tools`; then call `init_backend`, `init_frontend`, conditionally call `init_mobile` (skip if `SKIP_MOBILE=true`), `init_shared`, `init_specs`; print a completion banner ("Bootstrap complete. All departments initialized successfully.")

**Checkpoint**: At this point, User Story 1 is fully functional and independently testable.

---

## Phase 4: User Story 2 - Independent Department Operation (Priority: P2)

**Goal**: Each department operates in isolation. Updating one department's dependencies
does not affect others. Running `bootstrap.sh` a second time skips existing directories.

**Independent Test**: Run `./bootstrap.sh` twice; second run prints `[SKIP]` for all
departments with no modification to existing files. Delete `backend/` and re-run; only
backend is re-created.

### Implementation for User Story 2

- [x] T013 [US2] Add directory existence guard to `init_backend()` in `bootstrap.sh`: at the top of the function, check `[ -d "backend" ]`; if true, call `log_skip "backend/ — already exists"` and `return 0`
- [x] T014 [US2] Add directory existence guard to `init_frontend()` in `bootstrap.sh`: check `[ -d "frontend" ]`; if true, call `log_skip "frontend/ — already exists"` and `return 0`
- [x] T015 [US2] Add directory existence guard to `init_mobile()` in `bootstrap.sh`: check `[ -d "mobile" ]`; if true, call `log_skip "mobile/ — already exists"` and `return 0`
- [x] T016 [US2] Add directory existence guard to `init_shared()` in `bootstrap.sh`: check `[ -d "shared" ]`; if true, call `log_skip "shared/ — already exists"` and `return 0`
- [x] T017 [US2] Implement `--dry-run` mode throughout `bootstrap.sh`: create a helper `run_cmd()` that wraps every shell command — when `DRY_RUN=true`, print `[DRY-RUN] <command>` instead of executing; replace all direct `npm`, `flutter`, `mkdir`, and file-write calls in init functions with `run_cmd`

**Checkpoint**: US1 and US2 both independently functional. Bootstrap is idempotent.

---

## Phase 5: User Story 3 - Centralized Configuration Access (Priority: P3)

**Goal**: All project-level configuration lives in `core-config/`. Developers can
locate it in under 30 seconds. No department duplicates project-wide settings.

**Independent Test**: After bootstrap, run `ls core-config/` — verify `.env.example`
and `README.md` are present. Verify `backend/.env` does not duplicate content that
should only exist in `core-config/.env.example`.

### Implementation for User Story 3

- [x] T018 [US3] Implement `init_core_config()` in `bootstrap.sh`: add directory existence guard (`[ -d "core-config" ]` → skip); create `core-config/`; write `core-config/.env.example` via heredoc with sections: `# Backend` (PORT, NODE_ENV, DATABASE_URL), `# API` (API_BASE_URL), each with inline comments explaining the variable
- [x] T019 [US3] Write `core-config/README.md` via heredoc inside `init_core_config()` in `bootstrap.sh`: document that `core-config/` is the canonical project configuration location; explain how to copy relevant sections to each department's `.env` file; reference the constitution (Principle III: Shared Contracts & Data Consistency)
- [x] T020 [US3] Add `init_core_config()` call to `main()` in `bootstrap.sh`: insert after `init_specs` call; ensure `[SKIP]` behavior is covered by the guard added in T018

**Checkpoint**: All user stories are independently functional and testable.

---

## Phase N: Polish & Cross-Cutting Concerns

**Purpose**: Hardening, documentation accuracy, and closing the spec gap.

- [x] T021 [P] Validate `bootstrap.sh` against `specs/002-bootstrap-monorepo/quickstart.md`: trace through every quickstart step and confirm the script produces the expected output and file structure; update `quickstart.md` if any step is inaccurate
- [x] T022 [P] Amend `specs/002-bootstrap-monorepo/spec.md` FR-002 to add `shared/contracts/types/` to the list of required directories — closes the constitution Principle III gap documented in `plan.md` Complexity Tracking
- [x] T023 Smoke-test the complete bootstrap on a temporary clean directory: copy only `bootstrap.sh` and `.git/` reference, run `./bootstrap.sh`, verify all six directories exist, all three departments pass their independent test, and exit code is `0`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately
- **Foundational (Phase 2)**: Requires Phase 1 complete — T003–T006 require bootstrap.sh skeleton from T001
- **User Story 1 (Phase 3)**: Requires Foundational complete — init functions need helpers from T003–T006
- **User Story 2 (Phase 4)**: Requires Phase 3 complete — idempotency guards wrap existing init functions
- **User Story 3 (Phase 5)**: Requires Phase 3 complete (main() must exist to add init_core_config to it) — can start in parallel with Phase 4
- **Polish (Phase N)**: Requires all desired user stories complete

### User Story Dependencies

- **US1 (P1)**: Can start after Foundational (Phase 2)
- **US2 (P2)**: Depends on US1 (wraps US1's init functions with guards)
- **US3 (P3)**: Depends only on Foundational + main() existence (T012); can overlap with US2

### Within Each User Story (Phase 3)

- T007–T011 are all function definitions in `bootstrap.sh` — implement sequentially in one editing session
- T012 (main()) depends on T007–T011 existing

### Parallel Opportunities

- T021 and T022 (Polish) are fully independent — can run in parallel

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001–T002)
2. Complete Phase 2: Foundational (T003–T006)
3. Complete Phase 3: User Story 1 (T007–T012)
4. **STOP and VALIDATE**: Run `./bootstrap.sh`; verify all three departments start/build/compile
5. Demo the MVP bootstrap

### Incremental Delivery

1. Complete Setup + Foundational → bootstrap.sh skeleton ready
2. Complete US1 → Full bootstrap works (MVP!)
3. Complete US2 → Bootstrap is idempotent and departments are isolated
4. Complete US3 → Centralized config is established
5. Polish → Script hardened and docs accurate

---

## Notes

- All file writes in `bootstrap.sh` use heredocs (`cat << 'EOF'`) for embedded content — this keeps the script self-contained
- `run_cmd()` helper (T017) should be introduced in the Foundational phase or as part of T017 — it is used by all init functions once added
- `[P]` tasks (T021, T022) are separate files — they can be done concurrently
- Each user story phase ends with a concrete, runnable checkpoint test
- Commit after each phase checkpoint, not after individual tasks
