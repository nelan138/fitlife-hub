<template>
  <form
    class="club-form"
    novalidate
    @submit.prevent="submit"
  >
    <UFormField
      label="Full name"
      required
    >
      <UInput
        v-model="form.name"
        name="name"
        maxlength="100"
        autocomplete="name"
        class="w-full"
      />
    </UFormField>

    <UFormField
      label="Phone number"
      required
    >
      <UInput
        v-model="form.phone"
        name="phone"
        type="tel"
        inputmode="numeric"
        maxlength="10"
        class="w-full"
      />
    </UFormField>

    <UFormField
      label="Citizen ID (CCCD)"
      required
    >
      <UInput
        v-model="form.nationalId"
        name="nationalId"
        inputmode="numeric"
        maxlength="12"
        class="w-full"
      />
    </UFormField>

    <UFormField
      label="Date of birth"
      required
    >
      <UInput
        v-model="form.birthDate"
        name="birthDate"
        type="date"
        class="w-full"
      />
    </UFormField>

    <UFormField
      label="Gender"
      required
    >
      <USelect
        v-model="form.gender"
        name="gender"
        :items="genders"
        placeholder="Choose a gender"
        class="w-full"
      />
    </UFormField>

    <UFormField
      label="Email"
      :required="member?.CoTaiKhoan || enableLogin"
    >
      <UInput
        v-model="form.email"
        name="email"
        type="email"
        maxlength="100"
        autocomplete="email"
        class="w-full"
      />
    </UFormField>

    <UCheckbox
      v-if="!member?.CoTaiKhoan"
      v-model="enableLogin"
      label="Enable member sign-in"
      class="sm:col-span-2"
    />

    <UFormField
      v-if="enableLogin"
      label="Sign-in password"
      required
    >
      <UInput
        v-model="password"
        name="password"
        type="password"
        autocomplete="new-password"
        class="w-full"
      />
    </UFormField>

    <div class="flex gap-3 sm:col-span-2">
      <UButton
        type="submit"
        :label="member ? 'Save changes' : 'Register member'"
        :loading="busy"
        color="neutral"
      />

      <UButton
        label="Cancel"
        variant="outline"
        color="neutral"
        :disabled="busy"
        @click="emit('cancel')"
      />
    </div>
  </form>
</template>

<script setup lang="ts">
import { memberProfileInput } from '#shared/member-profile-input'
import type { MemberProfile, MemberProfileInput } from '#shared/types/member'

const props = defineProps<{ member?: MemberProfile, busy: boolean }>()
const emit = defineEmits<{
  submit: [input: MemberProfileInput]
  invalid: [message: string]
  cancel: []
}>()

const genders = [
  { label: 'Male', value: 'Nam' },
  { label: 'Female', value: 'Nữ' },
  { label: 'Other', value: 'Khác' }
]
const form = ref({
  name: props.member?.HoTen ?? '',
  phone: props.member?.SDT ?? '',
  nationalId: props.member?.CCCD ?? '',
  birthDate: props.member?.NgaySinh ?? '',
  gender: props.member?.GioiTinh as string | undefined,
  email: props.member?.Email ?? ''
})
const enableLogin = ref(false)
const password = ref('')

function submit() {
  if (props.busy) return
  const result = memberProfileInput.safeParse({
    ...form.value,
    email: form.value.email.trim() || null,
    password: enableLogin.value ? password.value : undefined
  })
  if (!result.success) return emit('invalid', result.error.issues[0]?.message ?? 'Check the member details.')

  if (props.member?.CoTaiKhoan && !result.data.email) return emit('invalid', 'Enter the member’s sign-in email.')
  if (result.data.birthDate >= (props.member?.NgayDangKy ?? reportingToday()))
    return emit('invalid', 'Date of birth must be before registration.')

  emit('submit', result.data)
}
</script>
