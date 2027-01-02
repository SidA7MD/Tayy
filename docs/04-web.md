# Web

## Stack

The web part is the admin plus a few public pages. These versions were installed together on 30 December 2026, the client was generated from the Thiyabi contract, and a sample page was type-checked, tested and built. Everything passed.

| Part | Choice | Version | Why |
| --- | --- | --- | --- |
| Interface | React | 19.3 | Your choice |
| Language | TypeScript | 7.1 | Finds a missing field before you do |
| Build | Vite | 8.4 | Builds the sample in under a second |
| Styles | Tailwind CSS | 4.3 | Your colors become names, and it mirrors for Arabic |
| Pages | React Router | 8.5 | The most used, small, stable |
| Server data | TanStack Query | 5.109 | Loading, caching, retry and refresh |
| API client | orval | 8.57 | Typed functions generated from `openapi.yaml` |
| Forms | React Hook Form with Zod | 7.94, 4.6 | Validation in one place |
| Languages | i18next, react-i18next | 27.2, 18.0 | Arabic’s six plural forms |
| Charts | Recharts | 3.11 | Only on the dashboard and finance |
| Tests | Vitest, Testing Library, MSW, Playwright | 5.1, latest, 3.0, 1.66 | From a function to a full day |
| Format and lint | Biome | 2.6 | One tool instead of two |

**Avoid `openapi-typescript`.** It is the best-known client generator, but its current version, 7.13, refuses to install with TypeScript 7. orval works.

There is no Redux, no server rendering and no component library to follow. The admin is used by a few people on a computer, behind a sign-in.

### Start it

`web/` holds this setup: the exact versions, your colors and font, both languages, the number formats and their tests. It passes every check of the pipeline.

```sh
cd web
npm ci
npm run gen      # writes the client from docs/openapi.yaml
npm run dev      # http://localhost:5173
```

The first page only shows that everything works together. The sign-in page replaces it in phase 1.

## Project layout

```text
web/
  package.json  vite.config.ts  orval.config.ts  biome.json
  src/
    main.tsx  routes.tsx  index.css        colors and fonts live in index.css
    api/
      http.ts                              cookie, CSRF header, typed errors
      generated/                           never edited by hand, not committed
      live.ts                              the live event stream
    features/
      sign-in/  dashboard/  orders/  laundries/  prices/  app-control/
      drivers/  finance/  complaints/  messages/
    ui/                                    button, badge, table, panel, dialog, field
    lib/format.ts                          money, numbers, phones, dates
    locales/fr.json  ar.json
  public-site/                             home, terms, privacy, delete account
  e2e/                                     Playwright
```

- A feature never imports from another feature. What two features share moves to `ui` or `lib`.
- Server data lives in TanStack Query. Filters, the open order and the current tab live in the address, so a page can be refreshed or sent to someone.
- The colors of [02-product.md](02-product.md) are declared once in `index.css` as Tailwind names: `bg-navy`, `bg-amber`, `text-muted`.

## Routes

The sidebar keeps the nine entries of your design, in the same order, after “Ce soir”. An entry disappears when the role has no permission for it, and appears once its phase is built.

| Address | Sidebar | Roles | Phase |
| --- | --- | --- | --- |
| `/sign-in`, `/sign-in/code` | None | Everyone | 1 |
| `/` | Tableau de bord | All | 6 |
| `/orders?day=&status=&q=&order=TY-2481` | Commandes | All | 2 |
| `/orders/new` | Button “Nouvelle commande” | Owner, dispatcher, support | 2 |
| `/laundries`, `/laundries/:id` | Laveries partenaires | Owner, dispatcher | 2 |
| `/prices` | Services et prix | Owner | 2 |
| `/evening` | Ce soir: booking, the orders to send, each laundry, the trip | Owner, dispatcher | 5 |
| `/app-control/plan`, `/settings`, `/holidays` | Contrôle de l’application | Owner | 2, 5, 7 |
| `/drivers`, `/drivers/:id`, `/rounds/:driver/:day`, `/zones`, `/map` | Livreurs et zones | Owner, dispatcher | 2, 3, 6 |
| `/finance`, `/handovers`, `/payouts`, `/payments` | Finances | Owner, finance | 5 |
| `/complaints`, `/complaints/:number` | Réclamations | Owner, dispatcher, support | 7 |
| `/messages`, `/customers`, `/team`, `/history` | Messages et équipe | Owner; support sees messages and customers | 7 |

Before phase 6, `/` opens Commandes.

## The nine sections

Your design shows Commandes in full. The other eight are only names in the sidebar, so what follows is a proposal for them.

### 1. Tableau de bord

- Six numbers for today: orders, late, on hold, open complaints, money in, margin.
- Orders by state as one bar, each part a link to the filtered list.
- Load of each laundry against its capacity, in amber above 80% and red above 100%.
- Cash held by each driver, with an alert above their limit.
- “Needs you now”: the late and blocked orders, oldest first. This list matters more than the numbers.

### 2. Commandes

- Table: N°, client, sacs, laverie, total, état. An estimated total is grey, a final one black, none is a dash.
- Filters: day, state, laundry, driver, late, on hold. Search by code, name or phone.
- The side panel follows the state. Only the buttons in `actions` appear.

| State | What the panel shows | Main button |
| --- | --- | --- |
| À envoyer | Laundries with load, drivers with stops that day | Envoyer à la laverie |
| En route | Driver, last position, bags | Changer de livreur |
| Lavage | Count, final price, deadline | Appeler la laverie |
| Prête | Who brings it back, and when | Planifier le retour |
| Livraison | Driver, amount due | Appeler le livreur |
| Livrée | Payment, confirmation, rating | None |
| Problème | The complaint, photos, history | Résoudre |

- At the top of the panel, one sentence says whose turn it is: the admin, the driver or the laundry. Under it, why the order is late or stopped, in the words of the person who met the problem.
- “Problème réglé” closes the problems and lets an order on hold go on. Sending an order again closes what stopped it.
- A banner on every page counts the new orders to send, and another the orders that are late or without a driver.
- “Modifier ou annuler” opens the slot, address, note and cancel choices. Cancelling asks for a reason.
- Over capacity, the button asks “En-Nour is at 148 of 150. Send 19 more pieces?”
- **Nouvelle commande:** type the phone first. A known customer fills the rest. A new one needs a name and a pin, which can come from a shared WhatsApp position.

### 3. Laveries partenaires

- List: name, load, capacity, what you owe, accepting jobs or not.
- Detail: contract date, contacts, map, payout number, sign-ins, orders of the week, share ready on time.
- Create a sign-in shows the PIN once, with a button to copy it.

### 4. Services et prix

- One line per garment: Arabic name, French name, customer price, laundry price, margin.
- Editing builds a draft with a start date. “Publish” shows old and new side by side and what TY-2481 would cost.
- History of price lists, read only.

### 5. Contrôle de l’application

- Settings: open or closed for booking, fees, minimum order, claim window, support number and hours.
- La journée: the hours of booking, collecting, washing and delivering, the orders an evening, the main laundry, the days. It says when that is more than the driver can do. Holidays: choose dates, see which orders are touched, then call those customers.
- Oldest allowed version per app, and the maintenance message in both languages.

### 6. Livreurs et zones

- Drivers: on duty or not, stops left, cash, districts, PIN reset.
- Round: the stops in order, moved by dragging, with the time of each. The driver’s phone updates.
- Map: drivers on duty and today’s stops. Districts: open or closed, with their outline.

### 7. Finances

- Summary for a period: money in, laundries, refunds, margin, and where the money is now.
- Handovers: declared, counted, gap. Type what you counted, then confirm.
- Payouts: prepare on Thursday, send with Bankily, paste the reference.
- Payments to check: transfers made at the door, and unclear Bankily answers.
- Export as a file your accountant can open.

### 8. Réclamations

- Three columns: new, in progress, closed.
- Detail: photos, the order’s history, who had the bags and when, past complaints of this customer.
- Close with a refund, a new wash, found, an apology, or refused. A refund asks for an amount and never exceeds what was paid.

### 9. Messages et équipe

- Send a message to customers who accept offers, by district, with a preview in both languages.
- Customers: orders, spending, complaints, block.
- Team: invite, role, block. History: who changed what, with before and after.

## Data, live updates and forms

### Loading data

- Every call uses a function generated by orval. Nobody writes an address by hand.
- Lists stay fresh for 30 seconds, one order for 10, settings and prices for 5 minutes. Coming back to the tab reloads what is old.
- Nothing is shown as done before the API says so. This is money and people’s clothes: the button shows it is working, then the new state appears.
- One failed read is retried once. A failed write is never retried by itself. The user sees why and decides.

### Live updates

The admin opens one stream, `GET /admin/events`. A message carries a name and an id, never the data. The page then reloads just that part.

| Event | Reloads |
| --- | --- |
| `order.changed` | That order, the current list, the dashboard |
| `round.changed` | That driver’s round |
| `driver.moved` | The map, at most every 5 seconds |
| `issue.opened` | Complaints, and a sound if you turned it on |
| `handover.declared` | Handovers |

The browser reconnects by itself and says which message it saw last. After more than a minute without the stream, everything on screen reloads.

### Forms

- Zod describes each form. The same rules as the API: phone `+222` then 8 digits starting with 2, 3 or 4, and whole numbers for money.
- Errors appear under the field when leaving it. After sending, the first wrong field gets the focus.
- A 400 from the API places each message on its field. Every other code shows a sentence at the top of the form.
- Buttons that cannot be undone say what they do: “Annuler la commande TY-2481”, not “OK”.
- A form with changes asks before closing.

## French, Arabic and right-to-left

French is the admin’s first language. The button at the top right switches to Arabic, and the choice is remembered.

- `<html lang dir>` changes with the language, and the whole page mirrors: sidebar, panel, arrows, progress bars.
- Use `ps-`, `pe-`, `ms-`, `text-start`, `border-e`. A check refuses `pl-`, `mr-`, `left-` and `text-right`.
- These never mirror: the logo, the map, digits, order codes, phone numbers.
- Keys are named by place: `orders.panel.sendToLaundry`. A test fails when a key exists in one language only.
- A name written in Arabic inside a French sentence, or the reverse, keeps the words around it in order when it is wrapped in `<bdi>`.

This file is the only place that formats a number, a phone or a date. It was tested against your designs.

```ts
export type Locale = 'fr' | 'ar';

// U+00A0, not an ordinary space: in right-to-left text an ordinary space turns 22 560 into 560 22.
const GAP = '\u00a0';
// Keeps "+222 45…", "86 / 150" and "−50" in order inside Arabic text.
export const isolate = (s: string) => `\u2066${s}\u2069`;

export function formatNumber(n: number): string {
  const digits = String(Math.abs(Math.trunc(n))).replace(/\B(?=(\d{3})+(?!\d))/g, GAP);
  return n < 0 ? isolate(`\u2212${digits}`) : digits;
}
export function formatMoney(n: number, locale: Locale): string {
  return `${formatNumber(n)}${GAP}${locale === 'ar' ? 'أوقية' : 'MRU'}`;
}
export function formatPhone(e164: string): string {
  return isolate(e164.replace(/^(\+222)(\d\d)(\d\d)(\d\d)(\d\d)$/, `$1${GAP}$2${GAP}$3${GAP}$4${GAP}$5`));
}
// "ar", not "ar-MR": the Mauritanian locale prints ٣٠ دجمبر instead of 30 ديسمبر.
const tag = (l: Locale) => (l === 'ar' ? 'ar-u-nu-latn' : 'fr');
const zone = { timeZone: 'Africa/Nouakchott' } as const;
export const formatDay = (iso: string, l: Locale) =>
  new Intl.DateTimeFormat(tag(l), { ...zone, weekday: 'long', day: 'numeric', month: 'long' }).format(new Date(iso));
export const formatTime = (iso: string, l: Locale) =>
  new Intl.DateTimeFormat(tag(l), { ...zone, hour: 'numeric', minute: '2-digit' }).format(new Date(iso));
```

## Sessions and browser security

- **Cookie, not storage.** The session is an HttpOnly, Secure, SameSite=Strict cookie. JavaScript cannot read it, so a bad script cannot steal it. Never put a token in `localStorage`.
- **One address.** The admin and its API share `admin.thiyabi.mr`: Caddy sends `/v1` to the API. There is no cross-site setup to get wrong.
- **CSRF.** Writes carry the `X-CSRF-Token` received with the session.
- **Rules for the browser.** Content-Security-Policy allows scripts from your own address only, plus Google Maps on the map page. Nobody can put the admin inside another page.
- **Leaving.** Two hours without activity, or twelve hours in total, ask for a new sign-in. What was typed in an open form is kept.
- **Roles.** Hiding a button is comfort. The API refuses anyway, and the page shows “Your role cannot do this”.

## Quality

### Every list and panel has five faces

1. **Loading:** grey shapes in the place of the content, after 200 ms.
2. **Empty:** one sentence and one action, such as “No order today. Take one by phone.”
3. **Error:** what failed, a “Try again” button, and the trace id in small.
4. **Offline:** a band at the top, with the last data still readable.
5. **Data.**

### Accessibility

- Everything works with the keyboard: arrows move in the table, Enter opens the panel, Escape closes it.
- A badge always has words. Color alone never carries the meaning.
- Text contrast is at least 4.5 to 1. The colors in [02-product.md](02-product.md) respect it.
- Below 900 px the panel opens over the table, so you can work from a phone in the street.

### Speed

- First load under 250 KB of compressed JavaScript. Each section loads when opened. Charts and the map never load with the orders page.
- The font files are served from your address: 21 KB for Arabic and 33 KB for Latin.

### Tests

| Level | What |
| --- | --- |
| Unit | `format.ts`, permissions, address filters |
| Component | Each panel state, with the API replaced by MSW, in French and Arabic |
| Full path (Playwright) | Sign in, send TY-2481 to En-Nour, take a phone order, confirm a handover |
| Picture | Orders page in both directions, compared at each pull request |

## Public pages and deployment

Both app stores ask for a privacy policy, and Google also wants a web page where a customer can delete their account. So `thiyabi.mr` needs four small pages before the first release, in Arabic and French, without sign-in.

| Page | Content |
| --- | --- |
| `/` | What Thiyabi does, prices, districts, links to the stores, WhatsApp |
| `/terms` | Service, prices, deadlines, care of clothes, compensation limit |
| `/privacy` | What you collect, why, for how long, who receives it, how to ask |
| `/delete-account` | Phone, code, confirmation. Works without the app |

They are plain HTML with the same colors and font, about 100 KB each. They open fast on any phone, and search engines read them.

### Deployment

1. The pull request builds the admin and runs the tests.
2. After the merge, the files go to staging together with the API.
3. A version tag sends the same files to production. Nothing is built twice.
4. Old files stay for a week, so a page left open keeps working.
5. A new version shows “Update available” and reloads when you click, never in the middle of a form.
