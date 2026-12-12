<template>
  <NuxtLayout
    name="staff"
    title="Members"
  >
    <ClubSection
      title="Member directory"
      class="club-panel space-y-6"
    >
      <template #actions>
        <UButton
          v-if="user?.role === 'reception'"
          :label="registering ? 'Close registration' : 'Register a member'"
          color="neutral"
          variant="outline"
          :disabled="busy"
          @click="registering = !registering"
        />
      </template>

      <ClubMemberPicker v-slot="{ member }">
        <UButton
          :to="'/members/' + member.MaHV"
          label="View member"
          color="neutral"
          variant="outline"
        />
      </ClubMemberPicker>
    </ClubSection>

    <ClubSection
      v-if="registering && user?.role === 'reception'"
      title="Register a member"
      class="club-panel"
    >
      <ReceptionMemberForm
        :busy="busy"
        @submit="register"
        @invalid="toast.add({ title: $event, color: 'error' })"
        @cancel="registering = false"
      />
    </ClubSection>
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
