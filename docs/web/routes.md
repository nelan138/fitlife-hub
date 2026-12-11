# FitLife Hub routes

| Route | Access and purpose |
| --- | --- |
| `/`, `/login` | Sign in. An existing session opens its role’s main workspace. |
| `/dashboard` | Member overview or staff navigation. |
| `/dashboard#bookings`, `/dashboard#history` | Members browse available PT slots, book and cancel appointments, see visits and rate completed sessions. |
| `/dashboard#gate` | Members enter or leave a branch with their pass and gate code. |
| `/members/[id]` | Members see their own details and plans. The **My invoices** tab opens their receipt history. Reception can edit a member’s record. |
| `/branches` | Members find branch addresses, hours, service plans, PT allowances and prices. |
| `/members` | Reception searches by member ID, phone, CCCD or name and can register a new member with optional sign-in. |
| `/bookings` | Reception books or cancels for a selected member at the employee’s assigned branch. |
| `/check-ins` | Reception views today’s branch visits and filters by entry hour. |
| `/teaching` | Trainers see their assigned sessions and confirm completion after the session ends. |
| `/checkout/plans` | Reception and branch managers sell or renew service plans and issue receipts. |
| `/checkout/retail` | Sales staff and branch managers sell products from their branch’s stock. |
| `/inventory` | Sales and managers view local stock and prices. Managers receive stock and adjust inventory. |
| `/invoices` | Managers review and print their branch’s plan and retail invoices. |
| `/members/follow-up` | Branch managers find members with expiring plans or a long gap since their last visit. |
| `/reports/branch` | Managers view branch revenue, occupancy by time slot and best-selling plans and products. |
| `/reports/company` | Executives compare branch revenue, leading plans over six months and membership tiers. |
| `/staff`, `/staff/[id]` | Managers view their branch’s staff and trainer performance. Employees can open their own profile. Executives manage employment, pay and transfers, and compare monthly commissions across branches. |
| `/catalog` | Executives manage branches, services, plans, product pricing and tier thresholds. |

Members’ older gate and booking URLs redirect to the matching dashboard section. `/dashboard/profile` redirects to the signed-in member’s own profile.

Role permissions are enforced on API requests. Record access comes from the signed-in member or the employee’s assigned branch. A member’s package can be used at any branch.

[Website specification](../context/website_spec.md) · [Project report, sections 2.1 and 2.2](../context/incomplete_project_rp.md)
