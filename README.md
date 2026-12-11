# FitLife Hub

## Local database

On x86-64 Linux with `flock` (util-linux), start Docker and install the project dependencies with Node.js 22.12+ and npm. From the project directory run:

```bash
npm ci
npm run db:setup
```

Setup starts SQL Server 2022 Developer on `127.0.0.1:1433`, creates `FitLifeHubLocal`, installs the 14 tables and the stored procedures, and tests the `fitlife_app` login. Setup stops the container when it finishes. New databases start empty. Rerun the same command to refresh the procedures while preserving data.

Credentials are stored in the Git-ignored `.env.sqlserver`. Keep this file with the Docker volume `fitlife_hub_sqlserver-data`. Stopping the container preserves the volume.

## Run Nuxt locally

Run `npm run local` to set up the database and launch Nuxt with the application credentials. SQL Server runs for the lifetime of the launcher. Ctrl+C stops Nuxt and the SQL Server container. The next run starts the same database again. Docker’s restart policy is `no`. Run one local launcher at a time.

## Sign-in credentials

Run local setup to add login columns to existing member and staff profiles. To enable a profile, set its `Email` and `MatKhauHash` to a unique sign-in email and a Nuxt Auth Utils scrypt password hash. Use `HoiVien` for members or `NhanVien` for staff. Staff access follows `ChucVu`, including `Ban giám đốc` for executives. Profiles with a null hash cannot sign in.

## Production sessions

For production, set `NUXT_APP_SECRET` in the server environment so Auth Utils
can seal session cookies. Generate a value with `openssl rand -hex 32` and
keep it stable across deployments. Nuxt supplies a secret during development.
