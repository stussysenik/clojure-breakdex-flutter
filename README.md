# Breakdex Flutter

Minimal Flutter implementation of Breakdex, with the live product runtime in Dart and a restored ClojureDart entrypoint for contribution.

## Table Of Contents

1. [Intentions](#intentions)
2. [Status](#status)
3. [What Is Here](#what-is-here)
4. [Run](#run)
5. [Design System](#design-system)
6. [Verify](#verify)
7. [Automation](#automation)
8. [Working Contract](#working-contract)

## Intentions

- keep Breakdex shippable as a Flutter product while moving runtime ownership into ClojureDart
- use OpenSpec as the source of execution truth for milestone work
- keep generated Dart as an artifact and move authored product logic into active CLJD modules under `src/`
- preserve the current product behavior, persistence shape, and design-system direction while the migration is in progress

## Status

Current migration state as of `2026-04-27`:

- [x] CLJD owns the app entrypoint again through `src/breakdex/main.cljd`
- [x] CLJD owns runtime reducers, selectors, snapshot-map codecs, and theme decision logic under `src/breakdex/`
- [x] Flutter still boots, analyzes, tests, and builds through the thin Dart shell and adapter seams
- [x] The iOS simulator smoke flow reaches Arsenal, Drill, and Settings on the migrated runtime
- [ ] CLJD compile warnings from dynamic member access still need cleanup
- [ ] Screen-by-screen CLJD composition is still ahead; this repo only moved runtime ownership, not every widget tree

## Most Recent TODO Tracklist

- [ ] Remove dynamic CLJD compiler warnings in `src/breakdex/domain/core.cljd`, `src/breakdex/domain/codec.cljd`, and `src/breakdex/theme/core.cljd`
- [ ] Extend Maestro beyond the current shell smoke into persisted settings, move edit/delete, and review-cycle flows
- [ ] Continue CLJD-first screen migration starting with Settings and Arsenal composition
- [ ] Decide whether persistence should remain a Dart-owned adapter or move behind a tighter CLJD seam

## What is here

- `lib/breakdex/`: Flutter shell, persistence seam, and Dart adapter surface around the CLJD-owned runtime
- `lib/breakdex/cljd_bridge.dart`: thin Dart bridge that lets CLJD boot the real Breakdex shell
- `lib/breakdex/domain.dart`: shared Dart data contract plus generated-API adapters into the CLJD runtime
- `lib/breakdex/store.dart`: `ValueNotifier` shell that applies CLJD reducers and persists resulting app state
- `lib/breakdex/persistence.dart`: local storage adapter that hydrates and saves the runtime snapshot
- `lib/breakdex/app.dart`: product shell with add, edit, delete, drill, stats, settings, and source-aligned panel/nav treatment
- `lib/breakdex/theme.dart`: Flutter theme primitives plus a Dart adapter around CLJD-owned theme decisions
- `assets/fonts/Inter/`: verified Inter font assets copied from the source Breakdex Flutter app for typography parity
- `src/breakdex/domain/`: active CLJD-authored runtime core and snapshot codecs
- `src/breakdex/theme/`: active CLJD-authored theme and appearance decision logic
- `src/`: active ClojureDart sources; `src/breakdex/main.cljd` is the app entrypoint source compiled into `lib/cljd-out/`
- `lib/breakdex/*.cljd`: preserved earlier CLJD reference files that are not on the active compile path
- `.maestro/smoke.yaml`: iOS simulator smoke flow for the shell
- `openspec/changes/ios-full-version/`: proposal, design, specs, and tasks for the finished iOS slice
- `openspec/changes/local-persistence/`: proposal, design, specs, and tasks for the persisted runtime slice
- `openspec/changes/move-maintenance/`: proposal, design, specs, and tasks for editable and removable saved moves
- `openspec/changes/appearance-system-alignment/`: proposal, design, specs, and tasks for inheriting the source Breakdex design system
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

## Design System

- the runtime intentionally tracks the sibling source app at `~/Desktop/breakdex-flutter`
- the local shell now reuses the source app's core palette, panel/shadow treatment, frosted bottom navigation direction, typography scale, viewing modes, and accent model
- the port is still smaller than the source app: it preserves the Breakdex look and control model without importing unrelated production features
- when design parity work continues, treat the source app as the visual contract and keep this repo's tokens/components derived from that implementation rather than inventing new local styles

## Verify

```sh
clojure -M:cljd compile
./repro.sh
flutter build ios --simulator --no-codesign
```

For fast local checks during UI work:

```sh
flutter analyze
flutter test
```

## Automation

FlowDeck is the preferred iOS simulator launcher in this repo:

```sh
flowdeck config set -w "$(pwd)/ios/Runner.xcworkspace" -s Runner
flowdeck simulator boot "iPhone 17"
flowdeck run -S "iPhone 17"
```

Maestro is used for a thin shell smoke pass after the app is running:

```sh
maestro test -p ios --device 539F1333-28B2-483A-8CCE-ED86523BB17B .maestro/smoke.yaml
```

Notes:

- the current Maestro flow validates exposed, stable controls and tab transitions
- FlowDeck remains useful for authoritative simulator screenshots and accessibility-tree inspection when a static text node is not exposed cleanly to Maestro
- the smoke flow assumes the default iOS simulator bundle id `com.example.cljdClojuredart`
- the last verified smoke run completed all app assertions, then hit a simulator-side SpringBoard teardown crash after the final screenshot

## Working Contract

- permanent milestone contract: [CLJD_MILESTONE.md](/Users/s3nik/Desktop/clojure-breakdex-flutter/CLJD_MILESTONE.md:1)
- active migration plan: [openspec/changes/cljd-runtime-migration/tasks.md](/Users/s3nik/Desktop/clojure-breakdex-flutter/openspec/changes/cljd-runtime-migration/tasks.md:1)
