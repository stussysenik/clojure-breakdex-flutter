# CLJD Runtime Migration Milestone

This document is the permanent working contract for the CLJD-first rewrite of Breakdex. For this milestone, always read this file together with the active OpenSpec change before editing runtime code.

## Mission

Move Breakdex from a Dart-owned runtime with a CLJD bridge to a CLJD-owned runtime that compiles to Dart, while keeping Flutter behavior stable and the generated Dart tree as a build artifact.

## Current Milestone

**Milestone name:** CLJD runtime ownership

**Active change:** `openspec/changes/cljd-runtime-migration/`

**Milestone outcome:**
- app state, reducers, selectors, snapshot codecs, store intents, and theme logic live in active CLJD source under `src/`
- Flutter continues to run the same product shell and persistence flow
- Dart source is reduced to package/Flutter adapters and thin interop seams
- generated Dart under `lib/cljd-out/` is treated as output, not hand-edited source

## Definition Of Done

This milestone is done when all of the following are true:

- `lib/breakdex/domain.dart`, `lib/breakdex/store.dart`, and `lib/breakdex/theme.dart` no longer contain product business logic that is duplicated from CLJD
- the running app consumes CLJD-generated runtime APIs for state and theme decisions
- persisted snapshot compatibility remains intact, including migration from the legacy `darkMode` shape
- `clojure -M:cljd compile`, `./repro.sh`, and `flutter build ios --simulator --no-codesign` all pass
- the OpenSpec change `cljd-runtime-migration` is complete

## Scope

In scope for this milestone:

- immutable domain models and reducers
- selectors and snapshot codecs
- appearance/theme logic
- store intent surface
- shell integration points needed to consume CLJD-owned runtime code
- tests and validation required to keep the migration safe

Out of scope for this milestone:

- rewriting every Flutter widget in CLJD
- removing all Dart source immediately
- introducing new state-management libraries or router changes
- visual redesign beyond preserving the current Breakdex design direction

## Working Rules

- Use OpenSpec as the execution system of record. New runtime work must map to the active change tasks.
- Prefer CLJD as the authored source for product logic. Keep Dart only for Flutter/package seams that CLJD needs to call into.
- Do not hand-edit generated files under `lib/cljd-out/` unless proving compiler output during debugging.
- Keep migration slices small enough to validate with the full smoke path.
- Update `SESSION.md` and `SESSION.json` when the active change meaningfully advances.

## Execution Loop

1. Read this file and the active OpenSpec artifacts.
2. Pick the next incomplete task from `openspec/changes/cljd-runtime-migration/tasks.md`.
3. Make the smallest viable CLJD-first change.
4. Run validation:
   `clojure -M:cljd compile`
   `./repro.sh`
   `flutter build ios --simulator --no-codesign` when the entrypoint/runtime seam changed
5. Update OpenSpec task status and session logs.

## Change Queue

Completed foundation:

- `cljd-shell-bridge`: CLJD owns the app entrypoint again and boots the real Breakdex shell

Active milestone:

- `cljd-runtime-migration`: move runtime core ownership from Dart to CLJD

Likely follow-on changes after this milestone:

- screen-by-screen CLJD composition for Settings and Arsenal
- review/drill surface migration
- persistence adapter migration if the CLJD interop story justifies it
- full sibling feature port per D8 (docs/manual/DECISIONS.md): sync (Appwrite),
  review engine, drill surface, web parity — the next milestone after the seam
  verdicts; two-fold with the factory (D6) proving it can generate the full product

## Git Discipline

- The repo is already inside a git work tree; use that history instead of nesting another repo.
- Keep each migration slice isolated enough for a local commit when requested.
- Do not rewrite or discard generated/runtime work without checking the active OpenSpec task first.
