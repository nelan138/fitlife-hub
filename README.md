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

Sign in at `/login` with a [local sample account](docs/data/accounts.md) to open `/dashboard`.

The local launcher runs the schema and sample SQL from `server/sql/`. Existing accounts keep their passwords on restart.

## Production sessions

For production, set `NUXT_APP_SECRET` in the server environment so Auth Utils
can seal session cookies. Generate a value with `openssl rand -hex 32` and
keep it stable across deployments. Nuxt supplies a secret during development.
