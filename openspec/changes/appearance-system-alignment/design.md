## Context

The repo already ships a small native Dart runtime with immutable move state, pure reducers, and local persistence. That slice is stable, but design concerns are still embedded in `app.dart` and limited to a `darkMode` boolean. The sibling Flutter app already defines a clearer design contract with explicit theme settings, viewing modes, font families, and accent-led semantic colors. The user explicitly asked that this ClojureDart port inherit that design system while keeping the code resilient, SRP-friendly, and easy to keep evolving.

## Goals / Non-Goals

**Goals:**
- Move shell appearance into explicit immutable domain state rather than widget-local or ad hoc theme logic.
- Derive the mini-runtime theme from dedicated Breakdex design tokens aligned with the source app's palette and typography direction.
- Add source-shaped appearance controls to Settings and persist them with the existing app snapshot.
- Keep business logic in pure reducers/selectors and presentation concerns in focused UI/theme modules.

**Non-Goals:**
- Port every source-app appearance feature, custom color editor, or all semantic state color overrides.
- Introduce Riverpod, routing packages, or a larger settings architecture into the mini runtime.
- Achieve pixel-perfect parity with the full production app.

## Decisions

### Appearance becomes a first-class immutable submodel
`AppState` will gain an `AppearancePreferences` value that contains theme setting, viewing mode, font family, and accent choice. Reducers will update this value and persistence will encode it with the rest of the snapshot.

Why:
- It preserves FRP/DOP constraints by keeping appearance data explicit and serializable.
- It avoids sprinkling theme state through widgets and keeps store responsibilities thin.

Alternative considered:
- Keep separate primitive fields (`darkMode`, `font`, `accent`) directly on `AppState`. Rejected because the preferences belong to one cohesive concern and would otherwise sprawl.

### Theme construction moves into a dedicated module
A new theme file will expose tokens and a `buildBreakdexTheme` function that maps appearance preferences to `ThemeData`.

Why:
- It separates design-system concerns from screen layout.
- It gives the port a stable place to inherit source-app palette, spacing, and typography choices.

Alternative considered:
- Continue building themes inline inside `app.dart`. Rejected because it mixes app bootstrap with token and styling logic.

### Accent color is configurable from a bounded preset list
The port will offer a small set of design-system-aligned accent options instead of a freeform color picker.

Why:
- It keeps the implementation deterministic and testable.
- It aligns with the source app's accent-driven theming without importing picker UI or complex validation.

Alternative considered:
- Add arbitrary color editing now. Rejected because it expands scope and requires more settings UX than this slice needs.

## Risks / Trade-offs

- Preference snapshot shape changes may invalidate older persisted state -> Mitigation: decoder treats missing appearance data as seed defaults.
- A smaller token set may still differ from the full source app -> Mitigation: borrow the source app's palette names, typography direction, and viewing modes so the port stays aligned conceptually.
- More settings controls increase widget test surface -> Mitigation: keep the options preset-driven and cover the reducers plus a persistence-oriented widget flow.

## Migration Plan

1. Add the new OpenSpec capability and task list.
2. Introduce theme tokens and immutable appearance preferences in the runtime domain.
3. Switch bootstrap and screens to the new theme system.
4. Expand Settings to edit appearance preferences.
5. Verify with analyzer, tests, and `repro.sh`.

## Open Questions

- None for this slice. Advanced semantic color customization can follow as a later change if parity work continues.
