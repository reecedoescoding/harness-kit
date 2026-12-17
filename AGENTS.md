# harness-kit: agent guide

This repo is harness-kit, a template that adds an agent harness to other
projects.

- **Asked to set up a new project?** Follow `docs/NEW-PROJECT.md`. Don't
  change this repo, and don't run anything from it: the project is made
  elsewhere with `copier copy gh:reecedoescoding/harness-kit`.
- **Asked to add the harness to an existing project?** Follow
  `docs/NEW-PROJECT.md` from step 2, in that project's folder: skip step 3,
  and in step 5 commit on a branch and open a pull request instead of
  pushing to `main`. Copier asks before overwriting a file; keep the
  project's version unless the human says otherwise.
- **Working on the kit itself?** Read "Working on the kit" in `README.md`.
  Before a pull request, run `bash tests/render.sh` and
  `python3 scripts/vendor-skills.py --check`.
