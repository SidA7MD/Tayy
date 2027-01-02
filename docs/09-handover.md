# Where the project stands

Read this first when you take the work over. It says what is finished, what was decided on the way and is not in the original design, where the code is, and what comes next. When something here stops being true, correct it in the same pull request.

Written on 2 January 2027, at the end of phase 5.

## State of each phase

| Phase | Code | Still open |
| --- | --- | --- |
| 1 Foundations | Merged | A staging server exists only as files in `infra/`. Codes by WhatsApp wait for the ChinqIT account |
| 2 Booking and dispatch | Merged | Google Play account, so that testers can install the apps |
| 3 Driver app | Merged | |
| 4 Laundry app | Merged | |
| 5 Money, and the evening plan | On `feat/phase-5`, one pull request | The real access to Bankily, and the closing test: see below |
| 6 Live | Not started | 9 operations |
| 7 Care and control | Not started | 17 operations |
| 8 Harden, 9 Pilot | Not started | |

Every operation with `x-phase` 1 to 5 exists: 117 of 143. No migration was added after `InitialCreate`; the plan of the evenings is one row of `app_settings`.

### What phase 5 still needs, outside the code

- **Bankily.** BPM has not given the access or its specification. `Bankily__Mode` is `off` on a server and `fake` on a computer. `BpayBankily` in `Infrastructure/Bankily/Bankily.cs` was written from another developer's public code and has never spoken to BPM.
- **The closing test.** “After a simulated week, every account matches to the ouguiya” was not done on real phones. The tests cover each movement of money, and `MoneyCheck` compares the ledger with the orders every night.
- **Release builds.** They were made when the money screens were added, not since the evening plan. Only debug builds were put on a phone after it.

## Decisions taken on the way

These came from the owner or from testing on a phone. Where they differ from the drawings, these win.

### One evening a day

There is one car, so there is one trip. The full table is in [02-product.md](02-product.md), “One evening a day”.

- Customers book from 08:00 to 18:00 for the same evening. They choose no day and no window. Clothes come back the evening after, before midnight.
- At 18:00 the apps say “closed, we open tomorrow at 8”, while the work goes on. The orders go to the main laundry and the driver by themselves.
- The driver collects from everyone, visits each laundry once to leave and to take, then delivers.
- The owner changes every hour in the admin, under Contrôle de l'application, La journée. **Until that page is saved once on a database, the old weekly windows still count.** The admin says so on every page.
- 8 orders an evening and 12 minutes a visit are guesses. Correct them after the first real evenings.

### Rules that testing added

- A new order is not late at once: dispatch has 15 minutes after booking closes, or after the order was booked or changed.
- The admin always says why an order is late or stopped, and whose turn it is (`lateReason`).
- A laundry works on a job only after it confirmed the bags and counted the pieces. The code for the driver appears once the job is ready, and the pieces are counted again before that.
- One code is enough for everything a driver takes at one laundry on one visit.
- The driver may open an order of a coming day and do it today, after he has called the customer.
- The driver sees what a laundry has not finished, and how many orders still wait to be sent.
- Every phone app opens in Arabic, with the language button on its main screen, and shows past work. The admin opens in French.

## Where the code of this phase is

| Subject | API, under `api/src` | Apps |
| --- | --- | --- |
| Hours of the evening | `Modules/Evening/EveningPlan.cs`, `EveningPlanEndpoints.cs` | `web/src/features/app-control/plan-page.tsx` |
| Open, full or closed | `Bookings` in `EveningPlan.cs` | `_Booking` in `customer/lib/features/home/home_view.dart` |
| Sending all orders, and the job at closing | `Modules/Evening/EveningSender.cs` | `web/src/features/evening/evening-page.tsx` |
| Order of the trip | `Modules/Rounds/RoundPlanner.cs`, `Thiyabi.Domain/RoutePath.cs` | `TripPart` in `driver/lib/features/day/day.dart` |
| Hour shown to the customer | `Modules/Evening/Arrivals.cs` | `arrivalOf` in `customer/lib/words.dart` |
| One visit to a laundry | `WithTheVisitAsync` and `IsCodeOfVisitAsync` in `Modules/Rounds/StopEndpoints.cs` | `Day.visit`, `laundry_views.dart`, `visit_lines.dart` |
| Tonight at the laundry | `LaundryMe` in `Modules/LaundryApp/LaundryEndpoints.cs` | `jobs_view.dart`, `receive_all_view.dart` |
| Late orders | `Modules/Orders/LateAlerts.cs`, and the same rule in `AdminOrders.cs` | `web/src/features/shell/late-alert.tsx` |
| Cash and handovers | `Modules/Finance/CashDesk.cs` | `driver/lib/features/cash` |
| Payouts | `Modules/Finance/Payouts.cs`, `LaundryMoney.cs` | `laundry/lib/features/money`, `web/src/features/finance` |
| Bankily and refunds | `Modules/Finance/BankilyPayments.cs`, `PaymentEndpoints.cs` | `customer/lib/features/orders/pay_view.dart` |
| Ledger and its check | `Thiyabi.Domain/Ledger.cs`, `Modules/Finance/Ledger.cs`, `MoneyCheck.cs` | |

## Things that are easy to break

- **The late rule is written twice**, in SQL for the job and in LINQ for the list. Change both, or the filter and the mark disagree.
- **The driver app repeats the server offline.** `Day.after` in `day.dart` must move the same stops as `StopEndpoints`. At a laundry, starting or arriving moves every stop of that visit.
- **The place of a stop** comes from `RoundPlanner.InsertAsync`, which respects what dispatch ordered by hand. Only `ArrangeAsync` plans the trip again.
- **The end of an evening is 23:59**, because a time cannot be 24:00. The apps write “minuit”.
- **Nouakchott is UTC all year.** Never use the time zone of the phone or of the computer.
- **After a change in `openapi.yaml`**, write both clients again: `npm run gen` in `web/`, and `scripts/generate-dart-client.sh` for the apps, which needs Java. The web client is not in git; the phone client is.
- **A new required field in an answer** must also be added to the answers in `test/fakes.dart`, or the tests of that app fail to read them.
- **Texts** go in Arabic and French together. `flutter gen-l10n` writes `app_localizations*.dart`; never edit them.
- **`slot_templates` still exist.** Saving the plan writes them. Their two operations remain in the contract, but the admin has no page for them any more.
- **The automatic sending** is written in the history under the person who saved the plan, with `auto`.

## Known limits

- Reminders appear only while an app is open. Push messages are phase 6.
- The trip is measured in a straight line, not along the streets. Dispatch can reorder it, and “Meilleur trajet” plans it again.
- The plan sends everything to one driver. A second car needs a rule that divides the orders, for example by district.
- An order that was booked in an old window before the plan was saved is not sent by itself once that window has ended.
- The customer app no longer changes the pickup time of an order. Dispatch can, from the order.
- What is not finished at midnight joins the round of the next day, and is late.

## Working on the owner's computer

Windows, with Git Bash, Docker Desktop, Flutter and one Android phone on a cable.

- **Open `Downloads/Tayy/tayy-config`.** It is a git worktree and holds the current branch. `Downloads/Tayy/Tayy` holds the `.git` folder that it uses, on an old branch: do not delete it and do not work there.
- `Tayy/.ship` holds personal helper scripts. They are not part of the project and are never committed.

| To do | Command in Git Bash |
| --- | --- |
| Start the database and the API | `bash /c/Users/PC/Downloads/Tayy/Tayy/.ship/api.sh` |
| Start the admin | `cd /c/Users/PC/Downloads/Tayy/tayy-config/web && npm run dev` |
| Put an app on the phone | `bash /c/Users/PC/Downloads/Tayy/Tayy/.ship/phone.sh customer`, or `driver`, or `laundry` |

Before a commit, run the checks of what you touched:

```sh
cd api && dotnet format --verify-no-changes && dotnet build -c Release -warnaserror && dotnet test -c Release
cd web && npm run gen && npm run lint && npm run typecheck && npm test && npm run build
cd mobile && flutter analyze --fatal-infos     # then flutter test inside each package and app
```

- The API tests need Docker. Close the window of the API first: on Windows a running program locks its files.
- The local database holds old test orders (TY-2477 to TY-2483) that are really late. They are not bugs. `scripts/seed-dev.sh` starts again from nothing, and erases everything.
- Pushing and opening pull requests is done with the owner's own git and `gh`. The owner merges.

**How the owner wants to work:** finish a whole phase, then open one pull request, to save GitHub minutes. Explain in simple English. Give commands for Git Bash only. Say plainly what was not tested.

## Next: phase 6, Live

Start from a fresh `develop` once phase 5 is merged:

```sh
git fetch origin && git switch -c feat/phase-6 --no-track origin/develop
```

1. **Push messages** (`registerDevice`, `listNotifications`, `readNotifications`): the most useful first. The laundry hears that it is 16:00 and something is not ready, the driver that his trip is there, the customer that he is next. It needs a Firebase project from the owner, and a new dependency: ask first.
2. **Messages for people without the app** (`messageStatus`): needs the ChinqIT account.
3. **Positions and tracking** (`sendPositions`, `trackOrder`, `listPositions`): “The place is kept from phase 6 on” in `StopEndpoints.cs`, and the map in `way_view.dart`, wait for it.
4. **Dashboard and live updates** (`getDashboard`, `streamEvents`): they replace the questions that the admin asks every 30 or 60 seconds.

### What only the owner can do

| What | Needed for |
| --- | --- |
| Access and specification of B-PAY from BPM | Bankily in the app. The most urgent |
| ChinqIT account | Real sign-in codes, and messages without the app |
| A server for staging | Testing with other people |
| Google Play account, and 12 testers for 14 days if it is personal | Publishing |
| The domain `thiyabi.mr` | Addresses, staging, the public pages |
| A signed laundry, open around 20:00 | The whole evening plan |
| A Firebase project | Push messages |

Keys and passwords never go in the repository or in a conversation.
