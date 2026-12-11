<template>
  <MemberPortal
    v-if="user?.role === 'member'"
    v-slot="{ data }"
    title="My profile"
  >
    <div class="space-y-6">
      <nav
        aria-label="Profile sections"
        class="portal-switch"
      >
        <NuxtLink
          :to="route.path"
          :aria-current="!invoices ? 'page' : undefined"
          class="rounded-full px-4 py-2 aria-[current=page]:bg-default"
        >
          Membership
        </NuxtLink>

        <NuxtLink
          :to="{ path: route.path, query: { tab: 'invoices' } }"
          :aria-current="invoices ? 'page' : undefined"
          class="rounded-full px-4 py-2 aria-[current=page]:bg-default"
        >
          My invoices
        </NuxtLink>
      </nav>

      <MemberInvoices v-if="invoices" />

      <MemberMembership
        v-else
        :data="data"
      />
    </div>
  </MemberPortal>

  <StaffPortal
    v-else
    :title="record?.member.name ?? 'Member record'"
  >
    <div
      v-if="error"
      role="alert"
      class="space-y-3"
    >
      <p>{{ error.statusCode === 404 ? 'Member not found.' : 'Couldn’t load this member.' }}</p>

      <NuxtLink
        to="/members"
        class="club-secondary"
      >Back to members</NuxtLink>
    </div>

    <template v-else-if="record">
      <div class="flex flex-wrap items-center justify-between gap-4 rounded-3xl bg-blush p-5 text-ink">
        <p class="font-semibold">
          Member #{{ record.member.id }} · {{ record.member.tier ?? 'Unranked' }} · {{ record.member.points }} loyalty points
        </p>

        <span class="text-sm">Joined {{ record.member.joined }}</span>
      </div>

      <section
        v-if="user?.role === 'reception'"
        class="club-panel"
      >
        <h2 class="font-headline text-2xl font-semibold">
          Contact and identity
        </h2>

        <ReceptionMemberForm
          :member="record.member"
          @saved="refresh()"
        />
      </section>

      <section class="club-panel">
        <h2 class="font-headline text-2xl font-semibold">
          Purchased plans
        </h2>

        <ul
          v-if="record.plans.length"
          class="divide-y divide-default"
        >
          <li
            v-for="(plan, index) in record.plans"
            :key="index"
            class="flex flex-wrap justify-between gap-3 py-3"
          >
            <strong>{{ plan.name }} · {{ plan.branch }}</strong>

            <span>{{ plan.starts }} – {{ plan.expires }}</span>
          </li>
        </ul>

        <p
          v-else
          class="text-muted"
        >
          No plan purchases yet.
        </p>
      </section>
    </template>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { ReceptionRecord } from '#shared/types/member-record'

definePageMeta({
  middleware: 'authorization',
  roles: ['member', 'reception', 'manager'],
  ownProfileRoles: ['member'],
  validate: route => /^\d+$/.test(String(route.params.id)),
  key: route => route.path
})

const { user } = useUserSession()
const route = useRoute()
const invoices = computed(() => route.query.tab === 'invoices')
const api = useRequestFetch()
const { data: record, error, refresh } = await useAsyncData('record-' + route.params.id, async () => {
  if (user.value?.role === 'member') return null
  return api<ReceptionRecord>('/api/members/' + route.params.id)
})
</script>
