import type { z } from 'zod'
import type { bookingRating, bookingRequest, commissionQuery, dateQuery, employeeTransfer, followUpQuery, gateEntry, invoiceRequest, periodQuery, productQuery, stockAdjustment } from '../club-input'

export type DateQuery = z.input<typeof dateQuery>

export type PeriodQuery = z.input<typeof periodQuery>

export type CommissionQuery = z.input<typeof commissionQuery>

export type FollowUpQuery = z.input<typeof followUpQuery>

export type ProductQuery = z.input<typeof productQuery>

export type GateEntry = z.input<typeof gateEntry>

export type BookingRequest = z.input<typeof bookingRequest>

export type BookingRating = z.input<typeof bookingRating>

export type StockAdjustment = z.input<typeof stockAdjustment>

export type EmployeeTransfer = z.input<typeof employeeTransfer>

export type InvoiceRequest = z.input<typeof invoiceRequest>

export type MemberEligibility = {
  CoQuyen: boolean
}

export type MemberVisit = {
  MaCN: number
  ThoiGianVao: string
  ThoiGianRa: string | null
}

export type TrainingBooking = {
  MaLH: number
  NgayGioTap: string
  TrangThai: string
  DiemDanhGia: number | null
  MaNV: number
  MaCN: number
}

export type MemberHistory = {
  visits: MemberVisit[]
  bookings: TrainingBooking[]
}

export type DailyVisit = {
  KhungGio: number
  MaHV: number
  HoTen: string
  ThoiGianVao: string
  ThoiGianRa: string | null
}

export type TrainerSlot = {
  GioTrong: number
}

export type TrainerBranch = {
  MaCN: number
}

export type BranchProduct = {
  MaSP: number
  TenSP: string
  LoaiSP: string
  GiaBan: number
  SoLuongTon: number
}

export type StockItem = {
  MaSP: number
  TenSP: string
  LoaiSP: string
  SoLuongTon: number
}

export type BranchRevenue = {
  DoanhThu: number | null
}

export type CompanyRevenue = {
  MaCN: number
  TenCN: string
  DoanhThu: number
}

export type OccupancyHour = {
  KhungGio: number
  SoHoiVien: number
  TyLeLapDay: number
}

export type TopPlan = {
  TenGoi: string
  DoanhThu: number
}

export type PlanSales = {
  MaGoi: number
  TenGoi: string
  SoLuongBan: number
}

export type ProductSales = {
  MaSP: number
  TenSP: string
  SoLuongBan: number
}

export type BestSellerReport = {
  plans: PlanSales[]
  products: ProductSales[]
}

export type ExpiringMembership = {
  MaHV: number
  NgayHetHan: string
}

export type InactiveMember = {
  MaHV: number
  LanVaoCuoi: string | null
}

export type FollowUpReport = {
  expiring: ExpiringMembership[]
  inactive: InactiveMember[]
}

export type TierDistribution = {
  Hang: string
  SoHoiVien: number
  TyLe: number
}

export type TrainerPerformance = {
  MaNV: number
  HoTen: string
  SoBuoiDay: number
  DiemTrungBinh: number | null
}

export type MonthlyCommission = {
  MaNV: number
  MaCN: number
  SoBuoi: number
  HoaHong: number
}

export type TrainerCommission = {
  MaCN: number
  SoBuoi: number
  HoaHong: number
}

export type WorkAssignment = {
  MaCN: number
  TenCN: string
  NgayBatDau: string
  NgayKetThuc: string | null
}

export type TrainerStatement = {
  commission: TrainerCommission[]
  assignments: WorkAssignment[]
}

export type CreatedInvoice = {
  MaHD: number
}

export type MaintenanceResult = { updated: number }
