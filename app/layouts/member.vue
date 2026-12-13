<template>
  <div class="min-h-svh bg-default text-highlighted">
    <PortalHeader
      :links="links"
      :user="user"
      @sign-out="signOut"
    />

    <div
      v-if="data"
      class="portal-banner"
    >
      <UIcon
        name="i-lucide-contact"
        class="size-5 shrink-0 text-rose-accent"
      />

      <span>{{ data.member.name }} · {{ data.plans[0]?.name ?? 'No active plan' }}</span>

      <NuxtLink
        :to="'/members/' + data.member.id"
        class="hidden rounded-full border border-default bg-white sm:inline-flex px-4 py-1.5 text-xs font-semibold text-ink hover:underline"
      >
        My profile
      </NuxtLink>
    </div>

    <UMain class="portal-frame">
      <h1 :class="featureHeading ? 'sr-only' : 'portal-title'">
        {{ title }}
      </h1>

      <UButton
        v-if="error"
        label="Try again"
        variant="outline"
        @click="refresh()"
      />

      <USkeleton
        v-else-if="pending && !data"
        class="h-40 rounded-2xl"
      />

      <slot
        v-else-if="data"
        :data="data"
      />
    </UMain>
  </div>
</template>

<script setup lang="ts">
const props = defineProps<{ title: string, featureHeading?: boolean }>()
defineSlots<{ default(props: { data: MemberDashboardData }): unknown }>()

useHead(function () {
  return { title: props.title + ' · FitLife Hub' }
})

const signOut = usePortalSignOut()
const { user } = useUserSession()
const training = useTrainingStore()
const dataKey = `member-dashboard-${user.value?.profileId}`

const { data, error, pending, refresh } = await usePageData(dataKey, function () {
  return training.overview(user.value!.profileId)
})

const route = useRoute()
const mounted = ref(false)

onMounted(function () {
  mounted.value = true
})

const activeLink = computed(function () {
  if (route.path !== '/dashboard' || !mounted.value) return route.path
  if (route.hash === '#history') return '/dashboard#bookings'
  return route.path + route.hash
})

const links = computed(function () {
  return [
    { label: 'Overview', to: '/dashboard' },
    { label: 'Schedule', to: '/dashboard#bookings' },
    { label: 'Profile', to: '/members/' + user.value?.profileId },
    { label: 'Gate pass', to: '/dashboard#gate' },
    { label: 'Branches', to: '/branches' }
  ].map(function (link) {
    return { ...link, active: activeLink.value === link.to }
  })
})
</script>
