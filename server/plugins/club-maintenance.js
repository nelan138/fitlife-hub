import sql from 'mssql'
import { getDatabase } from '../utils/database.js'

export default defineNitroPlugin((nitro) => {
  let pending = false
  async function maintain() {
    if (pending) return
    pending = true
    try {
      const pool = await getDatabase()
      await pool.request()
        .input('ActorId', sql.Int, null)
        .input('Role', sql.VarChar(20), 'system')
        .execute('dbo.CloseExpiredVisits')
      await pool.request().execute('dbo.RefreshClubLoyalty')
    } catch (error) {
      console.error('Club maintenance will retry in one minute.', error.code ?? 'Database unavailable')
    } finally {
      pending = false
    }
  }
  void maintain()
  const timer = setInterval(maintain, 60_000)
  timer.unref()
  nitro.hooks.hook('close', () => clearInterval(timer))
})
