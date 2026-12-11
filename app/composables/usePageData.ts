import type { NuxtApp } from '#app'
import type { ComputedRef, WatchSource } from 'vue'

export function usePageData<T>(
  key: string | ComputedRef<string>,
  read: (app: NuxtApp, context: { signal: AbortSignal }) => Promise<T>,
  options?: { watch: WatchSource[] }
) {
  const toast = useToast()
  let reported = false
  const request = useAsyncData<T>(key, async function (app, context) {
    try {
      return await read(app!, context)
    } catch (error) {
      if (import.meta.client && !context.signal.aborted) {
        reported = true
        toast.add({ title: commerceFailure(error), color: 'error' })
      }
      throw error
    }
  }, options)

  onMounted(() => {
    if (request.error.value && !reported)
      toast.add({ title: commerceFailure(request.error.value), color: 'error' })
  })

  return request
}
