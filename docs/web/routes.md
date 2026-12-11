FitLife Hub routes

/                    for redirecting to /dashboard after sign-in or /login for guests
/dashboard            for signed-in members and staff to open their role’s workspace
/login                for members and staff to sign in with the same email and password form
/members              for reception to search for or register members
/members/[id]         for members to view their own profile, plans, tier and loyalty points, and reception to view or edit member details
/members/follow-up    for branch managers to find inactive members and members with expiring plans
/bookings             for members to view trainer availability, book or cancel PT sessions, see visit and appointment history, and rate completed sessions; reception can book or cancel for a selected member
/teaching             for trainers to view assigned sessions and mark them complete
/gate                 for members to scan in or out at a branch gate
/check-ins            for reception to see today's branch visits and filter by time
/inventory            for sales staff and branch managers to check local prices and stock; managers can also receive stock or adjust quantities
/checkout/plans       for reception to sell or renew service plans and issue an invoice
/checkout/retail      for sales staff to sell products and issue an invoice
/invoices             for branch managers to review service plan and retail invoices in separate tabs
/staff                for branch managers to find employees at their branch and executives to find employees company-wide
/staff/[id]           for an employee's profile. Trainers see their ratings, monthly commissions and branch history. Managers see branch trainer performance. Executives manage pay and transfers and review commissions.
/reports/branch       for branch managers to see revenue, occupancy by time slot and best-selling plans and products
/reports/company      for executives to compare branch revenue, see the top plan over six months and review membership tier distribution

Navigation and access

My profile opens /members/[id] for a member or /staff/[id] for an employee, using the signed-in person's ID.
Member navigation links to /dashboard, /bookings, /members/[id] and /gate. The dashboard also links directly to recent PT sessions and club visits at /bookings#history.
Staff dashboard links are /members for reception, /teaching for trainers, /checkout/retail for sales, /reports/branch for managers and /reports/company for executives.
On shared pages, the server checks the viewer's permitted records, fields and actions. For member self-service bookings, the member ID comes from the signed-in session.

Pending website-scope confirmation (project report §2.2)

/branches             for members to browse branches, services, plans and prices
/catalog              for executives to manage branches, services, plans, products and membership tiers
Member invoice history would be a tab on /members/[id].

Sources: website_spec.md and incomplete_project_rp.md §§2.1–2.2.
