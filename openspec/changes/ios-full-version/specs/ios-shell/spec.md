## ADDED Requirements

### Requirement: Breakdex presents an iOS-ready training shell
The app SHALL launch into a stable Flutter shell that exposes Arsenal, Drill, Flow, Stats, and Settings from one runtime entrypoint.

#### Scenario: Initial launch shows the product shell
- **WHEN** the app starts
- **THEN** the user sees Breakdex navigation instead of the placeholder welcome screen

### Requirement: The shell is theme-aware
The app SHALL allow the user to switch between light and dark presentation without changing product behavior.

#### Scenario: Theme is toggled
- **WHEN** the user changes the appearance setting
- **THEN** the shell rebuilds using the new theme while preserving the current in-memory data

### Requirement: Secondary surfaces derive from the shared app state
The app SHALL render Flow and Stats from the same immutable state used by Arsenal and Drill.

#### Scenario: Move data changes
- **WHEN** the move collection is updated
- **THEN** the Flow and Stats surfaces reflect the updated state without separate mutable stores
