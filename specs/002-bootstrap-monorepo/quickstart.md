# Quickstart: Bootstrap Monorepo Project

**Feature**: 002-bootstrap-monorepo
**Date**: 2026-03-02

---

## Prerequisites

Before running the bootstrap, confirm all required tools are installed:

```bash
node --version      # Expect: v18.x or later
npm --version       # Expect: 8.x or later
npx --version       # Expect: bundled with npm
flutter --version   # Expect: 3.x or later
git --version       # Expect: any version
```

If any tool is missing, install it before proceeding. The bootstrap script will detect
and report all missing tools upfront without creating any files.

---

## Step 1: Clone the repository

```bash
git clone <repository-url>
cd trackit
```

---

## Step 2: Make the bootstrap script executable

```bash
chmod +x bootstrap.sh
```

---

## Step 3: Run the bootstrap from the repository root

```bash
./bootstrap.sh
```

Or with bash explicitly:

```bash
bash bootstrap.sh
```

Expected output on a clean run:

```
[CHECK]  Validating required tools...
[OK]     node found    (v18.x.x)
[OK]     npm found     (8.x.x)
[OK]     npx found
[OK]     git found
[OK]     flutter found

============================================
 Trackit Monorepo Bootstrap
============================================

[CREATE] backend/    Initializing Node.js + Express project...
[OK]     backend/    Done (Express, cors, dotenv installed)
[CREATE] frontend/   Initializing React + Vite project...
[OK]     frontend/   Done (Vite React template scaffolded)
[CREATE] mobile/     Initializing Flutter project...
[OK]     mobile/     Done (feature-first structure applied)
[CREATE] shared/     Creating shared contracts directory...
[OK]     shared/contracts/types/task.js created
[SKIP]   specs/ — already exists
[CREATE] core-config/ Creating centralized configuration directory...
[OK]     core-config/ Done (.env.example and README.md created)

============================================
 Bootstrap complete.
 All departments initialized successfully.
============================================
```

> **Note**: `specs/` is pre-created by the spec workflow so it will show `[SKIP]`
> on a standard first run. This is expected and correct.

---

## Step 4: Verify the Backend

```bash
cd backend
npm start            # uses the start script: node src/app.js
```

Expected: server logs `[server] Running on port 3000` and stays running.

Stop with `Ctrl+C`, then return to root: `cd ..`

---

## Step 5: Verify the Frontend

```bash
cd frontend
npm install          # Vite template may need this on first run
npm run dev
```

Expected: Vite prints a local URL (typically `http://localhost:5173`).
Open it in a browser — the React starter page should load.

Stop with `Ctrl+C`, then return to root: `cd ..`

---

## Step 6: Verify Mobile

```bash
cd mobile
flutter run          # Requires a connected device or emulator
```

Alternatively, verify it compiles without a device:

```bash
flutter build apk --debug   # Android
flutter build ios --debug   # iOS (macOS only)
```

Expected: build completes without errors.

Return to root: `cd ..`

---

## Step 7: Review centralized configuration

```bash
cat core-config/.env.example
```

When adding environment variables to any department, reference this file as the
canonical source and copy relevant entries to the department's `.env` file.

---

## Step 8: Review shared contracts

```bash
cat shared/contracts/types/task.js
```

This file defines the canonical Task type shared across backend, frontend, and mobile.
All departments MUST import from this location rather than redefining types locally.

---

## Running Bootstrap Again (Idempotency)

The bootstrap script is safe to run multiple times. Existing directories are skipped:

```bash
./bootstrap.sh

# Output:
[SKIP]   backend/ — already initialized
[SKIP]   frontend/ — already initialized
[SKIP]   mobile/ — already initialized
[SKIP]   shared/ — already exists
[SKIP]   specs/ — already exists
[SKIP]   core-config/ — already exists

 Bootstrap complete.
 All departments initialized successfully.
```

---

## Troubleshooting

### Tool not found

```
[ERROR] Missing required tools: flutter
```

Install Flutter from https://docs.flutter.dev/get-started/install, then re-run.

### Wrong directory

```
[ERROR] bootstrap.sh must be run from the repository root.
```

Navigate to the repository root (the directory containing `.git/`) and re-run.

### npm create vite fails

If Vite initialization fails mid-run, the partial `frontend/` directory may exist.
Remove it and re-run:

```bash
rm -rf frontend/
./bootstrap.sh
```

### Frontend needs node_modules

After bootstrap, the Vite template requires an explicit `npm install` in `frontend/`
before `npm run dev` will work (Vite's scaffolder does not auto-install).

---

## Next Steps

Once all departments are verified:

1. Review the project constitution: `.specify/memory/constitution.md`
2. Start the spec-driven workflow for the next feature: `/speckit.specify`
3. Refer to `core-config/.env.example` before adding environment variables
4. Reference `shared/contracts/types/task.js` for the canonical Task schema
