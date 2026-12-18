#!/usr/bin/env bash
# Checks that the harness itself is intact (harness-kit; updated by copier).
# Run locally or in CI: bash harness/lint.sh
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

MAX_CONTEXT_LINES="${HARNESS_MAX_CONTEXT_LINES:-150}"
errors=0
warnings=0
err()  { echo "ERROR: $*";   errors=$((errors + 1)); }
warn() { echo "WARNING: $*"; warnings=$((warnings + 1)); }
lines() { wc -l < "$1" | tr -d ' '; }

# 1. One short source of truth, thin pointers.
if [[ ! -f AGENTS.md ]]; then
  err "AGENTS.md is missing: it is the single source of truth for agents."
else
  total=0
  for f in AGENTS.md CLAUDE.md GEMINI.md; do
    [[ -f $f ]] && total=$((total + $(lines "$f")))
  done
  if (( total > MAX_CONTEXT_LINES )); then
    err "Always-loaded instructions are $total lines (limit $MAX_CONTEXT_LINES). Move detail into docs/ or turn rules into tests."
  fi
fi
for f in CLAUDE.md GEMINI.md; do
  [[ -f $f ]] || continue
  if (( $(lines "$f") > 10 )) || ! grep -q 'AGENTS.md' "$f"; then
    err "$f should be a short pointer to AGENTS.md, not a second rulebook."
  fi
done

# 2. One verify command, configured and executable.
if [[ ! -f harness/verify.sh ]]; then
  err "harness/verify.sh is missing."
else
  [[ -x harness/verify.sh ]] || err "harness/verify.sh is not executable (git update-index --chmod=+x harness/verify.sh)."
  grep -q 'HARNESS:UNCONFIGURED' harness/verify.sh && warn "harness/verify.sh still has no real checks."
fi

[[ -f harness/stop-check.sh ]] || err "harness/stop-check.sh is missing: agents' stop hooks call it."
if [[ -f REVIEW.md ]] && grep -q '\[the worst thing a bug can cause here' REVIEW.md; then
  warn "REVIEW.md still has its placeholders: say what a serious bug means in this repo."
fi

# 3. CI wired up.
[[ -f .github/workflows/harness.yml ]] || err ".github/workflows/harness.yml is missing: nothing runs verify.sh in CI."

# 4. Every protected path has an owner.
policy=harness/policy/protected-paths.txt
if [[ ! -f $policy ]]; then
  err "$policy is missing."
elif [[ ! -f .github/CODEOWNERS ]]; then
  err ".github/CODEOWNERS is missing."
else
  while IFS= read -r p; do
    [[ -z $p || $p == \#* ]] && continue
    grep -qE "^/?${p//./\\.}[[:space:]]+@" .github/CODEOWNERS \
      || err "Protected path '$p' has no owner in .github/CODEOWNERS."
  done < "$policy"
fi

# 5. Agent permission files parse.
if [[ -f .claude/settings.json ]]; then
  python3 -c 'import json,sys; json.load(open(sys.argv[1]))' .claude/settings.json 2>/dev/null \
    || err ".claude/settings.json is not valid JSON."
fi

# 6. Skills: one copy, valid headers, linked for Claude Code.
if [[ -d .agents/skills ]]; then
  for f in .agents/skills/*/SKILL.md; do
    [[ -f $f ]] || continue
    dir=$(basename "$(dirname "$f")")
    head -1 "$f" | grep -q '^---$' || { err "$f has no frontmatter."; continue; }
    grep -qE "^name: *['\"]?${dir}['\"]? *$" "$f" || err "$f: 'name:' should be '$dir'."
    grep -qE '^description: *.+' "$f" || err "$f has no description."
  done
  if [[ -d .claude && ! -L .claude/skills ]]; then
    warn ".claude/skills should be a link to ../.agents/skills (one copy of each skill)."
  fi
fi

echo "harness lint: $errors error(s), $warnings warning(s)"
(( errors == 0 ))
