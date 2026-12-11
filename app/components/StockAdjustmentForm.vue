<template>
  <form
    class="space-y-4"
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

    <label class="club-field">
      Stock operation
      <select
        v-model="operation"
        @change="quantity = null"
      >
        <option value="receive">Receive stock</option>

        <option value="adjust">Adjust stock</option>
      </select>
    </label>

    <label class="club-field">
      {{ operation === 'receive' ? 'Units received' : 'Quantity change (+ or −)' }}
      <input
        v-model.number="quantity"
        type="number"
        :min="operation === 'receive' ? 1 : -(stock)"
        :max="2147483647 - (stock)"
        step="1"
        required
      >
    </label>

    <p
      v-if="validChange"
      class="text-sm"
    >
      Projected stock <strong>{{ (stock) + Number(quantity) }} units</strong>
    </p>

    <div class="flex flex-wrap gap-2">
      <UButton
        type="submit"
        color="neutral"
        :disabled="!validChange || busy"
      >
        {{ operation === 'receive' ? 'Receive stock' : 'Apply adjustment' }}
      </UButton>

      <UButton
        type="button"
        color="neutral"
        variant="outline"
        @click="emit('cancel')"
      >
        Cancel
      </UButton>
    </div>
  </form>
</template>

<script setup lang="ts">
const props = defineProps<{ itemName: string, branchName: string, stock: number, busy: boolean }>()
const emit = defineEmits<{ submit: [quantity: number], cancel: [] }>()
const operation = ref<'receive' | 'adjust'>('receive')
const quantity = ref<number | string | null>(null)
const validChange = computed(() => {
  const delta = quantity.value
  if (typeof delta !== 'number' || !Number.isInteger(delta) || delta === 0) return false
  const stock = props.stock + delta
  return stock >= 0 && stock <= 2147483647 && (operation.value === 'adjust' || delta > 0)
})

function submit() {
  if (validChange.value && !props.busy && typeof quantity.value === 'number') emit('submit', quantity.value)
}
</script>
