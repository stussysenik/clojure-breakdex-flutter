## Objective

Close the migration: product flows proven by automation, seam verdicts written
to disk with dates. No new product features.

## Constraints

- Non-goals hold: no sibling feature port (sync, Appwrite, review engine), no
  new state-management libraries, no router changes.
- `lib/cljd-out/` stays build output; generated Dart is never hand-edited.
- A seam verdict that orders no code change is still a completed task — the
  decision is the deliverable, recorded in `docs/manual/DECISIONS.md` D3.

## Design

### Maestro product flows

The existing `.maestro/smoke.yaml` proves shell transitions. Product flows reuse
its device/bundle conventions and add state-carrying steps:

- settings: open Settings, toggle persisted appearance controls, restart the
  flow (or re-hydrate), assert the toggle held — proving persistence round-trip
  on the CLJD-owned store.
- moves: add a move (Arsenal), edit it through the move sheet, delete it with
  confirmation, assert the list reflects the change — proving
  `src/breakdex/ui/detail.cljd` + store intents on a real runtime.
- review cycle: walk the drill/flow surfaces far enough to prove the review
  state transitions dispatch and render.

Each flow ends with deterministic fixture data so screenshots stay comparable
with `tool/maestro_parity.sh` when parity runs again.

### Seam verdicts

Both verdicts read the same evidence: the current adapter surface
(`lib/breakdex/persistence.dart`, `lib/breakdex/ui.dart`), the cost of the CLJD
interop wrappers, and the shape of the next product work. The teacher session
that writes the verdict cites READINGS entries (sibling state architecture,
CLJD interop seam evidence) or records the gap honestly.

## Open Questions

- Q1: does the review-cycle flow need the review engine the sibling owns, or is
  the local review state machine enough for a flow? (affects flow breadth, not
  the change's shape)
