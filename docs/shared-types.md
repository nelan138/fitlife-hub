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

Used by: `GET /api/branches/:branchId/check-ins`, `GET /api/trainers/:trainerId/availability`, `GET /api/trainers/:trainerId/branches`, `GET /api/branches/:branchId/occupancy`, `useReportStore().visits()`, `useReportStore().branch()`, `useTrainingStore().availability()`, `useTrainingStore().schedule()` (optional date for `GET /api/trainers/:trainerId/sessions`).

## PeriodQuery

Tables involved: HoaDon, LichHenPT

Properties: from and to (inclusive YYYY-MM-DD dates in chronological order)

Used by: `GET /api/branches/:branchId/revenue`, `GET /api/branches/:branchId/best-sellers`, `GET /api/branches/:branchId/trainer-performance`, `GET /api/reports/revenue`, `useReportStore().branch()`, `useReportStore().company()`.

## CommissionQuery

Tables involved: LichHenPT, ChiTietHD_GDV, GoiDichVu

Properties: month (1–12), year (1–9999), optional rate (fixed at 10%), each as a digit string

Used by: `GET /api/reports/commissions`, `GET /api/trainers/:trainerId/statement`, `useStaffStore().commissions()`, `useStaffStore().statement()`.

## FollowUpQuery

Tables involved: HoaDon, CheckIn

Properties: expiringDays and absentDays (nonnegative integer day counts as digit strings, within the SQL INT and DATE ranges)

Used by: `GET /api/branches/:branchId/member-follow-ups`, `useReportStore().followUp()`.

## ProductQuery

Tables involved: SanPham, TonKho

Properties: keyword (up to 100 characters, empty string matches all)

Used by: `GET /api/branches/:branchId/products`, `useCommerceStore().products()`.

## GateEntry

Tables involved: CheckIn

Properties: branchId (positive integer), device (1–10 printable ASCII characters with a non-space character)

Used by: `POST /api/members/:memberId/check-ins`, `useTrainingStore().enter()`.

## BookingRequest

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, LichHenPT

Properties: memberId, invoiceId, planId, trainerId, branchId (positive integers), startsAt (local YYYY-MM-DDTHH:00:00)

Used by: `POST /api/bookings`, `useTrainingStore().book()`, `TrainingBookingForm` and `TrainingBooking`.

## BookingRating

Tables involved: LichHenPT

Properties: score (integer from 1 to 5)

Used by: `PUT /api/members/:memberId/bookings/:bookingId/rating`, `useTrainingStore().rate()`.

## StockAdjustment

Tables involved: TonKho

Properties: quantity (signed, nonzero integer stock change)

Used by: `POST /api/branches/:branchId/products/:productId/adjustments`, `useCommerceStore().adjust()`.

## EmployeeTransfer

Tables involved: CongTac, NhanVien

Properties: branchId (destination), startDate (YYYY-MM-DD)

Used by: `POST /api/staff/:staffId/transfers`, `useStaffStore().transfer()`.

## InvoiceRequest

Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, TonKho

Properties: memberId, branchId, discount (nonnegative integer), paymentMethod (Tiền mặt, VNPay, or Thẻ), kind and nonempty items. Gói dịch vụ items contain planId and startDate. Sản phẩm items contain productId and quantity (1–32767).

Used by: `POST /api/invoices`, `useCommerceStore().create()`, `CommerceInvoiceForm` and `CommerceCheckout`.

## MemberEligibility

Tables involved: HoiVien, HoaDon, ChiTietHD_GDV, GoiDichVu

Properties: `CoQuyen: boolean`

Used by: `GET /api/members/:memberId/eligibility`

## MemberVisit

Tables involved: CheckIn

Properties: `MaCN: number`, `ThoiGianVao: string`, `ThoiGianRa: string|null`

Used by: `GET /api/members/:memberId/history`, `POST /api/members/:memberId/check-ins`, `POST /api/members/:memberId/check-out`, `PUT /api/members/:memberId/bookings/:bookingId/cancellation`, `PUT /api/members/:memberId/bookings/:bookingId/rating`, `POST /api/bookings`, `useMemberStore().history()`.

## TrainingBooking

Tables involved: LichHenPT, HoaDon

Properties: `MaLH: number`, `NgayGioTap: string`, `TrangThai: string`, `DiemDanhGia: number|null`, `MaNV: number`, `MaCN: number`

Used by: `GET /api/members/:memberId/history`, `POST /api/members/:memberId/check-ins`, `POST /api/members/:memberId/check-out`, `PUT /api/members/:memberId/bookings/:bookingId/cancellation`, `PUT /api/members/:memberId/bookings/:bookingId/rating`, `POST /api/bookings`, `useMemberStore().history()`.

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

Used by: `GET /api/trainers/:trainerId/availability`, `POST /api/bookings`, `useTrainingStore().availability()`.

## TrainerBranch

Tables involved: CongTac

Properties: `MaCN: number`

Used by: `GET /api/trainers/:trainerId/branches`

## BranchProduct

Tables involved: SanPham, TonKho

Properties: `MaSP: number`, `TenSP: string`, `LoaiSP: string`, `GiaBan: number`, `SoLuongTon: number`

Used by: `GET /api/branches/:branchId/products`, `useCommerceStore().products()`, `useBranchStock().products()`.

## StockItem

Tables involved: SanPham, TonKho

Properties: `MaSP: number`, `TenSP: string`, `LoaiSP: string`, `SoLuongTon: number`

Used by: `GET /api/branches/:branchId/inventory`, `useCommerceStore().inventory()`, `useBranchStock().inventory()`.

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

Used by: `GET /api/reports/commissions`, `useStaffStore().commissions()`, `useStaffReports().directory()`.

## TrainerCommission

Tables involved: LichHenPT, ChiTietHD_GDV, GoiDichVu

Properties: `MaCN: number`, `SoBuoi: number`, `HoaHong: number`

Used by: `GET /api/trainers/:trainerId/statement`, `useStaffStore().statement()`, `useStaffReports().profile()`.

## WorkAssignment

Tables involved: CongTac, ChiNhanh

Properties: `MaCN: number`, `TenCN: string`, `NgayBatDau: string`, `NgayKetThuc: string|null`

Used by: `GET /api/trainers/:trainerId/statement`, `useStaffStore().statement()`, `useStaffReports().profile()`.

## TrainerStatement

Tables involved: LichHenPT, ChiTietHD_GDV, GoiDichVu, CongTac, ChiNhanh

Properties: `commission: TrainerCommission[]`, `assignments: WorkAssignment[]`

Used by: `GET /api/trainers/:trainerId/statement`, `useStaffStore().statement()`, `useStaffReports().profile()`.

## CreatedInvoice

Tables involved: HoaDon

Properties: `MaHD: number`

Used by: `POST /api/invoices`, `useCommerceStore().create()`, `CommerceCheckout`.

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

Properties: member profile, plans, sessions, history and visits.

Used by: `GET /api/members/:memberId/overview`, `useTrainingStore().overview()`, the member layout, `MemberOverview`, `MemberBookings`, `MemberMembership` and `MemberGatePass`.

## TrainingContext

Tables involved: ChiNhanh, CongTac

Properties: today and branches (TrainingBranch array).

Used by: `GET /api/branches`, `useTrainingStore().branches()`, `TrainingBookingForm` and `useStaffReports()`.

## TrainingBranch

Tables involved: ChiNhanh, CongTac

Properties: id, name, opens and closes.

Used by: `GET /api/branches`, `useTrainingStore().branches()`, `MemberGatePass` and `useTrainingAvailability()`.

## BookingOptionQuery

Tables involved: ChiNhanh, CongTac, LichHenPT, HoaDon, ChiTietHD_GDV, GoiDichVu

Properties: branchId (positive integer) and date (YYYY-MM-DD).

Used by: `GET /api/members/:memberId/booking-options`, `useTrainingStore().bookingOptions()`.

## BookingOptionResult

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, LichHenPT, NhanVien, CongTac

Properties: plans (TrainingPlan array) and trainers (TrainerChoice array).

Used by: `GET /api/members/:memberId/booking-options`, `useTrainingStore().bookingOptions()`, `useTrainingAvailability()`.

## TrainingPlan

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, LichHenPT

Properties: invoiceId, planId, name, expires and remaining.

Used by: `GET /api/members/:memberId/booking-options`, `useTrainingStore().bookingOptions()` and `TrainingBookingForm`.

## TrainerChoice

Tables involved: NhanVien, CongTac

Properties: id and name.

Used by: `GET /api/members/:memberId/booking-options`, `useTrainingStore().bookingOptions()` and `useTrainingAvailability()`.

## TrainingAvailability

Tables involved: ChiNhanh, CongTac, LichHenPT, HoaDon, ChiTietHD_GDV, GoiDichVu, NhanVien

Properties: plans and slots (trainerId, trainer, slotHour).

Used by: `useTrainingAvailability()` combines `GET /api/members/:memberId/booking-options` and `GET /api/trainers/:trainerId/availability` for `TrainingBooking` and `TrainingBookingForm`.

## UpcomingBooking

Tables involved: LichHenPT, HoaDon, NhanVien, ChiNhanh

Properties: id, starts, trainer and branch.

Used by: `GET /api/members/:memberId/bookings`, `GET /api/members/:memberId/overview`, `useTrainingStore().bookings()`, `useTrainingStore().overview()`, `MemberNextSession` and `TrainingReservations`.

## TeachingSession

Tables involved: LichHenPT, HoaDon, HoiVien, ChiNhanh

Properties: id, starts, member, branch, status, rating (nullable) and canComplete.

Used by: `GET /api/trainers/:trainerId/sessions`, `useTrainingStore().schedule()` and the teaching page.

## PlanQuery

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu

Properties: optional memberId for renewal dates.

Used by: `GET /api/branches/:branchId/plans`, `useCommerceStore().plans()`.

## CommerceItem

Tables involved: HoaDon, ChiTietHD_GDV, GoiDichVu, SanPham, TonKho

Properties: id, name, category, price, optional stock, stocked, months, sessions and renewFrom.

Used by: `GET /api/branches/:branchId/plans`, `GET /api/products`, `useCommerceStore().plans()`, `useCommerceStore().catalog()`, `useBranchStock()`, `CommerceCheckout`, `CommerceInvoiceForm` and inventory.

## CommerceCatalog

Tables involved: ChiNhanh, GoiDichVu, SanPham, TonKho

Properties: branch (id, name and today) and items (CommerceItem array).

Used by: No current frontend or backend call sites.

## CommerceKind

Tables involved: HoaDon

Properties: plan or retail.

Used by: `GET /api/invoices`, `GET /api/invoices/:invoiceId`, `useCommerceStore().invoices()`, `useCommerceStore().receipt()` and `CommerceCheckout`.

## PaymentMethod

Tables involved: HoaDon

Properties: cash, card or vnpay.

Used by: `CommerceInvoiceForm` translates the selection into the paymentMethod field for `POST /api/invoices`.

## CommerceReceipt

Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP, GoiDichVu, SanPham, ChiNhanh, HoiVien, NhanVien

Properties: invoice summary, kind, branch, memberId, discount, subtotal, points and lines (id, name, quantity, price, amount, optional starts and expires).

Used by: `GET /api/invoices/:invoiceId`, `useCommerceStore().receipt()`, `CommerceReceipt`, `CommerceCheckout`, `MemberInvoices` and the invoice register.

## CommerceInvoiceSummary

Tables involved: HoaDon, HoiVien, NhanVien

Properties: id, issued, memberName, staffName, payment and total.

Used by: `GET /api/invoices`, `GET /api/invoices/:invoiceId`, `useCommerceStore().invoices()` and `useCommerceStore().receipt()`.

## InvoiceQuery

Tables involved: HoaDon, HoiVien, NhanVien

Properties: optional page (positive integer), kind (CommerceKind) and q (up to 100 characters).

Used by: `GET /api/invoices`, `useCommerceStore().invoices()`.

## InvoicePage

Tables involved: HoaDon, ChiNhanh, HoiVien, NhanVien

Properties: items (invoice summaries with kind and branch) and hasMore.

Used by: `GET /api/invoices`, `useCommerceStore().invoices()`, `MemberInvoices` and the invoice register.

## ClubCatalog

Tables involved: ChiNhanh, DichVu, GoiDichVu, ChiTietHD_GDV, SanPham, HangHoiVien

Properties: branches, services, plans, products and tiers.

Used by: `GET /api/catalog`, `useCatalogStore().read()`, `CatalogEntryForm`, the catalog page and the branches page.

## CatalogInput

Tables involved: ChiNhanh, DichVu, GoiDichVu, SanPham, HangHoiVien

Properties: section in the URL and name in the body. All sections except tiers have a nullable id. Branches include address, phone, opens, closes, capacity and optional template. Plans include branchId, serviceId, months, price and sessions. Products include category and price. Tiers include threshold.

Used by: `POST /api/catalog/:section`, `useCatalogStore().save()`, `CatalogEntryForm` and the catalog page.

## CatalogSection

Tables involved: ChiNhanh, DichVu, GoiDichVu, SanPham, HangHoiVien

Properties: branches, services, plans, products or tiers.

Used by: `POST /api/catalog/:section`, `useCatalogStore().save()`, `CatalogEntryForm` and the catalog page.

## CatalogSaveResult

Tables involved: ChiNhanh, DichVu, GoiDichVu, SanPham, HangHoiVien

Properties: name for tiers or id for every other section.

Used by: `POST /api/catalog/:section`, `useCatalogStore().save()` and the catalog page.

## ReportFilter

Tables involved: None. These are user selections.

Properties: date and period (day, month, quarter or year).

Used by: No current frontend or backend call sites.

## RevenueTotals

Tables involved: HoaDon, ChiTietHD_GDV, ChiTietHD_SP

Properties: revenue, planRevenue, retailRevenue and invoices.

Used by: No current frontend or backend call sites.

## StaffEmployee

Tables involved: NhanVien, CongTac, ChiNhanh

Properties: id, name, phone, jobTitle, branchId, branch and active.

Used by: `GET /api/staff`, `GET /api/staff/:staffId`, `useStaffStore().employees()` and `useStaffStore().profile()`.

## StaffDirectory

Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT, ChiTietHD_GDV, GoiDichVu

Properties: employees, branches, branchCommissions and trainerCommissions.

Used by: `useStaffReports().directory()` combines `GET /api/staff`, `GET /api/branches` and optional `GET /api/reports/commissions` for the staff directory page.

## StaffProfileQuery

Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT

Properties: month (YYYY-MM).

Used by: `GET /api/staff/:staffId`, `useStaffStore().profile()`.

## StaffProfileResult

Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT

Properties: employee (including email and salary), assignments, overall session and review counts with rating, and earnings by branch.

Used by: `GET /api/staff/:staffId`, `useStaffStore().profile()` and `useStaffReports().profile()`.

## StaffProfile

Tables involved: NhanVien, CongTac, ChiNhanh, LichHenPT, ChiTietHD_GDV, GoiDichVu

Properties: StaffProfileResult with commission added to each earnings row and destinations for transfers.

Used by: `useStaffReports().profile()` combines `GET /api/staff/:staffId` with optional `GET /api/branches` and `GET /api/trainers/:trainerId/statement` for the staff profile page, `StaffEmploymentForm` and `ReportingStaffChanges`.

## StaffContactInput

Tables involved: NhanVien

Properties: name, phone, nullable email and optional password.

Used by: `PUT /api/staff/:staffId`, `useStaffStore().update()`, `StaffEmploymentForm` and the staff profile page.

## StaffHireInput

Tables involved: NhanVien, CongTac, ChiNhanh

Properties: name, phone, email, password, job, salary and branchId.

Used by: `POST /api/staff`, `useStaffStore().hire()`, `StaffEmploymentForm` and the staff directory page.

## StaffSalaryInput

Tables involved: NhanVien

Properties: salary (positive integer).

Used by: `PUT /api/staff/:staffId/salary`, `useStaffStore().salary()`.

## StaffSaveResult

Tables involved: NhanVien

Properties: id of the saved employee.

Used by: `POST /api/staff`, `PUT /api/staff/:staffId`, `useStaffStore().hire()` and `useStaffStore().update()`.

## MaintenanceResult

Tables involved: CheckIn, HoiVien, HoaDon, HangHoiVien

Properties: updated (number of changed rows).

Used by: `POST /api/branches/:branchId/overdue-visit-closures`, `POST /api/membership-spending-refreshes`, `useMaintenanceStore().closeOverdueVisits()`, `useMaintenanceStore().refreshSpending()`, the check-ins page and the company report.
