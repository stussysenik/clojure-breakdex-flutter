## Context

This repo currently launches a generated ClojureDart placeholder screen. The iOS runner is healthy, but the app does not implement the Breakdex product surface described in the sibling Expo project. The fastest low-risk path is to replace the runtime entrypoint with a small native Dart app while leaving the CLJD sources untouched as historical reference.

## Goals / Non-Goals

**Goals:**
- Ship a real Breakdex iOS app shell that builds and runs from this repo.
- Keep state immutable and explicit, with UI reading selectors and dispatching intents.
- Reuse Flutter SDK primitives only, so the finished app stays dependency-light and easy to verify.
- Cover the core loop: browse moves, create moves, review due cards, inspect progression, and adjust presentation settings.

**Non-Goals:**
- Persistence, sync, media capture, or Supabase integration.
- Rebuilding the CLJD generation pipeline.
- Exact visual parity with the Expo implementation.
- Complex navigation stacks or plugin-heavy platform integrations.

## Decisions

### Native Dart becomes the runtime entrypoint
The app will run from hand-authored Dart under `lib/breakdex/` and `lib/main.dart` will stop exporting generated code.

Why:
- The generated CLJD output is not the smallest reliable place to evolve product behavior.
- The current repo already verifies through Flutter tooling, so a native Dart shell is straightforward to test and ship.

Alternative considered:
- Continue editing CLJD and regenerating Dart. Rejected because the source/output layout is split and the repo goal is a finished iOS app, not CLJD toolchain work.

### App state is modeled as immutable data plus pure reducers/selectors
The domain will use immutable model objects and a single `AppState` value. State transitions will be pure functions and the imperative boundary will be a thin `ValueNotifier<AppState>` store.

Why:
- It matches the requested FRP/DOP style while staying very small.
- It keeps business logic testable without widget plumbing.

Alternative considered:
- Stateful widgets with local mutable state. Rejected because it couples presentation and logic and makes review progression harder to test.

### The first release is in-memory only
The app will ship with seeded sample moves and runtime-only edits.

Why:
- It removes persistence and migration complexity from the first finished iOS version.
- It keeps the vertical slice minimal while still exercising the full product loop.

Alternative considered:
- Add shared preferences or local storage now. Rejected because it expands scope without changing the core architecture.

### The shell uses a bottom navigation layout with lightweight detail routes
The app will present Arsenal, Drill, Flow, Stats, and Settings from a single shell, and move detail/create flows will use standard Flutter pages or sheets.

Why:
- It mirrors the Expo product shape closely enough for continuity.
- It keeps navigation explicit and iOS-friendly without requiring nested routers.

Alternative considered:
- Recreate the Expo file-router structure. Rejected because it adds framework complexity without user benefit in Flutter.

## Risks / Trade-offs

- In-memory state resets on app restart -> Mitigation: keep the state API clean so persistence can wrap the same reducers later.
- Native Dart diverges from the CLJD reference -> Mitigation: leave CLJD sources untouched and isolate the new runtime under `lib/breakdex/`.
- Minimal review logic is simpler than the Expo store -> Mitigation: keep rating transitions pure and easy to replace with a richer scheduler later.
- A five-tab shell can feel broad for a small codebase -> Mitigation: keep Flow and Settings intentionally lightweight and derived from the same state.

## Migration Plan

1. Add OpenSpec artifacts for the iOS completion change.
2. Replace the placeholder runtime with the native Dart shell and domain modules.
3. Update tests to assert the new app surface.
4. Verify with `./repro.sh` and `flutter build ios --simulator --no-codesign`.
5. Keep CLJD files in place but unused by the active runtime.

## Open Questions

- None for this minimal release. Persistence, sync, and media remain intentionally deferred.
