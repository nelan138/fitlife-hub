import { activeEmployeeAccount } from '../utils/employment.js'

export default defineNitroPlugin(() => {
  sessionHooks.hook('fetch', async (session, event) => {
    if (!session.user || session.user.role === 'member') return
    const employee = await activeEmployeeAccount(session.user)
    if (employee) session.user.name = employee.name
    else await clearUserSession(event)
  })
})
