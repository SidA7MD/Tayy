# Web admin

React 19, TypeScript, Vite, Tailwind CSS 4, React Router 8, TanStack Query. The API client is generated from the contract by orval.

## Commands

```sh
npm run gen        # regenerate src/api/generated from ../docs/openapi.yaml
npm run dev        # http://localhost:5173, /v1 is proxied to the API
npm run typecheck && npm run lint && npm test && npm run build
npm run e2e        # Playwright, needs the API running with seed data
```

## Layout

- `src/features/<section>`: one folder per sidebar section, with its pages, components and hooks.
- `src/ui`: buttons, badges, tables, panels. The only place that styles raw HTML controls.
- `src/api/http.ts`: cookies, CSRF header, typed errors. `src/api/generated`: never edit by hand.
- `src/lib/format.ts`: the only place that formats money, numbers, dates and times.
- `src/locales/fr.json`, `src/locales/ar.json`: a missing key fails the tests.

## Conventions

- Server data lives in TanStack Query. Filters, tabs and the selected order live in the URL. Nothing else is global.
- Show a button only when the order's `actions` list contains its action.
- Never calculate a price or a margin. Display what the API sends.
- Logical classes only: `ps-4`, `me-2`, `text-start`, `border-e`. Never `pl-`, `mr-`, `text-left`.
- Every list has four states: loading, empty, error with retry, data.
- French is the first language here, Arabic the second. Test both.
- No new dependency for something a few lines can do.
