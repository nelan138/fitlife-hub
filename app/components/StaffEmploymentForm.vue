<template>
  <section
    v-if="!employee || employee.active"
    class="club-panel"
  >
    <div class="flex flex-wrap items-center justify-between gap-3">
      <h2 class="font-headline text-2xl font-semibold">
        {{ staffId ? 'Employee contact and access' : 'Hire an employee' }}
      </h2>

      <button
        class="club-secondary"
        type="button"
        :aria-expanded="open"
        @click="open = !open"
      >
        {{ open ? 'Close' : staffId ? 'Manage employee' : 'New employee' }}
      </button>
    </div>

    <ReportingError
      v-if="error"
      :error="error"
      @retry="refresh()"
    />

    <template v-if="open && data && !error">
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
                v-for="branch in data.branches"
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
              max="999999999999"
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
          <button
            type="submit"
            class="club-button"
            :disabled="busy"
          >
            {{ staffId ? 'Save contact details' : 'Hire employee' }}
          </button>
        </div>
      </form>

      <div
        v-if="staffId && staffId !== user?.profileId"
        class="space-y-3 border-t border-default pt-5"
      >
        <button
          v-if="!confirming"
          type="button"
          class="club-secondary"
          @click="confirming = true"
        >
          End employment
        </button>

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

            <button
              class="club-secondary"
              type="button"
              @click="confirming = false"
            >
              Keep employee active
            </button>
          </div>
        </template>
      </div>
    </template>

    <p
      v-if="message"
      :role="failed ? 'alert' : 'status'"
      :class="failed ? 'text-error' : 'text-success'"
    >
      {{ message }}
    </p>
  </section>
</template>

<script setup lang="ts">
import type { EmploymentFormData } from '#shared/types/employment'
import { commerceFailure } from '~/utils/commerce'

const props = defineProps<{ staffId?: number }>()
const emit = defineEmits<{ changed: [] }>()
const { user } = useUserSession()
const endpoint = computed(() => props.staffId ? '/api/employment/' + props.staffId : '/api/employment')
const { data, error, refresh } = await useFetch<EmploymentFormData>(endpoint)
const employee = computed(() => data.value?.employee)
const open = ref(false)
const confirming = ref(false)
const busy = ref(false)
const message = ref('')
const failed = ref(false)
const form = reactive({
  name: '', phone: '', email: '', password: '', job: '', branchId: null as number | null, salary: null as number | null
})
watch(employee, (contact) => {
  if (contact) Object.assign(form, { name: contact.name, phone: contact.phone, email: contact.email || '' })
}, { immediate: true })
let hireRequest = ''

async function save() {
  if (busy.value) return
  busy.value = true
  failed.value = false
  message.value = ''
  try {
    const contact = { name: form.name, phone: form.phone, email: form.email, password: form.password || undefined }
    if (props.staffId) {
      await $fetch(endpoint.value, { method: 'PUT', body: contact })
      await refresh()
      message.value = 'Employee contact details saved.'
      emit('changed')
    } else {
      hireRequest ||= crypto.randomUUID()
      const result = await $fetch('/api/employment', {
        method: 'POST', body: { ...contact, branchId: form.branchId, salary: form.salary, job: form.job, requestId: hireRequest }
      })
      hireRequest = ''
      emit('changed')
      await navigateTo('/staff/' + result.id)
    }
    form.password = ''
  } catch (error) {
    failed.value = true
    message.value = commerceFailure(error)
  } finally {
    busy.value = false
  }
}

async function endEmployment() {
  if (!props.staffId || !confirming.value || busy.value) return
  busy.value = true
  message.value = ''
  try {
    await $fetch(endpoint.value, { method: 'DELETE', body: { confirm: true } })
    confirming.value = false
    open.value = false
    await refresh()
    emit('changed')
  } catch (error) {
    failed.value = true
    message.value = commerceFailure(error)
  } finally {
    busy.value = false
  }
}
</script>
