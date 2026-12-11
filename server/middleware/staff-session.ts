import sql from 'mssql'

export default defineEventHandler(async function (event) {
  const path = getRequestURL(event).pathname
  if (!path.startsWith('/api/') || path === '/api/auth/login') return
  const { user } = await getUserSession(event)
  if (!user || user.role === 'member') return
  const pool = await getDatabase()
  const result = await pool.request().input('MaNV', sql.Int, user.profileId).execute('dbo.sp_KiemTraTaiKhoanNhanVien')
  if (result.recordset.length) return
  await clearUserSession(event)
  if (path !== '/api/_auth/session') throw createError({ statusCode: 401, statusMessage: 'Employee sign-in has ended' })
})
