# FitLife Hub

## Run locally

Use x86-64 Linux with `flock` (util-linux), Docker, and Node.js 22.12+ with npm. Start Docker, then run these commands from the project directory.

```bash
npm ci
npm run local
```

The launcher sets up SQL Server and starts Nuxt with the `fitlife_app` database credentials. Open the local URL printed by Nuxt. Ctrl+C stops Nuxt and the SQL Server container. The next run reuses the same database. Run one local launcher at a time.

## Local database

Setup starts SQL Server 2022 Developer on `127.0.0.1:1433`, creates `FitLifeHubLocal` if needed, installs the 14 tables on a fresh database, loads the stored procedures, and verifies the `fitlife_app` login. A fresh database has empty tables, including the member and staff tables.

To set up the database or refresh the stored procedures without launching Nuxt, run `npm run db:setup`. The command preserves existing data and stops the container when it finishes.

Credentials are stored in the Git-ignored `.env.sqlserver`. Keep this file with the Docker volume `fitlife_hub_sqlserver-data`. Stopping the container preserves the volume.

## Sign-in credentials

For the first sign-in on a fresh database, add a member profile in `HoiVien` or a staff profile in `NhanVien`. Set `Email` to a unique sign-in email and `MatKhauHash` to a Nuxt Auth Utils scrypt password hash. Staff access follows `ChucVu`, including `Ban giám đốc` for executives.

## Production sessions

For production, set `NUXT_APP_SECRET` in the server environment so Auth Utils
can seal session cookies. Generate a value with `openssl rand -hex 32` and
keep it stable across deployments. Nuxt supplies a secret during development.
