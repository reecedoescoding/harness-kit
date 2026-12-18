# Getting started: a new project with the harness

This guide is for starting a brand-new project from nothing, with no coding
experience needed. Each step says what to type. If a step fails, paste the
error to your coding agent and ask what it means.

## One-time setup on your computer

You need three tools. Install them once and you are done.

1. **git** keeps the history of your project. On a Mac, open Terminal and
   type `git --version`; if it is missing, macOS offers to install it.
   On Windows, install "Git for Windows" from git-scm.com.
2. **GitHub CLI (`gh`)** lets the terminal talk to GitHub. Install it from
   cli.github.com, then run `gh auth login` and follow the prompts, then `gh auth setup-git`
   so git can reach your private repos.
3. **Copier** stamps the harness into a project. Install `uv` from
   docs.astral.sh/uv, then run `uv tool install copier`.

## Start a new project

**The easy way:** open a chat with your coding agent, anywhere, and say:

```text
Set up a new project called my-app by following
https://github.com/reecedoescoding/harness-kit/blob/main/docs/NEW-PROJECT.md
```

The agent checks your tools, creates the repo, adds the harness, and
explains each step before it runs it. The rest of this section is the same
thing by hand, if you'd rather.

Replace `my-app` with your project's name.

```bash
gh repo create my-app --private --clone      # a new, empty GitHub repo
cd my-app
copier copy gh:reecedoescoding/harness-kit .  # answer the questions
```

Copier takes the newest kit release and writes its exact version (such as
`v1.2.1`) into `.copier-answers.yml`, so `copier update` later knows where you
started. To choose an older release, add `--vcs-ref v1.2.0` with an exact
version. Never use plain `v1` there: it is a branch that moves with each
release, so Copier loses track of your version.

The questions, in plain words:

| Question | If unsure, pick |
| --- | --- |
| Project name | The suggested name |
| GitHub owner | Your GitHub username |
| Main branch | `main` |
| Main language | Ask your agent what the project should be built in first; "Other" is fine for now |
| Install command | Leave the suggestion |
| Agents | The ones you actually use |
| Orca files | Yes, if you use Orca |
| Starter skills | Yes |
| Website or app screens | Yes if people will use it in a browser or on a screen |
| Checks mode | `warn` |
| Extra protected paths / banned commands | `[]` |
| Kit repo and version | Leave the suggestions |

Then save the starting point. Type these yourself, not through an agent:
this is the one time anything goes straight onto `main`, to create it. From
here on, agents work on branches and never push to `main` (rule 1 in
`AGENTS.md`).

```bash
git add -A
git commit -m "Add agent harness"
git push
bash harness/setup-github.sh
```

The last command switches on GitHub's protection for your main branch. On a
private repo this needs GitHub Pro; without it, the checks still run and show
red or green, but GitHub won't stop a merge, or a push straight to `main`.
Then the agents' own rules are the only guard, so read every pull request
before you merge it.

## Your first task

Open the project in Orca (or your agent of choice) and say:

> Use the start-here skill. I want to build: <describe your idea in a few
> sentences>.

The agent picks the right skill at each step and says which. It starts by
asking you questions, then writes a plan. Read the plan, and
then ask the agent to set up the project and fill in `harness/verify.sh` with
real checks, as its first task. From then on, follow the loop in
`harness/README.md` inside your project.

Once the project has some shape, fill in `REVIEW.md`: a few lines on what a
serious bug would mean for this project. Every reviewer, agent or human,
reads it first. Your agent can draft it if you describe what worries you.

Always start your agent inside the project's folder. Its safety settings
(the commands it must never run, the files it must ask about) only load
there; started anywhere else, it never sees them.

## Add the harness to a project you already have

Same as above, but skip `gh repo create`: open the project's folder and run
`copier copy gh:reecedoescoding/harness-kit .` there. Copier asks before it
overwrites any file that already exists. Keep the checks in `warn` mode for a
week, so nothing that already works gets blocked.

## Keep the harness up to date

Every month or so, in the project folder with no unsaved changes:

```bash
copier update
```

Run it inside your project's folder (the one with `.copier-answers.yml`).
Anywhere else, Copier fails with "Template not found".

Review what changed (your agent can explain the diff), then commit it on a
branch and open a pull request like any other change.
