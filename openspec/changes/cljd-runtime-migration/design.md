## Context

The repo currently has a working Flutter product shell, persisted immutable runtime state, and a restored CLJD app entrypoint. The problem is architectural ownership: the domain, store, selectors, codecs, and theme logic still live in handwritten Dart, so the user cannot evolve the core product through CLJD without immediately crossing back into Dart source.

This milestone focuses on the first real ownership transfer. It does not try to rewrite every widget in one pass. Instead, it moves the runtime core into CLJD while keeping the existing Flutter shell stable and the generated Dart output as an implementation artifact.

## Goals / Non-Goals

**Goals:**
- Make CLJD the authored source for Breakdex runtime logic.
- Preserve current behavior, including persisted snapshot compatibility and appearance-system behavior.
- Keep the Flutter shell working during the migration by consuming generated CLJD APIs through thin adapters.
- Create a safe path for later screen-by-screen CLJD UI migration.

**Non-Goals:**
- Rewrite every screen in CLJD during this change.
- Remove all Dart files immediately.
- Change the product scope or redesign the interface.
- Introduce new state libraries or a second runtime architecture.

## Decisions

### Runtime logic moves before widget composition
The first ownership transfer will port domain/state, reducers, selectors, codecs, store intents, and theme decisions before large widget rewrites.

Why:
- It captures the highest-value product logic in CLJD first.
- It reduces future widget migration to calling CLJD-owned APIs instead of also translating business rules.

Alternative considered:
- Rewrite screens first. Rejected because it would still leave the product model in Dart and force UI work to carry business-logic migration at the same time.

### Dart remains as a thin interoperability shell
During this milestone, Dart will continue to host persistence adapters and Flutter/package seams, but product business logic should leave handwritten Dart modules as CLJD replacements land.

Why:
- Flutter interop is already stable in Dart.
- It keeps the migration incremental and testable instead of requiring a full platform rewrite.

Alternative considered:
- Eliminate Dart immediately. Rejected because it would turn a controlled migration into a wholesale rewrite with weaker checkpoints.

### Compatibility stays explicit at the codec boundary
The CLJD port must preserve the current encoded snapshot shape and legacy `darkMode` migration behavior so persisted user state survives the ownership transfer.

Why:
- Snapshot breakage would regress a user-visible capability that is already complete.
- Codec compatibility is a precise seam that can be tested independently.

Alternative considered:
- Redefine the persisted shape during the port. Rejected because it adds migration risk without helping CLJD ownership.

### Validation remains compile-first and app-facing
Every slice in this change must continue to prove CLJD compilation, Flutter analyze/test, and iOS simulator build viability.

Why:
- The migration changes the build seam and runtime ownership at the same time.
- The project already has a proven smoke path, so this change should strengthen it rather than invent a new one.

Alternative considered:
- Validate only CLJD compile until the port is complete. Rejected because it would allow app-level regressions to accumulate.

## Risks / Trade-offs

- CLJD/Dart interop may become awkward for some data types or enums -> Mitigation: port pure runtime modules first and keep adapter seams explicit.
- Generated output can diverge from authored CLJD intent if compile is skipped -> Mitigation: keep `clojure -M:cljd compile` in `repro.sh`.
- Runtime parity bugs could appear while moving reducers/codecs -> Mitigation: preserve current tests and add targeted compatibility tests as modules move.
- Some handwritten Dart files will temporarily coexist with CLJD equivalents -> Mitigation: remove or thin them as soon as each CLJD module becomes the app’s active source.

## Migration Plan

1. Map the current Dart runtime API surface to target CLJD modules.
2. Port domain models, reducers, selectors, and snapshot codecs into CLJD.
3. Port store intents and theme logic into CLJD and expose generated APIs to the shell.
4. Update the Flutter shell and adapters to consume CLJD-owned runtime modules.
5. Remove duplicated product logic from handwritten Dart.
6. Re-verify the full app path and close the milestone tasks.

## Open Questions

- Whether any remaining Flutter widget helpers should move into CLJD during this milestone or wait for dedicated screen-migration changes.
