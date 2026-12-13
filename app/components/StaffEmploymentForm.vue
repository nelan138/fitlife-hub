<template>
  <ClubSection
    v-if="!employee || employee.active"
    :title="staffId ? 'Employee contact and access' : 'Hire an employee'"
    class="club-panel"
  >
    <UButton
      v-if="!open"
      color="neutral"
      variant="outline"
      :label="staffId ? 'Manage employee' : 'New employee'"
      :disabled="!!busy"
      @click="open = true"
    />

    <template v-else>
      <form
        class="club-form"
        novalidate
        @submit.prevent="save"
      >
        <UFormField
          label="Full name"
          required
        >
          <UInput
            v-model.trim="form.name"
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
            v-model.trim="form.phone"
            type="tel"
            inputmode="numeric"
            maxlength="10"
            class="w-full"
          />
        </UFormField>

        <template v-if="!staffId">
          <UFormField
            label="Role"
            required
          >
            <USelect
              v-model="form.job"
              :items="roles"
              placeholder="Choose a role"
              class="w-full"
            />
          </UFormField>

          <UFormField
            label="Starting branch"
            required
          >
            <USelectMenu
              v-model="form.branchId"
              :items="branches"
              value-key="id"
              label-key="name"
              placeholder="Choose a branch"
              class="w-full"
            />
          </UFormField>

          <UFormField
            label="Monthly base salary (VND)"
            required
          >
            <UInput
              v-model="form.salary"
              type="number"
              min="1"
              max="2147483647"
              class="w-full"
            />
          </UFormField>
        </template>

        <UFormField
          label="Sign-in email"
          :required="!staffId || !!employee?.email"
        >
          <UInput
            v-model.trim="form.email"
            type="email"
            maxlength="100"
            class="w-full"
          />
        </UFormField>

        <UFormField
          v-if="!staffId || (!employee?.email && form.email)"
          label="Sign-in password"
          required
        >
          <UInput
            v-model="form.password"
            type="password"
            minlength="8"
            maxlength="128"
            autocomplete="new-password"
            class="w-full"
          />
        </UFormField>

        <div class="flex flex-wrap gap-3 sm:col-span-2">
          <UButton
            type="submit"
            color="neutral"
            :label="staffId ? 'Save contact details' : 'Hire employee'"
            :disabled="!!busy"
            :loading="busy === 'hire' || busy === 'update'"
          />

          <UButton
            color="neutral"
            variant="outline"
            label="Cancel"
            :disabled="!!busy"
            @click="cancel"
          />
        </div>
      </form>

      <UModal
        v-if="canEnd"
        :title="'End employment for ' + employee?.name + '?'"
        description="This employee will lose access immediately."
        :ui="{ title: 'font-headline text-xl', footer: 'flex-wrap gap-3' }"
      >
        <UButton
          label="End employment"
          color="error"
          variant="outline"
          :disabled="!!busy"
        />

        <template #footer="{ close }">
          <UButton
            label="Confirm end of employment"
            color="error"
            :loading="busy === 'end'"
            @click="emit('end')"
          />

          <UButton
            color="neutral"
            variant="outline"
            label="Keep employee active"
            :disabled="!!busy"
            @click="close"
          />
        </template>
      </UModal>
    </template>
  </ClubSection>
</template>

<script setup lang="ts">
import { staffHire, staffContact } from '#shared/staff-input'
import type { StaffProfile } from '#shared/types/reporting'

const props = defineProps<{
  employee?: StaffProfile['employee']
  busy: 'salary' | 'transfer' | 'update' | 'end' | 'hire' | null
  canEnd?: boolean
  branches?: { id: number, name: string }[]
}>()

const emit = defineEmits<{
  hire: [input: StaffHireInput]
  update: [input: StaffContactInput]
  end: []
  invalid: [message: string]
}>()

const staffId = computed(function () {
  return props.employee?.id
})

const open = ref(false)

const roles = [
  { label: 'Reception', value: 'reception' },
  { label: 'Trainer', value: 'trainer' },
  { label: 'Sales', value: 'sales' },
  { label: 'Branch manager', value: 'manager' }
]

const initial = {
  name: props.employee?.name ?? '', phone: props.employee?.phone ?? '', email: props.employee?.email ?? '',
  password: '', job: undefined as string | undefined, branchId: undefined as number | undefined, salary: undefined as number | undefined
}

const form = ref({ ...initial })

function cancel() {
  form.value = { ...initial }
  open.value = false
}

function save() {
  if (props.busy) return

  const { name, phone, email, password, branchId, salary, job } = form.value
  if ((!staffId.value || props.employee?.email) && !email) return emit('invalid', 'Enter the sign-in email.')
  if (!props.employee?.email && email && !password) return emit('invalid', 'Enter a password for the new account.')

  const contact = { name, phone, email: email || null, password: email && password ? password : undefined }
  if (staffId.value) {
    const result = staffContact.safeParse(contact)
    if (!result.success) return emit('invalid', result.error.issues[0]!.message)
    emit('update', result.data)
  } else {
    const result = staffHire.safeParse({ ...contact, branchId, salary, job })
    if (!result.success) return emit('invalid', result.error.issues[0]!.message)
    emit('hire', result.data)
  }
}
</script>
