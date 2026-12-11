export function usePortalSignOut() {
  const auth = useAuthStore()
  const toast = useToast()

  return async function signOut() {
    try {
      await auth.signOut()
      await navigateTo('/login', { replace: true })
    } catch {
      toast.add({ title: 'Unable to sign out. Please try again.', color: 'error' })
    }
  }
}
