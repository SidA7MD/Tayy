# GitHub, working solo

## One repository, one person

Everything lives in one private repository, `thiyabi`. When the contract changes, the API and the apps change in the same pull request, with one review and one line of history. Three repositories would need three versions of everything.

```text
thiyabi/
  CLAUDE.md               the rules Claude Code reads at every start
  .claude/settings.json   no AI credit, allowed and forbidden commands
  .githooks/              commit-msg, pre-push
  .github/                ci.yml, pull request and issue templates
  docs/                   this documentation, openapi.yaml, schema.sql, backlog.json
  api/  web/  mobile/     each with its own CLAUDE.md; web/ already runs
  infra/                  local database, server setup
  scripts/                setup-github.sh, check-authorship.sh, changed-areas.sh, generate-dart-client.sh
```

### The first day

1. On GitHub, turn on two-factor sign-in, then create a private repository named `thiyabi`, completely empty.
2. Install Git, the GitHub command line (`gh`) and `jq`, then run `gh auth login`.
3. Unzip the starter files, open a terminal in the `thiyabi` folder, and run:

```sh
git init -b main
git config user.name  "Your Name"
git config user.email "you@example.com"        # the address of your GitHub account
git config core.hooksPath .githooks
chmod +x .githooks/* scripts/*.sh
git add -A
git commit -m "chore: start the project"
git remote add origin https://github.com/YOUR-NAME/thiyabi.git
ALLOW_MAIN=1 git push -u origin main
scripts/setup-github.sh YOUR-NAME/thiyabi         # develop, labels, phases, 85 issues, rules
```

On Windows, run them in Git Bash.

Protected branches on a private repository [need GitHub Pro](https://docs.github.com/en/get-started/learning-about-github/githubs-plans). On the free plan the script says so and continues: the hooks on your computer still stop a push to `develop` or `main`. GitHub gives Pro to students for free.

### What the script sets on GitHub

| Setting | Value | Why |
| --- | --- | --- |
| Default branch | `develop` | Pull requests start there, and merging into it closes the issue |
| Ways to merge | Squash into `develop`, merge commit into `main` | One line of history for each task; a release keeps `develop` and `main` on one shared history |
| Message of the merge | The title of the pull request, nothing below it | No credit line can slip in from old commits |
| After a merge | The branch is deleted | You never wonder which one is alive |
| Pull request to reach `develop` or `main` | Required, with 0 approvals | GitHub does not let you approve your own |
| Check to pass | `gate`, and only this one | You can rename or add jobs without touching the rules |
| Force push, deleting `develop` or `main` | Refused | The history stays true |
| Wiki | Off | The documentation lives in `docs/` |

Everything in it can be changed later in the repository’s settings, by hand.

## The daily loop

![The daily loop: issue, branch, write and test, commit, pull request, gate, squash merge, staging, next issue. A red gate goes back to writing](images/daily-loop.png)

1. **Take one issue** of the current phase. If it needs more than two days, split it.
2. **Branch from `develop`:** `git switch develop && git pull`, then `git switch -c feat/12-order-list`. The number is the issue.
3. **Ask Claude Code for a plan first**, then for the code. Give it the issue, the operations, and the screen.
4. **Try it yourself**, in Arabic and in French, before looking at the code.
5. **Commit small.** `feat(customer): list past orders`. The hook refuses a vague title.
6. **Open the pull request into `develop`:** `gh pr create`. Read the whole diff on GitHub, as if someone else wrote it. This is your only review, so do it after a break.
7. **A second look:** open a new Claude Code session and ask it to find bugs in the diff. A session that wrote the code defends it.
8. **Merge when `gate` is green:** `gh pr merge --squash`. The branch is deleted and, once phase 1 has built it, staging updates itself.
9. **Check it on staging**, on a phone. The merge closed the issue; open it again if something is wrong.

| Kind | Branch | Title of the pull request |
| --- | --- | --- |
| New behavior | `feat/12-order-list` | `feat(customer): list past orders` |
| Repair | `fix/48-cash-total` | `fix(driver): count transfers out of the cash` |
| Urgent repair | `fix/51-login-down` | Same path, same checks. Never skip the gate |
| Text or documentation | `docs/60-runbook` | `docs: explain the restore` |

Scopes: api, web, mobile, customer, driver, laundry, admin, infra, docs, ci, deps.

### When something goes wrong

| What happened | What to do |
| --- | --- |
| You committed on `develop` by mistake | `git switch -c feat/7-page`, then `git branch -f develop origin/develop`. The work is now on the branch |
| The last message is wrong | `git commit --amend`. If it was already pushed, `git push --force-with-lease` on the branch |
| `develop` moved while you worked | `git fetch`, `git rebase origin/develop`, then `git push --force-with-lease` |
| Something you merged broke staging | On a new branch, `git revert <commit>`, and a pull request titled `revert(api): what it was` |
| `gate` is red and it is not your change | `gh run rerun --failed`, once. If it stays red, repair that before anything else |
| You pushed a password or a key | Replace it at its source at once. Cleaning the history comes second |

## Team rules, replaced

A team protects itself from misunderstandings. Alone, you protect yourself from haste. These are the usual team rules and what takes their place here.

| In a team | Alone |
| --- | --- |
| One or two people approve each pull request | 0 approvals. You read the diff, and `gate` must be green |
| CODEOWNERS says who reviews what | No such file |
| `develop`, `release/*`, `main` | `develop` for work, `main` for releases. No `release/*` branch: a pull request from `develop` into `main` is the release |
| CI on every push of every branch | CI on pull requests only. A new push cancels the old run |
| Every project is tested each time | Only the folders you changed. Everything once a week, on Monday |
| Linux, Windows and Mac machines | Linux. A Mac only to release the iPhone app |
| Merge queue, branch kept up to date | Not needed: one branch at a time |
| Daily meeting, sprint planning | One phase is one milestone. On Sunday, choose three to five issues |
| Dependabot opens pull requests | You update packages once a month, in one pull request. A bot would join your contributors |
| A colleague notices when you are tired | Never merge after midnight |

## Claude never appears as an author

You are the only author of Thiyabi. Claude Code normally adds `Co-Authored-By: Claude` to its commits, and GitHub then shows Claude among your contributors. Four locks stop that.

| Lock | File | What it does |
| --- | --- | --- |
| 1. Setting | `.claude/settings.json` | Claude Code stops adding its credit line, its “Generated with” line and its session link |
| 2. Rule | `CLAUDE.md` | Claude does not write one by itself in a commit, pull request, issue, comment, release note or file |
| 3. Hook | `.githooks/commit-msg` | Removes such a line from any message, and refuses a commit whose author is an AI |
| 4. Gate | `scripts/check-authorship.sh` | Blocks the merge if one passed anyway |

### Why the setting alone is not enough

- People have reported commits where [the setting was ignored](https://github.com/anthropics/claude-code/issues/18253).
- It changes the message, not the author. In a Claude cloud session, git is set up as `Claude <noreply@anthropic.com>`. This was checked in a real session. Such a commit makes Claude a contributor without any co-author line.
- When you squash a branch with commits from two authors, GitHub credits both.

### The setting

Claude Code 2.1.358 accepts this file without a warning. The hook line turns on `.githooks` in every session, even in a fresh copy of the repository.

```json
{
  "attribution": { "commit": "", "pr": "", "sessionUrl": false },
  "hooks": {
    "SessionStart": [
      { "hooks": [{ "type": "command", "command": "git config core.hooksPath .githooks" }] }
    ]
  }
}
```

Put the same `attribution` line in `~/.claude/settings.json` too, so it holds in all your projects. Many guides still show the older `includeCoAuthoredBy`. Claude Code’s own list of settings calls it deprecated and points to `attribution`, which [this article](https://dev.classmethod.jp/en/articles/claude-code-attribution-setting/) explains.

### The rule, as written in CLAUDE.md

```markdown
## Authorship: never credit an AI

The repository owner is the only author of this project.

- Never write `Co-Authored-By`, `Generated with`, `Claude-Session` or any line that credits Claude,
  Anthropic or another AI tool. This covers commits, branch names, pull requests, issues, comments,
  reviews, release notes, changelogs, the README and source code.
- Commit only with the owner's git identity. If `git config user.name` or `user.email` is empty or
  names an AI tool, stop and ask. Never set another author with `--author` or environment variables.
- Never comment on GitHub as a bot or through a GitHub App. Use the owner's `gh` login, and only
  when asked.
- Never use `--no-verify`. Never rewrite the history of `develop` or `main`.
- A commit message describes the change, nothing else.
```

### What was tested

In a scratch repository, on 30 December 2026:

- A commit made as `Claude <noreply@anthropic.com>` was refused, with the two commands that fix it.
- A message with the three AI lines was cleaned. A human co-author in the same message was kept, and so was the sentence “Explains CLAUDE.md rules”.
- Two commits that skipped the hook with `--no-verify` were caught by the gate.
- A credit line in the text of a pull request was caught too.

### If Claude already appears in a repository

- **Not merged yet:** run `git rebase develop --exec "git commit --amend --no-edit --reset-author"` on the branch, then `git push --force-with-lease`. Every commit becomes yours, and the hook cleans each message on the way. This was tested too.
- **Already in `develop` or `main`:** the history has to be rewritten, which changes every later commit. Do it once, alone, with a backup, before anyone else has a copy. GitHub can take a day to refresh the contributors list.

Use Claude Code on your own computer, where git already carries your name. In a cloud session, set your name and email before the first commit.

## Continuous integration

One workflow, `ci.yml`, runs when you open or update a pull request. It looks at what changed and starts only those jobs.

| Job | Runs when you changed | What it checks |
| --- | --- | --- |
| `changes` | Always | Authors, credit lines, title format, then which folders changed |
| `contract` | `docs/openapi.yaml` | The contract is valid |
| `api` | `api/` or the contract | Format, build with no warning, tests with a real PostgreSQL, known security holes |
| `web` | `web/` or the contract | Client regenerated, lint, types, tests, build |
| `mobile` | `mobile/` or the contract | The client matches the contract, format, analysis, tests of each package and app |
| `gate` | Always | Green when every job that had to run is green. The only check GitHub requires |

- A folder counts once its project exists. So `gate` is green from the first day, before `api/` has any code.
- A new push to the same pull request cancels the run in progress.
- Every Monday morning everything runs, to catch what broke without you.
- Nothing runs on a push to a branch without a pull request, and nothing runs twice after the merge.

Three more workflows arrive with their phase: `deploy.yml` in phase 1 (staging after each merge into `develop`), `apps.yml` in phase 2 (signed Android test builds), and `release.yml` in phase 8 (production by tag). `release.yml` does not exist yet, because it needs your servers and keys. `apps.yml` waits for the keys in infra/README.md.

**Minutes.** A private repository gets [2 000 minutes a month on the free plan, 3 000 on Pro](https://docs.github.com/en/get-started/learning-about-github/githubs-plans), counted on Linux. A pull request that touches one folder should use under 10. The whole project should use about 20. That leaves room for several pull requests a day.

The workflow was checked with two linters, and its scripts were run in a scratch repository. It has not run on GitHub yet: the first pull request is its real test.

## Releases, versions and secrets

`develop` collects finished work and runs on staging. `main` holds only what was released.

1. **Open the release:** `gh pr create --base main --head develop --title "chore(release): server-v1.4.0"`. The pull request lists everything since the last release.
2. **Merge it with a merge commit:** `gh pr merge --merge`. Never squash it: `develop` would then hold commits that `main` does not, and the next release would show them again.
3. **Tag `main`:** `git switch main && git pull`, then `git tag server-v1.4.0 && git push origin server-v1.4.0`.

Urgent repairs follow the same road: a pull request into `develop`, then a release at once.

| Tag | Ships | How |
| --- | --- | --- |
| `server-v1.4.0` | API, worker and admin, together | GitHub Actions. Pushing the tag is your approval |
| `customer-v1.4.0` | Customer app | Signed Android file by GitHub, iPhone from a Mac |
| `driver-v1.2.0`, `laundry-v1.1.0` | Partner apps | Signed Android file by GitHub |

- **Numbers:** the last one for repairs, the middle one for new behavior, the first one when old apps stop working.
- **Order:** the server ships first and still understands the previous apps. Then the apps ship.
- **Notes:** `gh release create server-v1.4.0 --generate-notes` lists your pull request titles. That is why titles matter.
- **Going back:** deploy the previous tag. Migrations already work with the previous version, so nothing else is needed.
- **Before each production release:** read the diff since the last tag, and check that last night’s backup exists.

### Secrets

| Secret | Where it lives |
| --- | --- |
| Database, Bankily, ChinqIT, storage, JWT key | On each server, readable by the service only |
| Deployment key, Android upload key | GitHub secrets. With GitHub Pro, inside the `staging` or `production` environment |
| Every one of them | Your password manager, with the date it was created |

- Never in the repository, a message, a screenshot or a conversation with an AI. Claude Code is told not to open `.env` and key files.
- Staging and production never share a secret.
- If one leaks, replace it first, then look for how it leaked. Deleting the commit is not enough.

## Issues, labels and upkeep

`scripts/setup-github.sh` creates the board for you. Running it again adds only what is missing.

- **10 milestones**, one per phase. GitHub shows how much of a phase is done.
- **85 issues**, each with a “Done when” you can check.
- **8 labels:** `area:api`, `area:web`, `area:mobile`, `area:infra`, `area:design`, `area:ops`, `bug`, `blocked`.

It was tested against a stand-in for GitHub, twice in a row. Run it on your empty repository first.

**A good issue** fits in two days, says who can do what once it is finished, and names the screen and the operations. “Improve orders” is not an issue.

### Your week

1. **Sunday, 20 minutes:** choose three to five issues, look at crashes and complaints.
2. **Each day:** one issue at a time. Finish before starting another.
3. **Friday:** merge what is ready, write in two lines what you learned.

### Upkeep

| When | What |
| --- | --- |
| Every month | Update packages by hand, all together, in one pull request. Restore a backup on staging |
| Every quarter | New Flutter version. Review who has access. Delete old staging data |
| Every year | Replace the JWT key and passwords. Renew the domain and the Apple account |
| Autumn 2027 | .NET 12, the next long-term version. You have until November 2028 |

Keep GitHub’s security alerts on, and its automatic pull requests off. An alert is an email. A pull request from a bot would put a bot in your history.
