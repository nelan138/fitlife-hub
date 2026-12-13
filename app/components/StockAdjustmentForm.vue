<template>
  <form
    class="space-y-4"
    novalidate
    @submit.prevent="submit"
  >
    <div class="space-y-1">
      <h2 class="font-headline text-xl font-semibold">
        {{ itemName }}
      </h2>

      <p class="text-sm text-muted">
        {{ stock }} units on hand · {{ branchName }}
      </p>
    </div>

    <UFormField label="Stock operation">
      <USelect
        :model-value="operation"
        :items="operations"
        :disabled="busy"
        class="w-full"
        @update:model-value="selectOperation"
      />
    </UFormField>

    <UFormField
      :label="operation === 'receive' ? 'Units received' : 'Quantity change (+ or −)'"
      required
    >
      <UInput
        v-model.number="quantity"
        type="number"
        :min="operation === 'receive' ? 1 : -stock"
        :max="2147483647 - stock"
        step="1"
        class="w-full"
        :disabled="busy"
        required
      />
    </UFormField>

    <p
      v-if="validChange"
      class="text-sm"
    >
      Projected stock <strong>{{ stock + Number(quantity) }} units</strong>
    </p>

    <div class="flex flex-wrap gap-2">
      <UButton
        type="submit"
        color="neutral"
        :loading="busy"
      >
        {{ operation === 'receive' ? 'Receive stock' : 'Apply adjustment' }}
      </UButton>

      <UButton
        type="button"
        color="neutral"
        variant="outline"
        :disabled="busy"
        @click="emit('cancel')"
      >
        Cancel
      </UButton>
    </div>
  </form>
</template>

<script setup lang="ts">
const props = defineProps<{ itemName: string, branchName: string, stock: number, busy: boolean }>()
const emit = defineEmits<{ submit: [quantity: number], cancel: [], invalid: [message: string] }>()

const operations: { label: string, value: 'receive' | 'adjust' }[] = [
  { label: 'Receive stock', value: 'receive' },
  { label: 'Adjust stock', value: 'adjust' }
]

const operation = ref<'receive' | 'adjust'>('receive')
const quantity = ref<number | string>('')

const validChange = computed(function () {
  const delta = quantity.value
  if (typeof delta !== 'number' || !Number.isInteger(delta) || delta === 0) return false
  const stock = props.stock + delta
  return stock >= 0 && stock <= 2147483647 && (operation.value === 'adjust' || delta > 0)
})

function selectOperation(value: 'receive' | 'adjust') {
  if (operation.value === value) return

  operation.value = value
  quantity.value = ''
}

function submit() {
  if (props.busy) return

  if (!validChange.value || typeof quantity.value !== 'number') {
    const message = operation.value === 'receive'
      ? 'Enter a positive whole number within the stock limit.'
      : 'Enter a nonzero whole number that keeps stock between 0 and 2147483647.'
    return emit('invalid', message)
  }

  emit('submit', quantity.value)
}
</script>
