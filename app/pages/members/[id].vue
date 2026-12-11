<template>
  <NuxtLayout
    v-if="user?.role === 'member'"
    v-slot="{ data }"
    name="member"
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
        :member="data.member"
        :plans="data.plans"
      />
    </div>
  </NuxtLayout>

  <NuxtLayout
    v-else
    name="staff"
    :title="member?.HoTen ?? 'Member record'"
  >
    <NuxtLink
      to="/members"
      class="text-sm font-semibold text-primary"
    >Back to members</NuxtLink>

    <USkeleton
      v-if="loading"
      class="h-36 w-full rounded-3xl"
    />

    <section
      v-else-if="member"
      class="club-panel space-y-5"
    >
      <h2 class="font-headline text-xl font-semibold">
        Member #{{ member.MaHV }}
      </h2>

      <dl class="grid gap-5 sm:grid-cols-2">
        <div
          v-for="item in details"
          :key="item.label"
        >
          <dt class="text-sm text-muted">
            {{ item.label }}
          </dt>

          <dd class="font-semibold text-highlighted">
            {{ item.value }}
          </dd>
        </div>
      </dl>

      <UButton
        v-if="editable && !editing"
        label="Edit member"
        color="neutral"
        @click="editing = true"
      />

      <ReceptionMemberForm
        v-if="editable && editing"
        :member="editable"
        :busy="busy"
        @submit="update"
        @invalid="toast.add({ title: $event, color: 'error' })"
        @cancel="editing = false"
      />
    </section>

    <UButton
      v-else-if="failed"
      label="Retry lookup"
      color="neutral"
      variant="outline"
      class="w-fit"
      @click="loadMember"
    />

    <p v-else>
      Member not found.
    </p>

    <section
      v-if="member"
      class="space-y-5"
    >
      <UButton
        label="View training history"
        color="neutral"
        variant="outline"
        :loading="historyLoading"
        @click="loadHistory"
      />

      <template v-if="history">
        <ReportingTable
          title="Club visits"
          :columns="['Branch', 'Entry', 'Exit']"
          :empty="history.visits.length ? undefined : 'No visits recorded.'"
        >
          <tr
            v-for="visit in history.visits"
            :key="visit.MaCN + visit.ThoiGianVao"
          >
            <td>#{{ visit.MaCN }}</td>

            <td>{{ visit.ThoiGianVao.slice(0, 16).replace('T', ' ') }}</td>

            <td>{{ visit.ThoiGianRa?.slice(0, 16).replace('T', ' ') ?? 'Checked in' }}</td>
          </tr>
        </ReportingTable>

        <ReportingTable
          title="PT bookings"
          :columns="['Start', 'Branch', 'Trainer', 'Status']"
          :empty="history.bookings.length ? undefined : 'No PT bookings recorded.'"
        >
          <tr
            v-for="booking in history.bookings"
            :key="booking.MaLH"
          >
            <td>{{ booking.NgayGioTap.slice(0, 16).replace('T', ' ') }}</td>

            <td>#{{ booking.MaCN }}</td>

            <td>#{{ booking.MaNV }}</td>

            <td>{{ sessionStatus[booking.TrangThai] ?? booking.TrangThai }}</td>
          </tr>
        </ReportingTable>
      </template>
    </section>
  </NuxtLayout>
</template>

<script setup lang="ts">
import type { MemberLookupResult, MemberProfile, MemberProfileInput } from '#shared/types/member'

definePageMeta({
  middleware: 'authorization',
  roles: ['member', 'reception', 'manager'],
  ownProfileRoles: ['member'],
  validate: route => /^\d+$/.test(String(route.params.id)) && Number(route.params.id) >= 1 && Number(route.params.id) <= 2147483647,
  key: route => route.path
})

const { user } = useUserSession()
const route = useRoute()
const invoices = computed(() => route.query.tab === 'invoices')
const store = useMemberStore()
const { data: history, loading: historyLoading, load: loadHistory } = useReportRequest(() => store.history(Number(route.params.id)))
const toast = useToast()
const member = ref<MemberLookupResult | null>(null)
const editable = ref<MemberProfile | null>(null)
const editing = ref(false)
const busy = ref(false)
const loading = ref(true)
const failed = ref(false)

const details = computed(() => {
  if (!member.value) return []

  return [
    { label: 'Phone number', value: member.value.SDT },
    { label: 'Citizen ID (CCCD)', value: member.value.CCCD },
    { label: 'Membership tier', value: member.value.TenHang ?? '—' },
    { label: 'Loyalty points', value: member.value.DiemLoyalty },
    { label: 'Spending in the past 12 months', value: commerceMoney(member.value.TongChiTieu12T) }
  ]
})

async function loadMember() {
  if (user.value?.role !== 'reception' && user.value?.role !== 'manager') return

  loading.value = true
  failed.value = false
  try {
    if (user.value.role === 'reception') {
      editable.value = await store.profile(Number(route.params.id))
      member.value = editable.value
    } else {
      const matches = await store.lookup({ memberId: String(route.params.id) })
      member.value = matches[0] ?? null
    }
  } catch (error) {
    if ((error as { statusCode?: number }).statusCode === 404) return
    failed.value = true
    toast.add({ title: 'Couldn’t load this member. Please try again.', color: 'error' })
  } finally {
    loading.value = false
  }
}

async function update(input: MemberProfileInput) {
  if (busy.value || user.value?.role !== 'reception' || !editable.value) return
  busy.value = true
  try {
    editable.value = await store.update(editable.value.MaHV, input)
    member.value = editable.value
    editing.value = false
    toast.add({ title: 'Member details saved.', color: 'success' })
  } catch (error) {
    toast.add({ title: memberSaveError(error), color: 'error' })
  } finally {
    busy.value = false
  }
}

onMounted(loadMember)
</script>
