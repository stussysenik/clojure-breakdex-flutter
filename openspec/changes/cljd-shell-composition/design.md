## Context

The repo has already completed the runtime-ownership milestone: reducers, selectors, codecs, and theme decisions now live in CLJD. The missing ownership layer is the shell itself. `BreakdexBootstrap`, `MaterialApp`, tab navigation, and every screen composition still live in `lib/breakdex/app.dart`, so contributors cannot actually develop the product surface in CLJD yet.

This change shifts UI ownership in stages. It does not attempt to clone the much larger sibling `~/Desktop/breakdex-flutter` app. The target is this repo’s current shipped feature set and shell behavior.

## Goals / Non-Goals

**Goals:**
- Make the active app root and shell composition authored from CLJD.
- Preserve current repo behavior and widget-test expectations while UI ownership moves.
- Keep Dart limited to explicit seams: persistence/package adapters and any temporarily unported leaf widgets.
- Create a clean base for future CLJD-first feature work under `src/`.

**Non-Goals:**
- Port every screen from the larger sibling source app into this repo.
- Remove every Dart file immediately.
- Redesign the current repo UI.
- Replace stable Flutter/package seams that already work unless CLJD ownership clearly benefits from it.

## Decisions

### Port the app root before every leaf screen
The first shell slice moves `MaterialApp`, loading root selection, `BreakdexScope` wrapping, and bottom-nav composition into CLJD before every detail widget is rewritten.

Why:
- It makes `src/` the actual UI entrypoint for development now.
- It reduces the remaining work to screen-by-screen CLJD composition rather than another top-level ownership transfer later.

Alternative considered:
- Rewrite every screen in one pass. Rejected because it is too large for a safe migration slice and would blur shell-ownership issues with many leaf-widget changes at once.

### Keep temporary Dart seam widgets explicit
Where CLJD still needs an existing Dart widget during the migration, expose it through small public wrappers instead of keeping private, ad hoc coupling.

Why:
- It keeps the seam inspectable and intentionally temporary.
- It avoids duplicating stable widget behavior while CLJD takes over the root.

Alternative considered:
- Duplicate the whole Dart screen tree in CLJD immediately. Rejected for the first slice because it adds unnecessary parity risk.

### Validation stays app-facing
Every shell slice must continue to pass CLJD compile, repo smoke validation, and concrete export builds.

Why:
- The user explicitly wants this repo to become the real CLJD development base, which means the generated shell path must stay build-safe for both simulator and web export.

Alternative considered:
- Validate only CLJD compile for shell moves. Rejected because export/build faults are exactly what this migration must avoid.

## Risks / Trade-offs

- CLJD widget composition may expose interop friction around callbacks or widget constructors -> Mitigation: introduce small public Dart seam wrappers where needed and keep them narrow.
- Shell ownership may move while too much leaf UI remains in Dart -> Mitigation: track the remaining screen ports explicitly in tasks instead of pretending the migration is finished.
- Generated shell output may drift if CLJD compile is skipped -> Mitigation: keep compile at the front of repo validation and use the generated shell from Dart only through compiled output.

## Migration Plan

1. Add a new CLJD-authored shell namespace for the app root and navigation shell.
2. Delegate `BreakdexBootstrap` root composition to generated CLJD output through a thin Dart seam.
3. Expose the minimum public Dart wrappers CLJD needs to reuse existing widgets and actions during the transition.
4. Port remaining screen composition from `lib/breakdex/app.dart` into CLJD in small slices.
5. Remove or thin superseded Dart shell code as each CLJD screen becomes the active source.
6. Re-verify compile, analyze, tests, simulator build, and web export after each slice.

## Open Questions

- Whether persistence/store adapters should remain Dart-owned after the full screen migration, or move behind a tighter CLJD seam once the shell itself is fully authored from `src/`.
