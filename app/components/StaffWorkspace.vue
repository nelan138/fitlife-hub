<template>
  <main class="mx-auto min-h-svh max-w-6xl space-y-6 px-4 pb-8 sm:px-8">
    <header class="flex items-center justify-between gap-4 border-b border-default py-4">
      <NuxtLink
        to="/dashboard"
        class="font-display text-2xl font-extrabold text-highlighted uppercase italic"
      >
        FitLife <span class="text-primary">Hub</span>
      </NuxtLink>

      <UButton
        label="Sign out"
        color="neutral"
        variant="outline"
        icon="i-lucide-log-out"
        @click="signOut"
      />
    </header>

    <section class="space-y-5 rounded-3xl bg-blush p-6 text-ink sm:p-10">
      <h1 class="font-headline text-5xl leading-none font-semibold sm:text-6xl">
        {{ title }}
      </h1>

      <p>Signed in as {{ user?.name }}</p>

      <UButton
        :to="to"
        :label="action"
        size="lg"
        trailing-icon="i-lucide-arrow-right"
        class="rounded-full bg-ink px-6 text-white hover:bg-ink/85"
      />
    </section>
  </main>
</template>

<script setup lang="ts">
defineProps<{ title: string, to: string, action: string }>()
const { user, clear } = useUserSession()

async function signOut() {
  await clear()
  await navigateTo('/login')
}
</script>
