import type { LocationQueryRaw } from 'vue-router'

export function usePageFilters() {
  const route = useRoute()
  const router = useRouter()

  function read(name: string, fallback = '') {
    const value = route.query[name]
    return typeof value === 'string' ? value : fallback
  }

  function matches(values: LocationQueryRaw) {
    for (const [name, value] of Object.entries(values)) {
      if (read(name) !== String(value)) return false
    }

    return true
  }

  function update(values: LocationQueryRaw) {
    return router.replace({ path: route.path, query: { ...route.query, ...values }, hash: route.hash })
  }

  function field(name: string, fallback = '', pattern?: RegExp) {
    return computed({
      get() {
        const value = read(name, fallback)
        return !pattern || pattern.test(value) ? value : fallback
      },
      set(value: string) {
        void update({ [name]: value === fallback ? undefined : value })
      }
    })
  }

  return { read, matches, update, field }
}
