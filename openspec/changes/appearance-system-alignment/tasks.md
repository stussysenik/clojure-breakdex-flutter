## 1. Domain and theme foundation

- [x] 1.1 Add immutable appearance preferences, reducers, and snapshot codecs to the Breakdex domain.
- [x] 1.2 Add a dedicated Breakdex theme module that inherits the source app's design-system direction for color, spacing, and typography.

## 2. Runtime integration

- [x] 2.1 Update bootstrap and shell rendering to use the new appearance preferences and theme module.
- [x] 2.2 Expand Settings so theme mode, viewing mode, font family, and accent can be changed through store intents.

## 3. Verification

- [x] 3.1 Add tests for appearance reducers, snapshot hydration fallback, and settings-driven persistence.
- [x] 3.2 Run `./repro.sh`.
