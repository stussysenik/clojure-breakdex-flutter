## 1. Runtime shell

- [x] 1.1 Replace the generated entrypoint with a native Dart Breakdex bootstrap.
- [x] 1.2 Add the tabbed iOS-ready app shell and theme switching.

## 2. Domain state

- [x] 2.1 Define immutable move, review, and app-state models with seeded sample data.
- [x] 2.2 Implement pure reducers and selectors for search, move progression, review ratings, flow hints, and stats.
- [x] 2.3 Add a thin notifier store that exposes intent methods without embedding business logic in widgets.

## 3. Product surfaces

- [x] 3.1 Implement Arsenal browsing, search, creation, and move detail flows.
- [x] 3.2 Implement the Drill screen with due-card ratings and completion state.
- [x] 3.3 Implement Flow, Stats, and Settings surfaces from shared derived state.

## 4. Verification

- [x] 4.1 Update tests to assert the new Breakdex app shell and core behavior.
- [x] 4.2 Run `./repro.sh`.
- [x] 4.3 Run `flutter build ios --simulator --no-codesign`.
