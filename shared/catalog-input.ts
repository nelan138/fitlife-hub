import { z } from 'zod'

const id = z.int().positive().max(2147483647)
const text = z.string().trim().min(1).max(100)
const key = { id: id.nullable(), name: text }
const time = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/)

export const catalogInput = z.discriminatedUnion('section', [
  z.strictObject({ section: z.literal('branches'), ...key, address: z.string().trim().min(1).max(200), phone: z.string().regex(/^\d{10}$/),
    opens: time, closes: time, capacity: id.max(32767), template: id.optional() }),
  z.strictObject({ section: z.literal('services'), ...key, name: text.max(50) }),
  z.strictObject({ section: z.literal('plans'), ...key, branchId: id, serviceId: id, months: z.union([z.literal(3), z.literal(6), z.literal(12)]), price: id, sessions: id.max(255).nullable() }),
  z.strictObject({ section: z.literal('products'), ...key, category: z.enum(['Thực phẩm bổ sung', 'Phụ kiện tập luyện']), price: id }),
  z.strictObject({ section: z.literal('tiers'), name: z.enum(['Silver', 'Gold', 'Platinum']), threshold: id })
])

export type CatalogInput = z.input<typeof catalogInput>
