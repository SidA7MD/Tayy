# Phases

## The road to launch

![Ten phases over 27 weeks: 0 week 1, 1 weeks 2–3, 2 weeks 4–7, 3 weeks 8–11, 4 weeks 12–13, 5 weeks 14–16, 6 weeks 17–18, 7 weeks 19–20, 8 weeks 21–23, 9 weeks 24–27](images/road-to-launch.png)

Each phase ends with something you can use, not with a finished layer. After phase 2 you could already serve ten friends, moving each step by hand from the admin.

The weeks are an estimate, from the number of screens and operations in each phase. After phase 1, compare the real time with the plan and stretch everything else by the same factor. If you work ten hours a week, count about 15 months instead of six.

If you run out of time, cut in this order: offers sent to customers, ratings, the drivers map, live tracking. Never cut the ledger, the offline queue, or the backups.

The same 85 tasks are in `docs/backlog.json`, and become GitHub issues with one command.

## Phase 0: Decide and register

**Week 1.** No open question blocks the code, and everything that takes weeks to arrive has been requested.

- [ ] **Answer the open decisions** (ops). The five boxes under “Your decisions” in [01-start-here.md](01-start-here.md) are ticked, with the answer beside each.
- [ ] **Buy the domain and create owner addresses** (ops). `owner@` and `support@` on your domain receive mail.
- [ ] **Ask BPM for a Bankily merchant account with B-PAY access** (ops). You hold the official specification, test credentials and the fee in writing.
- [ ] **Open a ChinqIT Verify account and test real numbers** (ops). A code arrives by WhatsApp and by SMS on a Mauritel, a Mattel and a Chinguitel number. You know the price of each.
- [ ] **Open the Google Play and Apple developer accounts** (ops). Both accounts are verified. As a company if you are registered: Google then skips the 12-tester rule.
- [ ] **Ask the data protection authority what Thiyabi must file** (ops). You know which form applies and whether hosting in Europe needs approval.
- [ ] **Sign the first laundry** (ops). Prices, daily capacity, deadline and who pays for damage are in a signed page.
- [ ] **Drive five real trips with the map open** (ops). You know if Google Maps finds the streets of your first district, and the real minutes between stops.
- [ ] **Draw the screens phase 2 needs** (design). Address form with pin, washing choices, cancelled order, empty and error states exist in both languages.
- [ ] **Create the repository** (infra). `scripts/setup-github.sh` ran: labels, milestones, issues and rules are in place.

**Move on when:** Your decisions are written down, the Bankily request is sent, and one laundry has agreed on prices and capacity.

## Phase 1: Foundations

**Weeks 2 to 3.** You can sign in on a phone and on the web, against a server on the internet. It builds 12 API operations (`x-phase: 1` in the contract).

- [ ] **Workspace skeleton with a green gate** (infra). The three folders build, `gate` passes, and a wrong commit message is refused.
- [ ] **First migration and seed data** (api). The database matches `schema.sql`, and one command loads the orders shown in the designs.
- [ ] **Errors, request ids, health checks** (api). Every error is a problem with a `code`. `/healthz` and `/readyz` answer.
- [ ] **Safe retries** (api). The same `Idempotency-Key` twice returns the first answer and changes nothing.
- [ ] **Customer sign-in by code** (api). ChinqIT in staging, a fixed code on your computer. Limits on phone and address are tested.
- [ ] **Admin sign-in with password and authenticator** (api). Cookie is HttpOnly and Strict, writes need the CSRF header, five failures lock for 15 minutes.
- [ ] **Rotating refresh tokens** (api). Using an old refresh token signs that device out.
- [ ] **Staging server, deploy on merge, nightly backup** (infra). A merge to `develop` is live on staging in under 10 minutes. A backup from last night was restored.
- [ ] **Admin shell** (web). Sidebar, header, French and Arabic switch, right to left, sign-in and permission guard.
- [ ] **Flutter workspace and Thiyabi design package** (mobile). Buttons, cards, steppers, badges and fields match the designs, with picture tests in Arabic and French.
- [ ] **Customer: welcome, sign-in, sign-up, sign out** (mobile). Everything works on staging, with the code filled in by itself on Android.
- [ ] **Update, maintenance and offline screens** (mobile). Changing the setting on the server shows each one at the next start.

**Move on when:** A new number signs up on a real Android phone in under a minute, you sign in to the admin with a password and a code, and last night’s backup restores.

## Phase 2: Booking and dispatch

**Weeks 4 to 7.** A real order runs from booking to delivery, with you moving the states by hand. It builds 40 API operations (`x-phase: 2` in the contract).

- [ ] **Districts and addresses** (api). A pin outside an open district is refused with a clear message.
- [ ] **Pickup windows** (api). Windows appear seven days ahead by themselves. Forty people race for eight places and eight get in.
- [ ] **Prices and the one calculator** (api). 4, 5 and 10 pieces give 638, 600 and 38. A new price never changes an old order.
- [ ] **Orders and the state machine** (api). Every allowed move works, every other move is refused, and each writes a line of history.
- [ ] **Dispatch and manual corrections** (api). The panel shows each laundry’s load. You can enter a count or a payment for someone whose phone is dead. Drivers come from the seed data until phase 3.
- [ ] **Customer: home and prices** (mobile). Shows the next window, the prices and any open order in one call.
- [ ] **Customer: booking in four steps** (mobile). Bags and washing choices, window, address, review, confirmation. Going back loses nothing.
- [ ] **Customer: addresses with a map pin** (mobile). Add, change, remove and choose a default address.
- [ ] **Customer: orders, detail, washing stages, cancel** (mobile). The buttons shown match the `actions` the API sends.
- [ ] **Orders table and side panel** (web). Filters live in the address bar. Choosing a laundry and a driver takes two clicks.
- [ ] **Take an order by phone** (web). An order for a caller takes under 90 seconds and sends the pickup code.
- [ ] **Laundries, prices, windows, districts, settings** (web). Everything seeded by hand in phase 1 can now be changed on screen.
- [ ] **Test builds on real phones** (infra). One click on GitHub puts the staging app on your phone and your friends’ phones, through Google Play’s internal track.

**Move on when:** Ten orders from friends and family go from booking to delivered. You could run a small service today, by phone.

## Phase 3: Driver app

**Weeks 8 to 11.** A driver works a full day without calling you. It builds 22 API operations (`x-phase: 3` in the contract).

- [ ] **PIN sign-in and reset** (api). Five wrong PINs lock for 15 minutes. A new PIN must be changed at first sign-in.
- [ ] **Rounds and stops** (api). Dispatch creates the stops. Ready laundry plans its own way back.
- [ ] **Stop actions** (api). Bags, codes and reasons are checked. Replaying an action changes nothing.
- [ ] **Ledger core** (api). Delivery, cash and laundry earnings post balanced entries, once each.
- [ ] **Photos** (api). The phone uploads straight to storage with a link that works once.
- [ ] **Driver: sign-in, round, duty switch** (mobile). Remaining, done and cash match the server.
- [ ] **Driver: on the way** (mobile). Call, open in Google Maps, and “arrived”.
- [ ] **Driver: pickup, drop-off, collect, deliver** (mobile). The four screens match the designs, with the code typed on large keys.
- [ ] **Driver: when it goes wrong** (mobile). No answer, wrong bag, shop closed: each has a reason, a photo if useful, and a next step.
- [ ] **Driver: offline queue** (mobile). Actions done without network are sent in order later, and a refusal is shown in plain words.
- [ ] **Drivers and rounds** (web). Add a driver, reset a PIN, reorder a round by dragging.

**Move on when:** One driver finishes a nine-stop round with airplane mode on for three stops, and every record is right.

## Phase 4: Laundry app

**Weeks 12 to 13.** A partner laundry works from the app alone. It builds 10 API operations (`x-phase: 4` in the contract).

- [ ] **Laundry jobs** (api). The answers never contain the customer’s name, phone, address or price. A test proves it.
- [ ] **Laundry: sign-in, jobs, receive bags** (mobile). New bags must be received before counting.
- [ ] **Laundry: count** (mobile). The total updates as pieces are added, and can be corrected for 15 minutes.
- [ ] **Laundry: ready, with the collection code** (mobile). The code is large enough to read across a counter.
- [ ] **Laundry: report a problem before washing** (mobile). A stain or tear is saved with a photo and the time.
- [ ] **Laundry sign-ins and load** (web). Create a sign-in after the contract. See today’s load against capacity.
- [ ] **Late alerts** (api). You are told when bags are not received within 15 minutes or not ready on time.

**Move on when:** A partner handles ten orders without paper and without calling you.

## Phase 5: Money

**Weeks 14 to 16.** Every ouguiya is explained. It builds 30 API operations (`x-phase: 5` in the contract).

- [ ] **Cash statement and handover** (api). A gap between declared and counted cash is recorded against the driver.
- [ ] **Weekly payouts** (api). Preparing Thursday’s payouts twice creates them once.
- [ ] **Bankily in the app** (api). An unclear answer stays pending and is checked every minute. The customer is never charged twice.
- [ ] **Transfers at the door and refunds** (api). One Bankily reference can pay one order only.
- [ ] **Customer: pay with Bankily** (mobile). Waiting, success, refusal and “still checking” each have a screen.
- [ ] **Driver: cash and handover** (mobile). The list adds up to the total, and the button closes the day. He reads his past days and handovers.
- [ ] **Laundry: earnings and payouts** (mobile). Days, pieces and the last payout match finance. Every finished job can be found again.
- [ ] **Finance** (web). Summary, handovers, payouts, payments to check, export.

**Move on when:** After a simulated week, cash held, office cash and Bankily match what customers paid minus what laundries received, to the ouguiya.

## Phase 6: Live

**Weeks 17 to 18.** People stop asking “where is my laundry?” It builds 9 API operations (`x-phase: 6` in the contract).

- [ ] **Push messages** (api). Sent after the change is saved, retried on failure, never twice.
- [ ] **Positions and tracking** (api). Tracking answers from memory. Positions are deleted after seven days.
- [ ] **Messages for people without the app** (api). Phone customers get the pickup code and the price by WhatsApp or SMS.
- [ ] **Customer: tracking and notifications** (mobile). Waiting, on the way and arrived. Polling stops when the screen closes.
- [ ] **Driver: position while on duty** (mobile). Runs with a visible notification and stops when duty ends.
- [ ] **Live updates, dashboard, drivers map** (web). A change made on a phone appears on the web within two seconds.

**Move on when:** A customer sees the driver move within 15 seconds, and each step sends one message in the right language.

## Phase 7: Care and control

**Weeks 19 to 20.** You can handle a complaint, a new colleague and a bad day without touching the database. It builds 17 API operations (`x-phase: 7` in the contract).

- [ ] **Customer: report, confirm, rate** (mobile). Reports accept photos and close 48 hours after delivery.
- [ ] **Complaints** (web). Take, answer, refund or reject, with the full history of the order beside it.
- [ ] **Messages, customers, team, history of changes** (web). Four roles, and every sensitive action names who did it.
- [ ] **Customer: devices, delete account** (mobile). Deleting erases the name, phone and addresses and keeps the accounts.
- [ ] **Public pages** (web). Home, terms, privacy and account deletion, in both languages, without signing in.
- [ ] **App control** (web). Maintenance, oldest allowed version, fees and holidays.

**Move on when:** A complaint goes from photo to refund on screen, and a customer deletes their account alone.

## Phase 8: Harden and publish

**Weeks 21 to 23.** Safe, fast and in the stores.

- [ ] **Security review** (api). Every line of the security checklist in [03-api.md](03-api.md) is ticked, with proof.
- [ ] **Load test** (api). 200 customers polling and 20 drivers sending: the targets in [03-api.md](03-api.md) hold.
- [ ] **Production server and release by tag** (infra). `server-v1.0.0` goes live when you push the tag. Going back to the previous one takes under five minutes.
- [ ] **Restore drill, alerts and emergency pages** (infra). A stranger could restore the service from your notes. A stopped API reaches your phone in five minutes. The seven pages listed at the end of [03-api.md](03-api.md) exist.
- [ ] **Low-cost phones and proofreading** (mobile). Works on a 2 GB Android phone. A native reader approved the Arabic and the French.
- [ ] **Store pages and review accounts** (ops). Texts, screenshots, privacy forms, and a test account that reviewers can use without a code.
- [ ] **Twelve testers for fourteen days** (ops). Only for a personal Google account. Start it during phase 6, so the days pass while you work. Invite 20 people: some will leave.
- [ ] **iPhone release** (mobile). TestFlight first, then review.

**Move on when:** Both stores approve the customer app, and a full restore takes under an hour.

## Phase 9: Pilot

**Weeks 24 to 27.** Prove it in one district before adding a second.

- [ ] **One district, two laundries, thirty invited customers** (ops). Everyone has your number and knows it is a pilot.
- [ ] **Fifteen minutes every evening** (ops). Late orders, complaints, cash gaps and app crashes are read daily.
- [ ] **Fix the three worst problems each week** (ops). Written on Sunday, shipped by Thursday.
- [ ] **Decide on the price again** (ops). The real cost of four stops is known. Change the fee or the margin before growing.

**Move on when:** 100 orders delivered, 95% on time, under 2% with a complaint, and a positive margin once the driver is paid.

## Closing a phase

Do the same five things each time. It takes an hour.

1. Run the “Move on when” test on staging, with real phones, and film it.
2. Move each unfinished issue to the next milestone, or delete it. Then close the milestone.
3. Correct this documentation where the code turned out differently.
4. Compare the planned weeks with the real ones, and move the later phases.
5. Take one day away from the project.

## After the launch

The first version leaves these out on purpose. Each has a sign that its time has come. The numbers are suggestions.

| Later | Why it waits | Start when |
| --- | --- | --- |
| Masrvi and Sedad | Cash and one wallet cover the pilot. Each wallet is another contract and another integration | One customer in ten asks for it |
| Dividing the orders between several drivers | With one car, every order goes to the driver of the evening | There is a second car |
| The trip along the streets | It is planned in a straight line, and dispatch can change it | A round passes 15 stops |
| Chat inside the app | Customers already use WhatsApp, and you can answer from there | Support no longer fits on one phone |
| Promo codes and referral | A discount on a margin of 2 MRU a piece is a loss | The margin covers the driver |
| Weekly or monthly plans | A fair price needs real habits | A third of customers order every week |
| iPhone for drivers and laundries | You choose their phones, and Android costs less | A good partner has only an iPhone |
| Pulaar, Soninke, Wolof | The texts are already in separate files, ready to translate | Customers ask, and you have a native reader |
| A second city | The app already works by district. Laundries and drivers are the hard part | Nouakchott has made money for three months |
