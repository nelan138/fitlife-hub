## useAuthStore

states: None. Nuxt Auth Utils owns the session.

methods:

1. `signIn(credentials: LoginRequest): Promise<void>` submits the credentials and refreshes the session.
2. `signOut(): Promise<void>` clears the session and cached page data.

## useMemberStore

states: None. Each lookup screen owns its result.

methods:

1. `lookup(query: MemberLookupQuery): Promise<MemberLookupResult[]>` searches by one member ID, phone number, or citizen ID.
2. `profile(id: number): Promise<MemberProfile>` loads the reception profile for editing.
3. `register(input: MemberProfileInput): Promise<MemberProfile>` registers a member.
4. `update(id: number, input: MemberProfileInput): Promise<MemberProfile>` saves the member’s profile.
5. `history(id: number): Promise<MemberHistory>` loads club visits and PT sessions for the staff member-detail screen.

## useReportStore

states: None. Each screen owns its current filters and results.

methods:

1. `visits(branchId: number, date: string): Promise<DailyVisit[]>` reads the branch’s daily check-ins.
2. `followUp(branchId: number, query: FollowUpQuery): Promise<FollowUpReport>` reads expiring memberships and inactive members.
3. `branch(branchId: number, date: string, period: PeriodQuery): Promise<{ revenue: BranchRevenue[], sales: BestSellerReport, occupancy: OccupancyHour[], trainers: TrainerPerformance[] }>` combines the branch report responses.
4. `company(period: PeriodQuery): Promise<{ branches: CompanyRevenue[], plans: TopPlan[], tiers: TierDistribution[] }>` combines the company report responses.

## useTrainingStore

states: None.

methods:

1. `branches(): Promise<TrainingContext>` returns the available branches and local date.
2. `overview(id: number): Promise<MemberDashboardData>` returns the member dashboard.
3. `bookings(id: number, signal?: AbortSignal): Promise<UpcomingBooking[]>` returns upcoming member bookings.
4. `bookingOptions(memberId: number, query: BookingOptionQuery, signal?: AbortSignal): Promise<BookingOptionResult>` returns eligible plans and trainers.
5. `availability(trainerId: number, query: DateQuery, signal?: AbortSignal): Promise<TrainerSlot[]>` returns free hours for one trainer. The booking screen uses `useTrainingAvailability()` to filter and combine these hours.
6. `schedule(id: number, date?: string): Promise<TeachingSession[]>` returns the trainer’s sessions.
7. `book(body: BookingRequest): Promise<void>` creates a booking.
8. `cancel(memberId: number, bookingId: number): Promise<void>` cancels a booking.
9. `rate(memberId: number, bookingId: number, score: number): Promise<void>` records a rating.
10. `complete(id: number): Promise<void>` marks a session complete.
11. `enter(memberId: number, branchId: number, device: string): Promise<void>` records entry.
12. `leave(memberId: number): Promise<void>` records exit.

## useCommerceStore

states: None.

methods:

1. `plans(branchId: number, memberId?: number): Promise<CommerceItem[]>` returns branch plans with optional renewal dates.
2. `products(branchId: number, query: ProductQuery): Promise<BranchProduct[]>` returns priced branch stock matching the keyword.
3. `inventory(branchId: number): Promise<StockItem[]>` returns the branch stock records.
4. `catalog(): Promise<CommerceItem[]>` returns all products and prices. The inventory screen combines them with stock through `useBranchStock()`.
5. `adjust(branchId: number, productId: number, quantity: number): Promise<void>` adjusts stock.
6. `create(body: InvoiceRequest): Promise<CreatedInvoice>` returns the new invoice ID in `MaHD`.
7. `invoices(page: number, kind?: CommerceKind, q?: string): Promise<InvoicePage>` returns a page of visible invoices.
8. `receipt(id: number): Promise<CommerceReceipt>` returns an invoice with its line items.

## useCatalogStore

states: None.

methods:

1. `read(): Promise<ClubCatalog>` returns visible catalog entries.
2. `save(input: CatalogInput): Promise<CatalogSaveResult>` returns the saved ID or tier name.

## useStaffStore

states: None. The staff pages use `useStaffReports()` to prepare display names, commission totals and transfer choices.

methods:

1. `employees(): Promise<StaffEmployee[]>` returns visible employees.
2. `commissions(query: CommissionQuery): Promise<MonthlyCommission[]>` returns monthly commissions by trainer and branch.
3. `profile(id: number, query: StaffProfileQuery): Promise<StaffProfileResult>` returns employee details, assignments and trainer performance.
4. `statement(id: number, query: CommissionQuery): Promise<TrainerStatement>` returns one trainer’s commissions and assignments.
5. `hire(body: StaffHireInput): Promise<StaffSaveResult>` creates an employee and returns the ID.
6. `update(id: number, body: StaffContactInput): Promise<StaffSaveResult>` saves employee contact information and returns the ID.
7. `salary(id: number, salary: number): Promise<void>` sets the employee salary.
8. `transfer(id: number, branchId: number, startDate: string): Promise<void>` transfers the employee.
9. `end(id: number): Promise<void>` ends employment and disables sign-in.

## useMaintenanceStore

states: None.

methods:

1. `closeOverdueVisits(branchId: number): Promise<MaintenanceResult>` returns the number of closed visits in `updated`.
2. `refreshSpending(): Promise<MaintenanceResult>` returns the number of updated member records in `updated`.
