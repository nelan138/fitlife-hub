<template>
  <ClubSection
    title="My invoices"
    class="space-y-5"
  >
    <div
      v-if="receipt"
      class="space-y-4"
    >
      <UButton
        type="button"
        color="neutral"
        variant="outline"
        @click="receipt = null"
      >
        Back to my invoices
      </UButton>

      <CommerceReceipt
        :receipt="receipt"
        @print="printCommerceReceipt"
      />
    </div>

    <template v-else>
      <UButton
        v-if="error"
        label="Try again"
        variant="outline"
        @click="refresh()"
      />

      <USkeleton
        v-else-if="pending"
        class="h-32 rounded-2xl"
      />

      <div
        v-else-if="!data?.items.length"
        class="space-y-3"
      >
        <p class="text-muted">
          {{ page === 1 ? 'No invoices yet.' : 'No more invoices.' }}
        </p>

        <UButton
          v-if="page === 1"
          label="Explore branches and plans"
          to="/branches"
          color="neutral"
          variant="outline"
        />
      </div>

      <ul
        v-else
        class="divide-y divide-default border-y border-default"
      >
        <li
          v-for="row in data?.items ?? []"
          :key="row.id"
        >
          <UButton
            color="neutral"
            variant="ghost"
            class="w-full flex-wrap justify-between gap-4 rounded-xl px-2 py-4 text-left whitespace-normal hover:bg-blush"
            :loading="opening === row.id"
            :disabled="opening !== null"
            type="button"
            @click="open(row.id)"
          >
            <span class="min-w-0 wrap-anywhere">
              <strong>{{ row.kind === 'plan' ? 'Service plan' : 'Retail' }} invoice #{{ row.id }}</strong>

              <span class="block text-sm text-muted">
                {{ row.branch }} · {{ row.issued }}
              </span>
            </span>

            <span class="ml-auto text-right font-semibold tabular-nums">{{ commerceMoney(row.total) }}</span>
          </UButton>
        </li>
      </ul>

      <USkeleton
        v-if="opening !== null"
        class="h-64 rounded-3xl"
      />

      <div
        v-if="page > 1 || data?.hasMore"
        class="flex items-center gap-3"
      >
        <UButton
          color="neutral"
          variant="outline"
          type="button"
          :disabled="page === 1 || pending || opening !== null"
          @click="page--"
        >
          Previous
        </UButton>

        <span>Page {{ page }}</span>

        <UButton
          color="neutral"
          variant="outline"
          type="button"
          :disabled="!data?.hasMore || pending || opening !== null"
          @click="page++"
        >
          Next
        </UButton>
      </div>
    </template>
  </ClubSection>
</template>

<script setup lang="ts">
const toast = useToast()
const page = ref(1)
const receipt = ref<CommerceReceipt | null>(null)
const opening = ref<number | null>(null)
const store = useCommerceStore()
const { user } = useUserSession()

const { data, pending, error, refresh } = await usePageData('member-invoices-' + user.value?.profileId,
  function () {
    return store.invoices(page.value)
  }, { watch: [page] })

async function open(id: number) {
  if (opening.value !== null) return

  opening.value = id

  try {
    receipt.value = await store.receipt(id)
  } catch (error) {
    toast.add({ title: commerceFailure(error), color: 'error' })
  } finally {
    opening.value = null
  }
}
</script>
