## Why

The current ClojureDart runtime is functionally usable, but it does not yet inherit the Breakdex design system from the source Flutter app. Appearance is still modeled as a single `darkMode` flag and the UI theme is generated ad hoc, which makes the port harder to extend and diverges from the product shape the user expects to keep working on.

## What Changes

- Replace the single dark-mode toggle with explicit immutable appearance preferences in app state.
- Introduce a dedicated Breakdex theme module that reuses the source app's color, spacing, and typography direction in a smaller runtime-safe form.
- Expand the Settings screen so the port supports theme mode, viewing mode, font family, and accent color controls.
- Persist appearance preferences with the existing local snapshot flow so the shell relaunches in the last chosen presentation mode.

## Capabilities

### New Capabilities
- `appearance-system`: Let dancers control shell appearance through persisted theme, viewing, typography, and accent preferences that drive the active Breakdex theme.

### Modified Capabilities

None.

## Impact

- Affects `lib/breakdex/domain.dart`, `lib/breakdex/store.dart`, `lib/breakdex/app.dart`, and new theme-support code under `lib/breakdex/`.
- Updates persisted snapshot structure and the widget/domain test coverage.
- Keeps dependencies unchanged and stays within Flutter SDK plus existing `shared_preferences`.
