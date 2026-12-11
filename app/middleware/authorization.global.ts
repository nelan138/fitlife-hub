import { canAccess, landingPage } from '#shared/access'

export default defineNuxtRouteMiddleware((to) => {
  const { user } = useUserSession()
  const path = to.path.replace(/\/$/, '') || '/'
  if (!user.value) {
    if (path !== '/login') return navigateTo('/login')
    return
  }
  if (path === '/' || path === '/login') return navigateTo(landingPage[user.value.role], { replace: true })
  if (user.value.role === 'member') {
    if (path === '/dashboard/profile') {
      return navigateTo({ path: '/members/' + user.value.profileId, query: to.query }, { replace: true })
    }
    const section = {
      '/gate': '#gate',
      '/dashboard/gate': '#gate',
      '/bookings': '#bookings',
      '/dashboard/bookings': '#bookings'
    }[path]
    if (section) {
      return navigateTo({ path: '/dashboard', query: to.query, hash: to.hash || section }, { replace: true })
    }
  }

  if (path !== '/dashboard' && !canAccess(path, user.value)) return navigateTo(landingPage[user.value.role])
})
