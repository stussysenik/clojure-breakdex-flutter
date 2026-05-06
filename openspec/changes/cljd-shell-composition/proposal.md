## Why

Breakdex now owns its runtime in CLJD, but the actual widget shell still lives in handwritten Dart. That means the repo is not yet a practical CLJD-first development home: any screen composition, navigation-shell work, or app boot behavior still sends contributors back into Dart.

## What Changes

- Move the active app root and shell composition from handwritten Dart into CLJD-authored source under `src/`.
- Keep persistence, package adapters, and any still-unported leaf widgets as explicit Dart seams during the migration.
- Port screen composition incrementally until the repo’s current shipped feature set is authored from CLJD rather than only consuming CLJD-generated runtime APIs.
- Preserve current shell behavior, snapshot compatibility, and design-system parity while the UI ownership moves.

## Capabilities

### New Capabilities
- `cljd-shell-root`: Author the active Breakdex app root, `MaterialApp`, and tab shell in CLJD.
- `cljd-screen-composition`: Incrementally author the repo’s current product screens from CLJD while reusing Dart seams only where necessary.

### Modified Capabilities

None.

## Impact

- Affects `src/breakdex/`, `lib/breakdex/app.dart`, `lib/breakdex/store.dart`, `lib/breakdex/persistence.dart`, and generated `lib/cljd-out/` shell output.
- Establishes a tracked path from “CLJD-owned runtime with Dart UI” to “CLJD-owned app for this repo’s current feature set.”
- Requires validation coverage so shell behavior remains stable while CLJD takes over widget composition.
