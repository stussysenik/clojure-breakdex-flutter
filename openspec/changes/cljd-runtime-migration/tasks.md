## 1. Runtime inventory

- [x] 1.1 Map the current Dart runtime API surface in `domain.dart`, `store.dart`, and `theme.dart` to target CLJD namespaces and generated outputs.
- [x] 1.2 Identify the minimum handwritten Dart that must remain as persistence and Flutter/package adapter seams for this milestone.

## 2. CLJD runtime core port

- [x] 2.1 Port immutable domain models, reducers, selectors, and snapshot codecs from the active Dart runtime into CLJD-authored modules under `src/`.
- [x] 2.2 Port appearance/theme logic and store intent behavior into CLJD-authored modules while preserving current behavior.

## 3. Shell adoption

- [x] 3.1 Update the Flutter shell and bridge layers to consume CLJD-generated runtime/theme APIs.
- [x] 3.2 Remove or thin duplicated handwritten Dart business logic once the CLJD-owned runtime is active.

## 4. Verification

- [x] 4.1 Update tests and validation scripts so CLJD compile, runtime compatibility, and current shell flows stay covered through the migration.
- [x] 4.2 Run `clojure -M:cljd compile`, `./repro.sh`, and `flutter build ios --simulator --no-codesign`.
