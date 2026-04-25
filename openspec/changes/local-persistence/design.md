## Context

The finished `ios-full-version` slice intentionally shipped as an in-memory runtime. The app architecture is already a good fit for persistence because state is centralized in one immutable `AppState` value and all mutations already flow through pure reducers.

## Goals / Non-Goals

**Goals:**
- Persist the full user-visible runtime state locally on device.
- Keep serialization explicit and deterministic so unit tests can validate round-trips.
- Preserve the current reducer/store split so widgets remain thin and state transitions stay pure.
- Keep boot behavior simple: load a saved snapshot if present, otherwise seed the sample library.

**Non-Goals:**
- Cloud sync, multi-device merge, or conflict resolution.
- Media persistence or external asset storage.
- Reworking the visual shell beyond the minimum controls needed for reset/status.

## Decisions

### Persist a serialized `AppState` snapshot
The runtime will encode `AppState`, `MoveEntry`, and `ReviewSession` as JSON-safe maps and store one snapshot under a single key.

Why:
- The current app state is compact and naturally serializable.
- A single snapshot keeps the persistence boundary small and easy to reason about.

Alternative considered:
- Persisting each field under separate keys. Rejected because it creates unnecessary schema surface and makes migrations harder to reason about.

### Use `shared_preferences` as the storage adapter
Persistence will live behind a dedicated adapter module that reads and writes JSON strings with `shared_preferences`.

Why:
- It is the smallest Flutter-native dependency for simple local state.
- It supports test mocking cleanly for repeatable verification.

Alternative considered:
- File-based storage with `path_provider`. Rejected because it adds more platform and lifecycle surface without adding value for a small state snapshot.

### Hydrate before rendering the product shell
The app bootstrap will asynchronously load the initial state before constructing the store and will render a lightweight loading scaffold during hydration.

Why:
- It avoids visible seeded-data flicker before the persisted state is applied.
- It keeps the store constructor synchronous once the initial snapshot is known.

Alternative considered:
- Boot with seeded data and patch in persisted state later. Rejected because it produces a misleading first frame and complicates tests.

### Save after each store mutation and expose reset as an intent
The store will accept persistence callbacks and invoke them after any state change, including reset.

Why:
- It keeps side effects at the imperative boundary instead of in widgets or reducers.
- It avoids introducing a more complex effect system for a small app.

Alternative considered:
- Manual save buttons. Rejected because the product should feel durable by default.

## Risks / Trade-offs

- Persisted schema can drift as models evolve -> Mitigation: keep codecs explicit and default to seeded state when decoding fails.
- Saving on each mutation can write frequently -> Mitigation: the state payload is small and mutations are low volume in the current app.
- Async hydration adds a boot state -> Mitigation: keep the loading UI minimal and deterministic for tests.

## Migration Plan

1. Add the persistence change artifacts and tests.
2. Introduce JSON codecs and the local storage adapter.
3. Update the app bootstrap to hydrate before rendering and reset through the same persistence boundary.
4. Verify with tests, `./repro.sh`, and an iOS simulator build.

## Open Questions

- None for this slice. Persistence remains strictly local and single-device.
