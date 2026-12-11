import { canAccess } from '#shared/access'

export default defineEventHandler(async (event) => {
  const path = getRequestURL(event).pathname.replace(/\/$/, '')
  if (!path.startsWith('/api/')) return
  if (['/api/auth/login', '/api/_auth/session', '/api/health/db'].includes(path)) return

  const { user } = await requireUserSession(event)
  if (!canAccess(path.slice(4), user)) {
    throw createError({ statusCode: 403, statusMessage: 'Forbidden' })
  }
})
