# What well-known AI engineers publish, and what the kit should take

Research done in December 2026. The question: which open-source work from
well-known AI engineers would make this kit better at holding a
non-engineer's hand, with the agent making more of the decisions?

## Where the kit stands today

The kit already uses two of the most popular sources: Matt Pocock's
`mattpocock/skills` and Jesse Vincent's `obra/superpowers`. It already
covers the loop most experts recommend: question the idea, write a plan,
build test-first, verify, then open a pull request. So the gaps are not
in the big picture. They are in the places where a non-engineer gets
stuck:

1. Knowing **which skill to use** at each moment.
2. **Judging the code**, which a non-engineer cannot do by reading it.
3. **Understanding** what the agent just said.
4. **Not losing track** of a project across many sessions.
5. **Getting better over time**: the same mistake should not happen twice.

## Who was looked at

| Person | What they publish | Main idea |
| --- | --- | --- |
| Matt Pocock | [mattpocock/skills](https://github.com/mattpocock/skills) (MIT), already in the kit | Small, sharp skills; grill the human before building |
| Jesse Vincent (obra) | [obra/superpowers](https://github.com/obra/superpowers), already in the kit | A whole method as skills: brainstorm, plan, TDD, review |
| Addy Osmani (Google) | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (MIT), 26 skills | Senior-engineer habits as skills, with a router skill |
| Anthropic | [anthropics/skills](https://github.com/anthropics/skills) | Reference skills: `frontend-design`, `webapp-testing`, `skill-creator` |
| Boris Cherny (made Claude Code) | Talks and posts | Give the agent a way to check its own work; add every mistake to `CLAUDE.md` ("compounding engineering") |
| Andrej Karpathy | Posts and talks | "Agentic engineering": you direct and check, agents type. Quality gates matter |
| Simon Willison | [simonwillison.net](https://simonwillison.net/tags/lethal-trifecta) | The "lethal trifecta": private data + untrusted content + a way to send data out = risk. Keep real credentials away from agents |
| Dex Horthy (HumanLayer) | Talks, HumanLayer repo | "Context engineering": research, then plan, then implement, keeping the agent's memory lean |
| Harper Reed | [His workflow post](https://harper.blog/2025/02/16/my-llm-codegen-workflow-atm/) | `spec.md` then a plan then a `todo.md` checklist the agent ticks off, so state survives between sessions |
| Kent Beck | [Augmented coding](https://tidyfirst.substack.com/p/augmented-coding-beyond-the-vibes) | Keep hand-coding standards: TDD, never disable a test to get green |
| Geoffrey Huntley | [The "Ralph" loop](https://ghuntley.com/ralph/) | Run an agent in a loop against specs and a plan file, fresh memory each time |
| Steve Yegge | [steveyegge/beads](https://github.com/steveyegge/beads) | An issue tracker stored in the repo, as memory for agents |
| GitHub | [github/spec-kit](https://github.com/github/spec-kit) | Spec-driven development with its own CLI and commands |

## Recommendations, best first

### Add (high value, small, fits the kit's rules)

1. **A "start here" router skill.** Both Pocock (`ask-matt`) and Osmani
   (`using-agent-skills`) ship one: the agent looks at the situation and
   picks the right skill, so you never have to remember names. Theirs
   point at their own catalogs, so the kit should write its own short one
   that only names the skills the kit ships. This is the single biggest
   hand-holding win.
2. **An agent code review before every pull request.** You can't judge
   code by reading it, so a second agent with fresh memory should. Pocock's
   `code-review` or superpowers' `requesting-code-review`. The kit left
   "agent reviewers" out on purpose (T1); this would be a skill you ask
   for, not an always-on reviewer, which keeps the cost down.
3. **`wait-what`** (Pocock): "explain that again, simply." Made for exactly
   the moment a non-engineer is lost.
4. **`retro`** (Pocock): at the end of a session, the agent *suggests*
   improvements to `AGENTS.md` and the harness. This is Boris Cherny's
   compounding-engineering idea, but a human approves each change, which
   keeps the kit's rule that nothing rewrites `AGENTS.md` by itself.
5. **`wizard`** (Pocock): turns steps only a human can do (settings,
   logins) into a guided script that asks one question at a time.
6. **A plan checklist rule** (Reed, Huntley, Yegge all land here): plans in
   `docs/plans/` end in a checkbox list the agent ticks off and commits, so
   a new session can pick up where the last stopped. A one-line change to
   the `writing-plans` patch, no new tool.
7. **A plain-English security note** (Willison): never give an agent
   production keys; use test accounts with spending limits. Belongs in
   `harness/README.md` next to the existing spending-cap advice.

### Add as options (only for some projects)

8. **`frontend-design`** (Anthropic, Apache-2.0): for projects with a
   website or app screen. Stops the generic "AI look".
9. **`webapp-testing`** (Anthropic): lets the agent open the app in a real
   browser and check it works. Boris Cherny's top tip is exactly this
   kind of self-checking. Ask in `copier.yml`: "does this project have a
   web interface?"

### Leave out (and why)

| Thing | Why not |
| --- | --- |
| `everything-claude-code`, `gstack` | Very large and always-on. Fills every session's memory; hard to audit |
| The Ralph loop | Runs unattended and spends money while you're away. Wrong default for a beginner |
| Beads | Needs a separate database tool (Dolt). The plan checklist gives most of the benefit |
| Spec Kit | Its own CLI and command set overlap the kit's grill-me → plan loop |
| Osmani's full set of 26 | Good, but overlaps what the kit has. Take ideas, not the whole set |
| Superpowers' `subagent-driven-development` | Many agents at once (T2/T3). The kit waits for proof that it earns its cost |

## What was done

Everything under "Add" and "Add as options" went into kit 1.3.0, plus a
quiet `verify.sh` that saves tokens (see `CHANGELOG.md`).

## Practical notes

- Some Pocock skills above (`wait-what`, `retro`, `wizard`, `code-review`)
  may be newer than the commit pinned in `skills/sources.toml`. Adding them
  means bumping the pin, reading the upstream diff, and checking the
  existing patches still apply.
- Check each skill's license before vendoring. Pocock and Osmani are MIT.
  Anthropic's example skills are Apache-2.0, but its document skills
  (`docx`, `pdf`, `pptx`, `xlsx`) are not open source.
- Popularity numbers in roundup articles disagree widely; treat them as
  rough.
