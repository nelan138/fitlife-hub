export function trainingInt(value, label, min = 1, max = 2147483647) {
  const number = typeof value === 'string' && /^\d+$/.test(value) ? Number(value) : value
  if (!Number.isInteger(number) || number < min || number > max) {
    throw createError({ statusCode: 400, statusMessage: 'Enter a valid ' + label + '.' })
  }
  return number
}

export function trainingDate(value) {
  if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) && !value.startsWith('0000')) {
    const date = new Date(value + 'T00:00:00Z')
    if (Number.isFinite(date.getTime()) && date.toISOString().startsWith(value + 'T')) return date
  }
  throw createError({ statusCode: 400, statusMessage: 'Enter a valid date.' })
}

// The database resolves the signed-in member and only accepts an explicit selection for reception.
export function selectedMemberId(value) {
  return value == null ? null : trainingInt(value, 'member ID')
}
