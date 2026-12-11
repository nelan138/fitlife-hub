<template>
  <section
    id="gate"
    tabindex="-1"
    aria-label="Gate pass"
    class="grid gap-6 rounded-3xl bg-ink p-5 text-white sm:p-8 lg:grid-cols-[1.2fr_1fr] lg:gap-12 lg:p-12"
  >
    <div class="flex flex-col items-start justify-center gap-4">
      <p
        v-if="branch"
        class="font-medium text-lavender"
      >
        {{ branch.name }} · Gate {{ gate }}
      </p>

      <div
        class="space-y-3"
        aria-live="polite"
        aria-atomic="true"
      >
        <UIcon
          :name="result ? (result.failed ? 'i-lucide-circle-x' : 'i-lucide-circle-check') : 'i-lucide-scan-line'"
          :class="result ? (result.failed ? 'text-error' : 'text-success') : 'text-lavender'"
          class="size-12"
        />

        <h2 class="font-headline text-4xl leading-tight font-semibold lg:text-6xl">
          {{ result?.title ?? (direction === 'entry' ? 'Scan to enter' : 'Scan to exit') }}
        </h2>

        <p>{{ result?.detail ?? 'Scan your pass with the gate reader or type the member ID printed below your QR code.' }}</p>
      </div>

      <p class="text-sm text-lavender">
        {{ visit ? 'Checked in at ' + visit.branch + ' since ' + visit.entered.slice(11, 16) : 'Currently checked out' }}
      </p>

      <form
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

          <label class="club-field">
            Branch
            <select
              v-model="branchId"
              required
              @change="result = null"
            >
              <option
                v-for="place in context?.branches"
                :key="place.id"
                :value="place.id"
              >{{ place.name }}</option>
            </select>
          </label>

          <label class="club-field">
            Gate code
            <input
              v-model.trim="gate"
              maxlength="10"
              required
              @input="result = null"
            >
          </label>

          <label class="club-field">
            Direction
            <select
              v-model="direction"
              @change="result = null"
            >
              <option value="entry">Entry</option>

              <option value="exit">Exit</option>
            </select>
          </label>

          <label class="club-field">
            Member ID
            <input
              v-model.trim="cardId"
              type="text"
              inputmode="numeric"
              pattern="[0-9]+"
              maxlength="10"
              required
              autocomplete="off"
              placeholder="Scan or enter ID"
              @input="result = null"
            >
          </label>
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
          @click="reloadBranches()"
        />

        <UButton
          v-else
          type="submit"
          :label="direction === 'entry' ? 'Record entry' : 'Record exit'"
          icon="i-lucide-scan-line"
          class="rounded-full bg-white px-5 text-ink hover:bg-lavender"
          :loading="scanning"
          :disabled="!branchId || !gate || !cardId"
        />
      </form>
    </div>

    <div class="grid content-center justify-items-center gap-3 rounded-2xl bg-white px-5 py-6 text-ink">
      <img
        :src="qr"
        width="240"
        height="240"
        class="w-full max-w-60 rounded-lg border-4 border-lavender"
        alt="Member ID QR code"
      >

      <p class="text-center font-medium">
        {{ data.member.name }} · Member ID {{ data.member.id }}
      </p>
    </div>
  </section>
</template>

<script setup lang="ts">
import type { MemberDashboardData } from '#shared/types/member-dashboard'
import { renderSVG } from 'uqr'
import { commerceFailure } from '~/utils/commerce'

const training = useTrainingStore()
const props = defineProps<{ data: MemberDashboardData }>()
const { data: context, error: branchError, refresh: reloadBranches } = await useAsyncData('training-branches-member-' + props.data.member.id, training.branches)
const toast = useToast()
const qr = computed(() => 'data:image/svg+xml,' + encodeURIComponent(renderSVG(String(props.data.member.id), { border: 4 })))
const visit = computed(() => props.data.visits.find(item => !item.exited))
const selectedBranch = ref<number>()
const branchId = computed({ get: () => selectedBranch.value ?? visit.value?.branchId ?? context.value?.branches[0]?.id, set: (value: number | undefined) => { selectedBranch.value = value } })
const branch = computed(() => context.value?.branches.find(item => item.id === branchId.value))
const selectedDirection = ref<'entry' | 'exit'>()
const direction = computed({ get: () => selectedDirection.value ?? (visit.value ? 'exit' : 'entry'), set: (value: 'entry' | 'exit') => { selectedDirection.value = value } })
const gate = ref('G01')
const cardId = ref('')
const scanning = ref(false)
const result = ref<{ failed: boolean, title: string, detail: string } | null>(null)

async function scan() {
  if (scanning.value || !branchId.value) return
  scanning.value = true
  result.value = null
  try {
    if (Number(cardId.value) !== props.data.member.id) throw new Error('Scan your own member pass.')
    if (direction.value === 'entry') await training.enter(props.data.member.id, branchId.value, gate.value)
    else await training.leave(props.data.member.id)
    result.value = { failed: false, title: direction.value === 'entry' ? 'Entry recorded' : 'Exit recorded', detail: '' }
    cardId.value = ''
    selectedDirection.value = undefined
  } catch (error) {
    toast.add({ title: 'Scan denied', description: Number(cardId.value) !== props.data.member.id ? 'Scan your own member pass.' : commerceFailure(error), color: 'error' })
  } finally {
    await refreshNuxtData('member-dashboard-' + props.data.member.id)
    scanning.value = false
  }
}
</script>
