# Maestro Smoke Flow

This folder contains the iOS simulator smoke coverage for the reduced Breakdex shell.

## What it covers

- app launch on the installed simulator build
- Arsenal shell visibility through the `Add Move` control
- navigation into Drill
- navigation into Settings
- screenshot capture for Arsenal and Settings

## Run

Start the app first:

```sh
flowdeck config set -w "$(pwd)/ios/Runner.xcworkspace" -s Runner
flowdeck simulator boot "iPhone 17"
flowdeck run -S "iPhone 17"
```

Then run the Maestro flow:

```sh
maestro test -p ios --device 539F1333-28B2-483A-8CCE-ED86523BB17B .maestro/smoke.yaml
```

## Why the flow uses tab coordinates

The shell renders correctly in the simulator and FlowDeck can inspect the tab labels, but Maestro is currently less reliable on some bottom-nav and static heading text nodes in this Flutter build. The flow therefore uses stable visible controls plus coordinate taps for tab navigation so the smoke test stays useful instead of flaking on accessibility-tree gaps.
