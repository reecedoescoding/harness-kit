# Changelog

## 1.5.0 (2026-12-18)

Changes from Anthropic's "Rethinking Claude Code best practices" (December
2026), kept agent-neutral: the shared files work for every agent, and the
Claude Code pieces are optional extras on top.

- Stop check: `harness/stop-check.sh` runs `verify.sh` when an agent says it
  is finished, and sends it back if anything fails. After two failures it
  lets the agent stop and report BLOCKED, matching `AGENTS.md` rule 9. Any
  agent's hook can call it; Claude Code projects get a Stop hook
  (`.claude/hooks/on-stop.sh`) that runs it in cloud sessions.
- Commands that throw away uncommitted work are denied for every agent:
  `git reset --hard`, `git checkout --`, `git restore`, `git stash drop`,
  `git stash clear`, `git clean`. `git reset --hard` and `git clean` move from
  the ask list, since an ask in the repo leaves a cloud session waiting.
- Claude Code may not edit the files that decide what passes: the hook, its
  own settings, `.codex/rules/`, `harness/stop-check.sh` and
  `harness/lint.sh`. They are listed under "Never edit" in
  `harness/policy/commands.md` for other agents, and the guard check still
  flags them for everyone.
- `REVIEW.md`: a short file the project owns, saying what a serious bug means
  here and capping style nits at five. It is a protected path, and the
  `code-review` skill reads it first. `harness/lint.sh` warns while its
  placeholders are still in.
- Branch protection from `harness/setup-github.sh` now requires PRs to be up
  to date and review conversations to be resolved, and pins each required
  check to GitHub Actions. Re-run the script to apply it to an existing repo.
- `AGENTS.md`: each hard rule says why. "How to work" keeps two habits (stay
  in scope, don't game tests), and the `Stack:` line is gone, since agents
  read that from the code.
- Docs: the Claude Code sandbox, auto mode and cloud environment settings,
  and what Project threads in the cloud don't load.

## 1.4.0 (2026-12-17)

Agents can merge when you type "merge", and ship kit changes when you say
"ship". Four working habits that hold for any model.

- The kit tags its own releases: a `release-tag` workflow creates `vX.Y.Z`
  from the top `CHANGELOG.md` heading once `kit-ci` passes on `main`.
- Setup by asking: tell any agent "Set up a new project called <name> by
  following <link to docs/NEW-PROJECT.md>". The kit repo is now public, so
  any agent can read the link. That file is now
  step-by-step instructions for the agent (questions to ask, exact commands,
  when to get a yes), not a note to paste.
- A short `AGENTS.md` (with a `CLAUDE.md` pointer) at the kit's root sends an
  agent that opens this repo to the right instructions. It is not copied into
  projects.
- Merge on request: type "merge" and the agent merges that pull request
  once its checks are green. `gh pr merge` moves from the deny list to the
  ask list, and `AGENTS.md` rule 1 says when it may run. Branch protection
  still blocks a merge with red checks.
- `AGENTS.md` gains a short "How to work" section with habits that hold for
  any model: read before claiming, stay in scope, don't game tests, clean up
  scratch files.

## 1.3.0 (2026-12-17)

More hand-holding and fewer wasted tokens, from a survey of what well-known
AI engineers publish (`docs/research/2026-12-ai-engineers.md`).

- New skill `start-here` (the kit's own): the agent picks the right skill
  at each stage, so the human never has to know the names. `AGENTS.md` now
  starts every task with it.
- New skills from mattpocock/skills (pin moved forward; the six skills
  already shipped are unchanged upstream): `code-review` (fresh agents check
  a change against the plan), `wizard` (a guided script for human-only
  steps), `wait-what` and `retro`. Patches point `code-review` at
  `docs/plans/` instead of an issue tracker, make `retro` propose harness
  changes rather than apply them, and let the agent start `wait-what` (when
  the human seems lost) and `retro` (after a bumpy session) by itself, so
  nobody has to remember a slash command.
- New question `web_ui`: adds Anthropic's `frontend-design` and
  `webapp-testing` skills.
- `writing-plans`: tick each step and commit the plan as it is done, so a
  fresh session can carry on from it.
- New projects: `harness/verify.sh` prints one line per passing check and
  the output only for a failure (`VERBOSE=1` for everything). An existing
  project keeps its own `verify.sh`; copy the `step` helper from the kit's
  `template/harness/verify.sh.jinja` to get the same.
- `harness/README.md`: sections on saving tokens and keeping secrets safe.

## 1.2.1 (2026-12-15)

- `v1` becomes a branch instead of a moving tag. Copier recorded the moving
  `v1` tag as a project's version, so after `v1` moved, `copier update` saw
  nothing to do. Projects need no change: `@v1` works for a branch too.
- Guides: `copier copy` no longer passes `--vcs-ref v1` (Copier takes the
  newest release and records its exact version); `copier update` must run in
  the project folder; the release steps move the `v1` branch.
- If a project's `.copier-answers.yml` says `_commit: v1`, set it to the exact
  version it was made from (for example `v1.0.0`) before `copier update`.

## 1.2.0 (2026-12-15)

Fixes the weak spots found by a first end-to-end test in a sandbox repo.

- Secret scan: an extra rule catches short or simple secrets assigned to names
  like `API_KEY`, `SECRET`, `TOKEN` or `PASSWORD` (for example
  `API_KEY="test-123-fake"`), which gitleaks's own rules skip. Placeholders
  such as `"${API_KEY}"` are ignored. A repo's own `.gitleaks.toml` still wins.
- Secret scan and guard: findings now show as warnings (errors in enforce mode)
  on the PR's changed files, plus a summary on the check page, so warn mode no
  longer hides them behind a green tick. Secret values are never printed.
- Self-test: fails if a reusable workflow asks for more permissions than a
  project's `harness.yml` grants (the 1.0.1 startup failure).
- `harness-change` label: agents are told never to add it, and `gh label` and
  `gh pr edit` now need a human yes. README states what is still open.
- Guides: the first push to `main` is the human's, once; `copier copy` pins
  `--vcs-ref v1`; start agents inside the project folder; plain words on what
  is unprotected without GitHub Pro, also in `setup-github.sh`.
## 1.1.0 (2026-12-15)

- `AGENTS.md`: every task ends with one status, DONE (verify passes, with
  evidence), BLOCKED (say what is needed from a human) or OUT OF BUDGET (say
  what is left). Running out of time is never DONE. New rule 8.
- `AGENTS.md`: if verify or CI fails the same way twice in a row, stop, don't
  retry, and report the error and what was tried. New rule 9.
- PR template: a Status section at the top for that one status.

## 1.0.1 (2026-12-15)

- Fix: the guard workflow asked for `pull-requests: read`, more than the
  project's `harness.yml` grants (`contents: read`), so GitHub refused to
  start every harness run ("startup failure"). Guard only reads labels from
  the event payload, so the extra permission is dropped.

## 1.0.0 (2026-12-15)

First version: T0 controls only.

- Copier template: `AGENTS.md` with pointer files, `harness/verify.sh`,
  `harness/lint.sh`, `harness/setup-github.sh`, protected-path and command
  policy, CODEOWNERS, Claude Code and Codex permission files, optional Orca
  files.
- Reusable workflows: `verify.yml`, `guard.yml`, `secret-scan.yml`, with warn
  and enforce modes.
- Kit self-test (`tests/render.sh`, `kit-ci.yml`).
- Starter skills (optional): grill-me, grilling, writing-plans, tdd,
  diagnosing-bugs, verification-before-completion, handoff and teach, pinned
  from mattpocock/skills and obra/superpowers, with patches, licences and a
  monthly upstream-change report (`skills-upstream.yml`).
- Plain-English guides: `docs/GETTING-STARTED.md` and `harness/README.md` in
  each project. PR template with an evidence section.
