<template>
  <ClubSection
    title="Employment changes"
    class="club-panel space-y-5"
  >
    <div class="grid gap-6 lg:grid-cols-2">
      <form
        class="club-form lg:grid-cols-[minmax(0,1fr)_auto]"
        novalidate
        @submit.prevent="saveSalary"
      >
        <UFormField
          label="Base salary (VND)"
          required
        >
          <UInput
            v-model="salary"
            type="number"
            min="1"
            max="2147483647"
            step="1"
            class="w-full"
          />
        </UFormField>

        <UButton
          type="submit"
          label="Save salary"
          :loading="busy === 'salary'"
          :disabled="!!busy"
          color="neutral"
        />
      </form>

      <form
        class="club-form lg:grid-cols-[minmax(0,1fr)_auto]"
        novalidate
        @submit.prevent="transfer"
      >
        <UFormField
          label="Destination branch (effective today)"
          required
        >
          <USelectMenu
            v-model="destination"
            :items="profile.destinations"
            label-key="name"
            value-key="id"
            placeholder="Select a branch"
            class="w-full"
          />
        </UFormField>

        <UButton
          type="submit"
          color="neutral"
          variant="outline"
          :label="profile.employee.branchId === null ? 'Assign branch' : 'Transfer employee'"
          :loading="busy === 'transfer'"
          :disabled="!!busy || !profile.destinations.length"
        />
      </form>
    </div>
  </ClubSection>
</template>

<script setup lang="ts">
import type { StaffProfile } from '#shared/types/reporting'

const props = defineProps<{ profile: StaffProfile, busy: 'salary' | 'transfer' | 'update' | 'end' | null }>()
const emit = defineEmits<{ salary: [amount: number], transfer: [branchId: number], invalid: [message: string] }>()
const salary = ref(props.profile.employee.salary)
const destination = ref<number>()

function saveSalary() {
  if (props.busy) return

  if (!salary.value || !Number.isInteger(salary.value) || salary.value < 1 || salary.value > 2147483647)
    return emit('invalid', 'Enter a whole salary from 1 to 2,147,483,647 VND.')

  emit('salary', salary.value)
}

function transfer() {
  if (props.busy) return

  const branch = props.profile.destinations.find(function (item) {
    return item.id === destination.value
  })
  if (!branch) return emit('invalid', 'Choose a destination branch.')

  emit('transfer', branch.id)
}
</script>
