# Breakdex Flutter

Minimal Flutter implementation of Breakdex, with the live product runtime in Dart and a restored ClojureDart entrypoint for contribution.

## Table Of Contents

1. [Intentions](#intentions)
2. [What Is Here](#what-is-here)
3. [Run](#run)
4. [Design System](#design-system)
5. [Verify](#verify)
6. [Automation](#automation)
7. [Working Contract](#working-contract)

## Intentions

- keep Breakdex shippable as a Flutter product while moving runtime ownership into ClojureDart
- use OpenSpec as the source of execution truth for milestone work
- keep generated Dart as an artifact and move authored product logic into active CLJD modules under `src/`
- preserve the current product behavior, persistence shape, and design-system direction while the migration is in progress

## What is here

- `lib/breakdex/`: native Dart runtime with immutable app state, reducers, selectors, and UI
- `lib/breakdex/cljd_bridge.dart`: thin Dart bridge that lets CLJD boot the real Breakdex shell
- `lib/breakdex/persistence.dart`: local storage adapter that hydrates and saves the runtime snapshot
- `lib/breakdex/app.dart`: product shell with add, edit, delete, drill, stats, settings, and source-aligned panel/nav treatment
- `lib/breakdex/theme.dart`: local design-system adapter that ports the source Breakdex Flutter theme primitives into the smaller runtime
- `assets/fonts/Inter/`: verified Inter font assets copied from the source Breakdex Flutter app for typography parity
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

- the runtime intentionally tracks the sibling source app at `../breaking-computer-vision/repos/breakdex-flutter`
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

## Working Contract

- permanent milestone contract: [CLJD_MILESTONE.md](/Users/s3nik/Desktop/clojure-breakdex-flutter/CLJD_MILESTONE.md:1)
- active migration plan: [openspec/changes/cljd-runtime-migration/tasks.md](/Users/s3nik/Desktop/clojure-breakdex-flutter/openspec/changes/cljd-runtime-migration/tasks.md:1)
