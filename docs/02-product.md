# Product

## Life of an order

Nine states carry an order from the first tap to the paid delivery, and each has exactly one person who can move it on. A tenth state, `cancelled`, ends it early.

![Life of an order: the customer books (placed), you send it to a laundry (dispatched), the driver sets off (pickup_en_route) and collects the bags (picked_up), the laundry receives them (at_laundry), counts the pieces (washing, the price is final here) and marks them ready, the driver takes the clean bags (out_for_delivery) and delivers (delivered), then the customer confirms or 24 hours pass](images/order-flow.png)

A problem does not change the state. It puts the order on hold, so when you release it the order continues from where it stopped.

No order waits in silence. After a visit that failed, when a pickup window ends without the bags, or when nobody confirmed them, the admin sees the order and the reason at once.

The driver sees the missions of the coming days and opens them: address, map, phone. He may do one today, a pickup or clothes that are ready early, once the customer has agreed on the phone.

## One evening a day

The service starts with one car, so the day has one trip. Every hour below is on one page of the admin, “La journée”, and changes without a release.

| Hour | What happens |
| --- | --- |
| 08:00 to 18:00 | Customers book for tonight. There is no day to choose: collected tonight, back tomorrow evening |
| 16:00 | The admin names the orders that the laundry has not finished, in time to call |
| 18:00 | Booking closes and the apps say when it opens again. Every order goes to the main laundry and the driver of the evening by itself, and the trip is planned |
| 18:00 to 20:00 | The driver collects, the last customer near the laundry |
| 19:30 | The clothes of yesterday are ready |
| 20:00 | One visit to each laundry: he leaves the new bags and takes the clean ones, with one code for the visit |
| 20:00 to midnight | He delivers, the shortest way. Each customer sees the hour in which he should come, and it moves if he is late |

- The main laundry takes everything while it has room. Another one is used only when it is full, because each laundry makes the trip longer.
- An order that fits nowhere stays, and every page of the admin says so.
- Until “La journée” is saved once, the old windows still count, and every page of the admin says so.
- Before the orders are sent, the driver sees how many wait and when they come. When nothing is left he reads that he has finished, and how much cash to hand over.
- Dispatch may send the orders earlier, change the order of the trip, or close booking for one evening.
- A day of rest needs two days without pickup: to rest on Friday, nothing is collected on Thursday or Friday.

## What each app calls a state

The API stores one name. Each app shows its own words, and those words live in the translation files.

| State | Admin (your design) | Customer | Laundry |
| --- | --- | --- | --- |
| `placed` | À envoyer | تم الحجز | Not visible yet |
| `dispatched` | Envoyée | تم الحجز | قادم |
| `pickup_en_route` | En route | السائق في الطريق | قادم |
| `picked_up` | En route | تم الاستلام | قادم |
| `at_laundry` | Lavage | تم الاستلام | جديد |
| `washing` | Lavage | في الغسيل | قيد الغسيل |
| `ready` | Prête | جاهز | جاهز |
| `out_for_delivery` | Livraison | في الطريق إليك | Leaves the list |
| `delivered` | Livrée | تم التسليم | Leaves the list |
| `cancelled` | Annulée | ملغى | Leaves the list |
| Any state, on hold | Problème | الدعم يتابع طلبك | معلّق |

Four moves leave the main path. Everything else is refused with `invalid_transition`.

- `dispatched` to `dispatched`: you choose another laundry or driver before the driver sets off.
- `pickup_en_route` back to `dispatched`: nobody answered. You give a new time or cancel.
- `out_for_delivery` back to `ready`: nobody answered. The bags wait at your office and the way back is planned again.
- `placed` or `dispatched` to `cancelled`: by the customer or you. From `pickup_en_route`, only by you.

Real life breaks rules: a phone dies, someone forgets a tap. The owner and the dispatcher can correct any state by hand, with a reason. The correction is written in the order’s history with their name.

## Rules

### Price

The API keeps two prices for each garment: what the customer pays and what the laundry receives. The margin is the difference, never typed by hand. TY-2481 is the example every test uses.

| Garment | Pieces | Customer pays | Laundry receives |
| --- | --- | --- | --- |
| Boubou, دراعة | 4 | 4 × 52 = 208 | 4 × 50 = 200 |
| Melhfa, ملحفة | 5 | 5 × 22 = 110 | 5 × 20 = 100 |
| Other clothes, ملابس أخرى | 10 | 10 × 32 = 320 | 10 × 30 = 300 |
| Total | 19 | **638** | **600** |

Total = pieces + delivery fee − discount ± adjustment. The estimate uses the same calculator, so it is right whenever the customer counts right. Prices are copied onto the order when it is placed: a new price list never changes an old order.

### Starting values

“Design” means it is on your screens. “Proposed” means the documentation chose it and you can change it.

| Rule | Starting value | From | Where to change it |
| --- | --- | --- | --- |
| Days a customer can book | Only tonight | Your plan | La journée |
| Booking | 08:00 to 18:00, for the same evening | Your plan | La journée |
| Pickup | 18:00 to 20:00 | Your plan | La journée |
| Orders an evening | 8 | Proposed | La journée |
| A visit, with the way to it | 12 minutes | Proposed | La journée |
| Laundry must be ready | Next day at 19:30 | Proposed | La journée |
| Return | Next day, 20:00 to midnight | Your plan | La journée |
| Laundry capacity | Pieces a day: 150, 100, 120 | Design | Partner laundries |
| Load before counting | Customer’s estimate, or 10 pieces a bag | Proposed | App control |
| Bags per order | 1 to 20 | Proposed | Code |
| Open orders per customer | 3 | Proposed | Code |
| Correcting a count | 15 minutes | Proposed | Code |
| Reporting a problem | 48 hours after delivery | Proposed | App control |
| Automatic confirmation | 24 hours after delivery | Proposed | Code |
| Cash a driver may hold | 10 000 MRU, then you get an alert | Proposed | Livreurs et zones |
| Laundry payout | Every Thursday by Bankily | Design | Finances |
| Payout covers | Orders the driver collected up to Wednesday midnight | Proposed | Finances |
| Support hours | 08:00 to 22:00 | Design | App control |

### Codes and seals

- **Pickup code, 4 digits.** The customer reads it to the driver after the bags are sealed. It proves the bags left the right person.
- **Laundry code, 4 digits.** The laundry reads it to the driver when the clean bags leave.
- **Bag labels.** TY-2481-A, TY-2481-B. The driver writes the label on a numbered seal in front of the customer. The same letters are ticked at every handover.
- **No code at delivery.** The payment and the customer’s “I received my clothes” close the order.

## Who may do what

Your design says “Connecté : propriétaire”, so the admin has roles. Start alone as owner. Add the others when you hire.

| Action in the admin | Owner | Dispatcher | Support | Finance |
| --- | --- | --- | --- | --- |
| See orders and customers | Yes | Yes | Yes | Yes |
| Take an order by phone | Yes | Yes | Yes | No |
| Send to a laundry, plan rounds | Yes | Yes | No | No |
| Cancel an order | Yes | Yes | Before pickup | No |
| Correct a state by hand | Yes | Yes | No | No |
| Change a price list, fee or window | Yes | No | No | No |
| Adjust the price of one order | Yes | No | No | Yes |
| Confirm cash, payouts, refunds | Yes | No | No | Yes |
| Answer complaints | Yes | Yes | Yes | No |
| Send a message to customers | Yes | No | Yes | No |
| Manage drivers and laundries | Yes | Yes | No | No |

The API names each row a permission, and each admin operation checks one. `getAdminSession` sends the list, so the admin shows only what the person may use.

| Permission | Row above | Owner | Dispatcher | Support | Finance |
| --- | --- | --- | --- | --- | --- |
| `orders.read`, `customers.read` | See orders and customers | Yes | Yes | Yes | Yes |
| `orders.create` | Take an order by phone | Yes | Yes | Yes | No |
| `orders.dispatch` | Send to a laundry, plan rounds | Yes | Yes | No | No |
| `orders.cancel` | Cancel an order | Yes | Yes | No | No |
| `orders.cancel_before_pickup` | Cancel before pickup | Yes | Yes | Yes | No |
| `orders.correct` | Correct a state by hand | Yes | Yes | No | No |
| `prices.manage` | Change a price list, fee or window | Yes | No | No | No |
| `orders.adjust_price` | Adjust the price of one order | Yes | No | No | Yes |
| `finance.confirm` | Confirm cash, payouts, refunds | Yes | No | No | Yes |
| `complaints.answer` | Answer complaints | Yes | Yes | Yes | No |
| `messages.send` | Send a message to customers | Yes | No | Yes | No |
| `partners.manage` | Manage drivers and laundries | Yes | Yes | No | No |
| `team.manage`, `settings.manage` | The team, app control | Yes | No | No | No |
| Team, app control, history of changes | Yes | No | No | No |

### What each app must never receive

Hiding something on screen is not enough, because anyone can read the network traffic of an app. The API leaves these fields out of its answers, and a test proves it.

| App | Never receives | Why |
| --- | --- | --- |
| Laundry | Customer’s name, phone, address, price | Privacy, and it stops the laundry from going around you |
| Customer | Laundry’s name, address, price, your margin | It stops the customer from going around you |
| Driver | Laundry price, your margin | Not needed for the job |
| Driver | A customer’s phone once the stop is finished | Privacy |

## Look and language

### Colors

Navy, amber and cream come from the brand sheet; the others were measured on your images. The badge text colors are slightly darker than in the pictures so they stay readable at small sizes; every pair below passes the 4.5 to 1 contrast rule.

| Name | Value | Use |
| --- | --- | --- |
| `navy` | `#0D131F` | Headers, sidebar, main text, dark cards |
| `navyRaised` | `#1A2231` | Fields on dark screens |
| `amber` | `#D9963D` | Main button, active tab, amounts on navy |
| `amberSoft` | `#F8EAD0` | Selected row |
| `page` | `#F4EEE2` | Page background |
| `card` | `#FFF9F0` | Cards and fields |
| `line` | `#E9E2D4` | Thin separators |
| `muted` | `#5D5C5A` | Second line of text |

| Badge | Background | Text | States |
| --- | --- | --- | --- |
| Amber | `#F6EEDA` | `#6B4E00` | À envoyer, استلام, جديد |
| Orange | `#F6E4DA` | `#8A3F12` | En route, Livraison, ملغى |
| Blue | `#E2ECEA` | `#1F5673` | Lavage, إيداع, أخذ |
| Green | `#E0E6DA` | `#2F5B3C` | Prête, Livrée, توصيل |
| Red | `#F0E2DC` | `#8A2331` | Problème |

Amber on cream has a contrast of 2.4 to 1. Never write amber text on a light background.

### Type and shape

- The lettering matches Readex Pro, the Arabic companion of Lexend. One font file covers both alphabets, and it is free to embed.
- Weights: 400 for text, 600 for names and buttons, 700 for big amounts.
- Cards have 18 px corners, buttons and fields 16 px, the sheet that covers the navy header 28 px.
- Buttons are 52 px high, with one filled amber button per screen. The name of a field is above it. Nothing that can be touched is smaller than 48 px, even when it looks smaller.
- The tabs at the bottom stay together in the middle, each icon over its word, with an amber pill behind the current one. Two or three choices share one frame, with a navy thumb under the chosen one. Every icon is drawn in the exact middle of its box: a test reads the icon font.
- Icons are thin lines from [Lucide](https://lucide.dev), with a boubou and a melhfa of our own. The mark of Thiyabi is folded clothes inside two arrows, the pickup and the return; its files are in `docs/brand/`. The launcher icon is navy for customers, cream for drivers and amber for laundries.
- One filled amber button per screen. The second action is an outline.
- The selected card has a 1.5 px navy border.

### Numbers, dates and words

- Digits are always 0–9, in Arabic too, as in your screens.
- Thousands are separated by a no-break space: 22 560, not 22,560. With an ordinary space, Arabic text shows the number backwards, as 560 22.
- The currency is أوقية in Arabic and MRU in French, after the number.
- Months are ديسمبر and يناير. The phone’s Mauritanian setting would print دجمبر and ٣٠, so the apps never use it. [04-web.md](04-web.md) and [05-mobile.md](05-mobile.md) give the exact code.
- Arabic counts in six forms: كيس, كيسان, 3 أكياس, 11 كيساً. Every countable word needs all of them.

Use one word for one thing, in the code, the apps and the admin:

| Code | French | Arabic |
| --- | --- | --- |
| order | commande | طلب |
| bag | sac | كيس |
| piece | pièce | قطعة |
| pickup | collecte | استلام |
| drop-off | dépôt | إيداع |
| collect | retrait | أخذ |
| delivery | livraison | توصيل |
| round | tournée | جولة |
| stop | arrêt | مهمة |
| laundry | laverie | مغسلة |
| driver | livreur | سائق |
| handover | remise de caisse | تسليم النقد |
| payout | versement | دفعة |
| issue | réclamation | مشكلة |

## Screens still to draw

You designed 28 screens: 15 for customers, 8 for drivers, 4 for laundries and 1 for the admin. The apps cannot ship without the ones below. Draw each group just before its phase, with the empty and error states.

### Customer

- **Phase 1:** update required, maintenance, no internet, terms and privacy, sign out.
- **Phase 2:** address form with a map pin, district not served yet, washing choices, cancel with a reason, cancelled order, order on hold, first home without an address, no orders yet, profile and language.
- **Phase 5:** pay with Bankily (number and passcode), waiting, refused, still checking, paid.
- **Phase 6:** booked and waiting for the driver, notifications list.
- **Phase 7:** report a problem with photos, rating, devices, delete account.

### Driver

- **Phase 3:** first sign-in with a new PIN, no stops today, stop failed with a reason and photo, bags do not match, code missing or wrong, waiting for the laundry to confirm, Bankily reference at the door, actions waiting to be sent, profile and sign out.
- **Phase 5:** handover waiting for the office.
- **Phase 6:** why the app needs your position.

### Laundry

- **Phase 4:** first sign-in with a new PIN, receive bags, ready card with the collection code, correct a count, report a problem with a photo, no jobs, pause new jobs, profile and sign out.
- **Phase 5:** the orders inside a payout.

### Admin

- **Phase 1:** sign-in and authenticator code.
- **Phase 2:** the order panel in each state, new order by phone, laundries, prices, windows and holidays, districts, settings.
- **Phase 3:** drivers, a driver’s round.
- **Phase 5:** finance: summary, handovers, payouts, payments to check.
- **Phase 6:** dashboard, drivers on a map.
- **Phase 7:** complaints, messages, customers, team, history of changes.

Small numbers in the designs also disagree, which matters only for test data. The driver’s round shows 2 340 in cash before the 362 of stop 4 is collected, and TY-2463 is “Livraison” in the admin while its cash is already in the driver’s list.
