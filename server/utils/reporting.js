import sql from 'mssql'

export function reportingInteger(value, { min = 1, max = 2147483647, message = 'Choose a valid record.' } = {}) {
  const number = typeof value === 'string' && /^\d+$/.test(value) ? Number(value) : value
  if (!Number.isSafeInteger(number) || number < min || number > max) {
    throw createError({ statusCode: 400, statusMessage: message })
  }
  return number
}

function reportingDate(value) {
  if (value === undefined) return null
  const date = typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value)
    ? new Date(value + 'T00:00:00Z')
    : null
  if (!date || Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== value || value < '0001-01-01' || value > '9998-12-31') {
    throw createError({ statusCode: 400, statusMessage: 'Choose a valid calendar date.' })
  }
  return date
}

export function reportingMonth(value) {
  if (value === undefined) return null
  if (typeof value !== 'string' || !/^\d{4}-\d{2}$/.test(value)) {
    throw createError({ statusCode: 400, statusMessage: 'Choose a month in YYYY-MM format.' })
  }
  return reportingDate(value + '-01')
}

export function bindReportingPeriod(request, { date, period = 'month' }) {
  if (!['day', 'month', 'quarter', 'year'].includes(period)) {
    throw createError({ statusCode: 400, statusMessage: 'Choose a calendar day, month, quarter or year.' })
  }
  request.input('ForDate', sql.Date, reportingDate(date)).input('Period', sql.VarChar(8), period)
}
