// Keep the original request and idempotency key until the server confirms a result.
export function usePendingCommerceRequest<T>(scope: string) {
  const pending = shallowRef<T | null>(null)
  const key = 'fitlife:' + scope

  onMounted(() => {
    try {
      const value = sessionStorage.getItem(key)
      if (value) pending.value = JSON.parse(value)
    } catch {
      // Browser storage can be disabled. The current tab can still retry in memory.
    }
  })

  function remember(request: T | null) {
    pending.value = request
    try {
      if (request) sessionStorage.setItem(key, JSON.stringify(request))
      else sessionStorage.removeItem(key)
    } catch {
      // Retain the in-memory request for this checkout or stock movement.
    }
  }

  return { pending, remember }
}
