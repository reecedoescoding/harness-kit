#!/usr/bin/env bash
# Claude Code Stop hook (harness-kit): runs the shared harness/stop-check.sh
# and turns its result into what Claude Code expects. Exit 2 sends Claude
# back with stderr as the reason; exit 0 lets it stop.
#
# Runs in cloud sessions only: hooks run outside the sandbox, so on your own
# machine the tests could reach everything. Set HARNESS_STOP_CHECK=1 to run it
# locally anyway.
[[ ${CLAUDE_CODE_REMOTE:-} == true || ${HARNESS_STOP_CHECK:-} == 1 ]] || exit 0
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 2

bash harness/stop-check.sh
case $? in
  0) exit 0 ;;
  3) echo '{"systemMessage": "harness/verify.sh still fails after two tries; Claude was allowed to stop."}'
     exit 0 ;;
  # Say something on stdout too: with only stderr, Claude Code can mistake a
  # test's "no such file" for a missing hook script.
  *) echo "Checks failed"
     exit 2 ;;
esac
