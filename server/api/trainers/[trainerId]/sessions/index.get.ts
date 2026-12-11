import sql from 'mssql'
import { z } from 'zod'

export default defineClubRoute(['trainer'], async function (event, actor) {
  requireOwnProfile(actor, routeId(event, 'trainerId'))
  const { date } = z.strictObject({ date: z.iso.date().optional() }).parse(getQuery(event))
  const pool = await getDatabase()
  const result = await pool.request().input('MaNguoiDung', sql.Int, actor.profileId).input('VaiTro', sql.VarChar(20), actor.role).input('Ngay', sql.Date, date ?? null)
    .execute('dbo.sp_XemLichDayHLV')
  const ratings = new Map<number, number>()
  if (date) {
    const reviews = await pool.request().input('MaNV', sql.Int, actor.profileId).input('Ngay', sql.Date, date)
      .execute<{ MaLH: number, DiemDanhGia: number }>('dbo.sp_XemDanhGiaBuoiTap')
    for (const row of reviews.recordset) ratings.set(row.MaLH, row.DiemDanhGia)
  }
  return result.recordset.map(session => ({ ...session, rating: ratings.get(session.id) ?? null }))
})
