<template>
  <UFormField
    label="Find a member"
    :help="member ? 'Member #' + member.id : undefined"
  >
    <USelectMenu
      v-model.nullable="member"
      :search-term="searchTerm"
      :search-input="{ placeholder: 'Member ID, phone, national ID or name', maxlength: 100, autocomplete: 'off' }"
      :items="status === 'success' ? matches : []"
      :loading="Boolean(query) && status === 'pending'"
      label-key="name"
      by="id"
      placeholder="Choose a member"
      size="lg"
      class="w-full"
      ignore-filter
      clear
      @update:search-term="search"
    >
      <template #item-description="{ item }">
        #{{ item.id }} · {{ item.phone }}
      </template>

      <template #empty>
        <span v-if="status === 'pending'">Searching…</span>

        <span
          v-else-if="error"
          role="alert"
        >Member search failed. Try again.</span>

        <span v-else>{{ searchTerm.trim() ? 'No matching members.' : 'Type to find a member.' }}</span>
      </template>
    </USelectMenu>
  </UFormField>
</template>

<script setup lang="ts">
import type { MemberMatch } from '#shared/types/member-record'

const member = defineModel<MemberMatch | null>({ required: true })
const searchTerm = ref('')
const query = computed(() => searchTerm.value.trim())

const { data: matches, status, error } = useAsyncData(
  'member-search-' + useId(),
  (_, { signal }): Promise<MemberMatch[]> => query.value
    ? $fetch('/api/members', { query: { q: query.value }, signal })
    : Promise.resolve([]),
  { watch: [query], default: () => [] }
)

function search(term: string) {
  searchTerm.value = term
  if (term) member.value = null
}
</script>
