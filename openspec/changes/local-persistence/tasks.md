## 1. Persistence foundation

- [x] 1.1 Add explicit state serialization and deserialization for the Breakdex domain models.
- [x] 1.2 Add a local storage adapter for loading and saving the serialized app snapshot.

## 2. Runtime integration

- [x] 2.1 Hydrate the app state before rendering the main shell and keep the store persistence-aware.
- [x] 2.2 Add a settings action to reset local data back to the seeded library.

## 3. Verification

- [x] 3.1 Add tests for codec round-trips, hydration fallback, and reset behavior.
- [x] 3.2 Run `./repro.sh`.
- [x] 3.3 Run `flutter build ios --simulator --no-codesign`.
