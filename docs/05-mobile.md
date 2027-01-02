# Mobile

## Three apps, one workspace

Customer, driver and laundry are three separate apps in the stores, built from one Flutter workspace. They share the look, the API client and the offline queue, so a fix is made once.

```text
mobile/
  pubspec.yaml                 the workspace, one lock file for everything
  apps/
    customer/  driver/  laundry/
      lib/
        main.dart  router.dart
        features/<feature>/    view, controller, repository
      env/dev.json  staging.json  prod.json
  packages/
    thiyabi_ui/                   colors, type, buttons, cards, steppers, badges
    thiyabi_api/                  client generated from openapi.yaml, sign-in, errors
    thiyabi_core/                 numbers and dates, network state, push, offline queue
```

| App | Store name | Id | Platforms at launch |
| --- | --- | --- | --- |
| Customer | ثيابي · Thiyabi | `mr.thiyabi.customer` | Android and iPhone |
| Driver | ثيابي للسائقين | `mr.thiyabi.driver` | Android |
| Laundry | ثيابي للمغاسل | `mr.thiyabi.laundry` | Android |

**Drivers and laundries start on Android only.** They are your partners, so you can tell them which phone to use. It saves two iPhone releases, two Apple reviews and most of the paid Mac minutes. Flutter keeps the iPhone door open.

An id can never change after the first release. Decide on the domain first.

### Create it

Run these once, in phase 1. They have not been tried yet.

```sh
cd mobile
flutter create --empty --org mr.thiyabi --platforms android,ios apps/customer
flutter create --empty --org mr.thiyabi --platforms android     apps/driver
flutter create --empty --org mr.thiyabi --platforms android     apps/laundry
flutter create --template package packages/thiyabi_ui
flutter create --template package packages/thiyabi_core
flutter create --template package packages/thiyabi_api
```

Write `mobile/pubspec.yaml`, and add the line `resolution: workspace` to the pubspec of each app and package:

```yaml
name: thiyabi_workspace
publish_to: none
environment:
  sdk: ^3.14.0
workspace:
  - apps/customer
  - apps/driver
  - apps/laundry
  - packages/thiyabi_ui
  - packages/thiyabi_core
  - packages/thiyabi_api
```

Then give the client what its generated code needs, and generate it:

```sh
cd packages/thiyabi_api
flutter pub add dio json_annotation copy_with_extension
flutter pub add --dev build_runner json_serializable copy_with_extension_gen
cd ../../.. && scripts/generate-dart-client.sh
```

## Architecture and packages

Flutter [3.50 with Dart 3.14](https://docs.flutter.dev/release/whats-new) is the current stable release, from 11 November 2026. Update once a quarter, two weeks after a release, in a pull request of its own.

Each feature has three layers, and calls go one way only.

1. **View:** draws the state and reports taps. No logic, no API call.
2. **Controller:** holds the state of the screen and decides what a tap does.
3. **Repository:** the only one that knows where data comes from: the API, the phone, or the waiting queue.

| Need | Package | Note |
| --- | --- | --- |
| State | `flutter_riverpod` | One way to do it, in the three apps |
| Navigation | `go_router` | Links from push messages open the right screen |
| Network | `dio` | Adds the token, renews it once, adds the idempotency key |
| API client | `dart-dio`, from openapi-generator | `scripts/generate-dart-client.sh` writes the 143 operations from the contract. Version 7.29.0 was run on it. A state added later does not crash an old app |
| Kept on the phone | `flutter_secure_storage` | Driver’s round and queue, encrypted: they hold addresses and phone numbers. `drift` the day it is too big for that |
| Secrets | `flutter_secure_storage` | Tokens |
| Map | `google_maps_flutter` | Free on phones, see Maps below |
| Position | `geolocator` | Driver while on duty, customer when placing the pin |
| Push | `firebase_messaging` | Android and iPhone |
| Languages | `flutter_localizations`, `intl` | Texts in ARB files |
| Code by itself | `smart_auth` | Reads the sign-in SMS on Android without asking for a permission |
| Photos | `image_picker` | Takes the photo and reduces it to 1600 px |
| Crashes | `sentry_flutter` | Same tool as the API and the web |

Add each one with `flutter pub add` when its phase starts, so you get the version of that day. The lock file then keeps it still.

Two changes to know before you begin:

- **Material is leaving Flutter’s core.** Since version 3.44 the design widgets are [moving to separate packages](https://www.cmarix.com/blog/latest-flutter-version/). Only `thiyabi_ui` touches them, so one package changes, not three apps.
- **CocoaPods is closing.** It [stops accepting updates in December 2026](https://verygood.ventures/blog/flutter-3-50-dart-3-14/). Turn on Swift Package Manager for the iPhone build from the first day.

## Customer app

The numbers are those on your designs. Operation names are the ones in the API reference.

| # | Screen | Uses | How it behaves |
| --- | --- | --- | --- |
| 1 | الترحيب | `getPublicConfig` | Starts in French on a French phone, in Arabic on any other. The Français button switches at once |
| 2 | تسجيل الدخول | `requestOtp`, `verifyOtp` | As many boxes as the API says, filled from left to right. The code types itself on Android. The last digit sends it |
| 3 | إنشاء حساب | `listZones`, `requestOtp`, `signUp` | Then the code screen. The terms box starts empty: your design shows it ticked, and consent must be an action |
| 4 | الرئيسية | `getHome` | Says صباح الخير before noon and مساء الخير after. An open order takes the top place |
| 5 | الأكياس | `quote` | Bags, the two washing choices, then the optional count. The estimate comes from the API |
| 6 | الموعد | | Not drawn: with one evening a day there is nothing to choose. Home says when the driver comes, when the clothes are back and until when to order, or when booking opens again |
| 7 | العنوان | `listAddresses`, `createAddress` | The map centers on the chosen address. The note starts from the address and belongs to this order |
| 8 | ملخص الطلب | `createOrder` | Each “تغيير” comes straight back here. Without a count, the price line says it is set after counting |
| 9 | تأكيد الطلب | None | Asks to send notifications here, when the customer understands why |
| 10 | تتبع الاستلام | `trackOrder` every 10 seconds | Before the driver leaves, it shows the window and the code, without a map |
| 11 | مراحل الغسيل | `getOrder` | Draws the `timeline` the API sends. The button opens WhatsApp with Thiyabi |
| 12 | تتبع التوصيل | `trackOrder`, `confirmReceipt` | “تأكيد استلام ملابسي” wakes up once the driver has delivered |
| 13 | سجل الطلبات | `listOrders` | Grouped by month. The last 20 can be read without network |
| 14 | تفاصيل الطلب | `getOrder` | “اطلب مرة أخرى” copies bags, address and payment, then asks for a window |
| 15 | الحساب | `getCustomer`, `updateCustomer` | Add sign out, terms, privacy, delete account and the version number: the design has none of them |

The three booking steps share one draft, saved on the phone. Closing the app in step 2 and coming back an hour later opens step 2. If the evening filled up meanwhile, the review says when booking opens again and every choice stays.

## Driver app

It opens in Arabic on every phone, and the language button is on every main screen. The driver sees **one trip in parts**: the customers to collect from, each laundry once, the customers to deliver to. The next door has the amber mark and its address, and the counters count doors. At a laundry he leaves and takes in one visit, with one code, and sees which orders to ask for. The small light at the top is green while he is on duty; off duty, nothing starts and the main button turns it on. Three tabs: the round, the cash and the profile, which opens the days he has worked.

It is used standing up, in the sun, with one hand. The main button names the place to go, amounts and codes are large, and no action needs typing except the code.

| # | Screen | Uses | How it behaves |
| --- | --- | --- | --- |
| 1 | تسجيل الدخول | `pinLogin`, `changePin` | Six digits. The first sign-in asks for a new PIN |
| 2 | جولة اليوم | `getRound`, `listComingRounds`, `setDuty` | Saved on the phone, readable without network. Under today, the missions of the coming days. Each one opens, and may be done today when the customer agrees. The main button starts the first stop left; a tap on another starts that one |
| 3 | الطريق إلى الزبون | `startStop`, `arriveStop` | Adds “Open in Google Maps” for the voice directions. “وصلت” tells the customer |
| 4 | استلام الأكياس | `completePickup` | Letters A, B, C are given by the app. “+ كيس آخر” adds one. Without a code, choose why |
| 5 | التسليم للمغسلة | `completeDropoff` | Tick each bag. The driver leaves at once; the laundry confirms on its side |
| 6 | الأخذ من المغسلة | `completeCollect` | Opens by itself after the drop-off. Everything that is ready appears together, with one code for the visit. What is not ready is named, so that he asks before he leaves |
| 7 | التوصيل والدفع | `completeDelivery` | Shows مدفوع and no choice when the customer paid in the app. Bankily at the door asks for the reference |
| 8 | النقد معي | `getCash`, `declareHandover` | The total is the sum of the lines. He counts first and types what he counted, so a gap is seen before the office sees it. After “تسليم النقد”, new cash starts a new list, even before the office has counted |
| 9 | أيامي السابقة | `getDriverHistory`, `listMyHandovers` | Month by month: missions and cash, without the customers. Past handovers show what the office counted |

### When a stop goes wrong

| Button | Choices | What happens next |
| --- | --- | --- |
| الزبون لا يجيب | No answer, absent, refused, wrong address | Offered after 10 minutes of waiting and two calls. The stop closes and dispatch decides |
| الكيس غير مطابق | A bag is missing, a bag is not ours, the seal is broken | Asks for a photo. The order goes on hold |
| Laundry closed | None | The bags stay with the driver, and dispatch chooses another laundry |

## Laundry app

Three tabs and three actions. The person using it is washing, not reading. The jobs, then مستحقاتي, then the laundry itself: its load, pausing new orders, the language and sign out.

| # | Screen | Uses | How it behaves |
| --- | --- | --- | --- |
| 1 | تسجيل الدخول | `pinLogin`, `changePin` | One sign-in per person, so the history says who counted |
| 2 | أعمال من ثيابي | `listJobs`, `receiveJob`, `readyJob` | Earliest deadline first. The button follows the state: استلمت الأكياس, then عدّ القطع, then الغسيل جاهز. At the top, what must be ready tonight, how long is left and when the driver comes. “Tout recevoir” ticks the bags of several orders on one page. The pieces are counted again before a job is ready. One code in large digits is for everything he takes |
| 3 | عدّ القطع | `countJob`, `laundryIssue` | A tap on the number opens a keypad for big loads. The total is the laundry’s amount, 600 for TY-2481, never the customer’s 638 |
| 4 | مستحقاتي | `getEarnings`, `listPayouts` | The money that waits, day by day, and the date of the next payout. Then the payouts, paid or being prepared. A tap on a payout lists its orders (`listPayoutOrders`) |
| 5 | الأعمال المنتهية | `listLaundryHistory`, `getJob` | Every finished job, month by month with its total, or by order number. Each one says whether it was paid |

- **مشكلة؟ اتصل بالإدارة** opens two choices: report with a photo, or call. A stain reported before washing protects the laundry and you.
- The washing choices appear as large chips above the count, as in your design. They come from step 1 of the booking.
- The list refreshes when a push message arrives, when the app opens, and every 30 seconds while it is open.
- Late jobs turn amber two hours before the deadline and red after it.

## Working without network

Only the driver app writes offline. The customer and laundry apps show the last known data, and keep what was typed until the network returns.

![The driver’s offline queue: an action is saved on the phone with its key and time, the next stop opens at once, and the queue sends the oldest first. Accepted or seen before: done. Refused: shown to the driver, that order pauses. No network or no answer: retried after 2 s, 10 s, 1 min, 5 min with the same key](images/offline-queue.png)

- **What is saved:** the whole round when it loads, with addresses, notes, positions and amounts. A driver can finish the day in airplane mode.
- **Order matters:** actions of one order are sent one after the other. Different orders do not wait for each other.
- **A wrong code** typed offline is accepted later and flagged, as [03-api.md](03-api.md) explains. The bags already left with the driver.
- **Refused** means the world changed, for example you cancelled the order meanwhile. The driver sees one sentence and one button: “Call dispatch”.
- **The counter** “3 actions not sent” stays at the top until it is empty. Signing out is refused while it is not.
- **Closing the app** loses nothing: each action is written on the phone before it counts.

## Maps and location

Maps cost nothing at your size. Google [does not charge for the map on phones](https://developers.google.com/maps/billing-and-pricing/pricing), and gives 10 000 route calculations a month before it charges.

- **The pin is required.** Nouakchott has few street addresses, so the pin and a note such as “blue door, ring twice” are the address. The customer moves the map under a fixed pin, starting from their position.
- **The API decides the district** from the pin. The app never compares names.
- **Arrival time, first version:** straight distance × 1.4 at 22 km/h, plus two minutes. It is free and works at once. Compare it with the five real trips of phase 0. If it is wrong by more than five minutes, ask Google for the route once when the driver sets off.
- **The line on the map** in screens 10 and 12 needs that route. Until then, show the two points without a line rather than an invented one.
- **Voice directions** open in Google Maps, which drivers already know. Do not build navigation.

### Following the driver

- Only while on duty. The switch in جولة اليوم starts and stops it.
- Android shows a permanent notification while it runs. With it, “while using the app” is enough. Never ask for “all the time”: Google reviews that request very strictly.
- One point every 10 seconds during a stop, every 60 between stops, sent in groups.
- The customer sees the position only during their own stop. Positions are erased after 7 days.

### Keys

One Google key per app, limited to that app’s signature, with a daily cap and a budget alert at 5 dollars.

## Notifications

The texts are in [03-api.md](03-api.md). The API writes the push text in the language chosen in the app, which may differ from the phone’s language.

| Channel | App | Sound |
| --- | --- | --- |
| Order updates | Customer | Normal |
| Offers | Customer | None, off by default |
| Round changes | Driver | Loud |
| Jobs and late alerts | Laundry | Loud |

- A tap opens the exact screen, even when the app was closed.
- Ask for permission after the first booking, not at the first start.
- Send the push token at every start, and remove it at sign-out.
- Many low-cost phones stop apps in the background. In the driver and laundry apps, a help page shows how to allow Thiyabi to stay awake, with pictures for the brands your partners use.
- Push is a bonus, never the only way. Every list also refreshes when it opens.

## Arabic, French, numbers and plurals

Arabic is the first language of the three apps. Write each text in Arabic, then in French, in the same pull request.

Arabic has a form for one, two, 3 to 10, and 11 to 99. These messages were tested with 1, 2, 3, 10, 11, 19, 99 and 100.

```json
{
  "bagCount": "{count, plural, one{كيس واحد} two{كيسان} few{{count} أكياس} many{{count} كيساً} other{{count} كيس}}",
  "pieceCount": "{count, plural, one{قطعة واحدة} two{قطعتان} few{{count} قطع} many{{count} قطعة} other{{count} قطعة}}"
}
```

- Copy the rules of `format.ts` from [04-web.md](04-web.md) into `thiyabi_core`, with the same tests: 638, 22 560, −50, `+222 45 00 00 00`, 30 ديسمبر.
- Phone numbers, codes such as TY-2481-A and “86 / 150” stay left to right inside Arabic text.
- Back arrows and chevrons mirror. The map, the clock, the logo and check marks do not.
- In your design the + sits on the left in Arabic. It moves to the right in French by itself if the row uses `start` and `end`.
- Leave 30% more room for French. “اطلب الاستلام” becomes “Demander la collecte”.
- A native reader checks both languages in phase 8. Machine translation of care and payment texts loses trust.

## Security and speed

- Tokens live in the phone’s secure storage. Nothing else secret is on the phone, and no key in the app can do harm if someone extracts it.
- Release builds hide names in the code and keep the symbols for Sentry.
- The app never decides a price, a right or a state. A modified app gains nothing.
- Crash reports carry ids and the version, never a name, a phone or an address.

| On a 2 GB Android phone | Target |
| --- | --- |
| Start to first screen | Under 2.5 seconds |
| Download size | Under 25 MB |
| Scrolling | 60 images a second, no visible jump |
| Driver’s battery on duty | Under 5% an hour |
| Data for one order, customer side | Under 2 MB |

Buy the cheapest phone your customers use and test on it every week. A fast phone hides every mistake.

## Tests

| Level | What |
| --- | --- |
| Unit | Controllers, formatting, plurals, the offline queue with a clock you can move |
| Widget | Each screen loading, empty, in error, offline, and full |
| Picture | Every `thiyabi_ui` component and the main screens, in Arabic and French, at normal and 1.3 text size |
| On a phone | Book an order, run a nine-stop round, count a job |
| By hand | Airplane mode in the middle of a delivery, app closed during a payment, a call during a count, battery at 5% |

The offline queue has the hardest test: 50 random actions, the network cut at random, some answers lost. At the end the server and the phone must agree, with nothing done twice.

## Builds, signing and the stores

### Three environments

`dev`, `staging` and `prod` differ by one settings file, passed with `--dart-define-from-file`. Staging has another icon color and the id `mr.thiyabi.customer.staging`, so both live on the same phone.

### Android

- New apps must target [Android 16, API 36](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en-419), since 31 August 2026.
- Google keeps the real signing key. You keep the upload key: one copy in GitHub secrets, one in your password manager.
- A personal developer account opened after November 2023 needs [12 testers during 14 days in a row](https://support.google.com/googleplay/android-developer/answer/14151465) before the first release. A company account does not. Count three weeks either way for the first review.
- Distribute the driver and laundry apps as closed tracks or unlisted, so customers do not install them by mistake.

### iPhone

- You need an Apple developer account, 99 dollars a year, and a Mac or a cloud Mac.
- Building on GitHub’s Macs is expensive: [18 dollars buys 3 000 minutes on Linux and 290 on a Mac](https://dev.to/kalemi/how-github-actions-pricing-works-m0o). Build iPhone versions only for a release, on your own Mac or a mobile build service.

### What both stores will ask

- [ ] Privacy policy address and the list of data you collect: name, phone, address, position, photos, payments.
- [ ] Account deletion inside the app, and on the web for Google.
- [ ] A test account for the reviewer. Sign-in uses a code, so give a phone number that always accepts a fixed code, on production, with fake orders.
- [ ] Why you need the position, in one sentence, in both languages.
- [ ] Screenshots in Arabic and in French.

### Releasing

1. Raise the version, `1.4.0+27`, and write what changed in both languages.
2. Tag `customer-v1.4.0`. GitHub builds the signed Android file.
3. Send it to your own phone, then to testers for two days.
4. Release to 10% of phones, look at crashes the next day, then 50%, then everyone.
5. If something is broken, stop the release and raise the oldest allowed version once the fix is out.
