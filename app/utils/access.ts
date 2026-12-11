import type { Role } from '#shared/types/auth'

export const landingPage: Record<Role, string> = {
  member: '/dashboard',
  reception: '/members',
  trainer: '/teaching',
  sales: '/checkout/retail',
  manager: '/reports/branch',
  executive: '/reports/company'
}

export const roleNames: Record<Role, string> = {
  member: 'Membership',
  reception: 'Reception',
  trainer: 'Personal training',
  sales: 'Retail',
  manager: 'Branch management',
  executive: 'Head office'
}
