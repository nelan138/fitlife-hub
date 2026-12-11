<template>
  <section class="club-panel space-y-5">
    <h2 class="text-xl font-semibold">
      Employment changes
    </h2>

    <div class="grid gap-6 lg:grid-cols-2">
      <form
        class="club-form lg:grid-cols-[minmax(0,1fr)_auto]"
        @submit.prevent="saveSalary"
      >
        <label class="club-field">
          <span>Base salary (VND)</span>

          <input
            v-model.number="salary"
            type="number"
            min="1"
            max="999999999999"
            step="1"
            required
          >
        </label>

        <button
          type="submit"
          :disabled="busy"
          class="club-button"
        >
          Save salary
        </button>
      </form>

      <form
        class="club-form lg:grid-cols-[minmax(0,1fr)_auto]"
        @submit.prevent="transfer"
      >
        <label class="club-field">
          <span>Destination branch (effective today)</span>

          <select
            v-model="destination"
            required
          >
            <option
              value=""
              disabled
            >
              Select a branch
            </option>

            <option
              v-for="branch in profile.destinations"
              :key="branch.id"
              :value="String(branch.id)"
            >
              {{ branch.name }}
            </option>
          </select>
        </label>

        <button
          type="submit"
          class="club-secondary"
          :disabled="busy || !profile.destinations.length"
        >
          {{ profile.employee.branchId === null ? 'Assign branch' : 'Transfer employee' }}
        </button>
      </form>
    </div>

    <p
      v-if="failure"
      role="alert"
      class="text-sm font-semibold text-error"
    >
      {{ failure }}
    </p>

    <p
      v-if="message"
      role="status"
      class="text-sm font-semibold text-success"
    >
      {{ message }}
    </p>
  </section>
</template>

<script setup lang="ts">
import type { StaffProfile } from '#shared/types/reporting'

const props = defineProps<{ profile: StaffProfile }>()
const emit = defineEmits<{ saved: [] }>()
const salary = ref<number | null>(props.profile.employee.salary)
const destination = ref('')
const busy = ref(false)
const failure = ref('')
const message = ref('')

async function saveSalary() {
  await save('salary', { salary: salary.value }, 'Base salary updated.')
}

async function transfer() {
  const branch = props.profile.destinations.find(item => String(item.id) === destination.value)
  if (!branch) return
  if (await save('transfer', { branchId: branch.id }, 'Assignment updated to ' + branch.name + '.')) {
    destination.value = ''
  }
}

async function save(action: 'salary' | 'transfer', body: { salary: number | null } | { branchId: number }, success: string) {
  if (busy.value) return false
  busy.value = true
  failure.value = ''
  message.value = ''
  try {
    const base = '/api/reporting/staff/' + props.profile.employee.id
    await $fetch(base + '/' + action, { method: 'POST', body })
    message.value = success
    emit('saved')
    return true
  } catch (error) {
    failure.value = reportingFailure(error)
    return false
  } finally {
    busy.value = false
  }
}
</script>
