import sql from 'mssql'
import { catalogInput } from '#shared/catalog-input'

export default defineClubRoute(['executive'], async function (event) {
  const body = await readBody(event)
  const input = catalogInput.parse({ ...body, section: getRouterParam(event, 'section') })
  return inClubTransaction(async function (transaction) {
    const request = transaction.request().input('Name', sql.NVarChar(100), input.name)
    if ('id' in input) request.input('Id', sql.Int, input.id)
    switch (input.section) {
      case 'branches':
        request.input('Address', sql.NVarChar(200), input.address).input('Phone', sql.Char(10), input.phone)
          .input('Opens', sql.VarChar(5), input.opens).input('Closes', sql.VarChar(5), input.closes)
          .input('Capacity', sql.SmallInt, input.capacity).input('Template', sql.Int, input.template ?? null)
        return (await request.execute<{ id: number }>('dbo.sp_SaveCatalogBranch')).recordset[0]!
      case 'services':
        return (await request.execute<{ id: number }>('dbo.sp_SaveCatalogService')).recordset[0]!
      case 'plans':
        request.input('Branch', sql.Int, input.branchId).input('Service', sql.Int, input.serviceId)
          .input('Months', sql.TinyInt, input.months).input('Sessions', sql.TinyInt, input.sessions).input('Price', sql.Int, input.price)
        return (await request.execute<{ id: number }>('dbo.sp_SaveCatalogPlan')).recordset[0]!
      case 'products':
        request.input('Category', sql.NVarChar(20), input.category).input('Price', sql.Int, input.price)
        return (await request.execute<{ id: number }>('dbo.sp_SaveCatalogProduct')).recordset[0]!
      case 'tiers':
        request.input('Threshold', sql.Int, input.threshold)
        return (await request.execute<{ name: string }>('dbo.sp_SaveCatalogTier')).recordset[0]!
    }
  })
})
