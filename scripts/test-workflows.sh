#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/schema.sh

# The app login and its local Docker instance are provisioned by npm run local.
sql_admin() {
  docker exec -i fitlife_hub-sqlserver-1 sh -c \
    'SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" exec /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -I -r1 -b "$@"' sh "$@"
}

npm run build
test_database="FitLifeHubTest_$(date +%s)_${BASHPID}"
server_pid=
test_log=$(mktemp)
sql_admin -Q "CREATE DATABASE [$test_database]"
cleanup() {
  if [[ -n "$server_pid" ]]; then
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  sql_admin -Q "ALTER DATABASE [$test_database] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$test_database]" >/dev/null
  rm -f "$test_log"
}
trap cleanup EXIT
sql_admin -d "$test_database" -Q 'CREATE USER fitlife_app FOR LOGIN fitlife_app'
apply_club_schema "$test_database" >/dev/null
# The launcher runs on every startup. The same data must survive a second pass.
apply_club_schema "$test_database" >/dev/null

test_port=$(node --input-type=module -e "
  import { createServer } from 'node:net'
  const listener = createServer()
  listener.listen(0, '127.0.0.1', () => {
    console.log(listener.address().port)
    listener.close()
  })
")
export FITLIFE_DB_NAME="$test_database" FITLIFE_TEST_DATABASE="$test_database"
export FITLIFE_TEST_URL="http://127.0.0.1:$test_port"
export NUXT_APP_SECRET
NUXT_APP_SECRET=$(node -p "require('node:crypto').randomBytes(32).toString('hex')")
HOST=127.0.0.1 PORT="$test_port" node --env-file=.env.sqlserver .output/server/index.mjs > "$test_log" 2>&1 &
server_pid=$!
for attempt in {1..60}; do
  if curl -fsS "$FITLIFE_TEST_URL/api/health/db" >/dev/null 2>&1; then break; fi
  if ! kill -0 "$server_pid" 2>/dev/null || [[ "$attempt" == 60 ]]; then
    cat "$test_log" >&2
    exit 1
  fi
  sleep 1
done
node test/workflows.mjs
