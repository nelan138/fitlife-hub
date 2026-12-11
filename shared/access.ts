export const landingPage = {
  member: '/dashboard',
  reception: '/members',
  trainer: '/teaching',
  sales: '/checkout/retail',
  manager: '/reports/branch',
  executive: '/reports/company'
} as const

export type Role = keyof typeof landingPage

const destinations = [
  { to: '/members', label: 'Members', icon: 'i-lucide-contact', roles: ['reception'] },
  { to: '/bookings', label: 'PT bookings', icon: 'i-lucide-calendar-days', roles: ['reception'] },
  { to: '/check-ins', label: 'Check-ins', icon: 'i-lucide-scan-line', roles: ['reception'] },
  { to: '/teaching', label: 'Teaching schedule', icon: 'i-lucide-calendar-days', roles: ['trainer'] },
  { to: '/reports/branch', label: 'Branch overview', icon: 'i-lucide-chart-column', roles: ['manager'] },
  { to: '/reports/company', label: 'Company overview', icon: 'i-lucide-chart-column', roles: ['executive'] },
  { to: '/inventory', label: 'Inventory', icon: 'i-lucide-package', roles: ['sales', 'manager'] },
  { to: '/checkout/plans', label: 'Plan checkout', icon: 'i-lucide-tickets', roles: ['reception', 'manager'] },
  { to: '/checkout/retail', label: 'Retail checkout', icon: 'i-lucide-shopping-bag', roles: ['sales', 'manager'] },
  { to: '/invoices', label: 'Invoices', icon: 'i-lucide-receipt-text', roles: ['manager'] },
  { to: '/catalog', label: 'Club catalog', icon: 'i-lucide-library', roles: ['executive'] },
  { to: '/staff', label: 'Staff', icon: 'i-lucide-users-round', roles: ['manager', 'executive'] },
  { to: '/members/follow-up', label: 'Member follow-up', icon: 'i-lucide-phone', roles: ['manager'] }
]

export const roleNames: Record<Role, string> = {
  member: 'Membership',
  reception: 'Reception',
  trainer: 'Personal training',
  sales: 'Retail',
  manager: 'Branch management',
  executive: 'Head office'
}

export function staffNavigation(user: { role: Role, profileId: number }) {
  return [
    ...destinations.filter(item => item.roles.includes(user.role)),
    { to: '/staff/' + user.profileId, label: 'My profile', icon: 'i-lucide-user-round' }
  ]
}

export function canAccess(path: string, user: { role: Role, profileId: number }) {
  const route = path.replace(/\/$/, '')
  if (route === '/member/dashboard' || route === '/gate' || route === '/branches') return user.role === 'member'
  if (route === '/bookings' && user.role === 'member') return true
  const profile = /^\/(members|staff)\/(\d+)$/.exec(route)
  if (profile) {
    const own = Number(profile[2]) === user.profileId
    if (profile[1] === 'members') return user.role === 'reception' || (user.role === 'member' && own)
    return user.role === 'executive' || user.role === 'manager' || (user.role !== 'member' && own)
  }
  return destinations.some(item => item.to === route && item.roles.includes(user.role))
}
