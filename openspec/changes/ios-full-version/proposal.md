## Why

The current Flutter app boots and builds for iOS, but it is still a placeholder welcome screen and does not expose the actual Breakdex product flow. We need a minimal, finished iOS-first version that preserves the Breakdex shape from the Expo app while keeping the implementation small, testable, and based on immutable state transitions.

## What Changes

- Replace the placeholder entrypoint with a native Dart Breakdex app shell.
- Add immutable move, review, and settings state with pure reducers and selectors.
- Add an Arsenal surface for browsing, searching, creating, and updating moves.
- Add a Drill surface for due-card review with simple rating-based progression.
- Add Flow, Stats, and Settings surfaces so the iOS app presents a complete product loop.
- Keep the implementation in-memory and dependency-light to minimize code and platform risk.

## Capabilities

### New Capabilities
- `ios-shell`: Present Breakdex as a tabbed iOS-ready Flutter app with theme-aware navigation and stable in-memory state.
- `move-arsenal`: Let dancers browse, search, create, inspect, and advance moves from a single immutable collection.
- `review-drill`: Let dancers review due moves, rate each card, and update move progression through pure state transitions.

### Modified Capabilities

None.

## Impact

- Affects `lib/main.dart` and new native Dart files under `lib/breakdex/`.
- Replaces the generated-Dart entrypoint as the running app path while leaving CLJD sources in place as reference material.
- Updates widget tests to validate the new product shell instead of the placeholder screen.
