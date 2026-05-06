## 1. Shell root ownership

- [x] 1.1 Add a CLJD-authored shell namespace under `src/` that owns the active app root selection and `MaterialApp` composition.
- [x] 1.2 Delegate `BreakdexBootstrap` root composition to generated CLJD output through a thin Dart seam.
- [x] 1.3 Expose the minimum public Dart wrappers CLJD needs for the current root shell without changing behavior.

## 2. Navigation shell migration

- [x] 2.1 Port the bottom-navigation shell composition into CLJD while reusing existing screen widgets as temporary seams.
- [x] 2.2 Port Arsenal, Drill, Flow, and Stats into CLJD-authored screen modules while preserving the current shell behavior.
- [x] 2.3 Port Settings and the remaining move-detail/editor composition out of `lib/breakdex/app.dart`.

## 3. Dart thinning

- [x] 3.1 Remove superseded handwritten Dart tab-screen code once the CLJD-authored tabs become the active source.
- [x] 3.2 Reassess whether `store.dart`, `persistence.dart`, and the remaining screen/detail seams stay justified after the full shell migration.

## 4. Verification

- [x] 4.1 Keep CLJD compile, analyze, tests, simulator build, and web export green after moving the root shell.
- [x] 4.2 Extend automation coverage once CLJD-owned screen composition replaces the current Dart widgets.
