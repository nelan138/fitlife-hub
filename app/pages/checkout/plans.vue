<template>
  <StaffPortal title="Service plan checkout">
    <CommerceCheckout kind="plan" />
  </StaffPortal>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Plan checkout', icon: 'i-lucide-tickets' }
})
</script>
