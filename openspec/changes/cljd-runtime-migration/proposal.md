## Why

Breakdex now boots through ClojureDart again, but the actual product runtime still lives in handwritten Dart. That leaves CLJD as an entrypoint wrapper instead of the source of truth, which blocks the user from getting the main benefits of Clojure: owning the immutable runtime, reducers, and composition model directly in CLJD.

## What Changes

- Port the Breakdex runtime core from handwritten Dart into active CLJD source under `src/`.
- Move immutable domain models, reducers, selectors, snapshot codecs, store intents, and theme logic to CLJD-owned modules.
- Keep the Flutter app shell working while Dart is reduced to thin interop and package-adapter seams.
- Preserve persisted snapshot compatibility and the current Breakdex design-system behavior during the migration.

## Capabilities

### New Capabilities
- `cljd-runtime-core`: Author the Breakdex runtime state, reducers, selectors, codecs, and theme logic in CLJD and compile them into the running Flutter app.
- `cljd-shell-integration`: Run the production Breakdex shell against CLJD-generated runtime APIs while keeping Dart limited to adapter seams.

### Modified Capabilities

None.

## Impact

- Affects `src/breakdex/`, `lib/breakdex/domain.dart`, `lib/breakdex/store.dart`, `lib/breakdex/theme.dart`, `lib/breakdex/app.dart`, and the generated `lib/cljd-out/` output path.
- Expands the CLJD build from entrypoint-only ownership to runtime-core ownership.
- Requires test and validation coverage to keep snapshot compatibility and shell behavior stable during the port.
