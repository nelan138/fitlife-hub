## PortalHeader

props: links (Nuxt UI navigation items)

slots: none

emit: none

## StaffPortal

props: title (workspace title)

slots: default (page content)

emit: none

## MemberBookings

props: data (member dashboard bookings and visit history)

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

emit: update:modelValue (numeric branch ID)

## MemberGatePass

props: data (member overview)

slots: none

emit: none

## MemberPortal

props: title, featureHeading (optional)

slots: default (member dashboard data)

emit: none

## TrainingBookingForm

props: memberId (reception’s selected member, otherwise the current member)

slots: none

emit: booked

## TrainingReservations

props: sessions (upcoming bookings), memberId (optional)

slots: none

emit: changed

## TrainingSessionRating

props: bookingId, rating

slots: none

emit: rated

## StaffEmploymentForm
props: optional employee for editing and branches for hiring.
slots: none.
emit: changed after a successful employment change.

## ReportingStaffChanges
props: staff profile.
slots: none.
emit: saved after a salary change or transfer.

## ReportDateFields
props: from and to (ISO dates).
slots: none.
emit: update:from and update:to when the range changes.

## MaintenancePanel
props: title, description, action, busy and optional disabled.
slots: none.
emit: run when the staff member requests maintenance.

## MemberNextSession
props: data (member dashboard).
slots: none.
emit: none.

## MemberDirectory
props: data (member dashboard).
slots: none.
emit: none.
