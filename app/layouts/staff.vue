<template>
  <div
    v-if="user"
    class="min-h-svh bg-default text-highlighted"
  >
    <PortalHeader
      :links="links"
      :user="user"
      @sign-out="signOut"
    />

    <div class="club-workspace">
      <UNavigationMenu
        :items="links"
        orientation="vertical"
        color="neutral"
        variant="link"
        aria-label="Staff navigation"
        class="sticky top-5 hidden rounded-3xl bg-blush p-3 lg:block print:hidden"
        :ui="{
          link: 'rounded-full px-4 py-2.5 font-semibold text-ink hover:bg-default data-active:bg-ink data-active:text-white',
          linkLeadingIcon: 'size-4 text-inherit'
        }"
      />

      <UMain class="club-body">
        <h1 class="portal-title">
          {{ title }}
        </h1>

        <slot />
      </UMain>
    </div>
  </div>
</template>

<script setup lang="ts">
const props = defineProps<{ title: string }>()
useHead(() => ({ title: props.title + ' · FitLife Hub' }))

const signOut = usePortalSignOut()
const { user } = useUserSession()
const links = useStaffNavigation()
</script>
