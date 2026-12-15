# Changelog

## 1.2.0 (2026-12-15)

Fixes the weak spots found by a first end-to-end test in a sandbox repo.

- Secret scan: an extra rule catches short or simple secrets assigned to names
  like `API_KEY`, `SECRET`, `TOKEN` or `PASSWORD` (for example
  `API_KEY="test-123-fake"`), which gitleaks's own rules skip. Placeholders
  such as `"${API_KEY}"` are ignored. A repo's own `.gitleaks.toml` still wins.
- Secret scan and guard: findings now show as warnings (errors in enforce mode)
  on the PR's changed files, plus a summary on the check page, so warn mode no
  longer hides them behind a green tick. Secret values are never printed.
- Self-test: fails if a reusable workflow asks for more permissions than a
  project's `harness.yml` grants (the 1.0.1 startup failure).
- `harness-change` label: agents are told never to add it, and `gh label` and
  `gh pr edit` now need a human yes. README states what is still open.
- Guides: the first push to `main` is the human's, once; `copier copy` pins
  `--vcs-ref v1`; start agents inside the project folder; plain words on what
  is unprotected without GitHub Pro, also in `setup-github.sh`.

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
