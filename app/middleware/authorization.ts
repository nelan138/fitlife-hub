export default defineNuxtRouteMiddleware(function (to) {
  const { user } = useUserSession()
  const path = to.path.replace(/\/$/, '') || '/'
  if (!user.value) {
    if (path !== '/login') return navigateTo('/login', { replace: true })
    return
  }

  const { role, profileId } = user.value
  const home = landingPage[role]
  if (path === '/' || path === '/login') return navigateTo(home, { replace: true })

  if (role === 'member') {
    if (path === '/dashboard/profile')
      return navigateTo({ path: '/members/' + profileId, query: to.query }, { replace: true })

    if (['/bookings', '/dashboard/bookings', '/gate', '/dashboard/gate'].includes(path)) {
      const hash = path.endsWith('/bookings') ? '#bookings' : '#gate'
      return navigateTo({ path: '/dashboard', query: to.query, hash }, { replace: true })
    }
  }

  if (to.meta.roles && !to.meta.roles.includes(role)) return navigateTo(home, { replace: true })
  if (to.meta.ownProfileRoles?.includes(role) && Number(to.params.id) !== profileId)
    return navigateTo(home, { replace: true })

  if (to.name === 'dashboard' && path !== '/dashboard') return navigateTo(home, { replace: true })
})
