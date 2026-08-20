#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
F="tasks/state.json"
[ ! -f "$F" ] && echo "no tasks/state.json — run the factory install first" && exit 1

B=$(jq -r '.blocked // false' "$F")
if [ "$B" = "true" ]; then
  echo "BLOCKED — $(jq -r '.blocked_reason' "$F")"
  exit 1
fi

C=$(jq -r '.change // "none"' "$F")
W=$(jq -r '.wave // 1' "$F")
N=$(jq -r '.task // "none"' "$F")

echo "WAVE $W — active change: $C"
if [ -f "openspec/changes/$C/tasks.md" ]; then
  NEXT=$(awk '/^- \[ \]/ {print; exit}' "openspec/changes/$C/tasks.md" | sed 's/^[- ]*//')
  [ -z "$NEXT" ] && NEXT="no unticked tasks — review gates, archive, or promote next change"
else
  NEXT="openspec/changes/$C/tasks.md missing"
fi
echo "NEXT: $NEXT"
echo "STATE: $N"
