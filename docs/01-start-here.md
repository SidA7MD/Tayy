# Thiyabi documentation

Written on 30 December 2026.

## What Thiyabi is

The product was first called Tayy. The code keeps that name where users never see it: the repository, the .NET namespaces, the Flutter packages, and the order numbers (`TY-`). The domain and the app ids (`mr.tayy.*`) still have it too, and must be decided before the first store release, because an app id can never change after it.

Thiyabi (ثيابي, “my clothes”) collects laundry at the customer’s door in Nouakchott, has a partner laundry wash it, and brings it back the next day before 7 pm. Your designs show four apps that share one order.

| App | Who uses it | First language | Screens designed | Built with |
| --- | --- | --- | --- | --- |
| Customer | People who send laundry | Arabic, then French | 15 | Flutter, Android and iOS |
| Driver | Your drivers | Arabic | 8 | Flutter, Android first |
| Laundry | Partner laundries | Arabic | 4 | Flutter, Android first |
| Admin | You, later your staff | French, then Arabic | 1 of 9 sections | React |

The customer books a pickup. You choose the laundry. The driver seals and numbers the bags, the laundry counts the pieces, and that count sets the final price. The clean bags come back the next day, paid in cash or with Bankily.

## Settle these before you write code

The screens contradict each other in eight places. The first two are business decisions only you can make. The other six have a safe default, and the rest of this documentation uses it.

| # | What the designs show | Why it matters | What this documentation assumes |
| --- | --- | --- | --- |
| 1 | The customer app totals TY-2481 at 600 MRU. The admin says the customer pays 638: 600 for the laundry and 38 margin. | The driver would ask for more than the customer’s phone shows, on every order. | The customer sees the full price everywhere. The gap is exactly 2 MRU a piece (19 pieces, 38 MRU), so prices become 52, 22 and 32 instead of 50, 20 and 30. |
| 2 | The margin is 38 MRU on a 638 MRU order, or 6%. | It has to pay for four driver stops, fuel, messages and Bankily fees. The designs have no delivery fee and no minimum order. | The API supports a delivery fee, a minimum order and a free-delivery threshold. All three start at 0 until you choose. |
| 3 | The driver types a laundry code (7302) to take clean bags. | No laundry screen shows that code. | The code appears on the laundry’s “ready” card. |
| 4 | The driver’s screen says the laundry confirms receipt in its own app. | The laundry app has no such button. | New jobs start with an “I received the bags” button, then counting. |
| 5 | The laundry sees “whites separately” and “light starch”. | The customer has nowhere to ask for them. | Step 1 of booking gets these two choices. |
| 6 | The customer sees a “drying and folding” stage. | The laundry never reports it, so the app would have to invent it. | The stage becomes “ready”, which the laundry does report. |
| 7 | The customer can “message the laundry”. | The laundry app has no inbox, and a direct line invites customers to go around you. | The button opens a WhatsApp chat with Thiyabi support, with the order number filled in. |
| 8 | Sign-up asks for a name, phone and district, then creates the account. | Nothing proves the phone number belongs to that person. | Sign-up ends on the same code screen as login. |

### Your decisions

- [x] Who pays the margin: the customer (52, 22, 32), or the laundry (customers keep 50, 20, 30 and the laundry receives less)?
  **The customer.** Customer prices are 52, 22 and 32 MRU; the laundry keeps 50, 20 and 30.
- [x] Is there a delivery fee or a minimum order? At 2 MRU a piece, a 5-piece order earns 10 MRU for four stops.
  **Neither, at first.** Delivery fee, minimum order and free-delivery threshold all start at 0. Decide again during the pilot, with the real cost of four stops (phase 9).
- [x] What do you pay for a lost or damaged piece, and within how many hours must the customer report it?
  **10 times the price the customer paid for that piece, reported within 48 hours of delivery.** Write it on `/terms` and in the laundry contract.
- [x] Which districts open first? The designs mention Tevragh Zeina, Ksar and Teyarett.
  **Teyarett only.** It is also the pilot district of phase 9.
- [ ] Which domain name? This documentation writes `tayy.mr`; check that it is free.

## The stack, and why

You chose Flutter and React. The backend is ASP.NET Core with PostgreSQL: the fastest of the five options compared, supported for years, and strict enough to catch mistakes when nobody reviews your code.

| Part | Choice | Why |
| --- | --- | --- |
| API | ASP.NET Core on .NET 10 | Supported until November 2028. Most of what Thiyabi needs comes in one download |
| Database | PostgreSQL with PostGIS | Orders, money, map positions and waiting messages in one place |
| Admin and public pages | React 19, TypeScript, Vite, Tailwind CSS | Your choice. These versions were tested together |
| Three phone apps | Flutter 3.50, one workspace | Your choice. One code for Android and iPhone |
| Contract between them | OpenAPI, 127 operations | The web and mobile clients are generated from it |
| Hosting | One 4 GB server, Docker and Caddy | About 20 dollars a month each for staging and production, and one person can run them |
| Code and checks | One private GitHub repository | The API and the apps change together |

Four decisions shape everything else:

- **The API decides.** Prices, rights and the next possible action come from the server. The apps only show them.
- **The driver never waits for the network.** Every action is saved on the phone first and sent later.
- **Money is a ledger.** Each movement is written once and never edited, so every balance can be explained.
- **Few parts.** No microservices, no Redis, no Kubernetes. Each one would be another thing to repair alone at night.

## How to use this documentation

| File | Open it when |
| --- | --- |
| [02-product.md](02-product.md) | You hesitate about a rule, a state, a color or a word |
| [03-api.md](03-api.md) | You start a module of the backend, or an app needs an answer from it |
| [04-web.md](04-web.md) | You build a section of the admin or a public page |
| [05-mobile.md](05-mobile.md) | You build a screen of one of the three apps |
| [06-github.md](06-github.md) | The first day, then every time you merge or ship |
| [07-phases.md](07-phases.md) | Every Sunday, to choose the week’s work |
| [08-launch.md](08-launch.md) | This week. Some answers take a month to arrive |

Beside them are `openapi.yaml`, the contract, `schema.sql`, the database, and `backlog.json`, the 85 tasks. The contract is easier to read as the [Thiyabi API reference](https://claude.ai/artifact/LcsE829ZcYNgDpJLoKipY7).

This folder is the copy that counts. When the code and a page disagree, correct one of them in the same pull request.

### With Claude Code

It reads `CLAUDE.md` by itself at every start. These four requests cover most of the work. Change the numbers to yours.

At the start of a phase:

```text
Read phase 2 in docs/07-phases.md and the operations with x-phase: 2 in docs/openapi.yaml.
Tell me in which order you would do the issues, and what you need from me. Write no code yet.
```

For each issue:

```text
Issue #29. Read screens 5 to 8 of the customer app in docs/05-mobile.md, and the operations
quote, listSlots, listAddresses and createOrder. Give me a plan in ten lines at most, then wait.
```

When it says it is finished:

```text
Run the checks of the area you changed and show me what they printed. Then list what you did not test.
```

In a new session, before you merge:

```text
Review the changes between main and this branch. Look for wrong amounts, a missing permission check,
a text missing in Arabic or French, and anything docs/openapi.yaml does not allow. Change nothing.
```
