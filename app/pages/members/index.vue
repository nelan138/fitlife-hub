<template>
  <StaffPortal title="Members">
    <section class="club-panel">
      <div class="flex flex-wrap items-center justify-between gap-4">
        <h2 class="font-headline text-2xl font-semibold">
          Member directory
        </h2>

        <button
          v-if="user?.role === 'reception'"
          class="club-secondary"
          type="button"
          :aria-expanded="registering"
          aria-controls="new-member"
          @click="registering = !registering"
        >
          {{ registering ? 'Close registration' : 'Register a member' }}
        </button>
      </div>

      <form
        role="search"
        class="flex flex-wrap items-end gap-3"
        @submit.prevent="find"
      >
        <label class="club-field min-w-0 flex-1">
          Search members
          <input
            v-model.trim="query"
            type="search"
            placeholder="Member ID, phone, national ID or name"
            maxlength="100"
          >
        </label>

        <button
          class="club-button"
          type="submit"
        >
          Search
        </button>
      </form>

      <p
        v-if="error"
        role="alert"
        class="text-error"
      >
        Couldn’t load members. Search again to retry.
      </p>

      <p
        v-else-if="!members?.length"
        role="status"
        class="text-muted"
      >
        No matching members.
      </p>

      <div
        v-else
        class="club-table-wrap"
      >
        <table class="club-table">
          <thead>
            <tr>
              <th scope="col">
                Member
              </th>

              <th scope="col">
                Member ID
              </th>

              <th scope="col">
                Phone
              </th>
            </tr>
          </thead>

          <tbody>
            <tr
              v-for="member in members"
              :key="member.id"
            >
              <td><NuxtLink :to="'/members/' + member.id">{{ member.name }}</NuxtLink></td>

              <td>#{{ member.id }}</td>

              <td>{{ member.phone }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>

    <section
      v-if="registering && user?.role === 'reception'"
      id="new-member"
      class="club-panel"
    >
      <h2 class="font-headline text-2xl font-semibold">
        Register a member
      </h2>

      <ReceptionMemberForm @saved="id => navigateTo('/members/' + id)" />
    </section>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { MemberMatch } from '#shared/types/member-record'

definePageMeta({
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Members', icon: 'i-lucide-contact' }
})

const { user } = useUserSession()
const registering = ref(false)
const query = ref('')
const applied = ref('')
const { data: members, error, refresh } = await useFetch<MemberMatch[]>('/api/members', {
  query: { q: applied },
  watch: false
})

async function find() {
  applied.value = query.value
  await refresh()
}
</script>
