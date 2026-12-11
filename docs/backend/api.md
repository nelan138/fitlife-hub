# Backend API

All routes except sign-in require a session. Member and trainer access to personal records is limited to their own profile. Branch-scoped staff routes verify the employee’s current assignment. Commission reports use the supplied percentage for the calculation.

## /api/auth/login

method: POST

input: `LoginRequest` with an email and password. Sign-in is public.

output: 204 with a session cookie. The session exposes `SessionUser` through the Auth Utils session endpoint.

error on: 400 for invalid fields, 401 for incorrect credentials or an ambiguous login email, 415 for a non-JSON body, and 500 for a database failure.

## /api/members

method: GET

input: A reception or branch manager session and exactly one `MemberLookupQuery` field. Use `memberId` (digits representing an integer from 1 to 2147483647), `phone` (10 digits), or `citizenId` (12 digits). For example, `GET /api/members?memberId=42`.

output: `200` with a `MemberLookupResult[]` containing the matching member, or `[]` when no member matches.

error on: `400` for missing, repeated, unknown, or invalid fields, `401` for a missing session, `403` for other roles, and `500` for a database failure.

## /api/members (registration)

method: POST

input: Reception session and a JSON `MemberProfileInput`. A password enables member sign-in and requires an email.

output: 201 with the created `MemberProfile`, including its assigned ID and registration date.

error on: 400 for invalid fields, 401 for no session, 403 for other roles, 409 for duplicate identifiers, an email conflict, or a birth date on or after registration, 415 for a non-JSON body, and 500 for database failures.

## /api/members/:memberId

method: GET

input: Reception session and a positive integer member ID.

output: 200 with a `MemberProfile` for editing.

error on: 400 for an invalid ID, 401 for no session, 403 for other roles, 404 for an unknown member, and 500 for database failures.

## /api/members/:memberId (profile update)

method: PUT

input: Reception session, a positive integer member ID, and a JSON `MemberProfileInput`. Supply a password only when enabling sign-in for the first time. An enabled account requires an email.

output: 200 with the saved `MemberProfile`. The registration date, loyalty balance, tier, and any existing password hash are preserved.

error on: 400 for invalid fields or ID, 401 for no session, 403 for other roles, 404 for an unknown member, 409 for a uniqueness, birth date, or sign-in conflict, 415 for a non-JSON body, and 500 for database failures.

## /api/members/:memberId/history

method: GET

input: Session role: member, reception, manager. Positive integer path parameters: memberId.

output: 200 with `MemberHistory`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/members/:memberId/eligibility

method: GET

input: Session role: member, reception, manager. Positive integer path parameters: memberId.

output: 200 with `MemberEligibility`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/check-ins

method: GET

input: Session role: reception, manager. Positive integer path parameters: branchId. Query: `DateQuery` (date (YYYY-MM-DD)).

output: 200 with `DailyVisit[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/trainers/:trainerId/availability

method: GET

input: Session role: member, reception, trainer. Positive integer path parameters: trainerId. Query: `DateQuery` (date (YYYY-MM-DD)).

output: 200 with `TrainerSlot[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/trainers/:trainerId/branches

method: GET

input: Session role: member, reception, trainer, executive. Positive integer path parameters: trainerId. Query: `DateQuery` (date (YYYY-MM-DD)).

output: 200 with `TrainerBranch[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/products

method: GET

input: Session role: sales, manager. Positive integer path parameters: branchId. Query: `ProductQuery` (keyword (up to 100 characters, empty string matches all)).

output: 200 with `BranchProduct[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/inventory

method: GET

input: Session role: manager. Positive integer path parameters: branchId.

output: 200 with `StockItem[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/revenue

method: GET

input: Session role: manager. Positive integer path parameters: branchId. Query: `PeriodQuery` (from and to (inclusive YYYY-MM-DD dates in chronological order)).

output: 200 with `BranchRevenue[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/occupancy

method: GET

input: Session role: manager. Positive integer path parameters: branchId. Query: `DateQuery` (date (YYYY-MM-DD)).

output: 200 with `OccupancyHour[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/best-sellers

method: GET

input: Session role: manager. Positive integer path parameters: branchId. Query: `PeriodQuery` (from and to (inclusive YYYY-MM-DD dates in chronological order)).

output: 200 with `BestSellerReport`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/trainer-performance

method: GET

input: Session role: manager. Positive integer path parameters: branchId. Query: `PeriodQuery` (from and to (inclusive YYYY-MM-DD dates in chronological order)).

output: 200 with `TrainerPerformance[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/branches/:branchId/member-follow-ups

method: GET

input: Session role: manager, reception. Positive integer path parameters: branchId. Query: `FollowUpQuery` (expiringDays and absentDays (nonnegative integer day counts as digit strings, within the SQL INT and DATE ranges)).

output: 200 with `FollowUpReport`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/reports/revenue

method: GET

input: Session role: executive. Query: `PeriodQuery` (from and to (inclusive YYYY-MM-DD dates in chronological order)).

output: 200 with `CompanyRevenue[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/reports/top-plans

method: GET

input: Session role: executive.

output: 200 with `TopPlan[]`

error on: 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/reports/member-tiers

method: GET

input: Session role: executive.

output: 200 with `TierDistribution[]`

error on: 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/reports/commissions

method: GET

input: Session role: executive. Query: `CommissionQuery` (month (1–12), year (1–9999), optional rate (fixed at 10%), each as a digit string).

output: 200 with `MonthlyCommission[]`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/trainers/:trainerId/statement

method: GET

input: Session role: executive, trainer. Positive integer path parameters: trainerId. Query: `CommissionQuery` (month (1–12), year (1–9999), optional rate (fixed at 10%), each as a digit string).

output: 200 with `TrainerStatement`

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure.

## /api/staff/:staffId/transfers

method: POST

input: Session role: executive. Positive integer path parameters: staffId. JSON body: `EmployeeTransfer` (branchId (destination), startDate (YYYY-MM-DD)).

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict.

## /api/branches/:branchId/products/:productId/adjustments

method: POST

input: Session role: manager. Positive integer path parameters: branchId, productId. JSON body: `StockAdjustment` (quantity (signed, nonzero integer stock change)).

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict.

## /api/bookings/:bookingId/completion

method: PUT

input: Session role: trainer. Positive integer path parameters: bookingId.

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict.

## /api/members/:memberId/check-ins

method: POST

input: Session role: member, reception. Positive integer path parameters: memberId. JSON body: `GateEntry` (branchId (positive integer), device (1–10 printable ASCII characters with a non-space character)).

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict.

## /api/members/:memberId/check-out

method: POST

input: Session role: member, reception. Positive integer path parameters: memberId.

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict.

## /api/bookings

method: POST

input: Session role: member or reception. Members book for themselves. Reception books at its assigned branch. JSON body: `BookingRequest` (memberId, invoiceId, planId, trainerId, branchId (positive integers), startsAt (local YYYY-MM-DDTHH:00:00)).

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict.

## /api/members/:memberId/bookings/:bookingId/cancellation

method: PUT

input: Session role: member, reception. Positive integer path parameters: memberId, bookingId.

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict. 404 if the member has no such booking.

## /api/members/:memberId/bookings/:bookingId/rating

method: PUT

input: Session role: member. Positive integer path parameters: memberId, bookingId. JSON body: `BookingRating` (score (integer from 1 to 5)).

output: 204, empty body

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict. 404 if the member has no such booking.

## /api/invoices

method: POST

input: Reception handles plan purchases, sales handles product purchases, and managers handle both at their assigned branch. JSON body: `InvoiceRequest` (memberId, branchId, discount (nonnegative integer), paymentMethod (Tiền mặt, VNPay, or Thẻ), kind and nonempty items. Gói dịch vụ items contain planId and startDate. Sản phẩm items contain productId and quantity (1–32767)).

output: 201 with `CreatedInvoice` after all line items, retail stock changes, and loyalty updates commit. Each successful POST creates a new invoice.

error on: 400 for invalid input, 401 for a missing session, 403 for denied access, 500 for a database failure, 409 for a data conflict.

## /api/branches

method: GET

input: Member or executive session for all branches, or reception, sales or manager session for assigned branches.

output: TrainingContext

error on: 400 for invalid parameters, 401 for a missing session, 403 for insufficient access, 500 for database failures.

## /api/members/:memberId/overview

method: GET

input: Member session and own member ID.

output: MemberDashboardData

error on: 400 for invalid parameters, 401 for a missing session, 403 for insufficient access, 500 for database failures.

## /api/members/:memberId/bookings

method: GET

input: Member (own profile) or reception session and member ID.

output: Upcoming TrainingBooking[] with trainer and branch labels. Reception sees its assigned branches.

error on: 400 for invalid parameters, 401 for a missing session, 403 for insufficient access, 500 for database failures.

## /api/members/:memberId/booking-options

method: GET

input: Member (own profile) or reception session, member ID, branchId and date.

output: Eligible TrainingPlan[] and assigned TrainerChoice[].

error on: 400 for invalid parameters, 401 for a missing session, 403 for insufficient access, 500 for database failures.

## /api/trainers/:trainerId/sessions

method: GET

input: Trainer session and own trainer ID, optional date.

output: TeachingSession[] with the member rating when available.

error on: 400 for invalid parameters, 401 for a missing session, 403 for insufficient access, 500 for database failures.

## /api/branches/:branchId/plans

method: GET

input: Optional memberId for renewals

output: CommerceItem[]

error on: Missing session, invalid input, or insufficient access. An inaccessible invoice detail returns 404.

## /api/products

method: GET

input: none

output: CommerceItem[]

error on: Missing session, invalid input, or insufficient access. An inaccessible invoice detail returns 404.

## /api/invoices

method: GET

input: Optional page, kind and q

output: InvoicePage

error on: Missing session, invalid input, or insufficient access. An inaccessible invoice detail returns 404.

## /api/invoices/:invoiceId

method: GET

input: invoiceId

output: CommerceReceipt

error on: Missing session, invalid input, or insufficient access. An inaccessible invoice detail returns 404.

## /api/catalog

method: GET

input: none

output: ClubCatalog; member reads include branches, services and plans

error on: Invalid session or role.

## /api/catalog/:section

method: POST

input: CatalogInput fields for the selected branches, services, plans, products or tiers section

output: Saved id or tier name

error on: Executive access required, invalid fields, duplicates or conflict with existing data.

## /api/staff

method: GET

input: none

output: StaffEmployee[] for the requester’s scope

error on: Invalid input, unauthorized role or profile, unavailable employee, or conflicting assignment or account.

## /api/staff/:staffId

method: GET

input: Month (YYYY-MM)

output: Employee details, visible assignments and trainer performance

error on: Invalid input, unauthorized role or profile, unavailable employee, or conflicting assignment or account.

## /api/staff

method: POST

input: StaffHireInput

output: Created employee id

error on: Invalid input, unauthorized role or profile, unavailable employee, or conflicting assignment or account.

## /api/staff/:staffId

method: PUT

input: StaffContactInput

output: Employee id

error on: Invalid input, unauthorized role or profile, unavailable employee, or conflicting assignment or account.

## /api/staff/:staffId/salary

method: PUT

input: salary (positive integer)

output: 204

error on: Invalid input, unauthorized role or profile, unavailable employee, or conflicting assignment or account.

## /api/staff/:staffId

method: DELETE

input: staffId

output: 204; closes employment and disables sign-in

error on: Invalid input, unauthorized role or profile, unavailable employee, or conflicting assignment or account.

## /api/branches/:branchId/overdue-visit-closures
method: POST

input: manager session, branchId.

output: MaintenanceResult.

error on: unauthorized session or database conflict.

## /api/membership-spending-refreshes
method: POST

input: executive session.

output: MaintenanceResult.

error on: unauthorized session or database conflict.
