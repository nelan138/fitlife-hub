export function usePendingCommerceRequest<T>(scope: string) {
  const pending = ref<T | null>(null)
  const key = 'fitlife:' + scope

  onMounted(function restoreRequest() {
    try {
      const value = sessionStorage.getItem(key)
      if (value) pending.value = JSON.parse(value)
    } catch {
      return
    }
  })

  function remember(request: T | null) {
    pending.value = request

    try {
      if (request) sessionStorage.setItem(key, JSON.stringify(request))
      else sessionStorage.removeItem(key)
    } catch {
      return
    }
  }

  return { pending, remember }
}
