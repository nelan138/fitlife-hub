<template>
  <NuxtLayout
    name="staff"
    title="Teaching schedule"
  >
    <div class="flex flex-wrap items-end gap-3">
      <UFormField label="Date">
        <UInput
          v-model="day"
          type="date"
        />
      </UFormField>

      <UButton
        v-if="day"
        label="Show all booked sessions"
        variant="outline"
        color="neutral"
        @click="day = ''"
      />

      <UButton
        label="Refresh"
        variant="outline"
        color="neutral"
        icon="i-lucide-refresh-cw"
        :loading="pending"
        @click="refresh()"
      />
    </div>

    <p class="text-sm text-muted">
      {{ day ? 'Showing all your sessions on this date.' : 'Showing your booked sessions. Select a date to see completed or cancelled sessions.' }}
    </p>

    <UAlert
      v-if="notice"
      color="success"
      variant="subtle"
      icon="i-lucide-circle-check"
      :title="notice"
      role="status"
    />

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

    <ReportingTable
      v-else
      title="Assigned sessions"
      :columns="['Start time', 'Member', 'Branch', 'Status', 'Member rating', 'Action']"
      :empty="sessions?.length ? undefined : 'No assigned sessions. Try a different date.'"
    >
      <tr
        v-for="session in sessions"
        :key="session.id"
      >
        <td>{{ session.starts }}</td>

        <td>{{ session.member }}</td>

        <td>{{ session.branch }}</td>

        <td>{{ sessionStatus[session.status] }}</td>

        <td>{{ session.rating !== null ? session.rating + ' / 5' : session.status === 'Đã hoàn thành' ? 'Awaiting rating' : '—' }}</td>

        <td>
          <UButton
            v-if="session.canComplete"
            variant="outline"
            :disabled="busyId !== null"
            :loading="busyId === session.id"
            @click="complete(session.id)"
          >
            Mark complete

            <span class="sr-only">for {{ session.member }} on {{ session.starts }}</span>
          </UButton>
        </td>
      </tr>
    </ReportingTable>
  </NuxtLayout>
</template>

<script setup lang="ts">
import { commerceFailure } from '~/utils/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['trainer'],
  staffLink: { label: 'Teaching schedule', icon: 'i-lucide-calendar-days' }
})

const filters = usePageFilters()
const { user } = useUserSession()
const training = useTrainingStore()
const day = filters.field('date', '', /^\d{4}-\d{2}-\d{2}$/)
const busyId = ref<number | null>(null)
const notice = ref('')
const toast = useToast()
const { data: sessions, error, pending, refresh } = await usePageData('trainer-schedule-' + user.value?.profileId,
  () => training.schedule(user.value!.profileId, day.value || undefined), { watch: [day] })

async function complete(id: number) {
  if (busyId.value !== null) return
  busyId.value = id
  notice.value = ''
  try {
    await training.complete(id)
    notice.value = 'Session marked complete.'
  } catch (error) {
    toast.add({ title: commerceFailure(error), color: 'error' })
  } finally {
    await refresh()
    busyId.value = null
  }
}
</script>
