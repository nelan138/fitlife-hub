<template>
  <div class="space-y-10 lg:space-y-16">
    <MemberNextSession :data="data" />

    <MemberDirectory :data="data" />

    <MemberGatePass
      :data="data"
      :branches="context?.branches ?? []"
      :branch-error="Boolean(error)"
      :scanning="scanning"
      :result="scanResult"
      @scan="scan"
      @invalid="scanDenied"
      @change="scanResult = ''"
      @retry="refresh()"
    />

    <MemberBookings :data="data" />

    <section
      aria-labelledby="activity-title"
      class="space-y-4 border-t border-default pt-6"
    >
      <div class="flex flex-wrap items-center justify-between gap-2">
        <h2
          id="activity-title"
          class="font-headline text-3xl font-semibold text-highlighted"
        >
          Recent activity
        </h2>

        <UButton
          to="/dashboard#history"
          label="View history"
          variant="link"
          trailing-icon="i-lucide-arrow-right"
        />
      </div>

      <ul
        v-if="data.history.length || data.visits.length"
        class="divide-y divide-default border-y border-default"
      >
        <li
          v-for="item in recentActivity(data)"
          :key="item.key"
          class="grid grid-cols-[auto_1fr] items-center gap-x-4 gap-y-1 py-3 sm:grid-cols-[auto_1fr_auto]"
        >
          <UIcon
            :name="item.icon"
            class="size-5 text-muted"
          />

          <div class="min-w-0">
            <strong>{{ item.title }}</strong>

            <p class="text-sm text-muted">
              {{ item.detail }}
            </p>
          </div>

          <time
            :datetime="item.at.replace(' ', 'T')"
            class="col-start-2 text-sm tabular-nums sm:col-start-3"
          >
            {{ item.at.slice(0, 16) }}
          </time>
        </li>
      </ul>

      <p
        v-else
        class="border-t border-default py-4 text-muted"
      >
        No PT sessions or club visits to show yet.
      </p>
    </section>
  </div>
</template>

<script setup lang="ts">
import type { MemberDashboardData } from '#shared/types/member-dashboard'

const props = defineProps<{ data: MemberDashboardData }>()
const training = useTrainingStore()
const toast = useToast()
const memberId = props.data.member.id
const { data: context, error, refresh } = await usePageData('training-branches-member-' + memberId, training.branches)
const scanResult = ref('')
const scanning = ref(false)

function scanDenied(message: string) {
  scanResult.value = ''
  toast.add({ title: 'Scan denied', description: message, color: 'error' })
}

async function scan(direction: 'entry' | 'exit', branch: number, gate: string) {
  if (scanning.value) return
  scanning.value = true
  scanResult.value = ''
  try {
    if (direction === 'entry') await training.enter(memberId, branch, gate)
    else await training.leave(memberId)
    scanResult.value = direction === 'entry' ? 'Entry recorded' : 'Exit recorded'
  } catch (error) {
    scanDenied(commerceFailure(error))
  } finally {
    await refreshNuxtData('member-dashboard-' + memberId)
    scanning.value = false
  }
}

function recentActivity({ history, visits }: MemberDashboardData) {
  const sessions = history.map(session => ({
    key: 'pt-' + session.id,
    icon: 'i-lucide-calendar-days',
    title: session.status === 'Hủy' ? 'Cancelled PT session' : 'PT session',
    detail: session.trainer + ' · ' + session.branch,
    at: session.starts
  }))

  const checkIns = visits.map(visit => ({
    key: 'visit-' + visit.branch + visit.entered,
    icon: 'i-lucide-scan-line',
    title: visit.exited ? 'Club check-out' : 'Club check-in',
    detail: visit.branch,
    at: visit.exited ?? visit.entered
  }))

  return [...sessions, ...checkIns].sort((a, b) => b.at.localeCompare(a.at)).slice(0, 4)
}
</script>
