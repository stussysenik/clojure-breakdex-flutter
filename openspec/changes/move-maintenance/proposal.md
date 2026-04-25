## Why

The app now persists the dancer's move library, which makes mistakes durable too. Once a move is saved there is no way to correct its details or remove it, so the next smallest product step is to make the local library maintainable.

## What Changes

- Add an in-app flow to edit an existing move's name, category, and notes.
- Add a delete action so a move can be removed from the local library after confirmation.
- Keep edit and delete behavior inside the immutable domain/store boundary so the persisted snapshot updates automatically.
- Expand tests and docs to cover move maintenance behavior.

## Capabilities

### New Capabilities
- `move-maintenance`: Let dancers edit and delete saved moves from the Breakdex library.

### Modified Capabilities

None.

## Impact

- Affects the Breakdex domain reducers, store intents, and move detail UI under `lib/breakdex/`.
- Reuses the existing local persistence path with no new storage dependency.
- Expands domain and widget coverage for editing and deleting persisted moves.
