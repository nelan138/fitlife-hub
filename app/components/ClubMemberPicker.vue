<template>
  <div class="space-y-4">
    <MemberLookupForm
      :loading="loading"
      @search="find"
      @change="reset"
      @invalid="showError"
    />

    <div
      v-if="member"
      class="flex flex-wrap items-center justify-between gap-4 rounded-2xl bg-elevated p-4"
    >
      <div>
        <p class="font-semibold text-highlighted">
          {{ member.HoTen }}
        </p>

        <p class="text-sm text-muted">
          Member #{{ member.MaHV }} · {{ member.SDT }}
        </p>
      </div>

      <slot :member="member" />
    </div>

    <p
      v-else-if="empty"
      role="status"
      class="text-sm text-muted"
    >
      No member matches that value. Check the number or try another search field.
    </p>
  </div>
</template>

<script setup lang="ts">
import type { MemberLookupQuery, MemberLookupResult } from '#shared/types/member'

const emit = defineEmits<{ select: [id: number | null] }>()
const store = useMemberStore()
const toast = useToast()
const { user } = useUserSession()

const member = ref<MemberLookupResult | null>(null)
const loading = ref(false)
const empty = ref(false)
let searchNumber = 0

function reset() {
  searchNumber++
  member.value = null
  empty.value = false
  loading.value = false
  emit('select', null)
}

function showError(message: string) {
  toast.add({ title: message, color: 'error' })
}

async function find(query: MemberLookupQuery) {
  if (user.value?.role !== 'reception' && user.value?.role !== 'manager') return

  reset()
  const current = searchNumber
  loading.value = true

  try {
    const matches = await store.lookup(query)
    if (current !== searchNumber) return

    member.value = matches[0] ?? null
    empty.value = !member.value
    emit('select', member.value?.MaHV ?? null)
  } catch {
    if (current === searchNumber) showError('Member search failed. Please try again.')
  } finally {
    if (current === searchNumber) loading.value = false
  }
}
</script>
