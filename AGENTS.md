# Repository Guidelines

## Commits

- Commit each completed task separately before starting the next one.

## Changes Requiring a User Decision

- If a necessary change falls outside the agreed scope or differs from what the user would reasonably expect, notify the user, explain why the change is needed and what it would affect, and wait for their decision before making it.
- Report bugs to the user and wait for confirmation before adding them to the [bug report](docs/bugs.md). Give each bug a heading and three short labeled lines. **Where** links to the file and names the affected object or code block. **What** states the fault and its effect. **Status** reflects site behavior. Use **Resolved** when the site handles the case correctly and name the fix, including an API fix for a SQL issue. Use **Not resolved** when the site still behaves incorrectly and state what needs to change.

## Where to Record Instructions

- Record new or updated instructions from the user in `AGENTS.md` when they apply across the repository.
- Put detailed or topic-specific instructions in the appropriate file under `.agents/`. Add or update its link in `AGENTS.md` and state when contributors must read it.

## Local Runtime

- Design the full project to run on the developer's machine, including the Nuxt application and SQL Server database.

## Backend Structure

- Implement the backend in `server/`.
- Staff trigger maintenance procedures manually through frontend buttons. Handle member registration, profile updates, and invoice history alongside the frontend and authentication work.
- Keep `.sql` scripts for creating tables and inserting data directly in `server/sql/`.
- Place stored procedure scripts in `server/sql/procedures/`.
- Place API routes in `server/api/`.
- Design and implement the backend from the project requirements, business rules, and reference SQL. The frontend must adapt to the backend contract.
- Backward compatibility with earlier code is optional when changing, deleting, or refactoring backend code.
- Obtain explicit developer confirmation before changing backend code to fix or accommodate a frontend issue.

## Backend Context

Read the [backend context guide](.agents/context/README.md) and consult the relevant sources before planning or implementing backend work.

Consult the [test-data generator references](.agents/context/db-generator.md) before choosing a generator or planning or implementing test-data seeding.

## SQL Source of Truth

- Read `.agents/context/*.sql` before implementing SQL or backend code that calls it. Follow the reference code exactly. API routes must use the schema and stored procedure interfaces defined there.
- Obtain the user's explicit confirmation before making any changes under `server/sql/`, modifying the reference SQL, or introducing any backend behavior that deviates from the reference code. If something is missing, ambiguous, or conflicts with the task, ask the user to resolve it before implementing that part.

## Backend API

- Read the [backend API pattern](.agents/patterns/backend/api.md) before changing routes or endpoint documentation. It defines route naming and hierarchy and the template for documenting each endpoint in `docs/backend/api.md`.
- Follow the [shared API type pattern](.agents/patterns/shared-types.md) when changing backend or frontend code. Check `docs/shared-types.md` and update any affected entries.

## Frontend Patterns

- Follow the [frontend page pattern](.agents/patterns/frontend/pages.md) when changing page structure, authentication, route access, loading states, or form validation.
- Follow the [frontend component pattern](.agents/patterns/frontend/components.md) when creating or changing components, pages, and layouts.
- Check the [allowed Vue APIs](.agents/patterns/frontend/components.md#allowed-vue-apis) when writing frontend state or lifecycle code, including in stores.
- Follow the [Pinia store pattern](.agents/patterns/frontend/stores.md) when creating or updating stores or connecting the frontend to an API.
- Follow the [frontend style guide](.agents/patterns/frontend/styles.md) when choosing imagery or styling pages, layouts, components, or animations. Consult the [Dribbble style reference](.agents/context/dribbble-style.md) when changing shared visual rules.

## Code Style

- Prefer straightforward code that does the job and can be followed by a beginner or someone new to the language. Prioritize readability over performance optimizations and avoid unnecessary complexity.
- In both frontend and backend code, keep small, one-off logic at its call site. Extract a helper when the logic grows large enough or becomes hard to follow inline.
- Prefer named `function` declarations. Use arrow functions only when their behavior is needed.
- Prefer a brace-free `if` for a single short statement when it stays clear, as in `if (!item) return`. Use braces for multiple statements or when they make the control flow easier to read.
- Rely on Nuxt auto-imports where they are available. Use explicit imports only for symbols that Nuxt does not auto-import in the current context.
- Do not add comments to code.
- Separate adjacent blocks of related code with a blank line.
- Separate sibling HTML elements with a blank line.
