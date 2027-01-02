# API

Every operation, field, example and error code is in the [Thiyabi API reference](https://claude.ai/artifact/LcsE829ZcYNgDpJLoKipY7). This page explains the decisions behind it. The contract itself is `openapi.yaml`.

## Backend: ASP.NET Core on .NET 10, with PostgreSQL

Five options were compared on speed, years of support and the work they leave to one person.

| Option | Database pages per second | What it gives you | What it costs you |
| --- | --- | --- | --- |
| **ASP.NET Core (C#)** | 609 966 | Validation, API description, rate limits, live events and database layer from one vendor | A third language, beside Dart and TypeScript |
| Go with Fiber | 338 096, estimated | Smallest memory, very stable language | More to write by hand |
| Spring Boot (Java) | 243 639 | The largest enterprise ecosystem | More memory and configuration |
| Node.js with Express | 78 136 | The same language as the admin | Many small packages to keep up to date |
| Laravel (PHP) | 16 800, estimated | A quick first version | The slowest of the five |

The speeds are the TechEmpower “Fortunes” test, round 23, as [ranked by Tuan Anh Pham](https://dev.to/tuananhpham/popular-backend-frameworks-performance-benchmark-1bkh). He estimated the two marked figures.

**Speed is not the reason.** 500 orders a day is a few requests a second, and all five can do that. It is room you will not have to think about again. Three things decided it:

- **Support.** .NET 10 is a long-term release, supported [until 14 November 2028](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core). A new long-term release comes every two years, so you upgrade once every two years.
- **Fewer parts.** Most of what Thiyabi needs ships in one download. Validation, rate limits, live events and time-ordered ids were checked on SDK 10.0.116: they work, and an empty API uses about 72 MB of memory.
- **A strict compiler.** Claude writes much of the code and nobody else reviews it. The compiler refuses a missing field or a wrong type before you run anything.

**When to choose something else:** if Mauri-service already runs on Spring Boot, NestJS or Laravel and you know it well, keep that. The contract, the database, the screens and the phases stay the same. Only “Project layout” below changes.

**PostgreSQL does everything at the start.** It holds orders, money, map positions (with PostGIS) and the queue of messages to send. There is no Redis, no message broker and no second database to run, back up and pay for.

## The system at a glance

One program, one database, one server. You can hold it all in your head, and one person can run it.

![Four apps share one API and one database: customer, driver, laundry and admin talk over HTTPS to Caddy on one server, which sends them to the API. The API and the worker share PostgreSQL with PostGIS. The server calls Bankily, ChinqIT Verify, Firebase, object storage and Sentry](images/architecture.png)

The apps use three outside services directly: Google Maps to draw the map, object storage to upload a photo with a one-time link, and Sentry to report crashes. Everything about money, prices and permissions goes through the API.

The worker is the same program started with another setting. It sends the messages, retries what failed and runs the timed jobs. The API itself calls an outside service only when someone is waiting for the answer: sending or checking a code, and starting a Bankily payment.

## Project layout

```text
api/
  Thiyabi.slnx  global.json  Directory.Packages.props
  src/
    Thiyabi.Domain/            no packages, no database: order flow, prices, ledger entries
    Thiyabi.Api/
      Modules/
        Auth/  Catalog/  Places/  Slots/  Orders/  Dispatch/  Rounds/
        Laundry/  Payments/  Finance/  Tracking/  Issues/  Messages/  Settings/  Team/
      Infrastructure/
        Database/  Bankily/  Verify/  Push/  Storage/  Jobs/
      Program.cs
  tests/
    Thiyabi.UnitTests/         the domain, in milliseconds
    Thiyabi.IntegrationTests/  the API against a real PostgreSQL in a container
```

A module is one folder with everything it needs. Modules call each other through small public functions, never through each other’s tables.

### Create it

`api/` holds the shared settings. These commands add the projects. They were run with SDK 10.0.116, and the empty API starts.

```sh
cd api
dotnet new sln      --name Thiyabi
dotnet new classlib -o src/Thiyabi.Domain
dotnet new web      -o src/Thiyabi.Api
dotnet new xunit    -o tests/Thiyabi.UnitTests
dotnet new xunit    -o tests/Thiyabi.IntegrationTests
dotnet sln add src/* tests/*
dotnet add src/Thiyabi.Api reference src/Thiyabi.Domain
dotnet add tests/Thiyabi.UnitTests reference src/Thiyabi.Domain
dotnet add tests/Thiyabi.IntegrationTests reference src/Thiyabi.Api
```

Then set the port to 5080 in `src/Thiyabi.Api/Properties/launchSettings.json`, where the admin looks for it, and commit the `packages.lock.json` files with the rest.

### Conventions

| Subject | Rule |
| --- | --- |
| Address | `https://api.thiyabi.mr/v1`. A breaking change becomes `/v2`; adding a field is not breaking |
| One prefix per app | `/customer`, `/driver`, `/laundry`, `/admin`. A token from one app is refused on the others |
| JSON | camelCase names, whole numbers for money, UTC times such as `2026-12-30T16:20:00Z` |
| Ids | UUID version 7. People see the code: TY-2481 |
| Lists | `cursor` and `limit`. No page numbers, no total |
| Language | The API sends codes and both names. The apps write the sentences |
| Buttons | Each order has an `actions` list. Apps show what is in it |
| Database names | snake\_case, plural tables, same words as the glossary in [02-product.md](02-product.md) |
| Time | `TimeProvider`, never `DateTime.Now`, so tests can move the clock |
| Packages | EF Core with Npgsql, NetTopologySuite, FirebaseAdmin, an S3 client, OpenTelemetry, Sentry. Ask before adding another |

## Data model

42 tables, all in `schema.sql`. The file was run on PostgreSQL 16 with PostGIS, with the orders from your designs loaded into it.

| Group | Tables | Worth knowing |
| --- | --- | --- |
| People | `users`, `credentials`, `customer_profiles`, `admin_roles`, `otp_challenges`, `sessions`, `devices` | One phone can be a customer and a driver, never two customers |
| Places, prices, windows | `zones`, `addresses`, `garment_categories`, `price_versions`, `prices`, `laundry_prices`, `slot_templates`, `slots`, `laundries`, `laundry_users` | `laundry_prices` is only for a laundry whose contract differs |
| Drivers | `drivers`, `driver_zones`, `driver_positions` | Positions are deleted after 7 days |
| Orders | `orders`, `order_items`, `order_bags`, `order_events`, `stops` | Name, address and prices are copied onto the order |
| Money | `payments`, `bankily_attempts`, `ledger_accounts`, `ledger_entries`, `ledger_lines`, `cash_handovers`, `payouts`, `payout_orders` | Balances are never stored, always added up from the ledger |
| Problems and messages | `issues`, `issue_files`, `files`, `ratings`, `notifications` | Messages are stored as a type and values, not as text |
| Plumbing | `idempotency_keys`, `outbox`, `app_settings`, `audit_log` | `outbox` is the list of things to send |

### What the database refuses by itself

These rules hold even when the code has a bug. Each one was tested.

- **Overbooking.** 40 people raced for 8 places in a window, and 8 got in.
- **Unbalanced money.** An entry that does not add up to zero is refused when the transaction ends.
- **Editing the past.** Ledger lines and order history cannot be changed or deleted. A mistake is corrected with a new entry.
- **Posting twice.** The same payment, delivery or payout can enter the ledger once.
- **Reusing a receipt.** One Bankily reference can pay one order.
- **Skipping a step.** An order cannot be washed before it is counted, or leave `placed` without a laundry.

Booking is one guarded statement, never “read, then write”:

```sql
update slots set reserved = reserved + 1
where id = @slot and not is_closed and reserved < capacity and bookable_until > now();
-- 1 row changed: the place is taken. 0 rows: answer slot_full.
```

### The money ledger

Each event writes one entry with two or more lines that add up to zero. Every balance you see on a screen is the sum of these lines.

| Event | Plus | Minus |
| --- | --- | --- |
| Laundry marks TY-2481 ready | `laundry_cost` 600 | `payable:laundry` 600 |
| Driver delivers it | `receivable` 638 | `revenue` 638 |
| Customer pays in cash | `cash:driver` 638 | `receivable` 638 |
| Or with Bankily | `bankily` 638 | `receivable` 638 |
| Driver hands over 2 340 and you count 2 330 | `cash:office` 2 330, `cash_shortage` 10 | `cash:driver` 2 340 |
| The office puts 20 000 on Bankily | `bankily` 20 000 | `cash:office` 20 000 |
| Thursday payout | `payable:laundry` 22 560 | `bankily` 22 560 |
| Refund of one piece | `claims` 52 | `bankily` 52 |

Margin = revenue − laundry cost − claims − cash shortage.

## Sign-in and permissions

| Who | How they sign in | How long it lasts | Limits |
| --- | --- | --- | --- |
| Customer | Phone, then a code by WhatsApp or SMS | Access 15 minutes, renewed for 60 days | 3 codes in 15 minutes and 10 a day per phone, 20 an hour per IP address, 5 tries per code |
| Driver, laundry | Phone and a 6-digit PIN you create | The same | 5 wrong PINs lock the account for 15 minutes |
| Admin | Email, password, authenticator code | A cookie, 12 hours, or 2 hours without activity | 5 failures lock for 15 minutes |

- **Code length.** Your design has 4 boxes. The API tells the app how many to draw, so you can change it without a new release. 6 is better: it is a hundred times harder to guess.
- **Tokens.** Signed JWT with the user, the app and the session. A customer’s token is refused on `/driver`, even for the same person.
- **Renewal.** A refresh token works once. If an old one comes back, someone copied it: that device is signed out.
- **PIN.** You see a new PIN once, give it to the person, and they must change it. 123456 and repeated digits are refused.
- **Same answer for everyone.** Asking for a code never reveals whether a phone has an account.
- **Permissions.** Each admin operation names one permission, such as `orders.dispatch`. Roles are lists of permissions, following the table in [02-product.md](02-product.md). The check is on the operation, never in the page.
- **Ownership.** Being signed in is not enough. A driver opens only their stops, a laundry only its jobs, a customer only their orders. Anything else answers `not_found`.

## Endpoints

143 operations in 17 groups. Each one carries the phase that builds it, so “build all operations with `x-phase: 3`” is a complete instruction for Claude Code.

| Group | Operations | Phases | What it covers |
| --- | --- | --- | --- |
| Public | 3 | 1, 2 | App settings, prices, districts, before sign-in |
| Sign-in | 13 | 1, 3, 6, 7 | Codes, PIN, admin, tokens, devices |
| Customer account | 10 | 1, 2, 6, 7 | Home, profile, addresses, notifications |
| Customer orders | 13 | 2, 5, 6, 7 | Windows, estimate, booking, tracking, Bankily, problems |
| Driver | 18 | 3, 5, 6 | Duty, round, the seven stop actions, positions, cash |
| Laundry | 12 | 4, 5 | Jobs, receive, count, ready, earnings, history |
| Files | 1 | 3 | Upload link for a photo |
| Admin: dashboard | 2 | 6 | Today’s numbers, live events |
| Admin: orders | 16 | 2, 3, 5 | List, phone order, windows, dispatch, problems solved, corrections, history |
| Admin: laundries | 6 | 2, 4 | Partners and their sign-ins |
| Admin: services and prices | 5 | 2 | Garments, dated price lists |
| Admin: app control | 7 | 2, 5 | Settings, the day of work, windows, holidays |
| Admin: drivers and zones | 11 | 2, 3, 6 | Drivers, rounds, map, districts |
| Admin: finance | 11 | 5 | Summary, cash, deposits on Bankily, payouts, payments, export |
| Admin: complaints | 4 | 7 | Take, answer, refund |
| Admin: messages and team | 7 | 7 | Messages, customers, roles, history |
| Webhooks | 1 | 6 | Delivery status of messages |

The contract comes first. To change an operation, edit `docs/openapi.yaml`, then the code, then regenerate the clients. A test in the API reads the file and fails when a path, a name or an error code differs.

## Flows that must never go wrong

### Booking a pickup

1. Look up the `Idempotency-Key`. If it was used, return the first answer.
2. Check the district is open, the window is bookable, the minimum order is met, and the customer has fewer than 3 open orders.
3. In one transaction: take a place in the window, create the order with its own copy of the address and prices, create the two codes, write the first line of history, and queue the messages.
4. Answer with the order. If the window filled up meanwhile, answer `slot_full`. The app says when booking opens again and keeps every choice.

### Pickup at the door, with or without network

1. The phone saves the action with a key and the time, shows it as done, and opens the next stop.
2. When there is network, it sends the actions in order.
3. The API checks that the stop belongs to this driver, that the order is waiting for pickup, and that the code is right.
4. A wrong code sent at once is refused, and the driver types it again.
5. A wrong code sent more than 2 minutes later is accepted, and the order is put on hold with a `code_mismatch` problem. The bags have already left, so refusing would only lose track of them.
6. If the number of bags differs from the booking, the real number wins.

### Counting

1. The laundry sends the pieces of each kind.
2. The API applies the prices copied on the order: 638 for the customer, 600 for the laundry.
3. The order becomes `washing`, and the customer receives the pieces and the total.
4. If the total is over the estimate by more than 20%, the message shows each line, and support sees a flag before the customer calls.
5. The laundry can correct the count for 15 minutes. After that, only you can adjust the price.

### Paying with Bankily in the app

This follows what a public Mauritanian project learned [while connecting to B-PAY](https://github.com/abdelalaoui/omraty-backend/pull/83). Check each point against the specification BPM gives you.

The price must be final: ready, or counted more than 15 minutes ago, when the laundry can no longer correct it. After five refusals in an hour, the order waits.

1. The customer creates a passcode in the Bankily app, then types it in Thiyabi with their Bankily number.
2. The API saves the attempt with its own operation id **before** calling Bankily. The passcode is never saved or logged.
3. It calls `/payment` and waits up to 45 seconds. That project saw [answers take about 20](https://github.com/abdelalaoui/omraty-backend/pull/84).
4. Bankily answers success (`TS`), failure (`TF`) or unclear (`TA`). Success confirms the order and posts to the ledger. Failure lets the customer try again.
5. Unclear, or no answer, stays `pending`. The worker asks `/checkTransaction` every minute for an hour, then puts it in your “payments to check” list.
6. While one payment is pending, a second is refused. Nobody pays twice.

### Delivery, cash and the end of the day

1. The stop shows the amount due, or 0 when the customer already paid.
2. The driver confirms the same amount, in cash or by transfer with its reference. A different amount is refused.
3. In one transaction the stop is done, the order is delivered, and the ledger gets its entries.
4. In the evening the driver declares the cash. What he takes after it belongs to the next handover. You count it and confirm. A gap is recorded against the driver.

### Thursday payout

1. “Prepare” gathers, for each laundry, the orders its drivers collected up to Wednesday midnight and that no payout covers yet.
2. You send the money with Bankily and type the reference.
3. The laundry sees the payout as soon as it is prepared. From then on, the count and the laundry of its orders cannot be corrected any more. Pressing “Prepare” twice changes nothing, because an order can belong to one payout only.

## Errors, retries and conflicts

Every error has the same shape. The apps read `code`, translate it, and offer the next step.

```json
{
  "type": "https://api.thiyabi.mr/errors/slot_full",
  "title": "Slot is full",
  "status": 409,
  "code": "slot_full",
  "traceId": "4bf92f3577b34da6a3ce929d0e0e4736"
}
```

| Status | Means | What the app does |
| --- | --- | --- |
| 400 | A field is wrong | Shows the message under the field |
| 401 | Not signed in, or the session ended | Renews the token once, then asks to sign in |
| 403 | Signed in, not allowed | Explains, offers support |
| 404 | Does not exist, or is not yours | Goes back to the list |
| 409 | The world changed: window full, already paid | Reloads and explains |
| 412 | Someone edited it since you opened it | Reloads and shows what changed |
| 422 | Understood, but refused: wrong code, wrong amount | Shows the reason |
| 429 | Too many tries | Shows when to try again |
| 503 | Maintenance, or Bankily is down | Keeps the work and tries later |

59 codes exist. The reference lists the ones each operation can return.

### Safe retries

A phone in Nouakchott loses the network in the middle of a request. The app cannot know whether the order was created. So it sends the same request again with the same `Idempotency-Key`.

- New key: do the work and keep the answer for 48 hours.
- Known key, same request: return the kept answer.
- Known key, different request: `idempotency_conflict`. It is a bug in the app.
- Known key, still running: `work_in_progress`. Try again in a second.

### Two people, one order

Reading an order gives a `version`. Changing it sends that version back in `If-Match`. If someone changed the order meanwhile, the answer is 412 and nothing is overwritten.

## Background jobs and messages

| Job | When | What it does |
| --- | --- | --- |
| Send | Every 2 seconds | Takes waiting messages from `outbox`, five tries with growing pauses, then an alert |
| Bankily check | Every minute | Asks about payments that are still unclear |
| Late alerts | Every 5 minutes | Order with no driver after a visit that failed, pickup not done when its window ended, order not sent to a laundry 15 minutes after booking has closed (one just booked or just moved has 15 minutes first), bags not received within 15 minutes, laundry not ready, delivery late. Each one opens a problem on the order, and closes it when the order has caught up, at once when someone gives a new time or sends it. The admin shows the reason beside “En retard” |
| Evening | Every minute | Once booking has closed, sends the orders that still wait to the laundry and the driver of the plan, and plans the trip |
| Open windows | 00:10 | Creates pickup windows seven days ahead |
| Confirm receipt | Every hour | Closes orders delivered more than 24 hours ago |
| Clean up | 03:00 | Positions over 7 days, used codes, keys over 48 hours, photos never attached, photos of complaints closed a year ago |
| Check the money | 04:00 | The ledger adds up to zero and matches the orders. Anything else wakes you |

A message is saved in the same transaction as the change that caused it. If the change fails, no message leaves. If sending fails, the message waits.

### Messages to people

| When | To | Arabic | French |
| --- | --- | --- | --- |
| Booked | Customer | تم حجز الاستلام، اليوم من 4 إلى 6 مساءً. | Collecte réservée aujourd’hui, de 16h à 18h. |
| Driver sets off | Customer | السائق سيدي في الطريق إليك. | Sidi est en route vers vous. |
| Driver arrived | Customer | وصل السائق، وهو أمام الباب. | Votre livreur est devant la porte. |
| Counted | Customer | عددنا 19 قطعة. المبلغ النهائي 638 أوقية. | 19 pièces comptées. Total : 638 MRU. |
| Coming back | Customer | ملابسك في الطريق إليك. | Vos vêtements sont en route. |
| Delivered | Customer | تم التسليم. هل كل شيء على ما يرام؟ | Livré. Tout est en ordre ? |
| Cancelled | Customer | أُلغي طلبك TY-2481. | Votre commande TY-2481 est annulée. |
| New or moved stop | Driver | تغيّرت جولتك، افتحها للمراجعة. | Votre tournée a changé. |
| Bags coming | Laundry | كيسان في الطريق إليك، TY-2481. | Deux sacs arrivent, TY-2481. |
| Paid | Laundry | حوّلنا لك 22 560 أوقية. | Versement de 22 560 MRU effectué. |

Customers get no message when the laundry is ready: they care when it comes, not when it is folded. The pickup code is never written in a push message, because it would show on a locked screen.

## Security

Tick each line in phase 8, with the test or the screenshot that proves it.

### Access

- [ ] Every operation outside Public and Sign-in needs a token and a permission. A test walks the whole contract and calls each one without a token.
- [ ] A customer who changes an id in the address gets `not_found`, never someone else’s order.
- [ ] A token from one app is refused on the other apps’ addresses.
- [ ] Laundry answers never contain a customer’s name, phone, address or price. Customer answers never contain the laundry or the margin.
- [ ] Admin sign-in needs the authenticator code. The last owner cannot be removed.

### Abuse

- [ ] Sending codes is limited by phone and by IP address, with a daily budget that stops the sending and alerts you.
- [ ] General limit: 120 requests a minute per person, 20 for writes.
- [ ] Only photos in JPEG or WebP, 5 MB at most, checked by their content. Location data inside photos is removed.
- [ ] Bodies over 64 KB are refused, except uploads, which never pass through the API.

### Data

- [ ] HTTPS everywhere, with HSTS. The database is not reachable from the internet.
- [ ] PINs and passwords are hashed. Authenticator secrets are encrypted.
- [ ] Logs hold ids, never a phone, an address, a code, a token or a passcode. A test sends each one and searches the logs.
- [ ] Backups are encrypted before they leave the server.
- [ ] Deleting an account erases the name, phone and addresses, and keeps the numbers the accounts need.

### Money

- [ ] Amounts sent by an app are compared with the API’s own calculation, never trusted.
- [ ] Every change to a price, a payment, a payout or a state by hand is in the audit log with a name.
- [ ] Two identical payment requests at the same moment produce one payment.

## Speed and load

500 orders a day is 2 to 6 requests a second on average, and up to 60 at the evening peak. Most of them are drivers sending their position and customers following them. One small server is enough for the first years.

| What | Target, 95 times out of 100 |
| --- | --- |
| Reading a list or an order | 150 ms on the server |
| Booking, stop actions, counting | 300 ms on the server |
| Follow the driver | 50 ms on the server, from memory |
| A change made on a phone appears on the admin | 2 seconds |
| Home screen on 4G in Nouakchott | 1.5 seconds, everything included |

The database was loaded with 200 000 orders, more than a year at 500 a day, on a machine with two processors. The orders table answered in under 0.2 ms, the load of each laundry in 0.8 ms, and a search by name in 5.4 ms. The database will not be the slow part. The network will.

- **Fewer trips.** Home, round and order screens load with one call each. HTTP/3 and compression are on.
- **Small answers.** Lists send only what the row shows. Photos are resized to 1600 px on the phone before upload.
- **The right index.** Each list has its own, already in `schema.sql`. Any query over 100 ms is logged.
- **Memory before Redis.** Settings, prices and last positions stay in the API’s memory. Add Redis only when you need two servers.
- **When to grow.** First a bigger machine, then the database on its own server, then a second API. Look at it when the processor stays above 60% at the evening peak.

## Tests

Test where a mistake costs money or trust. Do not chase a percentage.

| Level | What | Rule |
| --- | --- | --- |
| Domain | Prices, order flow, ledger entries | Every rule and every refused move. Runs in under a second |
| API | Each operation against a real PostgreSQL in a container | One success, each error code, one stranger trying to read it |
| Race | Booking, paying, payout | Many at once: 40 people for 8 places, two identical payments |
| Contract | The running API against `openapi.yaml` | Same paths, names and codes |
| Outside | Bankily and ChinqIT | A stand-in that can answer yes, no, unclear, or nothing for a minute |
| Full day | One script plays 50 orders with four roles | The ledger adds up to zero at the end |

Never test with an in-memory database: it accepts what PostgreSQL refuses.

## Environments, deployment, backups

|  | Your computer | Staging | Production |
| --- | --- | --- | --- |
| Address | `localhost:5080` | `api.staging.thiyabi.mr` | `api.thiyabi.mr` |
| Database | Container, seeded from the designs | Its own, invented data only | Its own |
| Codes | Always `0000` | ChinqIT, real phones | ChinqIT |
| Bankily | Stand-in | BPM test environment | Live |
| Deployed | By you | On every merge to `develop` | By you, from a version tag on `main` |

Never copy production data to staging. It holds real homes and real phone numbers.

### Settings

The API reads its settings from the environment. `.env.example` lists the names. The real values live on each server, and [06-github.md](06-github.md) says where every secret is kept.

| Name | What it is |
| --- | --- |
| `ConnectionStrings__Main` | PostgreSQL address |
| `Jwt__PrivateKey` | Signs tokens. Rotate once a year |
| `Verify__ApiKey` | ChinqIT |
| `Bankily__Mode` | `off` until BPM gives the access, then `bpay`. `fake` on your computer: passcode 0000 is refused, 9999 stays unclear for a minute, 5555 finds Bankily down, any other pays |
| `Bankily__BaseUrl`, `Bankily__Username`, `Bankily__Password` | B-PAY |
| `Firebase__CredentialsPath` | Push messages |
| `Storage__Endpoint`, `Storage__Bucket`, `Storage__Region`, `Storage__Key`, `Storage__Secret` | Photos and backups. Empty on your computer: photos go to a temporary folder |
| `Sentry__Dsn` | Error reports |
| `Run__Mode` | `api` or `worker` |

### Deploying

1. GitHub Actions builds one container image and stores it with the commit number.
2. The server pulls it, runs the migrations, starts the new copy, and waits for `/readyz`.
3. Caddy sends traffic to the new copy, and the old one stops. If `/readyz` fails, the old copy stays.

A migration must work with the old code and the new. To rename a column: add the new one, copy, switch the code, and remove the old one in the next release.

### Backups

- **Every minute:** changes are sent to object storage in another country, so you can go back to any minute of the last 14 days.
- **Every night:** a full copy, encrypted, kept 30 days.
- **Every month:** restore the last one on staging and read ten orders. A backup you never restored is a hope.

Targets: lose at most 5 minutes of data, be back within an hour.

### When something breaks

Write one page for each of these before the pilot: API down, database full, Bankily down, codes not arriving, wrong price published, lost driver phone, leaked key. Each page says how you notice, what to do first, and what to tell customers.
