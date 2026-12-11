import { canAccess } from '#shared/access'

export default defineNuxtRouteMiddleware((to) => {
  const { user } = useUserSession()
  const path = to.path.replace(/\/$/, '') || '/'
  if (!user.value) {
    if (path !== '/login') return navigateTo('/login')
    return
  }
  if (path !== '/dashboard' && !canAccess(path, user.value)) return navigateTo('/dashboard')
})
