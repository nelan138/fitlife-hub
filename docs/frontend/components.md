## PortalHeader

props: links (Nuxt UI navigation items), user (current session user)

slots: none

emit: signOut when the user selects Sign out


## MemberBookings

props: memberId, sessions, history, visits

slots: none

emit: none

## MemberLookupForm

props: idOnly (enter a known member ID), loading (request in progress)

slots: none

emit: search (validated MemberLookupQuery), change (input or field changed), invalid (validation message)

## ClubMemberPicker

props: none

slots: default (receives the matching member for an optional action)

emit: select (matching numeric member ID, or null when cleared)

## CommerceCheckout

props: kind (plan or retail)

slots: none

emit: none

## ReceptionMemberForm

props: member (optional MemberProfile to edit), busy (submission in progress)

slots: none

emit: submit (validated MemberProfileInput), invalid (validation message), cancel (close the form)

## BranchIdField

props: modelValue (branch ID)

slots: none

emit: update:modelValue (numeric branch ID or undefined when cleared)

## MemberGatePass

props: memberId, memberName, visit (open visit if any), branches, branchError, scanning, result

slots: none

emit: scan (direction, branch ID and gate), invalid, change, retry


## TrainingBooking

props: memberId (selected member at reception, defaults to the signed-in member)
slots: none
emit: booked after a successful reservation

## TrainingBookingForm

props: memberId, context, availability, loading, saving
slots: none
emit: search (branch ID and date), submit (validated booking request), invalid (date validation message)

## TrainingReservations

props: sessions, busy, cancellingId (booking being cancelled)
slots: none
emit: cancel (booking ID)

## TrainingSessionRating

props: rating, busy, saving (this rating is being submitted)
slots: none
emit: submit (whole-number score from 1 to 5)

## StaffEmploymentForm

props: employee (when editing), branches (when hiring), canEnd (termination allowed), busy (hire, update, end, salary, transfer, or null when idle)
slots: none
emit: hire, update, end (confirmed termination), invalid (validation message)

## ReportingStaffChanges

props: profile, busy (salary, transfer, update, end, or null when idle)
slots: none
emit: salary (new salary), transfer (destination branch ID), invalid (validation message)

## ReportMonthForm

props: month (YYYY-MM), label, action, loading
slots: none
emit: submit (valid month), invalid (validation message)

## ReportDateFields
props: from and to (ISO dates).
slots: none.
emit: update:from and update:to when the range changes.

## MaintenancePanel
props: title, description, action, busy and optional disabled.
slots: none.
emit: run when the staff member requests maintenance.

## MemberNextSession
props: next (upcoming session), membershipDetails, profilePath.
slots: none.
emit: none.

## MemberDirectory
props: pages (prepared member shortcuts).
slots: none.
emit: open (destination of the first search result).

## ClubSection

props: title, description (optional)
slots: default (section content), actions (optional controls beside the title)
emit: none

## MemberOverview

props: data (member overview)
slots: none
emit: none

## MemberMembership

props: member, plans
slots: none
emit: none

## MemberInvoices

props: none
slots: none
emit: none

## CommerceReceipt

props: receipt
slots: none
emit: print (request to print the receipt)

## ReportingTable

props: title, columns, numericColumns (optional column names), description (optional), empty (optional empty-state message)
slots: default (table rows), empty-action (optional recovery action)
emit: none

## CatalogEntryForm

props: section, singular (item label), catalog, selected (entry key), newTierNames (unused tier names), branchId, busy
slots: none
emit: submit (validated catalog entry), invalid (validation message)

## CommerceInvoiceForm

props: cart (lines with current prices, stock, and availability), memberId, branchId, isPlan, busy, ready, today
slots: none
emit: edit (changed line), remove (item ID), submit (validated invoice request), invalid (validation message)

## StockAdjustmentForm

props: itemName, branchName, stock, busy
slots: none
emit: submit (validated quantity change), cancel, invalid (validation message)
