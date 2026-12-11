import type { LoginRequest } from '#shared/types/auth'

export const useAuthStore = defineStore('auth', function () {
  const session = useUserSession()

  async function signIn(credentials: LoginRequest) {
    await $fetch('/api/auth/login', { method: 'POST', body: credentials })
    await session.fetch()
    if (session.error.value || !session.user.value) throw new Error('Session unavailable')
  }

  async function signOut() {
    await session.clear()
    clearNuxtData()
  }

  return { signIn, signOut }
})
