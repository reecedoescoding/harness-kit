# harness-kit

A small, versioned agent harness you can add to any repo and keep up to date.
It works the same whichever coding agent or model does the work (Claude Code,
Codex, Gemini or Antigravity, Cursor) and whether or not you run them in Orca.

The idea in one line: **Markdown guides agents; code stops them.** The kit
gives each repo one short `AGENTS.md`, one verify command, and checks that run
outside every agent: required CI, branch protection, CODEOWNERS, secret
scanning and agent permission files.

This is **T0**: one agent plus a harness. Reviewers, plan files and parallel
readers (T1 and up) are deliberately left out until a pilot shows they earn
their cost.

## What you get

The kit has two halves:

| Half | What it is | How a repo gets updates |
| --- | --- | --- |
| Copier template (`template/`) | Files that live in each repo | `copier update` re-applies the new kit version and keeps your local edits |
| Reusable workflows (`.github/workflows/`) | The CI checks, identical everywhere | Each repo calls them at `@v1`; moving the `v1` tag ships fixes |

Files added to a repo:

| File | Owner | Purpose |
| --- | --- | --- |
| `AGENTS.md` | Kit, with a project section | The one source of truth for every agent, under 150 lines |
| `CLAUDE.md`, `GEMINI.md` | Kit | One-line pointers to `AGENTS.md` (only for the agents you pick) |
| `harness/verify.sh` | **Project** | The single "is it done?" command. Agents, you and CI all run it. Copier never overwrites it |
| `harness/lint.sh` | Kit | Checks the harness is intact (sizes, pointers, owners, config) |
| `harness/setup-github.sh` | Kit | One-off: branch protection, label, secret scanning |
| `harness/policy/protected-paths.txt` | Kit | Paths that need human sign-off |
| `harness/policy/commands.md` | Kit | The deny and ask command lists, for agents without a generated file |
| `.github/CODEOWNERS` | Kit | Owner review on protected paths |
| `.github/workflows/harness.yml` | Kit | Calls the three reusable checks |
| `.claude/settings.json` | Kit | Claude Code deny and ask rules |
| `.codex/rules/harness.rules` | Kit | Codex forbidden and prompt rules |
| `orca.yaml`, `.worktreeinclude` | Kit | Optional Orca worktree setup |
| `.copier-answers.yml` | Copier | Your answers and the kit version, for `copier update` |

The three CI checks:

| Check name | Workflow | What it does |
| --- | --- | --- |
| `verify / verify` | `verify.yml` | Installs the toolchain, runs `harness/verify.sh` |
| `guard / harness-guard` | `guard.yml` | Runs `harness/lint.sh`; flags a PR that touches a protected path unless a human adds the `harness-change` label |
| `secrets / gitleaks` | `secret-scan.yml` | Scans the commits a PR or push adds for secrets |

The guard and secret scan start in **warn** mode (report, don't block) so a
new check never disrupts an existing repo. Switch to **enforce** after a week.

## Add it to a repo

You need [Copier](https://copier.readthedocs.io) 9.4 or later (`pipx install
copier` or `uv tool install copier`), git and the `gh` CLI.

```bash
cd my-repo                       # a clean git tree
copier copy gh:reecedoescoding/harness-kit .
```

Copier asks a few questions: stack, which agents you use, Orca or not, and any
extra protected paths or banned commands. Then:

1. Edit `harness/verify.sh` so it runs this repo's real lint and test commands.
2. `bash harness/verify.sh && bash harness/lint.sh`
3. Commit on a branch, push, open a PR, and check the three harness jobs run.
4. `bash harness/setup-github.sh` to turn on branch protection with the three
   required checks, the `harness-change` label and secret scanning.
5. Do the manual settings below.
6. After a week with no surprises:
   `copier update --defaults --data checks_mode=enforce`

To change an answer later, for example to protect migrations:

```bash
copier update --defaults --data 'extra_protected_paths=["db/migrations/"]'
```

## Keep it up to date

```bash
copier update            # in a clean git tree; review the diff, then commit
```

Copier applies the difference between your kit version and the newest tag,
and keeps your local edits. A conflict shows up as normal merge markers.
`harness/verify.sh` is never touched.

CI picks up fixes on its own, because `harness.yml` calls the workflows at
`@v1`. Pin a full tag such as `v1.2.0` with `copier update --data
kit_ref=v1.2.0` if you would rather take CI changes by hand.

## One-off settings outside the repo

No file can set these, so do them by hand once:

- **Kit repo, if private**: Settings, Actions, General, Access: allow access
  from repositories owned by you. Otherwise other repos cannot call the
  workflows.
- **Private repos need GitHub Pro to enforce.** On the Free plan, private repos
  get no branch protection: checks still run and show red but cannot block a
  merge. Pro, or a public repo, closes the gap.
- **Provider spending caps**: set a monthly cap in each model provider's
  console (Anthropic, OpenAI, Google). Usage views only warn.
- **Orca**: set nested worker depth to 1, turn off automatic account
  switching (it quietly carries on past a limit), and set bots that read
  outside content to Ask for approval. Leave coordinator self-approval off.
- **Codex**: trust the repo's `.codex/` folder, or its rules do not load.
- **Antigravity, Cursor and others**: copy `harness/policy/commands.md` into
  the agent's own deny and ask settings, and keep its sandbox on.

## What protects what

| Risk | Control that runs | Agent-side early warning |
| --- | --- | --- |
| Broken code merged | `verify` required check; branch protection | Rule 3 in `AGENTS.md` |
| Push or force-push to main | Branch protection, including admins | Deny rules |
| Agent edits CI or the harness to get green | `harness-guard` check, CODEOWNERS | Ask rules on protected paths |
| Secrets committed | gitleaks check; GitHub push protection | Deny reads of `.env*` and keys |
| Destructive commands | Sandbox (agent setting); server-side protection | Deny and ask rules |
| Instruction file bloat | `harness/lint.sh` caps always-loaded lines at 150 | |

Known limits, stated plainly:

- If agents run with your own GitHub token, they can add the `harness-change`
  label themselves. The guard makes a harness change visible; it is not a
  lock. Requiring code owner review would be one, but GitHub won't let you
  approve your own PR, so `setup-github.sh` only requires it when you pass
  `--require-review`. Use that once agents open PRs from a separate bot
  account.
- Agent deny rules match command prefixes, so `git push origin main --force`
  slips past `git push --force`. Branch protection still blocks it.

## Working on the kit

```bash
bash tests/render.sh     # renders 5 answer sets and checks each project
```

`kit-ci.yml` runs this on every PR, plus actionlint and shellcheck, so a broken
template never reaches a real repo.

Rules for changing the kit:

- Something goes in only if at least two repos use it. Project-specific
  content stays in the project, or every update becomes a merge conflict.
- Shared policy (protected paths, deny lists) lives in `copier.yml` under
  `kit_*`. These are not questions, so every `copier update` refreshes them.
- Prefer a check that runs over a new line in `AGENTS.md`.

Releasing: merge to `main`, note the change in `CHANGELOG.md`, tag `vX.Y.Z`,
then move the major tag so repos calling `@v1` get it:

```bash
git tag v1.1.0 && git tag -f v1 && git push origin v1.1.0 && git push -f origin v1
```

A change that would break existing repos (renamed inputs or check names) is a
new major version, `v2`.
