#!/bin/sh
# status.sh — the derived board.
#
# Derived, never stored: active change, next unticked task, gate state, queue.
# Reads tasks/state.json + openspec + git. When it disagrees with an assumption,
# the board wins.
cd "$(dirname "$0")" || exit 1
F="tasks/state.json"
[ ! -f "$F" ] && echo "no state — run the factory install" && exit 1

echo "== BOARD =="
echo "active change:  $(jq -r '.change' "$F")  (wave $(jq -r '.wave' "$F"))"
C=$(jq -r '.change' "$F")
if [ -f "openspec/changes/$C/tasks.md" ]; then
  DONE=$(grep -c '^- \[x\]' "openspec/changes/$C/tasks.md" || true)
  OPEN=$(grep -c '^- \[ \]' "openspec/changes/$C/tasks.md" || true)
  echo "tasks:          $DONE done, $OPEN open"
  awk '/^- \[ \]/ {print "  next: " $0; exit}' "openspec/changes/$C/tasks.md"
fi

echo
echo "== GATES =="
jq -r '.gates | to_entries[] | "  \(.key): \(.value)"' "$F"

echo
echo "== QUEUE =="
jq -r 'if (.next | length) > 0 then .next[] | "  next: \(.)" else "  next: (empty)" end' "$F"
echo "  parked sittings:"
jq -r '.parked | to_entries[] | "  \(.key): \(.value | length) open"' "$F"

echo
echo "== GIT =="
if git rev-parse --git-dir >/dev/null 2>&1; then
  BR=$(git branch --show-current 2>/dev/null || echo "(detached)")
  echo "  branch: $BR — $(git log --oneline -1 2>/dev/null)"
else
  echo "  not a git work tree"
fi
