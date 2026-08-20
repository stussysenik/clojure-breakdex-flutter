## Why

The CLJD migration is complete: shell, screens, runtime, codecs, and theme are
authored in ClojureDart, and Dart survives only as adapter seams. What is missing
is closure: automation still covers only the shell smoke, and the two seam
verdicts the migration deliberately deferred are still open. Until a decision
lands on the disk with a date, every future session re-derives it — the exact
queue-into-questions failure the factory pattern exists to prevent.

## What Changes

- Extend Maestro coverage beyond the shell smoke into the persisted flows:
  settings round-trip, move edit/delete, and the review cycle.
- Settle the persistence seam verdict: keep `persistence.dart` as the Dart
  adapter, or tighten it behind a CLJD seam — decided, dated, recorded in
  `docs/manual/DECISIONS.md` (D3).
- Settle the widget-surface verdict: keep `lib/breakdex/ui.dart` as a stable
  Dart seam, or continue shrinking it into CLJD-owned view code.
- Record both verdicts as decisions, not drift.

## Capabilities

### New Capabilities

- `maestro-product-flows`: Maestro flows that drive persisted settings, move
  edit/delete, and review-cycle behavior on the CLJD-owned runtime.

### Modified Capabilities

- `persistence-seam`: persistence behavior unchanged; the verdict about where
  the adapter boundary sits becomes a recorded decision with a date.
- `widget-surface-seam`: the reusable widget surface in `lib/breakdex/ui.dart`
  is either confirmed as a stable seam or given a tracked reduction plan.

## Impact

- Affects `.maestro/`, `tool/maestro_parity.sh`, and potentially
  `lib/breakdex/persistence.dart` and `lib/breakdex/ui.dart` — only if a verdict
  orders a change.
- Requires validation: `clojure -M:cljd compile`, `flutter analyze`,
  `flutter test`, `./repro.sh` green on every task that touches code.
- Visual flows remain owner-verified on the simulator (FlowDeck); Maestro
  proves interaction, never the face.
