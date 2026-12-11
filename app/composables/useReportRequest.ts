export function useReportRequest<T>(request: () => Promise<T>) {
  const data = ref<T | null>(null)
  const loading = ref(false)
  const toast = useToast()
  let version = 0

  async function load() {
    const current = ++version
    loading.value = true
    data.value = null
    try {
      const result = await request()
      if (current === version) data.value = result
    } catch (error) {
      if (current === version) toast.add({ title: reportingFailure(error), color: 'error' })
    } finally {
      if (current === version) loading.value = false
    }
  }

  return { data, loading, load }
}
