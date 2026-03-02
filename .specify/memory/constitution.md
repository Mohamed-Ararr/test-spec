# <!--

# SYNC IMPACT REPORT

Version Change: N/A → 1.0.0 (Initial adoption)
Modified Principles: None (initial creation)
Added Sections:

- Core Principles (6 principles)
- Technology Stack (Backend, Mobile, Admin Web)
- Architecture Rules (Backend, Mobile, Admin Web)
- API Governance
- Authentication Rules
- Branch Strategy
- Code Quality Standards
- Security Principles
- Scalability Principles
  Removed Sections: None
  Templates Requiring Updates:
- .specify/templates/plan-template.md: ✅ Compatible (Constitution Check section exists)
- .specify/templates/spec-template.md: ✅ Compatible (Requirements structure aligns)
- .specify/templates/tasks-template.md: ✅ Compatible (Phase structure supports modular approach)
  Follow-up TODOs: None
  ================================================================================
  -->

# Task Manager Constitution

## Core Principles

### I. Specification-First Development

All development MUST comply with this constitution. No feature or change may violate
these rules without a formal constitution update.

- No feature is implemented without a written specification
- API contracts MUST be defined before frontend/mobile implementation
- Cross-department contracts MUST be explicit and documented
- No undocumented breaking changes

**Rationale**: Written specifications ensure alignment across backend, mobile, and
admin-web departments before implementation begins, reducing rework and integration issues.

### II. Clean Architecture

Business logic MUST NOT live in controllers or UI components. Clean architecture
boundaries MUST be respected across all departments.

- Controllers MUST remain thin (backend)
- Business logic MUST live in services (backend)
- No API calls inside UI widgets (mobile)
- No business logic inside UI (mobile/admin-web)
- Repositories abstract data sources (mobile)

**Rationale**: Separation of concerns enables independent testing, easier maintenance,
and the ability to swap implementations without affecting business rules.

### III. Domain-Based Modularity

The system follows domain-based modular structure to enable future extraction as
microservices.

- One module per domain (backend)
- Feature-first folder structure (mobile)
- No circular dependencies between modules
- Backend modules MUST be isolated enough to extract as microservices later
- Shared contracts MUST be centralized

**Rationale**: Modular boundaries prevent coupling and support independent scaling
and deployment of system components.

### IV. Type Safety & Validation

Strict typing and validation MUST be enforced at system boundaries.

- TypeScript strict mode required (backend, admin-web)
- No `any` type allowed
- DTOs required for all request/response contracts (backend)
- Input validation required at API boundary
- class-validator for backend validation
- Remote models MUST be mapped to domain entities (mobile)

**Rationale**: Strong typing catches errors at compile time and validates data at
runtime boundaries, reducing production bugs.

### V. Security by Design

Security MUST be built into the architecture, not added as an afterthought.

- No secrets committed to repository
- All environment variables MUST be externalized
- HTTPS required in production
- Passwords MUST be hashed using bcrypt
- Tokens MUST be stored securely
- Rate limiting required on authentication endpoints
- All protected routes MUST use JWT guards

**Rationale**: Security vulnerabilities are costly to fix after deployment. Building
security into the design prevents breaches and maintains user trust.

### VI. Test-Driven Quality

Testing MUST be integral to development, not an optional add-on.

- Unit tests required for services (backend)
- Widget tests for critical flows (mobile)
- All async states MUST handle: loading, success, error
- Lint errors MUST NOT be ignored
- CI MUST pass before merge

**Rationale**: Comprehensive testing catches regressions early and provides confidence
for refactoring and feature additions.

## Technology Stack

### Backend

| Aspect         | Technology               |
| -------------- | ------------------------ |
| Framework      | NestJS                   |
| Language       | TypeScript (strict mode) |
| Database       | PostgreSQL               |
| ORM            | Prisma                   |
| Authentication | JWT (Access + Refresh)   |
| API Protocol   | REST                     |
| Validation     | class-validator          |
| Testing        | Jest                     |
| Linting        | ESLint + Prettier        |

### Mobile

| Aspect           | Technology                         |
| ---------------- | ---------------------------------- |
| Framework        | Flutter                            |
| Language         | Dart                               |
| Architecture     | Clean Architecture (Feature-based) |
| State Management | BLoC                               |
| Networking       | Dio                                |
| Secure Storage   | flutter_secure_storage             |
| Routing          | GoRouter                           |
| Linting          | Dart Analyzer (strict)             |

### Admin Web

| Aspect        | Technology           |
| ------------- | -------------------- |
| Framework     | Next.js (App Router) |
| Language      | TypeScript (strict)  |
| Data Fetching | React Query          |
| Networking    | Axios                |
| Linting       | ESLint + Prettier    |

## Repository Model

- **Repository Model**: Monorepo
- **Source of Truth**: Monorepo only
- **Deployment Model**: Git Subtree
- All development occurs inside the monorepo
- Deployment repositories are mirrors only
- Direct commits to deployment repositories are forbidden

### Department Structure

The system contains the following departments:

1. `backend/` - NestJS API
2. `mobile/` - Flutter application
3. `admin-web/` - Next.js admin panel

## Architecture Rules

### Backend Architecture

1. Domain-based modular structure (one module per domain)
2. Controllers MUST remain thin
3. Business logic MUST live in services
4. DTOs required for all request/response contracts
5. No direct database access outside services
6. All protected routes MUST use JWT guards
7. Passwords MUST be hashed using bcrypt
8. Environment variables required for:
   - `DATABASE_URL`
   - `JWT_SECRET`
   - `REFRESH_TOKEN_SECRET`
9. No `any` type allowed
10. Migrations MUST be versioned

### Mobile Architecture

1. Feature-first folder structure:

   ```
   lib/
     features/
       auth/
       tasks/
     core/
   ```

2. Each feature MUST contain:
   - `presentation/`
   - `application/`
   - `domain/`
   - `data/`

3. No API calls inside UI widgets
4. No business logic inside UI
5. Repositories abstract data sources
6. Remote models MUST be mapped to domain entities
7. Tokens MUST be stored securely
8. No global mutable state
9. All async states MUST handle: loading, success, error

### Admin Web Architecture

1. No direct API calls inside UI components
2. Use React Query for all data fetching
3. Business logic MUST NOT live inside page components
4. All API calls MUST go through a centralized Axios client
5. Protected routes MUST require authentication

## API Governance

### Base Path

All endpoints MUST follow: `/api/v1/<resource>`

### Standard Success Response

```json
{
  "success": true,
  "data": {},
  "message": ""
}
```

### Standard Error Response

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Readable error message"
  }
}
```

### Versioning

- Breaking changes require version increment (v2, etc.)
- Mobile and web MUST NOT rely on undocumented fields
- API documentation MUST be maintained (Swagger/OpenAPI)

## Authentication Rules

1. Access token expires within 60 minutes
2. Refresh token required for new access tokens
3. Refresh tokens MUST be stored securely
4. Protected routes MUST validate JWT
5. Role-based access required for admin routes

## Branch Strategy

### Branches

| Branch              | Purpose               |
| ------------------- | --------------------- |
| `main`              | Production-ready code |
| `develop`           | Integration branch    |
| `feature/<name>`    | New features          |
| `hotfix/<name>`     | Production fixes      |
| `release/<version>` | Release preparation   |

### Rules

1. No direct commits to `main`
2. All changes MUST go through Pull Request
3. CI MUST pass before merge
4. Feature branches MUST reference a feature specification

## Code Quality Standards

### Backend

- Strict TypeScript
- No `any`
- Unit tests required for services
- Lint errors MUST NOT be ignored

### Mobile

- No analyzer warnings
- No commented dead code
- Widget tests for critical flows

### Admin Web

- Strict TypeScript
- No unused variables
- No disabled ESLint rules without justification

## Governance

Constitution supersedes all other practices. Amendments require:

1. Documentation of the proposed change
2. Team agreement for any stack changes
3. Migration plan for breaking changes

### Amendment Procedure

1. Changes MUST be versioned
2. Constitution updates MUST follow commit format: `spec(constitution): describe the change`
3. Constitution version MUST be updated when modified

### Version Policy

- **MAJOR**: Backward incompatible governance/principle removals or redefinitions
- **MINOR**: New principle/section added or materially expanded guidance
- **PATCH**: Clarifications, wording, typo fixes, non-semantic refinements

### Compliance Review

All PRs/reviews MUST verify compliance with this constitution.

**Version**: 1.0.0 | **Ratified**: 2026-03-02 | **Last Amended**: 2026-03-02
