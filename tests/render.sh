#!/usr/bin/env bash
# Kit self-test: render the template with several answer sets and check each
# generated project. Run from anywhere: bash tests/render.sh
# Needs: copier, git, python3, shellcheck, actionlint.
set -euo pipefail
KIT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
fail() { echo "FAIL [$name]: $*" >&2; exit 1; }

render() {
  name=$1; shift
  local dest="$OUT/$name"
  echo "=== $name"
  copier copy --quiet --defaults --vcs-ref HEAD "$@" "$KIT" "$dest" >/dev/null
  cd "$dest"
  git init -q && git add -A && git -c user.name=t -c user.email=t@t commit -qm init

  bash harness/lint.sh || fail "harness lint"
  shellcheck --severity=warning harness/*.sh || fail "shellcheck"
  actionlint -shellcheck= .github/workflows/*.yml || fail "actionlint"
  [[ -x harness/verify.sh ]] || fail "verify.sh not executable"
  grep -q '^# Written by Copier' .copier-answers.yml || fail "answers file"
  if [[ -d .agents/skills ]]; then
    [[ -f .agents/skills/grill-me/SKILL.md && -f .agents/skills/LICENSES/mattpocock.txt ]] || fail "skills copied"
    if [[ -d .claude ]]; then
      [[ -L .claude/skills && -f .claude/skills/tdd/SKILL.md ]] || fail ".claude/skills link"
    fi
    grep -q 'docs/plans/' .agents/skills/writing-plans/SKILL.md || fail "writing-plans patch"
    for s in start-here code-review wait-what retro wizard; do
      [[ -f .agents/skills/$s/SKILL.md ]] || fail "skill $s"
    done
    grep -q 'setup-matt-pocock-skills' .agents/skills/code-review/SKILL.md && fail "code-review patch"
  fi
  [[ -f .github/pull_request_template.md && -f harness/README.md ]] || fail "PR template / guide"
  if [[ -f .claude/settings.json ]]; then
    python3 -I - <<'PY' || fail ".claude/settings.json"
import json
s = json.load(open(".claude/settings.json"))["permissions"]
assert "Bash(git push --force *)" in s["deny"], s["deny"]
assert "Read(./.env)" in s["deny"]
assert "Edit(./.github/**)" in s["ask"]
assert "Bash(gh pr edit *)" in s["ask"] and "Bash(gh label *)" in s["ask"]
assert "Bash(gh pr merge *)" in s["ask"] and "Bash(gh pr merge *)" not in s["deny"]
PY
  fi
  if [[ -f .codex/rules/harness.rules ]]; then
    # Starlark is a Python subset: load the rules with a stub prefix_rule.
    python3 -I - <<'PY' || fail ".codex/rules"
rules = []
def prefix_rule(pattern, decision="allow", justification="", match=(), not_match=()):
    assert pattern and decision in ("allow", "prompt", "forbidden")
    rules.append((pattern, decision))
exec(open(".codex/rules/harness.rules").read(), {"prefix_rule": prefix_rule})
assert (["git", "push", "--force"], "forbidden") in rules, rules
PY
  fi
  cd "$KIT"
}

# Defaults: stack other, Claude + Codex, Orca, warn mode.
render defaults
grep -q 'HARNESS:UNCONFIGURED' "$OUT/defaults/harness/verify.sh" || fail "placeholder verify"
if bash "$OUT/defaults/harness/verify.sh" 2>/dev/null; then fail "unconfigured verify.sh must fail"; fi
[[ -f $OUT/defaults/orca.yaml && -f $OUT/defaults/CLAUDE.md && ! -f $OUT/defaults/GEMINI.md ]] || fail "default files"
[[ -d $OUT/defaults/.agents/skills ]] || fail "skills on by default"
[[ ! -e $OUT/defaults/.agents/skills/frontend-design ]] || fail "web skills without web_ui"

render node-all -d stack=node -d 'agents=["claude","codex","gemini","other"]' -d checks_mode=enforce \
  -d 'extra_protected_paths=["db/migrations/"]' -d 'extra_deny_commands=["fly deploy"]' -d web_ui=true
d="$OUT/node-all"
for s in frontend-design webapp-testing; do
  [[ -f $d/.agents/skills/$s/SKILL.md ]] || fail "web skill $s"
done
grep -q '^/db/migrations/ @' "$d/.github/CODEOWNERS" || fail "extra protected path in CODEOWNERS"
grep -q '"Bash(fly deploy \*)"' "$d/.claude/settings.json" || fail "extra deny in Claude"
grep -q '"fly", "deploy"' "$d/.codex/rules/harness.rules" || fail "extra deny in Codex"
grep -q 'mode: enforce' "$d/.github/workflows/harness.yml" || fail "enforce mode"
grep -q 'npm ci' "$d/orca.yaml" || fail "orca setup"
[[ -f $d/GEMINI.md ]] || fail "GEMINI.md"

render python-minimal -d stack=python -d 'agents=["other"]' -d use_orca=false -d include_skills=false
d="$OUT/python-minimal"
[[ ! -e $d/.claude && ! -e $d/.codex && ! -e $d/CLAUDE.md && ! -e $d/orca.yaml && ! -e $d/.agents ]] || fail "optional files leaked"
grep -q 'grill-me' "$d/AGENTS.md" && fail "skills section without skills"

render go -d stack=go
# Quiet verify: one line for a pass, the full output for a failure.
# Swap in tiny checks so the helper runs without a Go toolchain.
name=quiet-verify
cd "$OUT/go"
sed -i -e '/^step /d' -e '/^printf .verify: all/d' harness/verify.sh
echo 'step pass echo noisy-pass-output' >> harness/verify.sh
out=$(bash harness/verify.sh) || fail "passing step failed"
grep -q 'noisy-pass-output' <<<"$out" && fail "passing output not hidden"
grep -q '^ok    pass' <<<"$out" || fail "no ok line"
echo 'step broken bash -c "echo why-it-broke; exit 3"' >> harness/verify.sh
out=$(bash harness/verify.sh) && fail "failing step passed"
grep -q 'why-it-broke' <<<"$out" || fail "failure output hidden"
cd "$KIT"
render rust -d stack=rust -d default_branch=trunk
grep -q 'branches: \[trunk\]' "$OUT/rust/.github/workflows/harness.yml" || fail "default branch"

echo "=== kit workflows"
actionlint .github/workflows/*.yml

# GitHub refuses to start a run ("startup failure") when a reusable workflow
# asks for a permission the calling harness.yml does not grant.
echo "=== reusable workflow permissions"
name=permissions
python3 -I - "$OUT/defaults/.github/workflows/harness.yml" \
  .github/workflows/verify.yml .github/workflows/guard.yml .github/workflows/secret-scan.yml <<'PY' \
  || fail "a reusable workflow asks for more than harness.yml grants"
import re, sys

LEVEL = {"none": 0, "read": 1, "write": 2}

def permissions(path):
    """Every scope: level pair in any `permissions:` block, at any indent."""
    found, block_indent = {}, None
    for line in open(path):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        indent = len(line) - len(line.lstrip())
        if block_indent is not None:
            if indent > block_indent:
                m = re.match(r"\s*([\w-]+):\s*(\w+)", line)
                if m:
                    scope, level = m.groups()
                    found[scope] = max(found.get(scope, 0), LEVEL[level])
                continue
            block_indent = None
        m = re.match(r"(\s*)permissions:\s*(\S*)", line)
        if m:
            if m.group(2):
                sys.exit(f"{path}: use a permissions block, not '{m.group(2)}'")
            block_indent = len(m.group(1))
    return found

caller_path, *callees = sys.argv[1:]
granted = permissions(caller_path)
bad = False
for path in callees:
    for scope, level in permissions(path).items():
        if granted.get(scope, 0) < level:
            print(f"{path} needs {scope}: {[k for k, v in LEVEL.items() if v == level][0]}, "
                  f"but harness.yml grants {granted.get(scope, 0) and 'read' or 'nothing'} for it")
            bad = True
sys.exit(1 if bad else 0)
PY
echo "All template checks passed."
