# Launch in Mauritania

## Start these in the first week

Other people decide how long these take, so ask before you write code. Everything else can be built while you wait.

| What | Why so early | What it costs |
| --- | --- | --- |
| A registered business | A company account at Google needs it, and BPM will probably ask for it too | Ask a local accountant which form suits one person |
| D-U-N-S number | Google opens no company account without one, and it [can take 30 days](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en-EN) | Free |
| Google Play account | A company account skips the test with 12 people | 25 dollars, once |
| Apple developer account | If joining from Mauritania is difficult, you want to know now | 99 dollars a year |
| Bankily merchant with B-PAY | Phase 5 cannot finish without the test access | Ask BPM |
| Codes by WhatsApp and SMS | Phase 1 needs them on staging | Ask ChinqIT |
| Data protection authority | The answer can change where you host | Ask the APD |
| Domain name | The app ids and every address depend on it | Ask the registrar |
| WhatsApp number for support | Customers write there from the first day | A SIM card kept for this only |

Two things to check before you pay:

- Google keeps [a list of countries](https://support.google.com/googleplay/android-developer/answer/9306917) where a developer can register. Check that Mauritania is on it.
- With a company account, Google shows your legal name, address, email and phone number on the store page. Use the office’s, not your home’s.

## Bankily

There are two ways to be paid with Bankily. Start with the first: it needs a merchant account, but nothing to connect.

1. **At the door, from the first order.** The customer transfers to your [merchant code or QR](https://www.techafricanews.com/?p=2423), and the driver types the reference in the app. You compare it with your Bankily statement in “payments to check”.
2. **Inside the app, from phase 5.** The customer types a passcode made in the Bankily app, and B-PAY confirms the payment.

What this documentation says about B-PAY comes from [another developer’s public project](https://github.com/abdelalaoui/omraty-backend/pull/83), not from BPM. It is good enough to plan with and not good enough to go live with. The code of `Infrastructure/Bankily` follows it: compare every name in `BpayBankily` with the specification of BPM before the first real payment.

### What to ask BPM

- [ ] The official B-PAY specification, with its version and date.
- [ ] A test address, a test merchant, and test customers with their passcodes.
- [ ] The fee on each payment, and who pays it. A fee of 1% on 638 MRU takes 6 of your 38.
- [ ] When the money reaches your account.
- [ ] The smallest and largest payment, and the limits per day.
- [ ] How to refund. Without a refund call, you send each refund by hand.
- [ ] What an unclear answer means, and how long a payment can stay unclear.
- [ ] Whether your server’s address must be registered with them.
- [ ] A daily statement as a file, to compare with the ledger.
- [ ] A way to pay several laundries at once on Thursday.
- [ ] A phone number for an incident in the evening, when you deliver.

## Codes by WhatsApp and SMS

Send sign-in codes by WhatsApp first and by SMS when WhatsApp fails. WhatsApp is [the most used messaging app in Mauritania](https://prelude.so/countries/mr), and an international SMS costs a large part of your margin.

| Option | Price found for one message | Remarks |
| --- | --- | --- |
| [ChinqIT Verify](https://docs.sms.chinqit.com/en/api-v2) | Not published. Ask | WhatsApp, SMS and email, in Arabic and French. It creates and checks the code itself |
| International SMS | [0.22 dollars at D7](https://d7networks.com/sms/mauritania/), [0.17 to 0.26 elsewhere](https://www.sent.dm/resources/mauritania-sms-pricing) | About 7 to 10 MRU, at 40 MRU a dollar |
| WhatsApp through Prelude | [0.0119 euros](https://prelude.so/countries/mr) | About half an ouguiya. Needs an account abroad |

ChinqIT is the first choice because one service covers both channels and both languages. The API reaches it through one small file, so changing provider later touches nothing else.

### Test it before you sign

- [ ] Send ten codes to each network, Mauritel, Mattel and Chinguitel, in the morning, afternoon and evening.
- [ ] Nine out of ten should arrive in under 20 seconds.
- [ ] Turn WhatsApp off on one phone. The SMS should follow within 30 seconds.
- [ ] Ask what a code costs when it is never typed. Some providers charge for sending, others for success.

### Protect the budget

Thieves ask an app for thousands of codes to numbers that earn them money. Accept only `+222` numbers, keep the limits written in [03-api.md](03-api.md), and stop sending when the daily budget is reached. The admin tells you when that happens.

## Privacy law and contracts

This is not legal advice. Use this section to prepare your questions, and have a Mauritanian lawyer read the final texts.

Law 2017-020 of 22 July 2017 protects personal data, and the Autorité de Protection des Données (APD) applies it. Its [internal rules](https://natlex.ilo.org/dyn/natlex2/r/natlex/fe/details?p3_isn=112890) date from October 2023, and it [signed an agreement with Morocco’s authority](https://www.cndp.ma/wp-content/uploads/2026/01/CNDP-CP-APIDE-2026-Partenariat-CNDP-et-APD-VFR.pdf) in January 2026, so it is active. The [national data strategy](https://mtnima.gov.mr/wp-content/uploads/2024/07/Strategie-de-donnees.pdf) plans to revise the law, including the rules for data that leaves the country.

### Ask the APD

- [ ] Does Thiyabi need a declaration or an authorization for names, phones, home positions and photos?
- [ ] Does following a driver’s position during work need something more?
- [ ] May the server and the backups be in Europe, and what must be signed?
- [ ] How long may orders and photos be kept?
- [ ] What must a customer read before accepting?

### What the privacy page says

| Data | Why you need it | How long you keep it | Who else sees it |
| --- | --- | --- | --- |
| Name, phone, district | The account, and reaching the customer | Until the account is deleted | The driver, until the stop is finished |
| Address, pin, note | Pickup and delivery | Until the account is deleted | The driver, until the stop is finished |
| Orders and payments | The service and the accounts | As long as accounting law asks | The laundry sees pieces only. Bankily sees the payment |
| Photos of a problem | Judging a complaint | One year after it is closed | Nobody outside Thiyabi |
| Driver’s position | Showing the way, on duty only | 7 days | The customer, during their own stop |
| Crash reports, without names | Repairing the apps | 90 days at most | Sentry |

### What each contract must settle

- **Customer, on `/terms`:** the count sets the price, not the estimate. The deadline, and what you give when you are late. The most you pay for a lost or damaged piece, and 48 hours to report it. What you refuse to wash. Money left in pockets. How long you keep clothes nobody receives.
- **Laundry:** price of each garment, pieces a day, ready at 14:00. Stains are reported before washing, or the laundry pays. Payout every Thursday. No contact with your customers. How either side stops, and with how much notice.
- **Driver:** cash is handed over every evening, and who pays a gap. Bags are sealed in front of the customer. The position is followed on duty only. Who pays for fuel, phone, internet and an accident.

## What it costs each month

The machines cost about 33 dollars a month while you build and 57 after the launch. Drivers will cost far more, so the pilot section matters more than this one.

| Dollars a month | While you build | After the launch | Where the price comes from |
| --- | --- | --- | --- |
| Server for staging, 4 GB | 20 | 20 | [Vultr, 20 dollars](https://tech-insider.org/hetzner-cloud-vs-digitalocean-vultr-linode-4gb-pricing-2026/), or [Hetzner, 19.49 euros](https://northflank.com/blog/hetzner-cloud-server-price-increases) |
| Server for production, 4 GB | 0 | 20 | The same. 8 GB costs 35.49 euros at Hetzner |
| Photos and backups | 1 | 5 | Estimate |
| GitHub Pro | 4 | 4 | From memory. Free for students |
| Apple | 8 | 8 | 99 dollars a year |
| Push messages, error reports, map on phones | 0 | 0 | Inside the free limits at this size |
| **Total** | **33** | **57** | About 1 300 and 2 300 MRU, at 40 MRU a dollar |

Not in this table: Google’s 25 dollars, paid once, the domain, codes and messages, Bankily’s fees and your Claude subscription.

**Choose the server by measuring.** Take a phone in Nouakchott and measure the delay to two or three European data centers, on each mobile network, for a day. Rent the closest one. Prices moved a lot in 2026, so look again on the day you order.

## A day with Thiyabi

The hours come from your designs: four windows from 12:00 to 20:00, laundry ready at 14:00, clothes back before 19:00.

| Time | You | Drivers | Laundries |
| --- | --- | --- | --- |
| 08:00 | Open the admin and read “Needs you now”. Answer the night’s messages |  | Wash what arrived yesterday |
| 10:30 | Send the orders of the first window to a laundry and a driver. Repeat an hour and a half before each window | Read the round | Say if they are full |
| 12:00 | Watch the late alerts | First pickups, then the laundry | Receive, count, start |
| 14:00 | Call any laundry whose bags are not ready | Collect the clean bags | Yesterday’s bags are ready |
| 14:00 to 19:00 | Take orders by phone, help drivers | Deliver and pick up on the same trips | Receive and count |
| 19:00 | Check that everything promised today was delivered | Last window of pickups |  |
| 20:30 | Count the cash with each driver and confirm | Last bags to the laundry, then hand over the cash | Receive the last bags |
| 21:00 | Fifteen minutes: complaints, cash gaps, crashes, tomorrow’s load |  |  |
| 22:00 | Support closes |  |  |

- **Thursday:** prepare the payouts, send them with Bankily, paste each reference.
- **Sunday:** read the numbers below and choose the week’s issues.
- **Before a holiday:** close its windows a week ahead, and call the customers who already booked.
- **Every month:** restore a backup, update the packages, compare the Bankily statement with the ledger.

This day fills 08:00 to 22:00. Until you have a dispatcher, open only two windows, 14–16 and 16–18, and keep the morning for code.

## The pilot and the numbers to watch

The pilot answers one question: does an order pay for its driver? The app will probably work. The price may not.

### What a driver may cost

TY-2481 leaves 38 MRU. This table shows the most a driver may cost you in a day, with salary, fuel and phone, before you lose money. It is simple multiplication, with orders the size of TY-2481.

| Orders a day for one driver | No delivery fee | Fee of 30 MRU | Fee of 50 MRU |
| --- | --- | --- | --- |
| 8 | 304 | 544 | 704 |
| 12 | 456 | 816 | 1 056 |
| 16 | 608 | 1 088 | 1 408 |

TY-2481 is a large order, with 19 pieces. An order of 8 pieces leaves 16 MRU, less than half. Write your real cost of a driver’s day beside this table before you choose the fee.

### Every Sunday

| Number | How to count it | Target | If you miss it |
| --- | --- | --- | --- |
| On time | Delivered before the promised hour | 95% | Fewer orders per window, or another laundry |
| Complaints | Orders with a problem | Under 2% | Read each one. Look for the same laundry or driver |
| Surprise | Final price over 20% above the estimate | Under 10% | Ask for the count at booking |
| Cash gap | Declared minus counted | 0 | Talk the same evening |
| Coming back | Customers who order again within two weeks | 40% | Call five who did not |
| Orders per driver per day | Delivered orders | 12 | A smaller district, not a second one |
| Margin after the driver | Margin and fees, minus the driver’s day | Above 0 | Change the price before growing |

The first two and the last close phase 9. The others are suggestions: replace them once you know your own numbers.

**Open a second district** when all seven have held for three weeks. Growing before that multiplies the loss.

## Sources, and what is not confirmed

Read on 30 December 2026. Prices and rules change, so open the page again before you decide.

| Subject | Source |
| --- | --- |
| Your own market study | [LivraisonSmart](https://claude.ai/artifact/Sj1s7DV7rL7F2TV8CWEMpi), 17 December 2026: wallets, cash on delivery, WhatsApp, no street addresses |
| B-PAY in practice | [First](https://github.com/abdelalaoui/omraty-backend/pull/83) and [second](https://github.com/abdelalaoui/omraty-backend/pull/84) reports of one project, and [a copy of a specification](https://github.com/Cheikh-dah/Bankily-api-doc) |
| Codes | [ChinqIT Verify](https://docs.sms.chinqit.com/en/api-v2), [Prelude](https://prelude.so/countries/mr), [D7](https://d7networks.com/sms/mauritania/), [sent.dm](https://www.sent.dm/resources/mauritania-sms-pricing) |
| Data law | [APD internal rules](https://natlex.ilo.org/dyn/natlex2/r/natlex/fe/details?p3_isn=112890), [national data strategy](https://mtnima.gov.mr/wp-content/uploads/2024/07/Strategie-de-donnees.pdf) |
| Google Play | [Company accounts](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en-EN), [12 testers](https://support.google.com/googleplay/android-developer/answer/14151465), [Android version](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en-419) |
| Servers | [Hetzner after June 2026](https://northflank.com/blog/hetzner-cloud-server-price-increases), [four providers compared](https://tech-insider.org/hetzner-cloud-vs-digitalocean-vultr-linode-4gb-pricing-2026/) |
| Technology | [.NET support dates](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core), [Flutter releases](https://docs.flutter.dev/release/whats-new), [Google Maps prices](https://developers.google.com/maps/billing-and-pricing/pricing) |
| GitHub and Claude Code | [Plans](https://docs.github.com/en/get-started/learning-about-github/githubs-plans), [attribution setting](https://dev.classmethod.jp/en/articles/claude-code-attribution-setting/), [report that it was ignored](https://github.com/anthropics/claude-code/issues/18253) |

### Still open

- **Bankily:** the official specification, the fees, and how long BPM takes to give access.
- **ChinqIT:** the price, and how fast codes arrive on each network.
- **The law:** which form applies to you, and the rule for hosting abroad.
- **The stores:** whether Google and Apple accept a developer account from Mauritania without difficulty.
- **Competitors:** one search found no laundry app in Nouakchott. That does not prove there is none. Ask ten people.

### Tested, and not tested

- **Tested:** the database file, the API contract, the project in `web/` with every check of the pipeline, the .NET features and commands, the client written for the phones, the git hooks, and the GitHub script against a stand-in.
- **Not tested:** compiling anything in Flutter, Entity Framework with PostGIS, and the workflow on GitHub itself. Phase 1 proves these three first.
