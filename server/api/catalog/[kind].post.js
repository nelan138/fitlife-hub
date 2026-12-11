import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  const kind = getRouterParam(event, 'kind')
  const invalid = field => createError({ statusCode: 400, statusMessage: 'Check the ' + field + ' field.' })
  function string(field, max) {
    const value = body?.[field]
    if (typeof value !== 'string' || !value.trim() || value.trim().length > max) throw invalid(field)
    return value.trim()
  }
  function integer(field, max = 2147483647, optional = false) {
    const value = body?.[field]
    if (optional && (value == null || value === '')) return null
    const num = Number(value)
    if (!Number.isSafeInteger(num) || num < 1 || num > max) throw invalid(field)
    return num
  }
  const procedures = { branches: 'SaveCatalogBranch', services: 'SaveCatalogService', plans: 'SaveCatalogPlan', products: 'SaveCatalogProduct', tiers: 'SaveCatalogTier' }
  if (!Object.hasOwn(procedures, kind)) throw createError({ statusCode: 404, statusMessage: 'Catalog section not found.' })
  const result = await runClubProcedure(event, ['executive'], 'dbo.' + procedures[kind], (request) => {
    const limit = kind === 'services' ? 50 : kind === 'tiers' ? 20 : 100
    request.input('Name', sql.NVarChar(limit), string('name', limit))
    if (kind !== 'tiers') request.input('Id', sql.Int, integer('id', undefined, true))
    if (kind === 'branches') {
      const phone = string('phone', 10)
      if (!/^\d{10}$/.test(phone)) throw invalid('phone')
      request.input('Phone', sql.Char(10), phone)
      request.input('Address', sql.NVarChar(200), string('address', 200))
      request.input('Capacity', sql.SmallInt, integer('capacity', 32767))
      for (const field of ['opens', 'closes']) {
        const value = string(field, 5)
        if (!/^(?:[01]\d|2[0-3]):[0-5]\d$/.test(value)) throw invalid(field)
        request.input(field, sql.VarChar(5), value)
      }
      request.input('Template', sql.Int, integer('template', undefined, true))
    } else if (kind === 'plans') {
      const months = integer('months', 12)
      if (![3, 6, 12].includes(months)) throw invalid('months')
      request.input('Branch', sql.Int, integer('branchId')).input('Service', sql.Int, integer('serviceId'))
        .input('Months', sql.TinyInt, months).input('Price', sql.Decimal(12, 0), integer('price', 999999999999))
        .input('Sessions', sql.TinyInt, integer('sessions', 255, true))
    } else if (kind === 'products') {
      const category = string('category', 20)
      if (!['Thực phẩm bổ sung', 'Phụ kiện tập luyện'].includes(category)) throw invalid('category')
      const branch = integer('branchId', undefined, true)
      request.input('Price', sql.Decimal(12, 0), integer('price', 999999999999))
        .input('Category', sql.NVarChar(20), category).input('Branch', sql.Int, branch)
        .input('BranchPrice', sql.Decimal(12, 0), branch ? integer('branchPrice', 999999999999) : null)
    } else if (kind === 'tiers') {
      request.input('Threshold', sql.Decimal(12, 0), integer('threshold', 999999999999))
    }
  })
  return result.recordset[0]
})
