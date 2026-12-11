# FitLife Hub

## Run locally

On x86-64 Linux, start Docker and use Node.js 22.12+ with npm. From the project directory run:

```bash
npm run local
```

The first run downloads SQL Server 2022 Developer and installs missing Node dependencies. The launcher creates the `FitLifeHub` database, connects with a dedicated application login, and starts Nuxt. Open the local URL printed by Nuxt. Visit `/api/health/db` to check the connection from the app. It should return `{"database":"FitLifeHub"}`.

Credentials are generated once in the Git-ignored `.env.sqlserver` file. Keep it with the database volume. SQL Server listens on the loopback interface. Application data persists across restarts in the Docker volume `fitlife_hub_sqlserver-data`.

To stop, press Ctrl+C in the Nuxt terminal, then run `docker stop fitlife_hub-sqlserver-1`. Run `npm run local` again to resume.

## Local sample accounts

Sign in at `/login` with a [local sample account](docs/data/accounts.md) to open the workspace for that role.

## Database setup

The launcher creates the 16 tables from the report’s physical design, installs the website extensions and loads one stored procedure per file. It seeds the 12 branches and sample accounts once. [Table definitions](server/sql/create-tables.sql) · [Website extensions](server/sql/app-support.sql) · [Procedures by feature](server/sql/procedures)

Run `npm run local -- --setup-only` to apply schema updates while Nuxt is running. New gate scans use whole seconds. If an existing database contains scans with milliseconds, setup keeps their original precision.

The app records club activity in Vietnam local time. While the server runs, a minute timer closes forgotten gate visits at the branch’s closing time and advances the 12-month loyalty window when a new day starts. Startup catches up after downtime. Staff record the payment method taken at the desk and can print the receipt.

## Verification

With the local SQL container running, `npm run test:workflows` builds the app, applies the database scripts twice to a disposable database, and tests the six roles through HTTP. It removes that test database on exit. Run `npm run lint` and `npm run typecheck` for the code checks.

[Role routes](docs/web/routes.md) · [Website specification](docs/context/website_spec.md)

## Production sessions

For production, set `NUXT_APP_SECRET` in the server environment so Auth Utils
can seal session cookies. Generate a value with `openssl rand -hex 32` and
keep it stable across deployments. Nuxt supplies a secret during development.
