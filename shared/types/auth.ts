import type { User } from '#auth-utils'
import { z } from 'zod'

export const loginSchema = z.strictObject({
  email: z.string().trim().pipe(z.email('Enter a valid email address.').max(100)),
  password: z.string().min(1, 'Enter your password.').max(1024)
})

export type LoginRequest = z.input<typeof loginSchema>

export type Role = 'member' | 'reception' | 'trainer' | 'sales' | 'manager' | 'executive'

export type SessionUser = Pick<User, 'profileId' | 'name' | 'role'>
