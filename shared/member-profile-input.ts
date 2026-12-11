import { z } from 'zod'

export const memberProfileInput = z.strictObject({
  name: z.string().trim().min(1, 'Enter a full name.').max(100),
  phone: z.string().regex(/^\d{10}$/, 'Enter a 10-digit phone number.'),
  nationalId: z.string().regex(/^\d{12}$/, 'Enter a 12-digit citizen ID.'),
  gender: z.enum(['Nam', 'Nữ', 'Khác'], 'Choose a gender.'),
  birthDate: z.iso.date('Enter a valid date of birth.').refine(date => date >= '0001-01-01'),
  email: z.email('Enter a valid email address.').max(100).nullable().optional(),
  password: z.string().min(8, 'Use at least 8 characters for the password.').max(128).optional()
}).refine(input => !input.password || input.email, { message: 'Enter an email to enable sign-in.', path: ['email'] })
