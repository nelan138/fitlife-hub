import sql from 'mssql'

export function getDatabase() {
  return sql.connect({
    server: '127.0.0.1',
    database: process.env.FITLIFE_DB_NAME || 'FitLifeHub',
    user: 'fitlife_app',
    password: process.env.FITLIFE_DB_PASSWORD,
    options: { encrypt: true, trustServerCertificate: true, enableArithAbort: true }
  })
}
