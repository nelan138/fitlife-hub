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

## Report data set (≥ 70,000 rows)

To match the report, build the database from these scripts in SSMS, in order, on an empty database:

1. `server/sql/create-tables.sql`, then every file in `server/sql/procedures/`
2. `server/sql/sample-bulk.sql` adds 12 branches, 216 packages, 20,000 members, 80,000 invoices, 140,000 invoice lines, about 74,000 PT bookings and 168,000 gate visits. The same rows are generated on every machine. It does nothing once invoices exist.
3. `server/sql/check-bulk.sql`: every rule must report `OK`.
4. `server/sql/index-partition.sql` adds the report's filtered unique indexes, the section 3.3.4 indexes and the monthly partition on `CheckIn`.
5. `server/sql/sample-accounts.sql` adds one sign-in account per role (`member@fitlife.test`, `reception@`, `trainer@`, `sales@`, `manager@`, `executive@`). The shared local password is at the top of the script.

To run the app against SQL Server installed on Windows instead of Docker, enable TCP/IP on port 1433 for the instance, then start Nuxt with `FITLIFE_DB_NAME` set to the database name and `FITLIFE_DB_PASSWORD` set to the `fitlife_app` login password.

## Sign-in credentials

For the first sign-in on a fresh database, add a member profile in `HoiVien` or a staff profile in `NhanVien`. Set `Email` to a unique sign-in email and `MatKhauHash` to a Nuxt Auth Utils scrypt password hash. Staff access follows `ChucVu`, including `Ban giám đốc` for executives.

## Production sessions

For production, set `NUXT_APP_SECRET` in the server environment so Auth Utils
can seal session cookies. Generate a value with `openssl rand -hex 32` and
keep it stable across deployments. Nuxt supplies a secret during development.
