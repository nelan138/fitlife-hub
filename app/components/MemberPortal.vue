<template>
  <div class="min-h-svh bg-default text-highlighted">
    <header class="portal-header">
      <UButton
        class="md:hidden"
        color="neutral"
        variant="ghost"
        :icon="menuOpen ? 'i-lucide-x' : 'i-lucide-menu'"
        aria-label="Member menu"
        aria-controls="member-navigation"
        :aria-expanded="menuOpen"
        @click="menuOpen = !menuOpen"
      />

      <NuxtLink
        to="/dashboard"
        class="font-display text-3xl font-extrabold uppercase italic"
      >
        FitLife Hub
      </NuxtLink>

      <nav
        id="member-navigation"
        aria-label="Member navigation"
        :class="menuOpen ? 'flex' : 'hidden'"
        class="portal-menu md:flex"
        @keydown.esc="closeMenu"
      >
        <NuxtLink
          v-for="link in links"
          :key="link.to"
          :to="link.to"
          exact-active-class="underline decoration-rose-accent underline-offset-8"
          class="rounded-lg px-3 py-2 text-sm font-semibold hover:bg-elevated"
          @click="menuOpen = false"
        >
          {{ link.label }}
        </NuxtLink>
      </nav>

      <UButton
        label="Sign out"
        class="min-h-12 justify-center rounded-full bg-ink px-6 font-semibold text-white hover:bg-ink/85 ml-auto"
        @click="signOut"
      />
    </header>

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

      <div
        v-if="error"
        role="alert"
        class="space-y-3"
      >
        <p>We couldn’t load your membership details.</p>

        <UButton
          label="Try again"
          variant="outline"
          @click="refresh()"
        />
      </div>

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

const { clear, user } = useUserSession()
const menuOpen = ref(false)
const dataKey = `member-dashboard-${user.value?.profileId}`
const { data, error, refresh } = await useFetch('/api/member/dashboard', { key: dataKey })

const links = computed(() => [
  { label: 'Overview', to: '/dashboard' },
  { label: 'Schedule', to: '/bookings' },
  { label: 'Profile', to: '/members/' + user.value?.profileId },
  { label: 'Gate pass', to: '/gate' }
])

function closeMenu() {
  menuOpen.value = false
  document.querySelector<HTMLButtonElement>('[aria-controls="member-navigation"]')?.focus()
}

async function signOut() {
  await clear()
  clearNuxtData(dataKey)
  await navigateTo('/login')
}
</script>
