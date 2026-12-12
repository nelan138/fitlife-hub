<template>
  <section
    id="gate"
    tabindex="-1"
    class="grid gap-6 rounded-3xl bg-gate p-5 text-white sm:p-8 lg:grid-cols-[1.2fr_1fr] lg:gap-12 lg:p-12"
  >
    <div class="flex min-w-0 flex-col items-start justify-center gap-4">
      <p
        v-if="branch"
        class="font-medium text-lavender"
      >
        {{ branch.name }} · Gate {{ gate }}
      </p>

      <div
        class="max-w-full space-y-3"
        role="status"
      >
        <UIcon
          :name="result ? 'i-lucide-circle-check' : 'i-lucide-scan-line'"
          :class="result ? 'text-success' : 'text-lavender'"
          class="size-12"
        />

        <h2 class="font-headline text-[4rem] leading-tight font-semibold tracking-tight wrap-anywhere">
          {{ result || (direction === 'entry' ? 'Scan to enter' : 'Scan to exit') }}
        </h2>

        <p v-if="!result">
          Scan your pass with the gate reader or type the member ID printed below your QR code.
        </p>
      </div>

      <p class="text-sm text-lavender">
        {{ visit ? 'Checked in at ' + visit.branch + ' since ' + visit.entered.slice(11, 16) : 'Currently checked out' }}
      </p>

      <form
        novalidate
        class="w-full space-y-3"
        @submit.prevent="scan"
      >
        <fieldset
          class="grid gap-3 sm:grid-cols-2"
          :disabled="scanning"
        >
          <legend class="sr-only">
            Gate location and scan details
          </legend>

          <UFormField
            :ui="{ label: 'text-white' }"
            label="Branch"
          >
            <USelect
              v-model="branchId"
              :items="branches"
              label-key="name"
              value-key="id"
              :disabled="scanning"
              @change="emit('change')"
            />
          </UFormField>

          <UFormField
            :ui="{ label: 'text-white' }"
            label="Gate code"
          >
            <UInput
              v-model.trim="gate"
              maxlength="10"
              required
              @input="emit('change')"
            />
          </UFormField>

          <UFormField
            :ui="{ label: 'text-white' }"
            label="Direction"
          >
            <USelect
              v-model="direction"
              :items="directions"
              :disabled="scanning"
              @change="emit('change')"
            />
          </UFormField>

          <UFormField
            :ui="{ label: 'text-white' }"
            label="Member ID"
          >
            <UInput
              v-model.trim="cardId"
              type="text"
              inputmode="numeric"
              maxlength="10"
              required
              autocomplete="off"
              placeholder="Scan or enter ID"
              @input="emit('change')"
            />
          </UFormField>
        </fieldset>

        <p
          v-if="branch"
          class="text-sm text-lavender"
        >
          Branch hours {{ branch.opens }}–{{ branch.closes }}
        </p>

        <UButton
          v-if="branchError"
          label="Reload branches"
          type="button"
          color="neutral"
          variant="outline"
          @click="emit('retry')"
        />

        <UButton
          v-else
          type="submit"
          :label="direction === 'entry' ? 'Record entry' : 'Record exit'"
          icon="i-lucide-scan-line"
          color="neutral"
          class="bg-white text-ink hover:bg-lavender disabled:bg-lavender"
          :loading="scanning"
          :disabled="!branchId || !gate || !cardId"
        />
      </form>
    </div>

    <div class="grid content-center justify-items-center gap-3 rounded-2xl bg-lavender px-5 py-6 text-ink">
      <img
        :src="qr"
        width="240"
        height="240"
        class="w-full max-w-60 rounded-xl bg-white"
        alt="Member ID QR code"
      >

      <p class="text-center font-medium">
        {{ memberName }} · Member ID {{ memberId }}
      </p>
    </div>
  </section>
</template>

<script setup lang="ts">
import type { MemberDashboardData } from '#shared/types/member-dashboard'
import { gateEntry } from '#shared/club-input'
import { renderSVG } from 'uqr'
import type { TrainingBranch } from '#shared/types/training'

const props = defineProps<{
  memberId: number
  memberName: string
  visit?: MemberDashboardData['visits'][number]
  branches: TrainingBranch[]
  branchError: boolean
  scanning: boolean
  result: string
}>()

const emit = defineEmits<{
  scan: [direction: 'entry' | 'exit', branchId: number, gate: string]
  invalid: [message: string]
  change: []
  retry: []
}>()

const qr = computed(function () {
  return 'data:image/svg+xml,' + encodeURIComponent(renderSVG(String(props.memberId), { border: 4 }))
})

const selectedBranch = ref<number>()

const branchId = computed({
  get() {
    return selectedBranch.value ?? props.visit?.branchId ?? props.branches[0]?.id
  },
  set(value: number | undefined) {
    selectedBranch.value = value
  }
})

const branch = computed(function () {
  return props.branches.find(function (item) {
    return item.id === branchId.value
  })
})

const directions: { label: string, value: 'entry' | 'exit' }[] = [
  { label: 'Entry', value: 'entry' },
  { label: 'Exit', value: 'exit' }
]

const selectedDirection = ref<'entry' | 'exit'>()

const direction = computed({
  get() {
    return selectedDirection.value ?? (props.visit ? 'exit' : 'entry')
  },
  set(value: 'entry' | 'exit') {
    selectedDirection.value = value
  }
})

const gate = ref('G01')
const cardId = ref('')

function scan() {
  if (props.scanning || !branch.value || !gate.value) return
  if (!/^[0-9]+$/.test(cardId.value)) return emit('invalid', 'Enter the digits printed below your QR code.')
  if (Number(cardId.value) !== props.memberId) return emit('invalid', 'Scan your own member pass.')

  const result = gateEntry.safeParse({ branchId: branch.value.id, device: gate.value })
  if (!result.success) return emit('invalid', 'Enter a gate code of up to 10 printable ASCII characters.')

  emit('scan', direction.value, result.data.branchId, result.data.device)
  cardId.value = ''
  selectedDirection.value = undefined
}
</script>
