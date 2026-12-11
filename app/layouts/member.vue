<template>
  <div class="min-h-svh bg-default text-highlighted">
    <PortalHeader :links="links" />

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

    <main class="portal-frame">
      <h1 :class="featureHeading ? 'sr-only' : 'portal-title'">
        {{ title }}
      </h1>

      <UAlert
        v-if="error"
        role="alert"
        color="error"
        variant="subtle"
        title="We couldn’t load your membership details."
        :actions="[{ label: 'Try again', onClick: () => refresh() }]"
      />

      <slot
        v-else-if="data"
        :data="data"
      />
    </main>
  </div>
</template>

<script setup lang="ts">
import type { MemberDashboardData } from '#shared/types/member-dashboard'

const props = defineProps<{ title: string, featureHeading?: boolean }>()
defineSlots<{ default(props: { data: MemberDashboardData }): unknown }>()
useHead(() => ({ title: props.title + ' · FitLife Hub' }))

const { user } = useUserSession()
const training = useTrainingStore()
const dataKey = `member-dashboard-${user.value?.profileId}`
const { data, error, refresh } = await useAsyncData(dataKey, () => training.overview(user.value!.profileId))

const route = useRoute()
const mounted = ref(false)
onMounted(() => {
  mounted.value = true
})
const activeLink = computed(() => {
  if (route.path !== '/dashboard' || !mounted.value) return route.path
  if (route.hash === '#history') return '/dashboard#bookings'
  return route.path + route.hash
})

const links = computed(() => [
  { label: 'Overview', to: '/dashboard' },
  { label: 'Schedule', to: '/dashboard#bookings' },
  { label: 'Profile', to: '/members/' + user.value?.profileId },
  { label: 'Gate pass', to: '/dashboard#gate' },
  { label: 'Branches', to: '/branches' }
].map(link => ({ ...link, active: activeLink.value === link.to })))
</script>
