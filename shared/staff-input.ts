import { z } from 'zod'

const contact = {
  name: z.string().trim().min(1).max(100), phone: z.string().regex(/^\d{10}$/),
  email: z.email().max(100).nullable(), password: z.string().min(8).max(128).optional()
}
export const staffContact = z.strictObject(contact)
export const staffHire = z.strictObject({ ...contact, email: z.email().max(100), password: z.string().min(8).max(128),
  job: z.enum(['reception', 'sales', 'manager', 'trainer']), branchId: z.int().positive().max(2147483647), salary: z.int().positive().max(2147483647) })
export type StaffContactInput = z.input<typeof staffContact>
export type StaffHireInput = z.input<typeof staffHire>
