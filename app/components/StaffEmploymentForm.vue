<template>
  <section
    v-if="!employee || employee.active"
    class="club-panel"
  >
    <div class="flex flex-wrap items-center justify-between gap-3">
      <h2 class="font-headline text-2xl font-semibold">
        {{ staffId ? 'Employee contact and access' : 'Hire an employee' }}
      </h2>

      <UButton
        color="neutral"
        variant="outline"
        type="button"
        :aria-expanded="open"
        @click="open = !open"
      >
        {{ open ? 'Close' : staffId ? 'Manage employee' : 'New employee' }}
      </UButton>
    </div>

    <template v-if="open">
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
            maxlength="10"
            pattern="[0-9]{10}"
            title="10 digits"
          >
        </label>

        <template v-if="!staffId">
          <label class="club-field">
            Role
            <select
              v-model="form.job"
              required
            >
              <option
                value=""
                disabled
              >Choose a role</option>

              <option value="reception">Reception</option>

              <option value="trainer">Trainer</option>

              <option value="sales">Sales</option>

              <option value="manager">Branch manager</option>
            </select>
          </label>

          <label class="club-field">
            Starting branch
            <select
              v-model="form.branchId"
              required
            >
              <option
                :value="null"
                disabled
              >Choose a branch</option>

              <option
                v-for="branch in branches"
                :key="branch.id"
                :value="branch.id"
              >{{ branch.name }}</option>
            </select>
          </label>

          <label class="club-field">
            Monthly base salary (VND)
            <input
              v-model.number="form.salary"
              type="number"
              min="1"
              max="2147483647"
              required
            >
          </label>
        </template>

        <label class="club-field">
          Sign-in email
          <input
            v-model.trim="form.email"
            type="email"
            maxlength="100"
            :required="!staffId || !!employee?.email"
          >
        </label>

        <label
          v-if="!staffId || (!employee?.email && form.email)"
          class="club-field"
        >
          Sign-in password
          <input
            v-model="form.password"
            type="password"
            minlength="8"
            maxlength="128"
            autocomplete="new-password"
            required
          >
        </label>

        <div class="sm:col-span-2">
          <UButton
            type="submit"
            color="neutral"
            :disabled="busy"
          >
            {{ staffId ? 'Save contact details' : 'Hire employee' }}
          </UButton>
        </div>
      </form>

      <div
        v-if="staffId && staffId !== user?.profileId"
        class="space-y-3 border-t border-default pt-5"
      >
        <UButton
          v-if="!confirming"
          type="button"
          color="neutral"
          variant="outline"
          @click="confirming = true"
        >
          End employment
        </UButton>

        <template v-else>
          <p>End employment for {{ employee?.name }}? Their sign-in will close immediately.</p>

          <div class="flex flex-wrap gap-3">
            <UButton
              label="Confirm end of employment"
              color="error"
              class="rounded-full"
              :disabled="busy"
              @click="endEmployment"
            />

            <UButton
              color="neutral"
              variant="outline"
              type="button"
              @click="confirming = false"
            >
              Keep employee active
            </UButton>
          </div>
        </template>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import type { StaffProfile } from '#shared/types/reporting'
import { staffHire, staffContact } from '#shared/staff-input'
import type { StaffContactInput, StaffHireInput } from '#shared/staff-input'

const props = defineProps<{ employee?: StaffProfile['employee'], busy: boolean, branches?: { id: number, name: string }[] }>()
const emit = defineEmits<{
  hire: [input: StaffHireInput]
  update: [input: StaffContactInput]
  end: []
  invalid: [message: string]
}>()
const { user } = useUserSession()
const staffId = computed(() => props.employee?.id)
const open = ref(false)
const confirming = ref(false)
const form = ref({
  name: props.employee?.name ?? '', phone: props.employee?.phone ?? '', email: props.employee?.email ?? '',
  password: '', job: '', branchId: null as number | null, salary: null as number | null
})

function save() {
  const { name, phone, email, password, branchId, salary, job } = form.value
  const contact = { name, phone, email: email || null, password: password || undefined }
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

function endEmployment() {
  if (confirming.value) emit('end')
}
</script>
