---
name: start-here
description: Use at the start of every new task and whenever you are unsure what to do next. Picks the right skill for where the work is, so the human never has to name one.
---

# Start here

The human may not be an engineer and may not know any skill names. Choose
for them: say in one sentence which skill you are using and why, then use it.
When they ask you to decide, give one recommendation, not a list of options.

| Where the work is | Use |
| --- | --- |
| A new idea or change that is not yet clear | `grill-me` |
| Agreed, and more than one step | `writing-plans` (saves to `docs/plans/`) |
| Plan approved: building | `tdd`, one plan task at a time; tick its box in the plan |
| Something is broken | `diagnosing-bugs` |
| About to say "done" | `verification-before-completion` |
| Built, before opening the pull request | `code-review`, against the default branch and the plan |
| Screens or pages (only if installed) | `frontend-design`, then check them with `webapp-testing` |
| Steps only the human can do (accounts, keys, dashboards) | `wizard` |
| The session is long or muddled | `handoff`, then a fresh session |

Skip `grill-me` and `writing-plans` for tiny tasks (a typo, a one-line
change), and say that you skipped them.

Only the human can start these, so suggest them at the right moment:

- `/wait-what` when they seem lost: it re-explains your last answer simply.
- `/retro` at the end of a long or bumpy session: it suggests harness fixes.
