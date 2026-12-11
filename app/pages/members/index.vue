<template>
  <NuxtLayout
    name="staff"
    title="Members"
  >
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
          :disabled="busy"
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

      <ReceptionMemberForm
        :busy="busy"
        @submit="register"
        @invalid="toast.add({ title: $event, color: 'error' })"
        @cancel="registering = false"
      />
    </section>
  </NuxtLayout>
</template>

<script setup lang="ts">
import type { MemberProfileInput } from '#shared/types/member'

definePageMeta({
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Members', icon: 'i-lucide-contact' }
})

const { user } = useUserSession()
const registering = ref(false)
const busy = ref(false)
const store = useMemberStore()
const toast = useToast()

async function register(input: MemberProfileInput) {
  if (busy.value || user.value?.role !== 'reception') return
  busy.value = true
  try {
    const member = await store.register(input)
    registering.value = false
    toast.add({ title: 'Member registered.', color: 'success' })
    await navigateTo('/members/' + member.MaHV)
  } catch (error) {
    toast.add({ title: memberSaveError(error), color: 'error' })
  } finally {
    busy.value = false
  }
}
</script>
