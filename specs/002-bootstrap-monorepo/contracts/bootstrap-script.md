# Contract: Bootstrap Script Interface

**Feature**: 002-bootstrap-monorepo
**Phase**: 1 — Design
**Date**: 2026-03-02

> The "contract" for this feature is the interface of the `bootstrap.sh` script —
> what it accepts as input, what it guarantees as output, and what errors it can
> produce.

---

## Script Identity

| Attribute | Value |
|-----------|-------|
| File | `bootstrap.sh` (repository root) |
| Invocation | `bash bootstrap.sh` or `./bootstrap.sh` (after chmod +x) |
| Language | Bash |
| Must run from | Repository root |

---

## Inputs

### Required Environment

The script requires the following tools to be available in `$PATH`:

| Tool | Purpose | Minimum Version |
|------|---------|-----------------|
| `node` | Backend runtime | LTS (18+) |
| `npm` | Backend + Frontend package manager | 8+ |
| `npx` | Vite scaffolding via npm create | Bundled with npm 8+ |
| `flutter` | Mobile project initialization | 3.x |
| `git` | Repository existence check | Any |

### Optional Arguments

| Argument | Effect |
|----------|--------|
| _(none)_ | Default: initialize all departments |
| `--help` | Print usage information and exit 0 |
| `--dry-run` | Print what would be created; create nothing |
| `--skip-mobile` | Skip Flutter initialization (for environments without Flutter SDK) |

---

## Outputs

### On Success (exit code `0`)

Each line is printed to stdout:

```
[CHECK] Validating required tools...
[OK]    node found (v20.x.x)
[OK]    npm found (v10.x.x)
[OK]    npx found
[OK]    flutter found (3.x.x)
[OK]    git found

[CREATE] backend/        Initializing Node.js project...
[OK]     backend/        Done (Express, cors, dotenv installed)

[CREATE] frontend/       Initializing React + Vite project...
[OK]     frontend/       Done (Vite React template installed)

[CREATE] mobile/         Initializing Flutter project...
[OK]     mobile/         Done (feature-first structure applied)

[CREATE] shared/         Creating shared contracts directory...
[OK]     shared/contracts/types/task.js created

[CREATE] specs/          Creating specs directory...
[OK]     specs/          Done

[CREATE] core-config/    Creating centralized config directory...
[OK]     core-config/    Done (.env.example and README.md created)

Bootstrap complete. All departments initialized successfully.
Run 'cat core-config/README.md' for next steps.
```

### On Skipped Directory (exit code `0`)

When a directory already exists:

```
[SKIP]   backend/        Already exists — skipping (use --force to reinitialize)
```

### On Validation Failure (exit code `1`)

When required tools are missing:

```
[CHECK] Validating required tools...
[ERROR] Missing required tools:
  - flutter (install: https://docs.flutter.dev/get-started/install)
  - node    (install: https://nodejs.org)

Please install all missing tools and re-run bootstrap.sh.
No files were created.
```

### On Wrong Directory (exit code `1`)

When invoked outside repository root:

```
[ERROR] bootstrap.sh must be run from the repository root.
        Current directory: /some/other/path
        Expected:          A directory containing .git/
```

---

## Guarantees

| Guarantee | Description |
|-----------|-------------|
| Idempotent | Running bootstrap twice produces the same result; existing directories are never modified |
| Atomic on failure | If tool validation fails, zero files or directories are created |
| No shared deps | Each department gets its own `node_modules` or Flutter packages |
| Ordered output | Status lines appear in creation order; summary line always last on success |
| Spec-compliant structure | All created directories and files conform to the constitution v1.1.0 |

---

## Error Codes Reference

| Exit Code | Meaning |
|-----------|---------|
| `0` | All requested initializations completed (or skipped) successfully |
| `1` | Validation failure (missing tools, wrong directory, or init command failed) |

---

## File Artifacts Created

| Path | Created by | Condition |
|------|-----------|-----------|
| `backend/package.json` | `npm init -y` | If `backend/` does not exist |
| `backend/.env` | bootstrap.sh | If `backend/` does not exist |
| `backend/src/app.js` | bootstrap.sh | If `backend/` does not exist |
| `backend/src/routes/` | bootstrap.sh | If `backend/` does not exist |
| `backend/src/controllers/` | bootstrap.sh | If `backend/` does not exist |
| `backend/src/services/` | bootstrap.sh | If `backend/` does not exist |
| `backend/src/data/` | bootstrap.sh | If `backend/` does not exist |
| `frontend/` (full) | `npm create vite@latest` | If `frontend/` does not exist |
| `mobile/` (full) | `flutter create mobile` | If `mobile/` does not exist |
| `mobile/lib/features/tasks/screens/` | bootstrap.sh | After `flutter create` |
| `mobile/lib/features/tasks/services/` | bootstrap.sh | After `flutter create` |
| `shared/contracts/types/task.js` | bootstrap.sh | If `shared/` does not exist |
| `specs/` | bootstrap.sh (mkdir) | If `specs/` does not exist |
| `core-config/.env.example` | bootstrap.sh | If `core-config/` does not exist |
| `core-config/README.md` | bootstrap.sh | If `core-config/` does not exist |
