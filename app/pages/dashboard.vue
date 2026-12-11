<template>
  <NuxtLayout
    v-if="user?.role === 'member'"
    v-slot="{ data }"
    name="member"
    title="Member dashboard"
    feature-heading
  >
    <MemberOverview :data="data" />
  </NuxtLayout>

  <NuxtLayout
    v-else-if="user"
    name="staff"
    :title="roleNames[user.role]"
  >
    <nav
      aria-label="Workspace destinations"
      class="grid gap-4 sm:grid-cols-2"
    >
      <NuxtLink
        v-for="link in links"
        :key="link.to"
        :to="link.to"
        class="group flex min-h-24 items-center gap-4 rounded-2xl border border-default p-5 hover:bg-blush"
      >
        <UIcon
          :name="link.icon"
          class="size-6 shrink-0 text-rose-accent"
        />

        <strong>{{ link.label }}</strong>

        <UIcon
          name="i-lucide-arrow-up-right"
          class="ml-auto size-4"
        />
      </NuxtLink>
    </nav>
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  alias: ['/gate', '/dashboard/gate', '/dashboard/bookings', '/dashboard/profile']
})

const { user } = useUserSession()
const links = useStaffNavigation()
</script>
