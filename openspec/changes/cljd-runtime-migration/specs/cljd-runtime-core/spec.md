## ADDED Requirements

### Requirement: Runtime core is authored in CLJD
The system SHALL define the active Breakdex runtime core in CLJD source under `src/`, including app state, immutable entities, reducers, selectors, snapshot codecs, and appearance/theme decision logic. Generated Dart output SHALL be treated as build output rather than hand-authored product source.

#### Scenario: CLJD compilation produces the active runtime surface
- **WHEN** `clojure -M:cljd compile` runs for the project
- **THEN** the generated Dart output SHALL expose the runtime modules consumed by the running Flutter app

#### Scenario: Product logic is not maintained only in handwritten Dart
- **WHEN** a runtime behavior such as move progression, snapshot hydration, or theme selection changes
- **THEN** the authored change SHALL live in CLJD source instead of only in handwritten Dart modules

### Requirement: Snapshot compatibility is preserved through the port
The system SHALL preserve the existing encoded app snapshot contract while runtime ownership moves to CLJD, including support for the current appearance snapshot shape and migration from the legacy `darkMode` field.

#### Scenario: Current snapshot shape hydrates after CLJD migration
- **WHEN** the app loads a snapshot encoded by the current runtime
- **THEN** the CLJD-owned runtime SHALL hydrate it into an equivalent app state

#### Scenario: Legacy darkMode snapshot still migrates
- **WHEN** the app loads a persisted snapshot that only contains the legacy `darkMode` appearance field
- **THEN** the CLJD-owned codec SHALL migrate it into the current appearance preferences without dropping other state

### Requirement: Theme decisions are CLJD-owned
The system SHALL derive theme mode, viewing mode, font family, accent behavior, and design-token decisions from CLJD-authored logic while preserving the current Breakdex design direction.

#### Scenario: Appearance preferences select the same theme behavior
- **WHEN** a user changes theme mode, viewing mode, font family, or accent preference
- **THEN** the app SHALL render the corresponding theme behavior through CLJD-owned theme logic
