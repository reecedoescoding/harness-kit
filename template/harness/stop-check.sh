#!/usr/bin/env bash
# Run when an agent says it is finished (harness-kit; updated by copier).
# Works with any agent that can run a command before it stops: that agent's
# hook calls this script and maps the exit code to its own convention.
#
#   0  verify passes: the agent may stop
#   1  verify fails: send the agent back (the reason is on stderr)
#   3  verify failed twice in a row: let the agent stop and report BLOCKED
#
# Two tries matches AGENTS.md rule 9 ("the same failure twice: stop"), and
# keeps a check that can never pass from holding a session for hours. CI runs
# the same verify.sh on the pull request, so nothing is lost if this gives up.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

# One counter per worktree, kept inside git's own folder so it is never
# committed. Outside a git repo, fall back to the temp folder.
git_dir=$(git rev-parse --absolute-git-dir 2>/dev/null || echo "${TMPDIR:-/tmp}")
tries_file="$git_dir/harness-stop-tries"
log=$(mktemp); trap 'rm -f "$log"' EXIT

if bash harness/verify.sh >"$log" 2>&1 </dev/null; then
  rm -f "$tries_file"
  exit 0
fi

echo try >>"$tries_file"
if (( $(wc -l <"$tries_file") >= 2 )); then
  rm -f "$tries_file"
  echo "harness/verify.sh failed twice in a row. Stop, report BLOCKED with the error and what you tried (AGENTS.md rule 9)." >&2
  exit 3
fi

{
  echo "harness/verify.sh failed, so the task is not done yet:"
  tail -n 80 "$log" | tail -c 8000
  echo "Fix the cause. If a check looks wrong or you can't reach something you need, don't work around it: say what is blocking you."
} >&2
exit 1
