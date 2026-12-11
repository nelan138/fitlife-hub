import sql from 'mssql'

export default defineClubRoute(['executive'], async function (event, actor) {
  const id = routeId(event, 'staffId')
  if (actor.profileId === id) throw createError({ statusCode: 409, statusMessage: 'You cannot end your own employment' })
  await inClubTransaction(async function (transaction) {
    await transaction.request().input('MaNV', sql.Int, id).execute('dbo.sp_ChoNhanVienThoiViec')
  })
  setResponseStatus(event, 204)
})
