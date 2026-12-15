# Changelog

## 1.1.0 (2026-12-15)

- `AGENTS.md`: every task ends with one status, DONE (verify passes, with
  evidence), BLOCKED (say what is needed from a human) or OUT OF BUDGET (say
  what is left). Running out of time is never DONE. New rule 8.
- `AGENTS.md`: if verify or CI fails the same way twice in a row, stop, don't
  retry, and report the error and what was tried. New rule 9.
- PR template: a Status section at the top for that one status.

## 1.0.1 (2026-12-15)

- Fix: the guard workflow asked for `pull-requests: read`, more than the
  project's `harness.yml` grants (`contents: read`), so GitHub refused to
  start every harness run ("startup failure"). Guard only reads labels from
  the event payload, so the extra permission is dropped.

## 1.0.0 (2026-12-15)

First version: T0 controls only.

- Copier template: `AGENTS.md` with pointer files, `harness/verify.sh`,
  `harness/lint.sh`, `harness/setup-github.sh`, protected-path and command
  policy, CODEOWNERS, Claude Code and Codex permission files, optional Orca
  files.
- Reusable workflows: `verify.yml`, `guard.yml`, `secret-scan.yml`, with warn
  and enforce modes.
- Kit self-test (`tests/render.sh`, `kit-ci.yml`).
- Starter skills (optional): grill-me, grilling, writing-plans, tdd,
  diagnosing-bugs, verification-before-completion, handoff and teach, pinned
  from mattpocock/skills and obra/superpowers, with patches, licences and a
  monthly upstream-change report (`skills-upstream.yml`).
- Plain-English guides: `docs/GETTING-STARTED.md` and `harness/README.md` in
  each project. PR template with an evidence section.
