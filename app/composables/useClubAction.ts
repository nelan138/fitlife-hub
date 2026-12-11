export function useClubAction() {
  const busy = ref(false)
  const toast = useToast()

  async function run(action: () => Promise<unknown>, success: string) {
    if (busy.value) return
    busy.value = true
    try {
      await action()
      toast.add({ title: success, color: 'success' })
    } catch (error) {
      toast.add({ title: commerceFailure(error), color: 'error' })
    } finally {
      busy.value = false
    }
  }

  return { busy, run }
}
