# Thiyabi

Laundry pickup and next-day delivery in Nouakchott. One order runs through four apps: customer, driver and laundry (Flutter) and admin (React). One API serves them (.NET 10, PostgreSQL). One person builds and owns it.

## Where things are

- `docs/09-handover.md`: where the project stands, what was decided on the way, what comes next. Read it first, and keep it true.
- `docs/`: the plan. Read the part that covers your task before writing code.
- `docs/openapi.yaml`: the API contract. Change it first, then the code. `x-phase` says which phase builds each operation.
- `docs/schema.sql`: the tested target for the first migration. After that, migrations are the truth.
- `api/`, `web/`, `mobile/`: each has its own CLAUDE.md with commands and conventions.

## Authorship: never credit an AI

The repository owner is the only author of this project.

- Never write `Co-Authored-By`, `Generated with`, `Claude-Session` or any line that credits Claude, Anthropic or another AI tool. This covers commits, branch names, pull requests, issues, comments, reviews, release notes, changelogs, the README and source code.
- Commit only with the owner's git identity. If `git config user.name` or `user.email` is empty or names an AI tool, stop and ask. Never set another author with `--author` or environment variables.
- Never comment on GitHub as a bot or through a GitHub App. Use the owner's `gh` login, and only when asked.
- Never use `--no-verify`. Never rewrite the history of `develop` or `main`.
- A commit message describes the change, nothing else.

## How we work

- One issue, one branch from `develop` (`feat/12-order-list`), one pull request into `develop`, squash merged. Never push to `develop` or `main`.
- `main` holds releases only. A release is a pull request from `develop` into `main`, titled `chore(release): …`, merged with a merge commit, never squashed.
- Commit and pull request titles: `type(scope): what changed`. Types: feat, fix, perf, refactor, test, docs, chore, ci, build, style, revert. Scopes: api, web, mobile, customer, driver, laundry, admin, infra, docs, ci, deps.
- Keep a pull request under about 400 changed lines, generated files aside. Propose a split when it grows.
- Run the checks of the area you touched before saying you are done. Say which commands you ran and what they printed. If something is untested, say so.
- Ask before you add a dependency or a service, break the contract, edit a migration that already ran, or delete data.

## Product rules that never bend

- Money is whole ouguiya (MRU) in integers. Only the API calculates a price.
- The laundry never receives the customer's name, phone, address or price. The customer never receives the laundry's name or price. The driver never receives the margin.
- An order changes state only through `OrderFlow` in the API, and every change writes an `order_events` row.
- The ledger is append only. Every movement of money is one balanced entry, posted once.
- Every write from a phone carries an `Idempotency-Key`.
- The API sends `actions`; apps show the matching buttons and never decide by themselves.
- All text lives in translation files, Arabic and French together. Digits are always 0-9. Thousands are separated by a no-break space (U+00A0); an ordinary space flips the number in Arabic.
- Layouts use start and end, never left and right.
- No secret in the repository. No phone number, address, code, token or passcode in a log.
