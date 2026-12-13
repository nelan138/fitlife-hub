<template>
  <UHeader
    v-model:open="open"
    title="FitLife Hub"
    to="/"
    toggle-side="left"
    class="static h-auto border-0 bg-default print:hidden"
    :ui="{
      container: 'max-w-[1600px] flex-wrap gap-2 px-4 py-3 md:gap-5 md:px-10 md:py-5',
      title: 'font-display text-2xl sm:text-3xl font-extrabold uppercase italic',
      left: 'lg:flex-none',
      right: 'ml-auto min-w-0 lg:flex-none',
      header: 'flex-wrap gap-2 h-auto py-3'
    }"
  >
    <UNavigationMenu
      v-if="user?.role === 'member'"
      :items="links"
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
        class="mr-2 min-w-0 text-right text-sm font-semibold wrap-anywhere hover:underline"
      >
        {{ user.name }}
      </NuxtLink>

      <UButton
        label="Sign out"
        color="neutral"
        size="lg"
        class="shrink-0"
        @click="emit('signOut')"
      />
    </template>

    <template #body>
      <UNavigationMenu
        :items="links"
        orientation="vertical"
        color="neutral"
        @click="open = false"
      />
    </template>
  </UHeader>
</template>

<script setup lang="ts">
import type { NavigationMenuItem } from '@nuxt/ui'

defineProps<{ links: NavigationMenuItem[], user?: import('#auth-utils').User | null }>()
const emit = defineEmits<{ signOut: [] }>()
const open = ref(false)
</script>
