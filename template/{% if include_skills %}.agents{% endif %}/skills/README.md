# Skills

Skills are short playbooks an agent loads when a task needs them. This
folder is the one copy every agent reads (Codex, Gemini, Cursor and
Antigravity read `.agents/skills/`; Claude Code reads it through the
`.claude/skills` link).

These come from harness-kit, which pins each one to a reviewed upstream
version. Do not edit them here: `copier update` replaces this folder.
Add a project-only skill in a new folder with a name of its own.

You don't need to remember names: `start-here` tells the agent which one
fits. You can still ask for one by name, for example: "use the grill-me
skill".

| Skill | What it is for | Source |
| --- | --- | --- |
| `start-here` | Picks the right skill for where the work is, so you never need to remember names. | harness-kit |
| `grill-me` | Before building: the agent interviews you until the idea is clear. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/productivity/grill-me) |
| `grilling` | The interview method grill-me uses. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/productivity/grilling) |
| `writing-plans` | Turns an agreed idea into a step-by-step plan in docs/plans/ before any code. | [obra/superpowers](https://github.com/obra/superpowers/tree/522986dabe61/skills/writing-plans) (adapted, see kit patch) |
| `tdd` | Builds features test-first, so every change comes with proof. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/engineering/tdd) (adapted, see kit patch) |
| `diagnosing-bugs` | Fixes bugs by reproducing them first, instead of guessing. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/engineering/diagnosing-bugs) |
| `verification-before-completion` | No 'done' without running the checks and showing the output. | [obra/superpowers](https://github.com/obra/superpowers/tree/522986dabe61/skills/verification-before-completion) |
| `handoff` | Writes notes so a fresh agent session can carry on the work. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/productivity/handoff) |
| `teach` | Teaches you a topic over several sessions. Run it in a separate learning folder, not in a project. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/productivity/teach) |
| `code-review` | Before a pull request: fresh agents check the change against the plan and good practice. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/engineering/code-review) (adapted, see kit patch) |
| `wait-what` | When an answer made no sense, the agent explains it again, simply. Runs by itself when you seem lost, or type /wait-what. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/productivity/wait-what) (adapted, see kit patch) |
| `retro` | After a bumpy session, the agent suggests harness fixes so mistakes don't repeat. You approve each one. Runs by itself, or type /retro. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/engineering/retro) (adapted, see kit patch) |
| `wizard` | Turns steps only you can do (accounts, keys, dashboards) into a script that walks you through them. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/0cf239c83ccd/skills/engineering/wizard) |

Only in projects with a web interface (Copier question `web_ui`):

| Skill | What it is for | Source |
| --- | --- | --- |
| `frontend-design` | Building screens: deliberate design choices instead of the generic AI look. | [anthropics/skills](https://github.com/anthropics/skills/tree/c82f95bc9d46/skills/frontend-design) |
| `webapp-testing` | Lets the agent open the app in a real browser and check it works. | [anthropics/skills](https://github.com/anthropics/skills/tree/c82f95bc9d46/skills/webapp-testing) |

## Credits

- **mattpocock/skills**: MIT, Copyright (c) 2026 Matt Pocock. Full text in `LICENSES/mattpocock.txt`.
- **obra/superpowers**: MIT, Copyright (c) 2025 Jesse Vincent. Full text in `LICENSES/superpowers.txt`.
- **anthropics/skills**: Apache-2.0, Copyright 2026 Anthropic, PBC. Full text in `LICENSES/anthropic.txt`.
