import sql from 'mssql'
import { invoiceRequest } from '#shared/club-input'
import type { CreatedInvoice } from '#shared/types/club'

export default defineClubRoute(['reception', 'sales', 'manager'], async (event, actor): Promise<CreatedInvoice> => {
  const input = invoiceRequest.parse(await readBody(event))

  await requireStaffBranch(actor, input.branchId)

  const invoice = await inClubTransaction(async (transaction) => {
    const header = await transaction.request()
      .input('MaHV', sql.Int, input.memberId)
      .input('MaNV', sql.Int, actor.profileId)
      .input('MaCN', sql.Int, input.branchId)
      .input('LoaiHD', sql.NVarChar(15), input.kind)
      .input('GiamGia', sql.Int, input.discount)
      .input('HinhThucTT', sql.NVarChar(10), input.paymentMethod)
      .execute<CreatedInvoice>('dbo.sp_LapHoaDon')
    const created = header.recordset[0]
    if (!created) throw createError({ statusCode: 500, statusMessage: 'Invoice creation failed' })

    if (input.kind === 'Gói dịch vụ') {
      for (const item of input.items) {
        const line = await transaction.request()
          .input('MaHD', sql.Int, created.MaHD)
          .input('MaGoi', sql.Int, item.planId)
          .input('NgayBatDau', sql.Date, item.startDate)
          .execute('dbo.sp_ThemGoiVaoHoaDon')

        requireAffectedRow(line)
      }
    } else {
      for (const item of input.items) {
        const line = await transaction.request()
          .input('MaHD', sql.Int, created.MaHD)
          .input('MaSP', sql.Int, item.productId)
          .input('SoLuong', sql.SmallInt, item.quantity)
          .execute('dbo.sp_ThemSanPhamVaoHoaDon')

        requireAffectedRow(line)

        const stock = await transaction.request()
          .input('MaCN', sql.Int, input.branchId)
          .input('MaSP', sql.Int, item.productId)
          .input('SoLuong', sql.SmallInt, item.quantity)
          .execute('dbo.sp_GiamTonKho')

        requireAffectedRow(stock)
      }
    }

    await transaction.request()
      .input('MaHD', sql.Int, created.MaHD)
      .execute('dbo.sp_ThanhToan')

    return created
  })

  setResponseStatus(event, 201)
  return invoice
})
