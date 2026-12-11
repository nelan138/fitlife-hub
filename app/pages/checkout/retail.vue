<template>
  <NuxtLayout
    name="staff"
    title="Retail checkout"
  >
    <CommerceCheckout kind="retail" />
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['sales', 'manager'],
  staffLink: { label: 'Retail checkout', icon: 'i-lucide-shopping-bag' }
})
</script>
