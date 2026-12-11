import type { CommerceItem } from '#shared/types/commerce'

const currency = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' })
const payments: Record<string, string> = { 'Tiền mặt': 'Cash', 'Thẻ': 'Card', 'VNPay': 'VNPay' }

export function commerceMoney(value: number) {
  return currency.format(value)
}

export function commercePaymentLabel(method: string) {
  return payments[method] ?? method
}

export function filterCommerceItems(items: CommerceItem[], query: string) {
  const fold = (text: string) => text.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '').replaceAll('đ', 'd')
  const term = fold(query.trim())
  return items.filter(item => fold([item.id, item.name, item.category].join(' ')).includes(term))
}

export function commerceFailure(error: unknown) {
  const failure = error as { data?: { statusMessage?: string }, statusMessage?: string } | null
  return failure?.data?.statusMessage ?? failure?.statusMessage ?? 'The server could not confirm the request. Please try again.'
}

export function commerceRejected(error: unknown) {
  const failure = error as { response?: { status: number }, statusCode?: number } | null
  const code = failure?.response?.status ?? failure?.statusCode ?? 0
  return code >= 400 && code < 500 && ![401, 403, 408, 429].includes(code)
}
