<template>
  <form
    class="flex flex-col gap-4 sm:flex-row sm:items-end"
    @submit.prevent="submit"
  >
    <UFormField
      v-if="!idOnly"
      label="Search by"
    >
      <USelect
        :model-value="field"
        :items="fields"
        size="xl"
        @update:model-value="changeField"
      />
    </UFormField>

    <UFormField
      :label="label"
      class="min-w-0 flex-1"
    >
      <UInput
        v-model="value"
        type="text"
        inputmode="numeric"
        autocomplete="off"
        size="xl"
        class="w-full"
        @update:model-value="emit('change')"
      />
    </UFormField>

    <UButton
      type="submit"
      :label="idOnly ? 'Use member ID' : 'Search'"
      :loading="loading"
      color="neutral"
      size="xl"
      class="min-h-11 justify-center rounded-full px-6"
    />
  </form>
</template>

<script setup lang="ts">
import type { MemberLookupQuery } from '#shared/types/member'

defineProps<{ idOnly?: boolean, loading?: boolean }>()

const emit = defineEmits<{
  search: [query: MemberLookupQuery]
  change: []
  invalid: [message: string]
}>()

const fields: { label: string, value: keyof MemberLookupQuery }[] = [
  { label: 'Member ID', value: 'memberId' },
  { label: 'Phone number', value: 'phone' },
  { label: 'Citizen ID (CCCD)', value: 'citizenId' }
]

const field = ref<keyof MemberLookupQuery>('memberId')
const value = ref('')
const label = computed(() => fields.find(item => item.value === field.value)?.label)

function changeField(next: keyof MemberLookupQuery) {
  if (field.value === next) return
  field.value = next
  value.value = ''
  emit('change')
}

function submit() {
  const input = value.value.trim()
  if (field.value === 'phone') {
    if (!/^\d{10}$/.test(input)) return emit('invalid', 'Enter a 10-digit phone number.')
    return emit('search', { phone: input })
  }

  if (field.value === 'citizenId') {
    if (!/^\d{12}$/.test(input)) return emit('invalid', 'Enter a 12-digit citizen ID.')
    return emit('search', { citizenId: input })
  }

  if (!/^\d+$/.test(input) || Number(input) < 1 || Number(input) > 2147483647)
    return emit('invalid', 'Enter a member ID from 1 to 2147483647.')

  emit('search', { memberId: input })
}
</script>
