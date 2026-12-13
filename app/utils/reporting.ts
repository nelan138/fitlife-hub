import { periodQuery } from '#shared/club-input'

const clubDate = new Intl.DateTimeFormat('en-CA', {
  timeZone: 'Asia/Ho_Chi_Minh', year: 'numeric', month: '2-digit', day: '2-digit'
})

const displayDate = new Intl.DateTimeFormat('en-GB', {
  timeZone: 'UTC', year: 'numeric', month: 'short', day: 'numeric'
})

const vnd = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' })

const titles: Record<string, string> = {
  'HLV': 'Trainer',
  'Lễ tân': 'Reception',
  'Nhân viên bán hàng': 'Sales',
  'Quản lý chi nhánh': 'Branch manager',
  'Ban giám đốc': 'Executive'
}

export const reportMonthPattern = /^(?!0000|9999)\d{4}-(0[1-9]|1[0-2])$/

export function reportingToday() {
  return clubDate.format(new Date())
}

// Ngày mai theo giờ của câu lạc bộ: sp_DieuChuyenNhanVien chỉ nhận ngày chuyển sau hôm nay.
export function reportingTomorrow() {
  const next = new Date(reportingToday() + 'T00:00:00Z')
  next.setUTCDate(next.getUTCDate() + 1)
  return next.toISOString().slice(0, 10)
}

export function reportingDateLabel(date: string) {
  return displayDate.format(new Date(date + 'T00:00:00Z'))
}

export function reportingRange(start: string, end: string) {
  return start === end ? reportingDateLabel(start) : reportingDateLabel(start) + ' – ' + reportingDateLabel(end)
}

export function reportingMoney(value: number) {
  return vnd.format(value)
}

export function reportingJob(title: string) {
  return titles[title] ?? title
}

export function reportingFailure(error: unknown) {
  const failure = error as { data?: { statusMessage?: string }, statusMessage?: string } | null
  return failure?.data?.statusMessage ?? failure?.statusMessage ?? 'Could not reach FitLife. Please try again.'
}

export function reportingMonthLabel(month: string) {
  return new Intl.DateTimeFormat('en-GB', {
    month: 'long', year: 'numeric', timeZone: 'UTC'
  }).format(new Date(month + '-01T00:00:00Z'))
}

export function validBranchId(value?: number): value is number {
  return value !== undefined && Number.isInteger(value) && value >= 1 && value <= 2147483647
}

export function validReportPeriod(from: string, to: string) {
  return from >= '0001-01-01' && periodQuery.safeParse({ from, to }).success
}
