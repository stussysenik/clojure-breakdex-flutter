## Context

The Dart app shell is now the real product, but the repo was originally seeded as a ClojureDart project. The user explicitly wants to keep contributing "via clojure," which requires more than preserving old `.cljd` files in the tree. The current CLJD source is a placeholder demo, the generated output directory in `deps.edn` is stale, and Flutter boots directly into Dart instead of compiled CLJD output.

## Goals / Non-Goals

**Goals:**
- Make the app boot through CLJD again without duplicating the stable Dart runtime.
- Keep the Breakdex design system, appearance state, persistence, and screens in one source of truth.
- Make `clojure -M:cljd compile` a first-class, verified part of the local workflow.

**Non-Goals:**
- Rewrite the entire product surface in CLJD in this slice.
- Port reducers, theme construction, or persistence out of Dart.
- Introduce new dependencies or a second app architecture.

## Decisions

### CLJD owns the entrypoint, Dart owns the runtime
`lib/main.dart` will export the generated CLJD `main`, while CLJD delegates immediately into a small Dart bridge that returns or runs the real `BreakdexBootstrap`.

Why:
- It gives the user a true Clojure-owned boot path.
- It avoids a second implementation of app state and UI.

Alternative considered:
- Re-implement the full shell in CLJD now. Rejected because it would fork the runtime right after stabilizing it.

### A thin Dart bridge keeps interop stable
A small `cljd_bridge.dart` module will expose top-level functions for CLJD to call instead of making CLJD import multiple Dart runtime files directly.

Why:
- It reduces CLJD interop surface area.
- It provides a stable seam for future CLJD-owned screens or wrappers.

Alternative considered:
- Import `app.dart` directly from CLJD and construct `BreakdexBootstrap` there. Rejected because the bridge API is clearer and easier to evolve.

### CLJD compilation becomes part of smoke verification
`repro.sh` will compile CLJD before analyze/test so entrypoint drift gets caught early.

Why:
- The user's desired contribution path is CLJD, so compilation cannot remain an optional side workflow.

Alternative considered:
- Rely on manual CLJD compilation. Rejected because drift already happened.

## Risks / Trade-offs

- Generated `lib/cljd-out/` files can drift if compilation is skipped -> Mitigation: include CLJD compile in `repro.sh`.
- CLJD entrypoint bugs can break the app before Flutter widget tests run -> Mitigation: keep the bridge thin and reuse the existing widget smoke tests.
- The runtime still primarily lives in Dart -> Mitigation: this slice focuses on restoring the CLJD contribution path first; deeper CLJD surface ownership can follow in later slices.

## Migration Plan

1. Create the OpenSpec artifacts for the CLJD bridge slice.
2. Normalize CLJD output configuration and switch `lib/main.dart` back to generated output.
3. Replace the placeholder CLJD main with a bridge to `BreakdexBootstrap`.
4. Update docs and validation to include CLJD compilation.
5. Verify with `clojure -M:cljd compile` and `./repro.sh`.

## Open Questions

- None for this slice. CLJD-owned feature modules can follow once the shared entrypoint path is stable again.
