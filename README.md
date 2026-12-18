# harness-kit

A small, versioned agent harness you can add to any repo and keep up to date.
It works the same whichever coding agent or model does the work (Claude Code,
Codex, Gemini or Antigravity, Cursor) and whether or not you run them in Orca.

The idea in one line: **Markdown guides agents; code stops them.** The kit
gives each repo one short `AGENTS.md`, one verify command, and checks that run
outside every agent: required CI, branch protection, CODEOWNERS, secret
scanning and agent permission files.

It also ships a small set of reviewed **starter skills** (playbooks agents
load when a task needs them), a plain-English guide for the human, and a pull
request template that asks for evidence.

**New here?** To start a project, open a chat with your coding agent and say:

> Set up a new project called <name> by following
> https://github.com/reecedoescoding/harness-kit/blob/main/docs/NEW-PROJECT.md

The agent does the rest and explains each step. The plain-English guide is
[docs/GETTING-STARTED.md](docs/GETTING-STARTED.md).

The controls are **T0**: one agent plus a harness. Agent reviewers, parallel
readers and orchestration (T1 and up) are deliberately left out until a pilot
shows they earn their cost.

## How it works

### How the kit reaches a project

```mermaid
flowchart LR
  subgraph KIT["harness-kit (this repo)"]
    T["template/<br/>AGENTS.md, harness/verify.sh,<br/>agent permission files, PR template"]
    W["Shared CI checks<br/>verify · harness-guard · gitleaks"]
  end
  subgraph PROJ["Your project"]
    F["Harness files<br/>AGENTS.md, harness/, .claude/, .codex/<br/>.copier-answers.yml (exact kit version)"]
    H[".github/workflows/harness.yml"]
  end
  T -- "copier copy, later copier update<br/>(new rules arrive when you update)" --> F
  W -- "run on every PR: harness.yml calls them at @v1<br/>(a branch: fixes arrive automatically)" --> H
```

### The loop for every change

```mermaid
flowchart TD
  A(["You describe an idea"]) --> B["Agent asks questions<br/>(grill-me skill)"]
  B --> C["Agent writes a plan<br/>in docs/plans/"]
  C --> D{"You approve<br/>the plan?"}
  D -- "No, change it" --> C
  D -- "Yes" --> E["Agent builds on its own branch<br/>tests first, runs harness/verify.sh"]
  E --> V{"verify<br/>passes?"}
  V -- "No, try a fix" --> E
  V -- "Same failure twice" --> G(["Agent stops and reports<br/>BLOCKED or OUT OF BUDGET"])
  V -- "Yes" --> P["Agent opens a pull request<br/>Status: DONE, with verify output"]
  P --> CI["CI runs three checks<br/>verify · harness-guard · gitleaks"]
  CI --> J{"Protected file<br/>changed?"}
  J -- "Yes" --> K["You add the harness-change label,<br/>only if you meant it"]
  J -- "No" --> L["You review the evidence"]
  K --> L
  L --> M(["You merge, or type merge<br/>and the agent does it"])
```

## What you get

The kit has two halves:

| Half | What it is | How a repo gets updates |
| --- | --- | --- |
| Copier template (`template/`) | Files that live in each repo | `copier update` re-applies the new kit version and keeps your local edits |
| Reusable workflows (`.github/workflows/`) | The CI checks, identical everywhere | Each repo calls them at `@v1`, a branch; moving it forward ships fixes |

Files added to a repo:

| File | Owner | Purpose |
| --- | --- | --- |
| `AGENTS.md` | Kit, with a project section | The one source of truth for every agent, under 150 lines |
| `CLAUDE.md`, `GEMINI.md` | Kit | One-line pointers to `AGENTS.md` (only for the agents you pick) |
| `harness/verify.sh` | **Project** | The single "is it done?" command. Agents, you and CI all run it. Copier never overwrites it |
| `REVIEW.md` | **Project** | What a serious bug means here, for every reviewer, agent or human. Copier never overwrites it |
| `harness/stop-check.sh` | Kit | Runs verify when an agent says it is finished; any agent's stop hook can call it |
| `harness/README.md` | Kit | Plain-English guide for the human: the loop for any change |
| `.agents/skills/` | Kit | Starter skills, one copy for every agent (optional) |
| `.claude/skills` | Kit | Link to `.agents/skills` so Claude Code sees the same copy |
| `.github/pull_request_template.md` | Kit | Asks for evidence and flags protected-file changes |
| `harness/lint.sh` | Kit | Checks the harness is intact (sizes, pointers, owners, config) |
| `harness/setup-github.sh` | Kit | One-off: branch protection, label, secret scanning |
| `harness/policy/protected-paths.txt` | Kit | Paths that need human sign-off |
| `harness/policy/commands.md` | Kit | The deny and ask command lists, for agents without a generated file |
| `.github/CODEOWNERS` | Kit | Owner review on protected paths |
| `.github/workflows/harness.yml` | Kit | Calls the three reusable checks |
| `.claude/settings.json` | Kit | Claude Code deny and ask rules, and the Stop hook |
| `.claude/hooks/on-stop.sh` | Kit | Claude Code Stop hook: calls `harness/stop-check.sh` in cloud sessions |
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

## Starter skills

Skills are short playbooks in a standard format that Claude Code, Codex,
Gemini, Cursor and Antigravity all read. The kit ships thirteen, plus two
for web projects, picked from
[mattpocock/skills](https://github.com/mattpocock/skills),
[obra/superpowers](https://github.com/obra/superpowers) (both MIT) and
[anthropics/skills](https://github.com/anthropics/skills) (Apache-2.0), plus
one of its own. The reasons for each pick are in
[docs/research/2026-12-ai-engineers.md](docs/research/2026-12-ai-engineers.md).

| Skill | Use it when |
| --- | --- |
| `start-here` (kit's own) | Every task: the agent picks the right skill below, so you don't have to |
| `grill-me` (+ `grilling`) | You have an idea and want the agent to question you until it is clear |
| `writing-plans` | Turning an agreed idea into a step-by-step plan in `docs/plans/` |
| `tdd` | Building: write a failing test, then the code that passes it |
| `diagnosing-bugs` | Something is broken: reproduce it first, then fix |
| `verification-before-completion` | Before any "done": run the checks and show the output |
| `code-review` | Before a pull request: fresh agents check the change against the plan |
| `wizard` | Steps only a human can do: the agent writes a script that walks you through them |
| `handoff` | A session is long or muddled: write notes for a fresh one |
| `teach` | You want to learn a topic (run it in a separate learning folder) |
| `wait-what` | You seem lost: the agent explains its last answer again, simply |
| `retro` | After a bumpy session: the agent suggests harness fixes for you to approve |
| `frontend-design`, `webapp-testing` | Web projects only (`web_ui`): better design, and checking it in a real browser |

The agent starts every skill by itself when it fits; you can also type
`/wait-what` or `/retro` to start those two.

How they are kept safe and current:

- Each skill is **pinned** to one upstream commit in `skills/sources.toml` and
  was read before it went in. They never update themselves.
- Local changes are **patches** in `skills/patches/` (for example,
  `writing-plans` saves to `docs/plans/` and no longer calls superpowers
  skills the kit does not ship).
- `kit-ci` re-fetches every pin and fails if the copies were edited by hand.
- On the 1st of each month, `skills-upstream` opens an issue listing skills
  that changed upstream, with links to the diffs. Nothing changes until you
  bump a pin in a PR.

Saving tokens: `harness/verify.sh` prints one line per passing check and
full output only for a failure, because passing output fills an agent's
context for nothing. `AGENTS.md` tells agents to keep one task per session
and tick off plans, so a fresh session can resume from the plan.

Deliberately left out: superpowers' always-on bootstrap (it loads into every
session), its subagent-driven workflow (T2/T3), and Cursor's plugins, which
are mostly Cursor-only or app connectors. The "continual learning" plugin
rewrites `AGENTS.md` by itself, which the harness avoids on purpose.

## Add it to a repo

You need [Copier](https://copier.readthedocs.io) 9.4 or later (`pipx install
copier` or `uv tool install copier`), git and the `gh` CLI.

```bash
cd my-repo                       # a clean git tree
copier copy gh:reecedoescoding/harness-kit .   # newest release, recorded exactly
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

`v1` is a **branch**, not a tag, on purpose. GitHub accepts either after `@`,
but Copier versions a project by tags: a moving `v1` tag on the same commit
as `v1.2.0` gets recorded instead, and the next `copier update` then thinks
there is nothing to do. Release tags (`vX.Y.Z`) never move.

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
- **Claude Code, on your own machine**: these live in `~/.claude/settings.json`,
  not the repo. Turn on the sandbox (`/sandbox`; `sandbox.enabled` and
  `failIfUnavailable` true, `allowUnsandboxedCommands` false, and a
  `sandbox.credentials.envVars` deny entry for each token in your shell). Use
  auto mode, and tell it which repos and hosts you trust with
  `/auto-mode-setup`, keeping `"$defaults"`. Remove old allow rules you no
  longer need (`/permissions`): they skip auto mode's checks.
- **Claude Code, in the cloud**: make one environment per project with
  Limited network access, only the hosts it needs, test values as
  environment variables, and real API keys only as network secrets.

## What protects what

| Risk | Control that runs | Agent-side early warning |
| --- | --- | --- |
| Broken code merged | `verify` required check; branch protection | Rule 3 in `AGENTS.md` |
| Push or force-push to main | Branch protection, including admins | Deny rules |
| Agent edits CI or the harness to get green | `harness-guard` check, CODEOWNERS | Deny rules on the files that decide what passes; ask rules on other protected paths |
| Agent says "done" while checks fail | `verify` required check | Stop check sends it back (Claude Code, cloud sessions) |
| Agent throws away uncommitted work | | Deny rules (`git reset --hard`, `git checkout --`, `git restore`, `git clean`, `git stash drop`) |
| Secrets committed | gitleaks check; GitHub push protection | Deny reads of `.env*` and keys |
| Destructive commands | Sandbox (agent setting); server-side protection | Deny and ask rules |
| Instruction file bloat | `harness/lint.sh` caps always-loaded lines at 150 | |

Known limits, stated plainly:

- If agents run with your own GitHub token, they can add the `harness-change`
  label themselves. The guard makes a harness change visible; it is not a
  lock. Requiring code owner review would be one, but GitHub won't let you
  approve your own PR, so `setup-github.sh` only requires it when you pass
  `--require-review`. Use that once agents open PRs from a separate bot
  account. Until then the agents are told never to add the label, and
  `gh label` and `gh pr edit` need a human yes, but an agent could still pass
  `--label` when it creates a PR.
- Merging: agents merge only when you type "merge" for that PR, and
  `gh pr merge` needs a permission yes. Branch protection (including admins)
  still refuses a merge while a required check is red. With your token an
  agent could merge without being asked; only `--require-review` with a
  separate bot account stops that.
- Agent permission files (`.claude/`, `.codex/`) only load when the agent is
  started inside the repo's folder. Started elsewhere, it gets none of the
  deny or ask rules.
- `.claude/skills` is a symlink. On Windows, turn on git symlinks
  (`git config --global core.symlinks true`, with Developer Mode on) or
  Claude Code will not see the skills; other agents read `.agents/skills`
  directly and are unaffected.
- Agent deny rules match command prefixes, so `git push origin main --force`
  slips past `git push --force`. Branch protection still blocks it. The same
  goes for discarding work: `git checkout .` slips past `git checkout --`.
- The stop check is wired up for Claude Code only, and only in cloud
  sessions, because hooks run outside its sandbox. Other agents can call
  `harness/stop-check.sh` from their own hooks (exit 0 stop, 1 send back,
  3 give up). For every agent, the `verify` check on the PR is the real gate.
- Claude Code Project threads in the cloud don't load the repo's
  `.claude/settings.json`, so no deny rules or Stop hook there. `AGENTS.md`
  still loads; CI and branch protection are what enforce.
- Branch protection requires PRs to be up to date and review conversations
  to be resolved. Projects set up before 1.5.0 get this by re-running
  `bash harness/setup-github.sh`.

## Working on the kit

```bash
bash tests/render.sh                       # renders 5 answer sets and checks each
python3 scripts/vendor-skills.py --check   # skills match pins and patches
```

`kit-ci.yml` runs both on every PR, plus actionlint and shellcheck, so a
broken template never reaches a real repo.

To add a skill or take an upstream update: read the skill (all of it,
including scripts), add or bump it in `skills/sources.toml`, run
`python3 scripts/vendor-skills.py`, and open a PR. To change a skill's text,
edit a scratch copy, save the difference as `skills/patches/<name>.patch`, and
re-run the script.

Rules for changing the kit:

- Something goes in only if at least two repos use it. Project-specific
  content stays in the project, or every update becomes a merge conflict.
- Shared policy (protected paths, deny lists) lives in `copier.yml` under
  `kit_*`. These are not questions, so every `copier update` refreshes them.
- Prefer a check that runs over a new line in `AGENTS.md`.

Releasing: on `main`, rename "Unreleased" in `CHANGELOG.md` to the new
version, for example `## 1.2.1 (2026-12-17)`, and push. When `kit-ci` passes,
the `release-tag` workflow tags `v1.2.1` by itself (cloud agent sessions
cannot push tags). Once the tag is there, move the `v1` branch forward so
repos calling `@v1` get it:

```bash
git switch main && git pull
git push origin main:v1          # moves the v1 branch; never a v1 tag
```

A change that would break existing repos (renamed inputs or check names) is a
new major version, `v2`.
