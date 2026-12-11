# Local sample accounts

Open `/login` after running `npm run local`.

| Role | Email | Password | Opens after sign-in |
| --- | --- | --- | --- |
| Member | member@fitlife.test | `FitLifeDemo2026!` | `/dashboard` |
| Reception | reception@fitlife.test | `FitLifeDemo2026!` | `/members` |
| Trainer | trainer@fitlife.test | `FitLifeDemo2026!` | `/teaching` |
| Sales | sales@fitlife.test | `FitLifeDemo2026!` | `/checkout/retail` |
| Branch manager | manager@fitlife.test | `FitLifeDemo2026!` | `/reports/branch` |
| Executive | executive@fitlife.test | `FitLifeDemo2026!` | `/reports/company` |

A new local database includes 12 sample branches. The demo staff start at Thảo Điền. The member starts with an active PT package, an upcoming session, completed training, visit history and receipts. Reception can register additional members and set their sign-in password.

The demo computes commissions at **10%** of the purchased plan’s price per PT session, credited to the branch where the trainer completed it. The project report leaves the percentage configurable. The value is stored in `dbo.ClubSettings.CommissionRate`.
