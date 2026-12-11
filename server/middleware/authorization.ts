import { canAccess } from '#shared/access'
import { activeEmployeeAccount } from '../utils/employment.js'

export default defineEventHandler(async (event) => {
  const url = getRequestURL(event)
  const path = url.pathname.replace(/\/$/, '')
  if (!path.startsWith('/api/')) return
  const origin = getHeader(event, 'origin')
  if (!['GET', 'HEAD', 'OPTIONS'].includes(event.method) && origin && origin !== url.origin) {
    throw createError({ statusCode: 403, statusMessage: 'Cross-origin requests are unavailable.' })
  }
  if (['/api/auth/login', '/api/_auth/session', '/api/health/db'].includes(path)) return

  const { user } = await requireUserSession(event)
  if (user.role !== 'member' && !await activeEmployeeAccount(user)) {
    await clearUserSession(event)
    throw createError({ statusCode: 401, statusMessage: 'Your employee sign-in is no longer active.' })
  }
  if (/^\/api\/(training|commerce|reporting|catalog|members|employment)(\/|$)/.test(path)) return
  if (!canAccess(path.slice(4), user)) {
    throw createError({ statusCode: 403, statusMessage: 'Forbidden' })
  }
})
