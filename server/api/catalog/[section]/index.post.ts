import sql from 'mssql'
import { catalogInput } from '#shared/catalog-input'

export default defineClubRoute(['executive'], async function (event) {
  const body = await readBody(event)
  const input = catalogInput.parse({ ...body, section: getRouterParam(event, 'section') })
  return inClubTransaction(async function (transaction) {
    const request = transaction.request()
    switch (input.section) {
      case 'branches':
        request.input('TenCN', sql.NVarChar(100), input.name).input('MaCN', sql.Int, input.id)
        request.input('DiaChi', sql.NVarChar(200), input.address).input('SDT', sql.Char(10), input.phone)
          .input('GioMoCua', sql.VarChar(5), input.opens).input('GioDongCua', sql.VarChar(5), input.closes)
          .input('SucChua', sql.SmallInt, input.capacity).input('MaCNMau', sql.Int, input.template ?? null)
        return (await request.execute<{ id: number }>('dbo.sp_LuuChiNhanh')).recordset[0]!
      case 'services':
        request.input('TenDV', sql.NVarChar(50), input.name).input('MaDV', sql.Int, input.id)
        return (await request.execute<{ id: number }>('dbo.sp_LuuDichVu')).recordset[0]!
      case 'plans':
        request.input('TenGoi', sql.NVarChar(100), input.name).input('MaGoi', sql.Int, input.id)
        request.input('MaCN', sql.Int, input.branchId).input('MaDV', sql.Int, input.serviceId)
          .input('ThoiHan', sql.TinyInt, input.months).input('SoBuoiPT', sql.TinyInt, input.sessions).input('GiaTien', sql.Int, input.price)
        return (await request.execute<{ id: number }>('dbo.sp_LuuGoiDichVu')).recordset[0]!
      case 'products':
        request.input('TenSP', sql.NVarChar(100), input.name).input('MaSP', sql.Int, input.id)
        request.input('LoaiSP', sql.NVarChar(20), input.category).input('GiaBan', sql.Int, input.price)
        return (await request.execute<{ id: number }>('dbo.sp_LuuSanPham')).recordset[0]!
      case 'tiers':
        request.input('TenHang', sql.NVarChar(20), input.name)
        request.input('NguongChiTieu', sql.Int, input.threshold)
        return (await request.execute<{ name: string }>('dbo.sp_LuuHangHoiVien')).recordset[0]!
    }
  })
})
