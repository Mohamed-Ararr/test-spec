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
