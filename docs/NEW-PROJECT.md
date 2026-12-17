# New project setup note

Paste this into the first message of a new chat, or tell the agent
"follow docs/NEW-PROJECT.md" once it can read this repo.

```text
I'm starting a new project and I'm not an experienced engineer, so please go
step by step and explain each choice before you make it.

Project name: <name-of-project>

1. Check that git, the GitHub CLI (gh) and Copier are installed. If any are
   missing, tell me how to install them and wait for me to confirm.
2. Create an empty private GitHub repo with:
   gh repo create <name-of-project> --private --clone
   then cd into it.
3. Add the agent harness with:
   copier copy gh:reecedoescoding/harness-kit .
   Explain each question Copier asks before I answer it. If I'm unsure, use
   the suggested default. Use checks mode "warn".
4. Ask me what language I want to build in, then fill in harness/verify.sh
   with the real lint and test commands for that language.
5. Commit and push to main once, then run bash harness/setup-github.sh.
   Tell me what it does before running it.
6. Stop and ask me what I want to build. Use the grill-me skill to ask
   questions, then the writing-plans skill to write a plan. Don't build
   anything until I approve the plan.

Rules to follow for the whole project: work on branches, never push to main,
run harness/verify.sh before opening a pull request, and never merge a pull
request yourself.
```
