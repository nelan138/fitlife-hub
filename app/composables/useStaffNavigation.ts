export function useStaffNavigation() {
  const router = useRouter()
  const { user } = useUserSession()

  return computed(function () {
    if (!user.value || user.value.role === 'member') return []

    const links = []
    for (const route of router.getRoutes()) {
      if (route.meta.staffLink && route.meta.roles?.includes(user.value.role))
        links.push({ to: route.path, ...route.meta.staffLink })
    }

    links.sort(function (left, right) {
      return left.label.localeCompare(right.label)
    })
    links.push({ to: '/staff/' + user.value.profileId, label: 'My profile', icon: 'i-lucide-user-round' })
    return links
  })
}
