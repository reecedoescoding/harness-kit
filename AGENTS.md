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

## Shipping a kit change

When the human says "ship" (or "ship it", "release it"), they approve every
step below for the changes on the current branch. Do them in order, without
asking again, and stop at the first failure:

1. Open a pull request into `main` (if none is open) and wait for `kit-ci`.
   `main` has no branch protection, so check the result yourself: merge only
   when every check is green. Squash-merge it.
2. Release: in `CHANGELOG.md`, rename "Unreleased" to the new version and
   today's date (patch for fixes, minor for anything new). A change that
   breaks existing projects (renamed inputs or check names) is `v2`: stop
   and ask. Commit to `main` and push. The `release-tag` workflow tags
   `vX.Y.Z` once `kit-ci` passes: wait for the tag, then
   `git push origin main:v1`. Never move or delete an existing tag.
3. Update projects: find repos with a `.copier-answers.yml` that points at
   this kit (`gh api -X GET search/code -f q='harness-kit
   filename:.copier-answers.yml'`). In each, on a new branch, run
   `copier update --defaults`, keep the project's own edits when there is a
   conflict, run `bash harness/verify.sh` and `bash harness/lint.sh`, and
   open a pull request. Merge it when its checks are green; if they are not,
   leave it open and say why.
4. Report one line per repo: merged, left open (and why), or skipped.

Never use `--admin`, force-push, or skip a failing check to finish.
