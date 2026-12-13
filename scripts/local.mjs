import { spawn, spawnSync } from 'node:child_process'
import { createHash, randomBytes } from 'node:crypto'
import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { setTimeout as delay } from 'node:timers/promises'
import sql from 'mssql'

const database = 'FitLifeHubLocal'
const container = 'fitlife_hub-sqlserver-1'
const credentials = '.env.sqlserver'
const options = { encrypt: true, trustServerCertificate: true }

let stopDatabaseOnExit = false
let dev

function docker(args) {
  const result = spawnSync('docker', args, { encoding: 'utf8' })
  if (result.error) throw result.error
  if (result.status !== 0) throw new Error(result.stderr.trim() || 'Docker command failed')
  return result.stdout.trim()
}

function startDatabase() {
  const containers = docker(['ps', '-a', '--format', '{{.Names}}']).split('\n')
  const volume = 'fitlife_hub_sqlserver-data'
  if (!existsSync(credentials)) {
    if (containers.includes(container) || docker(['volume', 'ls', '--format', '{{.Name}}']).split('\n').includes(volume))
      throw new Error('Restore .env.sqlserver for the existing SQL Server volume before starting.')

    const password = () => 'Fl1!' + randomBytes(24).toString('hex')
    writeFileSync(credentials, 'MSSQL_SA_PASSWORD=' + password() + '\nFITLIFE_DB_PASSWORD=' + password() + '\n', { flag: 'wx', mode: 0o600 })
  }

  process.loadEnvFile(credentials)
  if (!process.env.MSSQL_SA_PASSWORD || !process.env.FITLIFE_DB_PASSWORD)
    throw new Error('Both MSSQL_SA_PASSWORD and FITLIFE_DB_PASSWORD are required in .env.sqlserver.')

  if (containers.includes(container)) {
    docker(['update', '--restart=no', container])
    stopDatabaseOnExit = true
    docker(['start', container])
  } else if (spawnSync('docker', ['compose', 'version']).status === 0) {
    stopDatabaseOnExit = true
    docker(['compose', '--project-name', 'fitlife_hub', 'up', '-d', 'sqlserver'])
  } else {
    stopDatabaseOnExit = true
    docker(['run', '-d', '--name', container, '--restart', 'no',
      '-p', '127.0.0.1:1433:1433', '-v', volume + ':/var/opt/mssql',
      '-e', 'ACCEPT_EULA=Y', '-e', 'MSSQL_PID=Developer', '-e', 'MSSQL_SA_PASSWORD',
      '-e', 'TZ=Asia/Ho_Chi_Minh', 'mcr.microsoft.com/mssql/server:2022-latest'])
  }

  if (!docker(['port', container, '1433/tcp']).split('\n').includes('127.0.0.1:1433'))
    throw new Error('Expected the project container to publish SQL Server on 127.0.0.1:1433.')
}

async function connectAdmin() {
  const config = { server: '127.0.0.1', user: 'sa', password: process.env.MSSQL_SA_PASSWORD, database: 'master', options, connectionTimeout: 3000 }
  for (let attempt = 1; ; attempt++) {
    const pool = new sql.ConnectionPool(config)
    try {
      return await pool.connect()
    } catch (error) {
      await pool.close()
      if (!['ESOCKET', 'ETIMEOUT'].includes(error.code) || attempt >= 40) throw error
      await delay(1500)
    }
  }
}

async function installDatabase() {
  const schema = readFileSync('server/sql/create-tables.sql', 'utf8')
  const digest = createHash('sha256').update(schema).digest('hex')
  const procedures = readdirSync('server/sql/procedures').filter(name => name.endsWith('.sql')).sort()
  const admin = await connectAdmin()
  try {
    await admin.request().batch('IF DB_ID(N\'FitLifeHubLocal\') IS NULL CREATE DATABASE FitLifeHubLocal')
    await admin.request().input('password', sql.NVarChar(128), process.env.FITLIFE_DB_PASSWORD).query(`
      IF SUSER_ID(N'fitlife_app') IS NULL
      BEGIN
        DECLARE @statement nvarchar(500) = N'CREATE LOGIN fitlife_app WITH PASSWORD = ' + QUOTENAME(@password, '''');
        EXEC (@statement);
      END
    `)
  } finally {
    await admin.close()
  }

  const target = await new sql.ConnectionPool({ server: '127.0.0.1', database, user: 'sa', password: process.env.MSSQL_SA_PASSWORD, options }).connect()
  try {
    const transaction = target.transaction()
    await transaction.begin()
    try {
      await transaction.request().batch(`
        DECLARE @result int;
        EXEC @result = sys.sp_getapplock @Resource = 'FitLifeHub schema setup', @LockMode = 'Exclusive', @LockTimeout = 30000;
        IF @result < 0 THROW 50000, 'Could not acquire the schema setup lock.', 1;
      `)
      const state = await transaction.request().query(`
        SELECT (SELECT CAST(value AS varchar(64)) FROM sys.extended_properties
                WHERE class = 0 AND name = N'FitLifeSchemaHash') AS digest,
               (SELECT COUNT(*) FROM sys.tables) AS tableCount
      `)
      const current = state.recordset[0]
      if (current.digest === null && current.tableCount === 0) {
        await transaction.request().batch(schema)
        await transaction.request().input('digest', sql.VarChar(64), digest)
          .query('EXEC sys.sp_addextendedproperty @name=N\'FitLifeSchemaHash\', @value=@digest')
      } else if (current.digest === '0437a6ff83774d5bd44108a42bfbf82dca2ad38a64b1d6ce1d8edd9dded604c7') {
        await transaction.request().batch(readFileSync('server/sql/upgrade-login.sql', 'utf8'))
        await transaction.request().input('digest', sql.VarChar(64), digest)
          .query('EXEC sys.sp_updateextendedproperty @name=N\'FitLifeSchemaHash\', @value=@digest')
      } else if (current.digest !== digest) {
        throw new Error('FitLifeHubLocal contains a different schema. Existing data has been preserved.')
      }

      await transaction.request().batch('IF USER_ID(N\'fitlife_app\') IS NULL CREATE USER fitlife_app FOR LOGIN fitlife_app')
      for (const file of procedures) {
        const script = readFileSync('server/sql/procedures/' + file, 'utf8')
        for (const batch of script.split(/^\s*GO\s*$/mi)) {
          if (batch.trim()) await transaction.request().batch(batch)
        }
        const name = file.slice(0, -4)
        if (!/^sp_\w+$/.test(name)) throw new Error('Unexpected procedure filename: ' + file)
        await transaction.request().batch('GRANT EXECUTE ON dbo.[' + name + '] TO fitlife_app')
      }
      await transaction.commit()
    } catch (error) {
      await transaction.rollback()
      throw error
    }
  } finally {
    await target.close()
  }

  const app = await new sql.ConnectionPool({ server: '127.0.0.1', database, user: 'fitlife_app', password: process.env.FITLIFE_DB_PASSWORD, options }).connect()
  try {
    await app.request().input('MaHV', sql.Int, 1).output('CoQuyen', sql.Bit).execute('dbo.sp_KiemTraQuyenHoiVien')
    console.log(database + ' is ready at 127.0.0.1:1433. Verified the application login and installed ' + procedures.length + ' procedures.')
  } finally {
    await app.close()
  }
}

process.on('exit', () => {
  if (!stopDatabaseOnExit) return
  try {
    docker(['stop', container])
    console.log('Local SQL Server stopped.')
  } catch (error) {
    console.error(error.message)
    process.exitCode = 1
  }
})

for (const [signal, status] of [['SIGINT', 130], ['SIGTERM', 143], ['SIGHUP', 129]]) {
  process.on(signal, () => {
    if (dev?.pid) dev.kill(signal)
    else process.exit(status)
  })
}

try {
  if (typeof Promise.withResolvers !== 'function') throw new Error('Use Node.js 22.12 or newer to run local setup.')
  startDatabase()
  await installDatabase()
  if (!process.argv.includes('--setup-only')) {
    delete process.env.MSSQL_SA_PASSWORD
    process.env.FITLIFE_DB_NAME = database
    dev = spawn('node_modules/.bin/nuxt', ['dev'], { stdio: 'inherit' })
    process.exitCode = await new Promise((resolve, reject) => {
      dev.once('error', reject)
      dev.once('exit', (code, signal) => resolve(code ?? (signal === 'SIGINT' ? 130 : 1)))
    })
  }
} catch (error) {
  console.error(error.message)
  process.exitCode = 1
}
