# Skills

Skills are short playbooks an agent loads when a task needs them. This
folder is the one copy every agent reads (Codex, Gemini, Cursor and
Antigravity read `.agents/skills/`; Claude Code reads it through the
`.claude/skills` link).

These come from harness-kit, which pins each one to a reviewed upstream
version. Do not edit them here: `copier update` replaces this folder.
Add a project-only skill in a new folder with a name of its own.

To use one, ask your agent by name, for example: "use the grill-me skill".

| Skill | What it is for | Source |
| --- | --- | --- |
| `grill-me` | Before building: the agent interviews you until the idea is clear. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/4cf254eb8ad1/skills/productivity/grill-me) |
| `grilling` | The interview method grill-me uses. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/4cf254eb8ad1/skills/productivity/grilling) |
| `writing-plans` | Turns an agreed idea into a step-by-step plan in docs/plans/ before any code. | [obra/superpowers](https://github.com/obra/superpowers/tree/522986dabe61/skills/writing-plans) (adapted, see kit patch) |
| `tdd` | Builds features test-first, so every change comes with proof. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/4cf254eb8ad1/skills/engineering/tdd) (adapted, see kit patch) |
| `diagnosing-bugs` | Fixes bugs by reproducing them first, instead of guessing. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/4cf254eb8ad1/skills/engineering/diagnosing-bugs) |
| `verification-before-completion` | No 'done' without running the checks and showing the output. | [obra/superpowers](https://github.com/obra/superpowers/tree/522986dabe61/skills/verification-before-completion) |
| `handoff` | Writes notes so a fresh agent session can carry on the work. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/4cf254eb8ad1/skills/productivity/handoff) |
| `teach` | Teaches you a topic over several sessions. Run it in a separate learning folder, not in a project. | [mattpocock/skills](https://github.com/mattpocock/skills/tree/4cf254eb8ad1/skills/productivity/teach) |

## Credits

- **mattpocock/skills**: MIT, Copyright (c) 2026 Matt Pocock. Full text in `LICENSES/mattpocock.txt`.
- **obra/superpowers**: MIT, Copyright (c) 2025 Jesse Vincent. Full text in `LICENSES/superpowers.txt`.
