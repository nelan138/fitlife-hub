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
            max="2147483647"
            step="1"
            required
          >
        </label>

        <UButton
          type="submit"
          :disabled="busy"
          color="neutral"
        >
          Save salary
        </UButton>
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

        <UButton
          type="submit"
          color="neutral"
          variant="outline"
          :disabled="busy || !profile.destinations.length"
        >
          {{ profile.employee.branchId === null ? 'Assign branch' : 'Transfer employee' }}
        </UButton>
      </form>
    </div>
  </section>
</template>

<script setup lang="ts">
import type { StaffProfile } from '#shared/types/reporting'

const props = defineProps<{ profile: StaffProfile, busy: boolean }>()
const emit = defineEmits<{ salary: [amount: number], transfer: [branchId: number] }>()
const salary = ref<number | null>(props.profile.employee.salary)
const destination = ref('')

function saveSalary() {
  if (salary.value && Number.isInteger(salary.value) && salary.value > 0) emit('salary', salary.value)
}

function transfer() {
  const branch = props.profile.destinations.find(item => String(item.id) === destination.value)
  if (branch) emit('transfer', branch.id)
}
</script>
