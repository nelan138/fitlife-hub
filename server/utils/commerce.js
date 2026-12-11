export function invalidCommerceInput(message) {
  throw createError({ statusCode: 400, statusMessage: message })
}

export function commerceKind(value) {
  if (value !== 'plan' && value !== 'retail') invalidCommerceInput('Choose service plans or retail products.')
  return value
}

export function commerceId(value) {
  const number = typeof value === 'string' && /^\d+$/.test(value) ? Number(value) : value
  if (!Number.isInteger(number) || number < 1 || number > 2147483647) invalidCommerceInput('Choose a valid record.')
  return number
}

export function commerceRequestId(value) {
  if (typeof value !== 'string' || !/^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(value)) {
    invalidCommerceInput('A valid request reference is required.')
  }
  return value
}

export function commerceAmount(value) {
  if (!Number.isSafeInteger(value) || value < 0 || value > 999999999999) {
    invalidCommerceInput('Amounts must be whole, nonnegative VND values.')
  }
  return value
}

export function commerceLines(lines, kind) {
  if (!Array.isArray(lines) || !lines.length) invalidCommerceInput('Add at least one item to the invoice.')
  const ids = new Set()
  return lines.map((line) => {
    const id = commerceId(line?.id)
    if (ids.has(id)) invalidCommerceInput('Each item can appear once on an invoice.')
    ids.add(id)
    const quotedPrice = commerceAmount(line.quotedPrice)
    if (!quotedPrice) invalidCommerceInput('Refresh the catalog to get the current price.')
    if (kind === 'plan') {
      const starts = line.starts
      if (typeof starts !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(starts)) invalidCommerceInput('Enter a valid plan start date.')
      const date = new Date(starts + 'T00:00:00Z')
      if (Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== starts || starts < '0001-01-01') {
        invalidCommerceInput('Enter a valid plan start date.')
      }
      if (line.quantity !== 1) invalidCommerceInput('A plan may appear only once on an invoice.')
      return { id, quantity: 1, starts, quotedPrice }
    }
    const quantity = line.quantity
    if (!Number.isInteger(quantity) || quantity < 1 || quantity > 32767) invalidCommerceInput('Enter a quantity from 1 to 32,767.')
    return { id, quantity, starts: null, quotedPrice }
  })
}

export function commerceCatalogResult(result) {
  return { branch: result.recordsets[0][0], items: result.recordsets[1] }
}

export function commerceReceiptResult(result) {
  return { ...result.recordsets[0][0], lines: result.recordsets[1] }
}
