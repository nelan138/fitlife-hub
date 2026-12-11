<template>
  <StaffPortal title="Members">
    <section class="club-panel space-y-6">
      <div class="flex flex-wrap items-center justify-between gap-4">
        <h2 class="font-headline text-2xl font-semibold">
          Member directory
        </h2>

        <UButton
          v-if="user?.role === 'reception'"
          :label="registering ? 'Close registration' : 'Register a member'"
          color="neutral"
          variant="outline"
          @click="registering = !registering"
        />
      </div>

      <ClubMemberPicker v-slot="{ member }">
        <UButton
          :to="'/members/' + member.MaHV"
          label="View member"
          color="neutral"
          variant="outline"
        />
      </ClubMemberPicker>
    </section>

    <section
      v-if="registering && user?.role === 'reception'"
      class="club-panel"
    >
      <h2 class="font-headline text-2xl font-semibold">
        Register a member
      </h2>

      <ReceptionMemberForm @saved="id => navigateTo('/members/' + id)" />
    </section>
  </StaffPortal>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Members', icon: 'i-lucide-contact' }
})

const { user } = useUserSession()
const registering = ref(false)
</script>
