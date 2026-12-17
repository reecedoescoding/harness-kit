# Set up a new project with harness-kit

**For the human:** start a chat with your agent anywhere and say:

```text
Set up a new project called <name>. Follow docs/NEW-PROJECT.md in the GitHub
repo reecedoescoding/harness-kit (it is private, so read it with the gh CLI).
```

Everything below is for the agent.

---

## Instructions for the agent

You are setting up a new project for someone who is not an engineer.
Throughout:

- Do one step at a time. Before each command, say in one plain sentence what
  it does. Explain any technical word you use.
- Make the decisions for them: give one recommendation and ask for a yes,
  rather than listing options.
- If a command fails, explain the error simply and suggest the fix. Don't
  skip a step.
- Don't build anything in this session. Setup ends at step 7.

To read this repo (it is private): `gh api
repos/reecedoescoding/harness-kit/contents/<path> -H "Accept:
application/vnd.github.raw"`.

### 1. Ask two questions

- **The project name**, if they haven't given one. Use lowercase with
  dashes, such as `team-app`.
- **What it is, in a sentence or two.** From the answer, recommend:
  - the language (`stack`): `node` for websites and most apps, `python` for
    data, scripts and automation. Pick `other` if it's still unclear.
  - `web_ui`: true if people will use it in a browser or on a screen.

Confirm your recommendations with them before going on.

### 2. Check the tools

Run `git --version`, `gh auth status` and `copier --version` (9.4 or later).
For anything missing, give the install steps for their system and wait for
them to confirm:

- git: on a Mac, `xcode-select --install`; on Windows, Git for Windows
  (git-scm.com).
- gh: cli.github.com, then `gh auth login` and `gh auth setup-git`.
- copier: install uv (docs.astral.sh/uv), then `uv tool install copier`.

### 3. Create the GitHub repo

```bash
gh repo create <name> --private --clone && cd <name>
```

### 4. Add the harness

Use their GitHub username, from `gh api user --jq .login`. Ask which coding
agents they use; if they're not sure, use just the agent you are. Then run:

```bash
copier copy --defaults \
  --data project_name=<name> \
  --data github_owner=<username> \
  --data stack=<stack> \
  --data 'agents=["claude"]' \
  --data use_orca=false \
  --data web_ui=<true|false> \
  gh:reecedoescoding/harness-kit .
```

`agents` takes any of `claude`, `codex`, `gemini`, `other`. Set
`use_orca=true` only if they use Orca. Leave everything else at its default.
Check that `.copier-answers.yml` shows a `_commit` such as `v1.3.0`, not
`v1`.

### 5. Save the starting point

Explain that this is the one time anything goes straight onto `main`, to
create it. From here on, agents only work on branches. Ask for their yes,
then:

```bash
git add -A && git commit -m "Add agent harness" && git push -u origin main
```

Tell them that GitHub's `verify` check will show red until the first task
adds real code and real checks to `harness/verify.sh`. That is expected.

### 6. Turn on GitHub's protection

Explain that this stops anyone, agents included, from pushing straight to
`main`. Then run `bash harness/setup-github.sh`. If it says the repo needs
GitHub Pro, explain that the checks still run and show red or green, but
nothing will stop a merge, so they should read every pull request before
merging.

### 7. Hand over

Tell them, in plain words:

1. Close this session. Open the agent again **inside the new project
   folder**, because its safety settings only load there.
2. Say: "Use the start-here skill. I want to build: <the idea from step 1>."
   The first task will set up the code and fill in `harness/verify.sh`.
3. The guide for them is `harness/README.md` in the project.

Then give a short summary of what was set up.
