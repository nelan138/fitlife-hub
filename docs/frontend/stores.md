## useAuthStore

states: The session belongs to Nuxt Auth Utils.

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

5. `history(id): Promise<MemberHistory>` loads club visits and PT sessions for the staff member-detail screen.

## useReportStore

states: None. Each screen owns its current filters and results.

methods:

1. `visits(branchId, date): Promise<DailyVisit[]>` reads the branch’s daily check-ins.
2. `followUp(branchId, query: FollowUpQuery): Promise<FollowUpReport>` reads expiring memberships and inactive members.
3. `branch(branchId, date, period: PeriodQuery)` returns revenue, best sellers, occupancy, and trainer performance.
4. `company(period: PeriodQuery)` returns branch revenue, leading plans, and the current tier distribution.

## useTrainingStore

states: None.

methods:

1. `branches()` returns the branch list and local date.
2. `overview(id)` returns the member dashboard.
3. `bookings(id, signal?)` returns upcoming member bookings.
4. `availability(memberId, branch, date, signal?)` returns eligible plans and future trainer hours that fit inside the selected branch's hours.
5. `schedule(id, date?)` returns the trainer’s sessions.
6. `book(BookingRequest)`, `cancel(memberId, bookingId)`, `rate(memberId, bookingId, score)`, and `complete(id)` resolve after the booking change.
7. `enter(memberId, branchId, device)` and `leave(memberId)` resolve after the gate records the visit.

## commerce
states: none

methods:
1. plans(branchId, memberId?): branch plans with optional renewal dates.
2. products(branchId): priced branch stock.
3. inventory(branchId, includeUnstocked): stock with catalog prices.
4. adjust(branchId, productId, quantity): updates stock.
5. create(body): created invoice ID.
6. invoices(page, kind?, q?): paginated visible invoices.
7. receipt(id): invoice and line items.

## catalog
states: none

methods:
1. read(): visible catalog entries.
2. save(input): saved ID or tier name.

## staff
states: none

methods:
1. directory(month, includeCommission): visible employees and branch and trainer commission totals.
2. profile(id, month, includeCommission, executive): visible contact details, assignments and trainer performance.
3. hire(body): creates an employee and returns the ID.
4. update(id, body): saves employee contact information.
5. salary(id, salary): sets the employee salary.
6. transfer(id, branchId, startDate): transfers the employee.
7. end(id): ends employment and disables sign-in.

## useMaintenanceStore
states: none

methods:
1. closeOverdueVisits(branchId): returns the number of overdue visits closed.

2. refreshSpending(): returns the number of member balances or tiers updated.
