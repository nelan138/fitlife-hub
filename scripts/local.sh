#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

docker info >/dev/null

# Docker Compose's default names for this project, so either launcher can reuse the data.
container=fitlife_hub-sqlserver-1
volume=fitlife_hub_sqlserver-data
secrets=.env.sqlserver
if [[ ! -f "$secrets" ]]; then
  (umask 077; set -o noclobber
   node --input-type=module -e '
     import { randomBytes } from "node:crypto"
     for (const key of ["MSSQL_SA_PASSWORD", "FITLIFE_DB_PASSWORD"])
       console.log(key + "=Fl9!" + randomBytes(24).toString("hex"))
   ' > "$secrets")
fi

if [[ ! -x node_modules/.bin/nuxt ]] || ! node -e "require.resolve('mssql')" 2>/dev/null; then
  npm install
fi

if docker container inspect "$container" >/dev/null 2>&1; then
  docker start "$container" >/dev/null
else
  docker run --detach --name "$container" \
    --env-file "$secrets" --env ACCEPT_EULA=Y --env MSSQL_PID=Developer \
    --publish 127.0.0.1:1433:1433 --volume "$volume:/var/opt/mssql" \
    mcr.microsoft.com/mssql/server:2022-latest >/dev/null
fi

sql_admin() {
  docker exec -i "$container" sh -c \
    'SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -l 2 -b "$@"' sh "$@"
}

echo 'Waiting for SQL Server...'
for attempt in {1..60}; do
  if sql_admin -Q 'SELECT 1' >/dev/null 2>&1; then break; fi
  if [[ "$attempt" == 60 ]]; then
    echo "SQL Server is unavailable. Check: docker logs $container" >&2
    exit 1
  fi
  sleep 2
done

# A hex-encoded Unicode literal keeps the password out of process arguments and SQL syntax.
password_hex=$(node --env-file="$secrets" -e 'console.log(Buffer.from(process.env.FITLIFE_DB_PASSWORD, "utf16le").toString("hex"))')
{
  printf ':setvar PasswordHex "%s"\n' "$password_hex"
  cat server/sql/setup.sql
} | sql_admin
sql_admin -d FitLifeHub < server/sql/auth.sql
sql_admin -d FitLifeHub < server/sql/member-dashboard.sql
sql_admin -d FitLifeHub < server/sql/sample-accounts.sql

export FITLIFE_DB_PASSWORD
FITLIFE_DB_PASSWORD=$(node --env-file="$secrets" -p 'process.env.FITLIFE_DB_PASSWORD')
node --input-type=module -e '
  import { getDatabase } from "./server/utils/database.js"
  const pool = await getDatabase()
  try {
    const { recordset } = await pool.request().query("SELECT DB_NAME() AS db")
    console.log("Connected to " + recordset[0].db + " as fitlife_app.")
  } finally {
    await pool.close()
  }
'
exec npm run dev
