import { getDatabase } from '../../utils/database.js'

export default defineEventHandler(async () => {
  const pool = await getDatabase()
  const { recordset } = await pool.request().query('SELECT DB_NAME() AS [database]')
  return recordset[0]
})
