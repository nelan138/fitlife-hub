export const landingPage = {
  member: '/bookings',
  reception: '/members',
  trainer: '/teaching',
  sales: '/checkout/retail',
  manager: '/reports/branch',
  executive: '/reports/company'
} as const

export type Role = keyof typeof landingPage

const access: Record<string, readonly Role[]> = {
  '/member/dashboard': ['member'],
  '/members': ['reception'],
  '/members/follow-up': ['manager'],
  '/bookings': ['member', 'reception'],
  '/teaching': ['trainer'],
  '/gate': ['member'],
  '/check-ins': ['reception'],
  '/inventory': ['sales', 'manager'],
  '/checkout/plans': ['reception'],
  '/checkout/retail': ['sales'],
  '/invoices': ['manager'],
  '/staff': ['manager', 'executive'],
  '/reports/branch': ['manager'],
  '/reports/company': ['executive']
}

export function canAccess(path: string, user: { role: Role, profileId: number }) {
  const route = path.replace(/\/$/, '')
  const profile = /^\/(members|staff)\/(\d+)$/.exec(route)
  if (profile) {
    const own = Number(profile[2]) === user.profileId
    if (profile[1] === 'members') return user.role === 'reception' || (user.role === 'member' && own)
    return user.role === 'executive' || user.role === 'manager' || (user.role !== 'member' && own)
  }
  return access[route]?.includes(user.role) ?? false
}
