#!/usr/bin/env bash
# verify.sh — the cumulative binary-truth gate.
#
# Usage: ./verify.sh [--quick]
#   --quick skips tests for the edit loop; a done-claim requires the full run.
#
# This gate proves EXACTLY the listed layers, nothing more: specs parse, CLJD
# compiles, generated Dart analyzes, tests pass, smoke path holds. Device
# runtime, visual parity, and the face stay owner-verified.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
QUICK=false
[ "${1:-}" = "--quick" ] && QUICK=true

fail=0
step() { printf '\n== %s ==\n' "$1"; }

step "1/5 openspec validate --changes --strict"
openspec validate --changes --strict || fail=1

step "2/5 clojure -M:cljd compile"
clojure -M:cljd compile || fail=1

step "3/5 flutter analyze"
flutter analyze || fail=1

step "4/5 flutter test"
if [ "$QUICK" = true ]; then
  echo "skipped (--quick)"
else
  flutter test || fail=1
fi

step "5/5 ./repro.sh"
./repro.sh || fail=1

echo
if [ "$fail" = "0" ]; then
  echo "ALL GATES PASSED"
  echo "NOT PROVEN: device runtime, visual parity, the face — owner-verified."
  exit 0
else
  echo "GATE FAILED — see the failing step above."
  exit 1
fi
