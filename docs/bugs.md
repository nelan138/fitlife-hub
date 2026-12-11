# Confirmed bugs

## Booking with another member’s package

**Where** — The package lookup in [sp_DatLichPT.sql](../server/sql/procedures/sp_DatLichPT.sql).

**What** — The procedure checks that the package is valid but never checks its owner. A booking can use another member’s package.

**Status** — **Resolved.** The booking API rolls back the reservation if it does not appear in the intended member’s booking history.

## Double-booking a trainer

**Where** — The `LichHenPT` table in [create-tables.sql](../server/sql/create-tables.sql#L108).

**What** — The table allows two active bookings with the same trainer (`MaNV`) and start time (`NgayGioTap`). The unique index intended to prevent this is missing.

**Status** — **Resolved.** The booking API checks trainer availability and reserves the slot in one serializable transaction, preventing competing requests from both claiming it.

## Running the spending update twice can deduct the same invoices twice

**Where** — The `TongChiTieu12T` update in [sp_TruHoaDonQuaHan.sql](../server/sql/procedures/sp_TruHoaDonQuaHan.sql).

**What** — Two runs on the same day select the same expired invoices. A second deduction can understate a member’s 12-month spending and lower their tier incorrectly.

**Status** — **Resolved.** The executive maintenance action recomputes each balance from invoices within the 12-month window in one serializable transaction. Repeating it preserves balances and loyalty points.

## Member and staff sign-in

**Where** — The login fields on [HoiVien and NhanVien](../server/sql/create-tables.sql) and the [sign-in handler](../server/api/auth/login/index.post.ts).

**What** — Profiles had no password hash, and the sign-in form posted to a missing endpoint. Members and staff could not start a session.

**Status** — **Resolved.** The login API verifies the stored hash and creates a session with the profile’s role. Route middleware sends the signed-in user to their workspace.

## Reception could not register or edit members

**Where** — The [registration form](../app/components/ReceptionMemberForm.vue) and the [staff member record](../app/pages/members/%5Bid%5D.vue).

**What** — Registration submitted to a missing endpoint. Reception could look up an existing member but could not open and save their profile for editing.

**Status** — **Resolved.** The [registration API](../server/api/members/index.post.ts) and [update API](../server/api/members/%5BmemberId%5D/index.put.ts) save validated profiles through the member stored procedure. Reception can reopen the saved record and edit it.

## Branch visits, follow-up lists, and reports failed to load

**Where** — The [report store](../app/stores/reports.ts) and its branch and company report pages.

**What** — The screens requested discontinued training and reporting endpoints and expected fields absent from the SQL reports.

**Status** — **Resolved.** The frontend uses the branch and company APIs with their documented filters and displays the returned rows.

## Gate and PT screens called removed training endpoints

**Where** — The [training store](../app/stores/training.ts), member dashboard, and trainer schedule.

**What** — The portal could not load member data, reserve a PT hour, record visits, or update booking status.

**Status** — **Resolved.** Scoped overview and schedule reads supply the screens. The booking form shows future slots within the selected branch's opening hours. Booking, cancellation, rating, completion, and gate controls submit the documented methods and payloads.

## Checkout, inventory and invoice history called retired routes

**Where** — [CommerceCheckout](../app/components/CommerceCheckout.vue), [inventory](../app/pages/inventory.vue) and the member and manager invoice lists.

**What** — Checkout and stock updates submitted obsolete payloads. Invoice lists and receipts had no available read endpoint.

**Status** — **Resolved.** Checkout and inventory use the documented write APIs. Scoped invoice list and detail reads provide history and receipts. Retrying a receipt read does not charge again.

## Member and executive catalogs could not load or save

**Where** — [Branch finder](../app/pages/branches.vue) and [catalog management](../app/pages/catalog.vue).

**What** — Both screens requested a missing catalog. The editor also submitted branch-specific product prices absent from the schema.

**Status** — **Resolved.** The catalog exposes branch plans to members and validates executive edits against the current schema and purchased plan terms.

## Staff pages used retired reporting and employment routes

**Where** — [Staff directory](../app/pages/staff/index.vue), [staff profile](../app/pages/staff/%5Bid%5D.vue) and [employment form](../app/components/StaffEmploymentForm.vue).

**What** — Staff profiles, employment changes and commission reports requested unavailable routes. Transfers omitted the effective date.

**Status** — **Resolved.** Staff screens use scoped personnel reads and writes. Transfers and commissions use the existing APIs with their required date and rate.

## PT commission reports allow different rates for the same sessions

**Where** — The [staff directory](../app/pages/staff/index.vue) and [trainer profile](../app/pages/staff/%5Bid%5D.vue) rate fields, and the [commission query](../shared/club-input.ts) used by both reporting endpoints.

**What** — The system-wide PT commission rate is 10%. Each viewer can enter a rate from 0% to 100%, so the same sessions can produce different commission totals.

**Status** — **Resolved.** Both reporting endpoints enforce 10% and the staff reports apply it automatically.

## Staff member records omitted training history

**Where** — [Member detail](../app/pages/members/%5Bid%5D.vue), staff view.

**What** — Reception and branch managers could find a member but could not open their visits or PT history.

**Status** — **Resolved.** The staff record loads both lists from the existing member history API.

## Trainers could not read individual session ratings

**Where** — [Teaching schedule](../app/pages/teaching.vue), session list.

**What** — Trainers could view aggregates but could not see the rating for a completed session.

**Status** — **Resolved.** Selecting a teaching date displays member ratings for the trainer’s own sessions.

## Branch staff could not close overdue visits

**Where** — [Branch check-ins](../app/pages/check-ins.vue), maintenance panel.

**What** — Open visits remained on the register after the branch closed when a member missed check-out.

**Status** — **Resolved.** Managers can close overdue visits at their assigned branch. Repeating the action skips visits already closed.
