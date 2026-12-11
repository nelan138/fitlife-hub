<template>
  <MemberPortal
    v-slot="{ data }"
    title="My profile"
  >
    <MemberMembership
      :data="data"
      details
    />
  </MemberPortal>
</template>

<script setup lang="ts">
definePageMeta({
  validate: route => /^\d+$/.test(String(route.params.id)),
  middleware: () => {
    if (useUserSession().user.value?.role !== 'member') return navigateTo('/members')
  }
})
</script>
