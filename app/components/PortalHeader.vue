<template>
  <UHeader
    v-model:open="open"
    title="FitLife Hub"
    to="/dashboard"
    toggle-side="left"
    class="static h-auto border-0 bg-default print:hidden"
    :ui="{
      container: 'max-w-[1600px] gap-3 px-4 py-3 md:gap-10 md:px-10 md:py-5',
      title: 'font-display text-3xl font-extrabold uppercase italic',
      left: 'lg:flex-none',
      right: 'ml-auto lg:flex-none'
    }"
  >
    <UNavigationMenu
      v-if="user?.role === 'member'"
      :items="links"
      aria-label="Member navigation"
      color="neutral"
      variant="link"
      :ui="{ link: 'font-semibold data-active:underline data-active:decoration-rose-accent data-active:underline-offset-8' }"
    />

    <span
      v-else-if="user"
      class="border-l border-default pl-5 text-sm font-semibold text-muted"
    >
      {{ roleNames[user.role] }}
    </span>

    <template #right>
      <NuxtLink
        v-if="user && user.role !== 'member'"
        :to="'/staff/' + user.profileId"
        class="mr-2 hidden text-sm font-semibold hover:underline sm:block"
      >
        {{ user.name }}
      </NuxtLink>

      <UButton
        label="Sign out"
        color="neutral"
        size="lg"
        class="min-h-11 rounded-full px-5"
        @click="signOut"
      />
    </template>

    <template #body>
      <UNavigationMenu
        :items="links"
        :aria-label="user?.role === 'member' ? 'Member navigation' : 'Staff navigation'"
        orientation="vertical"
        color="neutral"
        @click="open = false"
      />
    </template>
  </UHeader>
</template>

<script setup lang="ts">
import type { NavigationMenuItem } from '@nuxt/ui'

defineProps<{ links: NavigationMenuItem[] }>()

const { user } = useUserSession()
const auth = useAuthStore()
const toast = useToast()
const open = ref(false)

async function signOut() {
  try {
    await auth.signOut()
    await navigateTo('/login', { replace: true })
  } catch {
    toast.add({ title: 'Unable to sign out. Please try again.', color: 'error' })
  }
}
</script>
