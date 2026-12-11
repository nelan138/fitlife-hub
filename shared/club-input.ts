import { z } from 'zod'

const id = z.int().min(1).max(2147483647)
const digits = z.string().regex(/^\d+$/).transform(Number)
const days = digits.pipe(z.int().min(0).max(2147483647))

export const dateQuery = z.strictObject({
  date: z.iso.date()
})

export const periodQuery = z.strictObject({
  from: z.iso.date(),
  to: z.iso.date()
}).refine(range => range.from <= range.to, 'from must precede or equal to')

export const commissionQuery = z.strictObject({
  month: digits.pipe(z.int().min(1).max(12)),
  year: digits.pipe(z.int().min(1).max(9999)),
  rate: z.literal('10').default('10').transform(Number)
})

export const followUpQuery = z.strictObject({
  expiringDays: days,
  absentDays: days
})

export const productQuery = z.strictObject({
  keyword: z.string().max(100)
})

export const gateEntry = z.strictObject({
  branchId: id,
  device: z.string().regex(/^[ -~]{1,10}$/).refine(value => value.trim().length > 0)
})

export const bookingRequest = z.strictObject({
  memberId: id,
  invoiceId: id,
  planId: id,
  trainerId: id,
  branchId: id,
  startsAt: z.iso.datetime({ local: true }).regex(/^\d{4}-\d{2}-\d{2}T\d{2}:00:00$/)
})

export const bookingRating = z.strictObject({
  score: z.int().min(1).max(5)
})

export const stockAdjustment = z.strictObject({
  quantity: z.int().min(-2147483648).max(2147483647).refine(value => value !== 0)
})

export const employeeTransfer = z.strictObject({
  branchId: id,
  startDate: z.iso.date()
})

const invoiceHeader = {
  memberId: id,
  branchId: id,
  discount: z.int().min(0).max(2147483647),
  paymentMethod: z.enum(['Tiền mặt', 'VNPay', 'Thẻ'])
}

export const invoiceRequest = z.discriminatedUnion('kind', [
  z.strictObject({
    ...invoiceHeader,
    kind: z.literal('Gói dịch vụ'),
    items: z.array(z.strictObject({ planId: id, startDate: z.iso.date() })).min(1)
  }),
  z.strictObject({
    ...invoiceHeader,
    kind: z.literal('Sản phẩm'),
    items: z.array(z.strictObject({ productId: id, quantity: z.int().min(1).max(32767) })).min(1)
  })
])
