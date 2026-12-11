## MemberLookupQuery

Tables involved: `HoiVien`

Properties: Exactly one string field. `memberId` matches `MaHV`, `phone` matches `SDT`, and `citizenId` matches `CCCD`. Phone and citizen ID preserve leading zeros.

Used by: `GET /api/members`, `MemberLookupForm`, `ClubMemberPicker`, and `useMemberStore().lookup()`.

## MemberLookupResult

Tables involved: `HoiVien`

Properties: `MaHV` (numeric member ID), `HoTen` (full name), `SDT` (phone), `CCCD` (citizen ID), `TenHang` (tier name or null), `DiemLoyalty` (points), and `TongChiTieu12T` (spending in the past 12 months).

Used by: `GET /api/members` and `useMemberStore().lookup()` return an array of this type. `ClubMemberPicker` and the staff view of `/members/:id` display a match.

## DateQuery

Tables involved: CongTac, ChiNhanh, LichHenPT, CheckIn

Properties: date (YYYY-MM-DD)

Used by: `GET /api/branches/:branchId/check-ins`, `GET /api/trainers/:trainerId/availability`, `GET /api/trainers/:trainerId/branches`, `GET /api/branches/:branchId/occupancy`, `useReportStore().visits()`, `useReportStore().branch()`.

## PeriodQuery

Tables involved: HoaDon, LichHenPT

Properties: from and to (inclusive YYYY-MM-DD dates in chronological order)

Used by: `GET /api/branches/:branchId/revenue`, `GET /api/branches/:branchId/best-sellers`, `GET /api/branches/:branchId/trainer-performance`, `GET /api/reports/revenue`, `useReportStore().branch()`, `useReportStore().company()`.

## CommissionQuery

Tables involved: LichHenPT, ChiTietHD_GDV, GoiDichVu

Properties: month (1–12), year (1–9999), optional rate (fixed at 10%), each as a digit string

Used by: `GET /api/reports/commissions`, `GET /api/trainers/:trainerId/statement`

## FollowUpQuery

Tables involved: HoaDon, CheckIn

Properties: expiringDays and absentDays (nonnegative integer day counts as digit strings, within the SQL INT and DATE ranges)

Used by: `GET /api/branches/:branchId/member-follow-ups`, `useReportStore().followUp()`.

## ProductQuery

Tables involved: SanPham, TonKho

Properties: keyword (up to 100 characters, empty string matches all)

Used by: `GET /api/branches/:branchId/products`

## GateEntry

Tables involved: CheckIn

Properties: branchId (positive integer), device (1–10 printable ASCII characters with a non-space character)

Used by: `POST /api/members/:memberId/check-ins`

## BookingRequest

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, LichHenPT

Properties: memberId, invoiceId, planId, trainerId, branchId (positive integers), startsAt (local YYYY-MM-DDTHH:00:00)

Used by: `POST /api/bookings`. TrainingBookingForm emits this request to TrainingBooking, which submits it through the training store.

## BookingRating

Tables involved: LichHenPT

Properties: score (integer from 1 to 5)

Used by: `PUT /api/members/:memberId/bookings/:bookingId/rating`

## StockAdjustment

Tables involved: TonKho

Properties: quantity (signed, nonzero integer stock change)

Used by: `POST /api/branches/:branchId/products/:productId/adjustments`

## EmployeeTransfer

Tables involved: CongTac, NhanVien

Properties: branchId (destination), startDate (YYYY-MM-DD)

Used by: `POST /api/staff/:staffId/transfers`

## InvoiceRequest

Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, TonKho

Properties: memberId, branchId, discount (nonnegative integer), paymentMethod (Tiền mặt, VNPay, or Thẻ), kind and nonempty items. Gói dịch vụ items contain planId and startDate. Sản phẩm items contain productId and quantity (1–32767).

Used by: `POST /api/invoices`. CommerceInvoiceForm validates the request and emits it to CommerceCheckout for submission.

## MemberEligibility

Tables involved: HoiVien, HoaDon, ChiTietHD_GDV, GoiDichVu

Properties: `CoQuyen: boolean`

Used by: `GET /api/members/:memberId/eligibility`

## MemberVisit

Tables involved: CheckIn

Properties: `MaCN: number`, `ThoiGianVao: string`, `ThoiGianRa: string|null`

Used by: `GET /api/members/:memberId/history`, `POST /api/members/:memberId/check-ins`, `POST /api/members/:memberId/check-out`, `PUT /api/members/:memberId/bookings/:bookingId/cancellation`, `PUT /api/members/:memberId/bookings/:bookingId/rating`

## TrainingBooking

Tables involved: LichHenPT, HoaDon

Properties: `MaLH: number`, `NgayGioTap: string`, `TrangThai: string`, `DiemDanhGia: number|null`, `MaNV: number`, `MaCN: number`

Used by: `GET /api/members/:memberId/history`, `POST /api/members/:memberId/check-ins`, `POST /api/members/:memberId/check-out`, `PUT /api/members/:memberId/bookings/:bookingId/cancellation`, `PUT /api/members/:memberId/bookings/:bookingId/rating`

## MemberHistory

Tables involved: CheckIn, LichHenPT, HoaDon

Properties: `visits: MemberVisit[]`, `bookings: TrainingBooking[]`

Used by: `GET /api/members/:memberId/history`, `useMemberStore().history()`, staff member detail.

## DailyVisit

Tables involved: CheckIn, HoiVien

Properties: `KhungGio: number`, `MaHV: number`, `HoTen: string`, `ThoiGianVao: string`, `ThoiGianRa: string|null`

Used by: `GET /api/branches/:branchId/check-ins`, `useReportStore().visits()`.

## TrainerSlot

Tables involved: CongTac, ChiNhanh, LichHenPT

Properties: `GioTrong: number`

Used by: `GET /api/trainers/:trainerId/availability`, `POST /api/bookings`

## TrainerBranch

Tables involved: CongTac

Properties: `MaCN: number`

Used by: `GET /api/trainers/:trainerId/branches`

## BranchProduct

Tables involved: SanPham, TonKho

Properties: `MaSP: number`, `TenSP: string`, `LoaiSP: string`, `GiaBan: number`, `SoLuongTon: number`

Used by: `GET /api/branches/:branchId/products`

## StockItem

Tables involved: SanPham, TonKho

Properties: `MaSP: number`, `TenSP: string`, `LoaiSP: string`, `SoLuongTon: number`

Used by: `GET /api/branches/:branchId/inventory`

## BranchRevenue

Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP

Properties: `DoanhThu: number|null`

Used by: `GET /api/branches/:branchId/revenue`, `useReportStore().branch()`.

## CompanyRevenue

Tables involved: ChiNhanh, HoaDon, ChiTietHD_GDV, ChiTietHD_SP

Properties: `MaCN: number`, `TenCN: string`, `DoanhThu: number`

Used by: `GET /api/reports/revenue`, `useReportStore().company()`.

## OccupancyHour

Tables involved: ChiNhanh, CheckIn

Properties: `KhungGio: number`, `SoHoiVien: number`, `TyLeLapDay: number`

Used by: `GET /api/branches/:branchId/occupancy`, `useReportStore().branch()`.

## TopPlan

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu

Properties: `TenGoi: string`, `DoanhThu: number`

Used by: `GET /api/reports/top-plans`, `useReportStore().company()`.

## PlanSales

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu

Properties: `MaGoi: number`, `TenGoi: string`, `SoLuongBan: number`

Used by: `GET /api/branches/:branchId/best-sellers`, `useReportStore().branch()`.

## ProductSales

Tables involved: HoaDon, ChiTietHD_SP, SanPham

Properties: `MaSP: number`, `TenSP: string`, `SoLuongBan: number`

Used by: `GET /api/branches/:branchId/best-sellers`, `useReportStore().branch()`.

## BestSellerReport

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, ChiTietHD_SP, SanPham

Properties: `plans: PlanSales[]`, `products: ProductSales[]`

Used by: `GET /api/branches/:branchId/best-sellers`, `useReportStore().branch()`.

## ExpiringMembership

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu

Properties: `MaHV: number`, `NgayHetHan: string`

Used by: `GET /api/branches/:branchId/member-follow-ups`, `useReportStore().followUp()`.

## InactiveMember

Tables involved: HoaDon, CheckIn

Properties: `MaHV: number`, `LanVaoCuoi: string|null`

Used by: `GET /api/branches/:branchId/member-follow-ups`, `useReportStore().followUp()`.

## FollowUpReport

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, CheckIn

Properties: `expiring: ExpiringMembership[]`, `inactive: InactiveMember[]`

Used by: `GET /api/branches/:branchId/member-follow-ups`, `useReportStore().followUp()`.

## TierDistribution

Tables involved: HoiVien

Properties: `Hang: string`, `SoHoiVien: number`, `TyLe: number`

Used by: `GET /api/reports/member-tiers`, `useReportStore().company()`.

## TrainerPerformance

Tables involved: LichHenPT, NhanVien

Properties: `MaNV: number`, `HoTen: string`, `SoBuoiDay: number`, `DiemTrungBinh: number|null`

Used by: `GET /api/branches/:branchId/trainer-performance`, `useReportStore().branch()`.

## MonthlyCommission

Tables involved: LichHenPT, ChiTietHD_GDV, GoiDichVu

Properties: `MaNV: number`, `MaCN: number`, `SoBuoi: number`, `HoaHong: number`

Used by: `GET /api/reports/commissions`

## TrainerCommission

Tables involved: LichHenPT, ChiTietHD_GDV, GoiDichVu

Properties: `MaCN: number`, `SoBuoi: number`, `HoaHong: number`

Used by: `GET /api/trainers/:trainerId/statement`

## WorkAssignment

Tables involved: CongTac, ChiNhanh

Properties: `MaCN: number`, `TenCN: string`, `NgayBatDau: string`, `NgayKetThuc: string|null`

Used by: `GET /api/trainers/:trainerId/statement`

## TrainerStatement

Tables involved: LichHenPT, ChiTietHD_GDV, GoiDichVu, CongTac, ChiNhanh

Properties: `commission: TrainerCommission[]`, `assignments: WorkAssignment[]`

Used by: `GET /api/trainers/:trainerId/statement`

## CreatedInvoice

Tables involved: HoaDon

Properties: `MaHD: number`

Used by: `POST /api/invoices`. CommerceInvoiceForm validates the request and emits it to CommerceCheckout for submission.

## LoginRequest

Tables involved: HoiVien, NhanVien

Properties: email (up to 100 characters) and password (1–1024 characters).

Used by: `useAuthStore().signIn()` and `POST /api/auth/login`.

## Role

Tables involved: HoiVien, NhanVien

Properties: One of member, reception, trainer, sales, manager, or executive.

Used by: SessionUser, route access metadata, and role-based landing pages.

## SessionUser

Tables involved: HoiVien, NhanVien

Properties: role, profileId (member or employee ID), and name.

Used by: `POST /api/auth/login` creates the session. Auth Utils exposes the user to page middleware and portals.

## MemberProfileInput

Tables involved: HoiVien, NhanVien (checks for a conflicting staff sign-in email)

Properties: name (1–100 characters), phone (10 digits), nationalId (12 digits), gender (Nam, Nữ, or Khác), birthDate (YYYY-MM-DD), optional email (up to 100 characters or null), and optional password (8–128 characters, for enabling sign-in).

Used by: `ReceptionMemberForm`, `useMemberStore().register()`, `useMemberStore().update()`, `POST /api/members`, and `PUT /api/members/:memberId`.

## MemberProfile

Tables involved: HoiVien

Properties: The fields of MemberLookupResult plus Email (nullable), GioiTinh, NgaySinh and NgayDangKy (YYYY-MM-DD), and CoTaiKhoan (whether sign-in is enabled).

Used by: `POST /api/members`, `GET /api/members/:memberId`, `PUT /api/members/:memberId`, the member store’s register, profile and update methods, and the reception profile page and form.

## MemberDashboardData
Tables involved: HoiVien, HoaDon, ChiTietHD_GDV, GoiDichVu, NhanVien, ChiNhanh, LichHenPT, CheckIn
Properties: member profile, active plans, upcoming sessions, past bookings and visits
Used by: member overview API, useTrainingStore.overview(), the member layout, and MemberOverview. Dashboard sections receive the fields they display.

## TrainingContext
Tables involved: ChiNhanh, CongTac
Properties: today, branches (TrainingBranch array)
Used by: GET /api/branches, useTrainingStore.branches().

## TrainingBranch
Tables involved: ChiNhanh
Properties: id, name, opens, closes
Used by: TrainingContext, gate and booking branch selection.

## TrainingPlan
Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, LichHenPT
Properties: invoiceId, planId, name, expires, remaining
Used by: booking-options API, useTrainingStore.availability().

## TrainerChoice
Tables involved: NhanVien, CongTac
Properties: id, name
Used by: booking-options API, useTrainingStore.availability().

## TrainingAvailability
Tables involved: ChiNhanh, CongTac, LichHenPT, HoaDon, ChiTietHD_GDV, GoiDichVu
Properties: plans, slots (trainerId, trainer, slotHour)
Used by: useTrainingStore.availability(), TrainingBooking and TrainingBookingForm.

## UpcomingBooking
Tables involved: LichHenPT, HoaDon, NhanVien, ChiNhanh
Properties: id, starts, trainer, branch
Used by: member bookings and overview APIs, TrainingReservations.

## TeachingSession
Tables involved: LichHenPT, HoaDon, HoiVien, ChiNhanh
Properties: id, starts, member, branch, status, rating (nullable), canComplete
Used by: trainer sessions API, useTrainingStore.schedule(), teaching page.

## CommerceItem
Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, GoiDichVu, SanPham, TonKho and associated branch, member and staff records.
Properties: id, name, category, price, optional stock, months, sessions and renewFrom.
Used by: the commerce store, invoice, inventory and checkout screens.

## CommerceKind
Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, GoiDichVu, SanPham, TonKho and associated branch, member and staff records.
Properties: plan or retail.
Used by: the commerce store, invoice, inventory and checkout screens.

## PaymentMethod
Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, GoiDichVu, SanPham, TonKho and associated branch, member and staff records.
Properties: cash, card or vnpay.
Used by: the commerce store, invoice, inventory and checkout screens.

## CommerceReceipt
Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, GoiDichVu, SanPham, TonKho and associated branch, member and staff records.
Properties: invoice summary, kind, branch, memberId, discount, subtotal, points and lines.
Used by: the commerce store, invoice, inventory and checkout screens.

## CommerceInvoiceSummary
Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, GoiDichVu, SanPham, TonKho and associated branch, member and staff records.
Properties: id, issued, memberName, staffName, payment and total.
Used by: the commerce store, invoice, inventory and checkout screens.

## InvoicePage
Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, GoiDichVu, SanPham, TonKho and associated branch, member and staff records.
Properties: items and hasMore.
Used by: the commerce store, invoice, inventory and checkout screens.

## ClubCatalog
Tables involved: ChiNhanh, DichVu, GoiDichVu, ChiTietHD_GDV, SanPham, HangHoiVien.
Properties: branches, services, plans, products and tiers.
Used by: GET /api/catalog, useCatalogStore.read(), and CatalogEntryForm.

## CatalogInput
Tables involved: ChiNhanh, DichVu, GoiDichVu, SanPham and HangHoiVien.
Properties: section and the fields accepted for its catalog entry.
Used by: POST /api/catalog/:section, useCatalogStore.save(), CatalogEntryForm and the catalog page.

## CatalogSection
Tables involved: the five catalog tables above.
Properties: branches, services, plans, products or tiers.
Used by: executive catalog section selection.

## StaffEmployee
Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT.
Properties: id, name, phone, jobTitle, branchId, branch, active.
Used by: staff directory API and staff store.

## StaffDirectory
Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT.
Properties: employees, branches, branchCommissions, trainerCommissions.
Used by: staff store and directory page.

## StaffProfile
Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT.
Properties: employee, assignments, overall, earnings, destinations.
Used by: staff profile API, staff store and profile page.

## StaffContactInput
Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT.
Properties: name, phone, email and optional password.
Used by: the staff update API, StaffEmploymentForm and the staff profile page.

## StaffHireInput
Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT.
Properties: contact data, job, salary and branchId.
Used by: the staff creation API, StaffEmploymentForm and the staff directory page.

## MaintenanceResult
Tables involved: CheckIn, HoiVien.
Properties: updated (number of changed rows).
Used by: maintenance endpoints and useMaintenanceStore.
