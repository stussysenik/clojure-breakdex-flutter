# Breakdex Flutter

Minimal Flutter implementation of Breakdex, with the live product runtime in Dart and a restored ClojureDart entrypoint for contribution.

## Table Of Contents

1. [Intentions](#intentions)
2. [What Is Here](#what-is-here)
3. [Run](#run)
4. [Verify](#verify)
5. [Working Contract](#working-contract)

## Intentions

- keep Breakdex shippable as a Flutter product while moving runtime ownership into ClojureDart
- use OpenSpec as the source of execution truth for milestone work
- keep generated Dart as an artifact and move authored product logic into active CLJD modules under `src/`
- preserve the current product behavior, persistence shape, and design-system direction while the migration is in progress

## What is here

- `lib/breakdex/`: native Dart runtime with immutable app state, reducers, selectors, and UI
- `lib/breakdex/cljd_bridge.dart`: thin Dart bridge that lets CLJD boot the real Breakdex shell
- `lib/breakdex/persistence.dart`: local storage adapter that hydrates and saves the runtime snapshot
- `lib/breakdex/app.dart`: product shell with add, edit, delete, drill, stats, and settings flows
- `src/`: active ClojureDart sources; `src/breakdex/main.cljd` is the app entrypoint source compiled into `lib/cljd-out/`
- `lib/breakdex/*.cljd`: preserved earlier CLJD reference files that are not on the active compile path
- `openspec/changes/ios-full-version/`: proposal, design, specs, and tasks for the finished iOS slice
- `openspec/changes/local-persistence/`: proposal, design, specs, and tasks for the persisted runtime slice
- `openspec/changes/move-maintenance/`: proposal, design, specs, and tasks for editable and removable saved moves
- `openspec/changes/cljd-shell-bridge/`: proposal, design, and tasks for the restored CLJD boot path
- `openspec/changes/cljd-runtime-migration/`: active milestone for moving runtime ownership from Dart to CLJD
- `CLJD_MILESTONE.md`: permanent migration contract for the active CLJD-first rewrite
- `repro.sh`: smoke-test harness for local verification

## Run

```sh
flutter pub get
clojure -M:cljd compile
flutter run
```

For live ClojureDart work, edit files under `src/` and use `clojure -M:cljd flutter`.

## Verify

```sh
clojure -M:cljd compile
./repro.sh
flutter build ios --simulator --no-codesign
```

## Working Contract

- permanent milestone contract: [CLJD_MILESTONE.md](/Users/s3nik/Desktop/clojure-breakdex-flutter/CLJD_MILESTONE.md:1)
- active migration plan: [openspec/changes/cljd-runtime-migration/tasks.md](/Users/s3nik/Desktop/clojure-breakdex-flutter/openspec/changes/cljd-runtime-migration/tasks.md:1)
