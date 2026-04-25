## Why

The repo now has a stable Dart Breakdex runtime with persisted appearance state and a dedicated theme module, but the ClojureDart path is still effectively dormant. `src/breakdex/main.cljd` remains a welcome-screen placeholder, `lib/main.dart` bypasses CLJD entirely, and the configured CLJD output path no longer matches the checked-in generated output directory. That means the app cannot yet be evolved from Clojure without first repairing the bridge back into the live Flutter product.

## What Changes

- Restore the Flutter entrypoint so it loads the generated CLJD main again.
- Replace the placeholder CLJD `main` namespace with a bridge that boots the real `BreakdexBootstrap`.
- Normalize the CLJD compiler output path to the tracked `lib/cljd-out/` tree used by the repo.
- Extend docs and smoke validation so CLJD compilation is part of the maintained workflow.

## Capabilities

### New Capabilities
- `cljd-shell-bridge`: Let ClojureDart boot the production Breakdex shell while reusing the existing Dart runtime, persistence, and design system.

### Modified Capabilities

None.

## Impact

- Affects `deps.edn`, `lib/main.dart`, `src/breakdex/main.cljd`, and a new CLJD bridge module under `lib/breakdex/`.
- Reuses the current Dart runtime instead of forking reducers, state, or theme logic.
- Adds CLJD compilation to the supported verification flow documented in `README.md` and `repro.sh`.
