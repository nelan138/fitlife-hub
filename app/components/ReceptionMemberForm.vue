<template>
  <form
    class="club-form"
    @submit.prevent="save"
  >
    <label class="club-field">
      Full name
      <input
        v-model.trim="form.name"
        required
        maxlength="100"
        autocomplete="name"
      >
    </label>

    <label class="club-field">
      Phone number
      <input
        v-model.trim="form.phone"
        type="tel"
        required
        inputmode="numeric"
        pattern="[0-9]{10}"
        maxlength="10"
        title="10 digits"
      >
    </label>

    <label class="club-field">
      National ID (CCCD)
      <input
        v-model.trim="form.nationalId"
        required
        inputmode="numeric"
        pattern="[0-9]{12}"
        maxlength="12"
        title="12 digits"
      >
    </label>

    <label class="club-field">
      Date of birth
      <input
        v-model="form.birthDate"
        type="date"
        required
      >
    </label>

    <label class="club-field">
      Gender
      <select
        v-model="form.gender"
        required
      >
        <option
          disabled
          value=""
        >Select gender</option>

        <option value="Nam">Male</option>

        <option value="Nữ">Female</option>

        <option value="Khác">Other</option>
      </select>
    </label>

    <label class="club-field">
      Email
      <input
        v-model.trim="form.email"
        type="email"
        maxlength="100"
        :required="member?.hasAccount || enableLogin"
      >
    </label>

    <label
      v-if="!member?.hasAccount"
      class="flex items-center gap-3 text-sm font-semibold sm:col-span-2"
    >
      <input
        v-model="enableLogin"
        type="checkbox"
        class="size-4"
      >
      Enable member sign-in
    </label>

    <label
      v-if="enableLogin"
      class="club-field"
    >
      Sign-in password
      <input
        v-model="password"
        type="password"
        minlength="8"
        maxlength="128"
        autocomplete="new-password"
        required
      >
    </label>

    <div class="flex flex-wrap items-center gap-4 sm:col-span-2">
      <button
        class="club-button"
        type="submit"
        :disabled="busy"
      >
        {{ busy ? 'Saving…' : member ? 'Save changes' : 'Register member' }}
      </button>

      <p
        v-if="message"
        role="status"
        :class="failed ? 'text-error' : 'text-success'"
      >
        {{ message }}
      </p>
    </div>
  </form>
</template>

<script setup lang="ts">
import type { ReceptionRecord } from '#shared/types/member-record'

const props = defineProps<{ member?: ReceptionRecord['member'] }>()
const emit = defineEmits<{ saved: [id: number] }>()
const form = reactive({
  name: '', phone: '', nationalId: '', birthDate: '', gender: '', email: ''
})
watch(() => props.member, (member) => {
  if (member) Object.assign(form, { name: member.name, phone: member.phone, nationalId: member.nationalId, birthDate: member.birthDate, gender: member.gender, email: member.email ?? '' })
}, { immediate: true })

const busy = ref(false)
const enableLogin = ref(false)
const password = ref('')
const message = ref('')
const failed = ref(false)

async function save() {
  if (busy.value) return
  busy.value = true
  failed.value = false
  message.value = ''
  try {
    const body = { ...form, password: enableLogin.value ? password.value : undefined }
    const result = props.member
      ? await $fetch('/api/members/' + props.member.id, { method: 'PUT', body })
      : await $fetch('/api/members', { method: 'POST', body })
    enableLogin.value = false
    password.value = ''
    message.value = 'Member details saved.'
    emit('saved', result.id)
  } catch (error) {
    failed.value = true
    message.value = (error as { data?: { statusMessage?: string } }).data?.statusMessage ?? 'Unable to save this member. Try again.'
  } finally {
    busy.value = false
  }
}
</script>
