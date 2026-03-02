#!/usr/bin/env bash
# bootstrap.sh — Trackit monorepo bootstrap script
#
# Initializes all department projects and shared infrastructure.
# Run from the repository root: ./bootstrap.sh
#
# Usage: ./bootstrap.sh [--help] [--dry-run] [--skip-mobile]

set -euo pipefail

# ============================================================================
# Configuration
# ============================================================================

DRY_RUN=false
SKIP_MOBILE=false

# ============================================================================
# Output Helpers                                                        (T003)
# ============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

log_create() { echo -e "${BLUE}[CREATE]${NC} $1"; }
log_ok()     { echo -e "${GREEN}[OK]${NC}     $1"; }
log_skip()   { echo -e "${YELLOW}[SKIP]${NC}   $1"; }
log_error()  { echo -e "${RED}[ERROR]${NC}  $1" >&2; }
log_check()  { echo -e "${BOLD}[CHECK]${NC}  $1"; }

# ============================================================================
# Command Execution Wrapper                                             (T017)
# Defined in Foundational phase so all init functions can use it.
# ============================================================================

run_cmd() {
  if [ "$DRY_RUN" = true ]; then
    echo "  [DRY-RUN] $*"
  else
    "$@"
  fi
}

# ============================================================================
# Argument Parsing                                                      (T006)
# ============================================================================

usage() {
  cat << 'EOF'
Usage: ./bootstrap.sh [OPTIONS]

Initialize the Trackit monorepo with all department projects.

Options:
  --help         Show this help message and exit
  --dry-run      Print planned actions without executing them
  --skip-mobile  Skip Flutter mobile project initialization (for environments
                 without the Flutter SDK installed)

Examples:
  ./bootstrap.sh
  ./bootstrap.sh --dry-run
  ./bootstrap.sh --skip-mobile
EOF
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --help)
        usage
        exit 0
        ;;
      --dry-run)
        DRY_RUN=true
        ;;
      --skip-mobile)
        SKIP_MOBILE=true
        ;;
      *)
        log_error "Unknown option: $1"
        echo "" >&2
        usage >&2
        exit 1
        ;;
    esac
    shift
  done
}

# ============================================================================
# Validators                                                       (T004, T005)
# ============================================================================

validate_root_dir() {
  if [ ! -d ".git" ]; then
    log_error "bootstrap.sh must be run from the repository root."
    log_error "Current directory: $(pwd)"
    log_error "Expected: A directory containing .git/"
    exit 1
  fi
}

validate_tools() {
  log_check "Validating required tools..."
  local missing=()

  command -v node >/dev/null 2>&1 \
    || missing+=("node    — install: https://nodejs.org")
  command -v npm >/dev/null 2>&1 \
    || missing+=("npm     — bundled with Node.js")
  command -v npx >/dev/null 2>&1 \
    || missing+=("npx     — bundled with npm 8+")
  command -v git >/dev/null 2>&1 \
    || missing+=("git     — install: https://git-scm.com")

  if [ "$SKIP_MOBILE" = false ]; then
    command -v flutter >/dev/null 2>&1 \
      || missing+=("flutter — install: https://docs.flutter.dev/get-started/install")
  fi

  if [ ${#missing[@]} -gt 0 ]; then
    log_error "Missing required tools:"
    for tool in "${missing[@]}"; do
      echo "  - $tool" >&2
    done
    echo "" >&2
    echo "Please install all missing tools and re-run bootstrap.sh." >&2
    echo "No files were created." >&2
    exit 1
  fi

  log_ok "node found    ($(node --version))"
  log_ok "npm found     ($(npm --version))"
  log_ok "npx found"
  log_ok "git found"
  if [ "$SKIP_MOBILE" = false ]; then
    log_ok "flutter found ($(flutter --version --machine 2>/dev/null | grep '"frameworkVersion"' | cut -d'"' -f4 || echo 'version unknown'))"
  fi
  echo ""
}

# ============================================================================
# Init: Backend                                                (T007, T013)
# ============================================================================

init_backend() {
  # US2: Idempotency guard (T013)
  if [ -d "backend" ] && [ "$(ls -A backend)" ]; then
    log_skip "backend/ — already initialized"
    return 0
  fi

  log_create "backend/    Initializing Node.js + Express project..."

  run_cmd mkdir -p backend/src/routes \
                   backend/src/controllers \
                   backend/src/services \
                   backend/src/data

  if [ "$DRY_RUN" = false ]; then
    (cd backend && npm init -y --loglevel=error > /dev/null 2>&1)
    (cd backend && npm pkg set scripts.start="node src/app.js" > /dev/null 2>&1)
    (cd backend && npm install express cors dotenv --loglevel=error > /dev/null 2>&1)

    cat > backend/src/app.js << 'HEREDOC'
require('dotenv').config();
const express = require('express');
const cors = require('cors');

const app = express();

app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`[server] Running on port ${PORT}`);
});

module.exports = app;
HEREDOC

    cat > backend/.env << 'HEREDOC'
PORT=3000
NODE_ENV=development
HEREDOC

    cat > backend/.gitignore << 'HEREDOC'
node_modules/
.env
dist/
*.log
HEREDOC
  else
    echo "  [DRY-RUN] (cd backend && npm init -y)"
    echo "  [DRY-RUN] (cd backend && npm install express cors dotenv)"
    echo "  [DRY-RUN] write backend/src/app.js"
    echo "  [DRY-RUN] write backend/.env"
    echo "  [DRY-RUN] write backend/.gitignore"
  fi

  log_ok "backend/    Done (Express, cors, dotenv installed)"
}

# ============================================================================
# Init: Frontend                                               (T008, T014)
# ============================================================================

init_frontend() {
  # US2: Idempotency guard (T014)
  if [ -d "frontend" ] && [ "$(ls -A frontend)" ]; then
    log_skip "frontend/ — already initialized"
    return 0
  fi

  log_create "frontend/   Initializing React + Vite project..."

  if [ "$DRY_RUN" = false ]; then
    npm create vite@latest frontend -- --template react > /dev/null 2>&1
  else
    echo "  [DRY-RUN] npm create vite@latest frontend -- --template react"
  fi

  log_ok "frontend/   Done (Vite React template scaffolded)"
  echo "             Note: run 'cd frontend && npm install' before first use."
}

# ============================================================================
# Init: Mobile                                                 (T009, T015)
# ============================================================================

init_mobile() {
  # US2: Idempotency guard (T015)
  if [ -d "mobile" ] && [ "$(ls -A mobile)" ]; then
    log_skip "mobile/ — already initialized"
    return 0
  fi

  log_create "mobile/     Initializing Flutter project..."

  if [ "$DRY_RUN" = false ]; then
    flutter create mobile --quiet > /dev/null 2>&1
    # Post-process: establish feature-first structure (constitution Principle VI)
    mkdir -p mobile/lib/features/tasks/screens \
             mobile/lib/features/tasks/services
  else
    echo "  [DRY-RUN] flutter create mobile --quiet"
    echo "  [DRY-RUN] mkdir -p mobile/lib/features/tasks/screens"
    echo "  [DRY-RUN] mkdir -p mobile/lib/features/tasks/services"
  fi

  log_ok "mobile/     Done (feature-first structure applied)"
}

# ============================================================================
# Init: Shared Contracts                                       (T010, T016)
# ============================================================================

init_shared() {
  # US2: Idempotency guard (T016)
  if [ -d "shared" ]; then
    log_skip "shared/ — already exists"
    return 0
  fi

  log_create "shared/     Creating shared contracts directory..."

  run_cmd mkdir -p shared/contracts/types

  if [ "$DRY_RUN" = false ]; then
    cat > shared/contracts/types/task.js << 'HEREDOC'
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
HEREDOC
  else
    echo "  [DRY-RUN] write shared/contracts/types/task.js"
  fi

  log_ok "shared/contracts/types/task.js created"
}

# ============================================================================
# Init: Specs                                                         (T011)
# ============================================================================

init_specs() {
  if [ -d "specs" ]; then
    log_skip "specs/ — already exists"
    return 0
  fi

  log_create "specs/      Creating specs directory..."
  run_cmd mkdir -p specs
  log_ok "specs/      Done"
}

# ============================================================================
# Init: Core Config                                            (T018, T019)
# ============================================================================

init_core_config() {
  # US3: Idempotency guard (T018)
  if [ -d "core-config" ]; then
    log_skip "core-config/ — already exists"
    return 0
  fi

  log_create "core-config/ Creating centralized configuration directory..."

  run_cmd mkdir -p core-config

  if [ "$DRY_RUN" = false ]; then
    # T018: .env.example
    cat > core-config/.env.example << 'HEREDOC'
# Trackit Project Configuration
# ============================================================
# This is the canonical reference for all project-level
# environment variables. Copy relevant sections to each
# department's local .env file.
#
# See core-config/README.md for full usage instructions.
# ============================================================

# Backend
PORT=3000                # Port the Express server listens on
NODE_ENV=development     # Runtime environment: development | production
DATABASE_URL=postgresql://localhost:5432/trackit  # PostgreSQL connection

# API
API_BASE_URL=http://localhost:3000/api  # Base URL consumed by frontend and mobile
HEREDOC

    # T019: README.md
    cat > core-config/README.md << 'HEREDOC'
# Core Config

Centralized project-level configuration for the Trackit monorepo.

## Purpose

This directory is the **single source of truth** for all project-wide environment
variables and shared configuration. It is not a runnable project — it is a
canonical reference layer shared across all departments.

> **Constitution reference**: Principle III — Shared Contracts & Data Consistency

## Usage

1. Open `core-config/.env.example` to review all available variables.

2. Copy the relevant section to your department's `.env` file:

   ```bash
   # Example: set up backend environment
   cp core-config/.env.example backend/.env
   # Then edit backend/.env to remove non-backend variables
   # and fill in real values for your local environment
   ```

3. Never commit `.env` files — they are gitignored per-department.

## Rules

- All project-level configuration MUST be defined here first.
- Department `.env` files MUST NOT introduce variables that belong project-wide.
- Any new environment variable affecting multiple departments MUST be added here.
- Secrets MUST NOT be committed here; this file is for templates only.
HEREDOC
  else
    echo "  [DRY-RUN] write core-config/.env.example"
    echo "  [DRY-RUN] write core-config/README.md"
  fi

  log_ok "core-config/ Done (.env.example and README.md created)"
}

# ============================================================================
# Main                                                         (T012, T020)
# ============================================================================

main() {
  parse_args "$@"
  validate_root_dir
  validate_tools

  echo -e "${BOLD}============================================${NC}"
  echo -e "${BOLD} Trackit Monorepo Bootstrap${NC}"
  if [ "$DRY_RUN" = true ]; then
    echo -e "${YELLOW} (DRY-RUN mode — no files will be created)${NC}"
  fi
  echo -e "${BOLD}============================================${NC}"
  echo ""

  init_backend
  init_frontend

  if [ "$SKIP_MOBILE" = false ]; then
    init_mobile
  else
    log_skip "mobile/ — --skip-mobile flag set"
  fi

  init_shared
  init_specs
  init_core_config   # T020: added to main() for US3

  echo ""
  echo -e "${BOLD}============================================${NC}"
  echo -e "${GREEN}${BOLD} Bootstrap complete.${NC}"
  echo -e "${BOLD} All departments initialized successfully.${NC}"
  echo -e "${BOLD}============================================${NC}"
  echo ""
  echo "Next steps:"
  echo "  1. Review core-config/README.md for configuration guidance"
  echo "  2. Backend:  cd backend && node src/app.js"
  echo "  3. Frontend: cd frontend && npm install && npm run dev"
  if [ "$SKIP_MOBILE" = false ]; then
    echo "  4. Mobile:   cd mobile && flutter run"
  fi
  echo "  5. Spec workflow: see .specify/memory/constitution.md"
  echo ""
}

main "$@"
