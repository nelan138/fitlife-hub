<template>
  <MemberDashboard v-if="user?.role === 'member'" />

  <StaffWorkspace
    v-else-if="user"
    :title="titles[path] ?? 'Dashboard'"
    :to="path === '/dashboard' ? landingPage[user.role] : '/dashboard'"
    :action="path === '/dashboard' ? titles[landingPage[user.role]] ?? 'Open workspace' : 'Back to dashboard'"
  />
</template>

<script setup lang="ts">
import { landingPage } from '#shared/access'

definePageMeta({
  alias: [
    '/members',
    '/teaching',
    '/checkout/retail',
    '/reports/branch',
    '/reports/company'
  ]
})

const titles: Record<string, string> = {
  '/dashboard': 'Dashboard',
  '/members': 'Members',
  '/teaching': 'Teaching schedule',
  '/checkout/retail': 'Retail checkout',
  '/reports/branch': 'Branch reports',
  '/reports/company': 'Company reports'
}

const route = useRoute()
const path = computed(() => route.path.replace(/\/$/, ''))
const { user } = useUserSession()
</script>
