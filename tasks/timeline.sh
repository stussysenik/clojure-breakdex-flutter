#!/bin/sh
cd "$(dirname "$0")/.." || exit 1

echo "# timeline"
echo
if [ -f docs/manual/session.log ]; then
  cat docs/manual/session.log
fi
echo
git log --reverse --format="commit %ci — %s" -- . 2>/dev/null
