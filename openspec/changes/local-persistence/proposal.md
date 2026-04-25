## Why

The current iOS runtime resets to seeded sample data every time the app restarts. That makes the app demonstrable but not yet usable as a real personal training log, so local persistence is the next smallest product step.

## What Changes

- Add local on-device persistence for the Breakdex app state.
- Hydrate the runtime from saved state on launch and fall back to seeded sample data when no snapshot exists.
- Persist move creation, level changes, review ratings, and theme changes without changing the pure reducer model.
- Add a reset action so users can clear local data and restore the seeded library.

## Capabilities

### New Capabilities
- `local-persistence`: Save and restore the Breakdex runtime state on device while preserving the immutable state architecture.

### Modified Capabilities

None.

## Impact

- Affects `lib/breakdex/` domain, store, and app bootstrap/runtime files.
- Adds a local storage dependency for Flutter.
- Expands tests to cover state serialization, hydration, and reset behavior.
- Updates docs and session logs to reflect the persisted runtime.
