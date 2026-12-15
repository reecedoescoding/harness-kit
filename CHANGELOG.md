# Changelog

## 1.0.0 (unreleased)

First version: T0 controls only.

- Copier template: `AGENTS.md` with pointer files, `harness/verify.sh`,
  `harness/lint.sh`, `harness/setup-github.sh`, protected-path and command
  policy, CODEOWNERS, Claude Code and Codex permission files, optional Orca
  files.
- Reusable workflows: `verify.yml`, `guard.yml`, `secret-scan.yml`, with warn
  and enforce modes.
- Kit self-test (`tests/render.sh`, `kit-ci.yml`).
