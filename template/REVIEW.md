# Review instructions

For anyone reviewing a change here, agent or human: the `code-review` skill,
Claude's Code Review and any other reviewer read this first. Owned by this
repo: harness-kit created it once and `copier update` never touches it. Keep
it short, and fill in the brackets.

Failure in this repo means [the worst thing a bug can cause here, such as
"someone sees another user's data" or "a customer is charged twice"]. A
finding that could cause that is always Important.

- A claim about behaviour needs a file and a line as evidence.
- If a bug is part of a pattern, say so, so every case gets fixed.
- When [this part] changes, check [what broke there last time].
- Skip lockfiles, generated code, and anything CI already checks.
- Style and naming are a Nit. Report five at most: each one becomes a fix,
  another commit and another review round.
- On a second review of the same pull request, look only at what changed
  since the first.
