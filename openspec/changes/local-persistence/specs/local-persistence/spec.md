## ADDED Requirements

### Requirement: App state survives relaunch
The system SHALL restore the most recently persisted Breakdex runtime state when the app launches, and it MUST fall back to the seeded sample state when no saved snapshot exists or decoding fails.

#### Scenario: Existing snapshot is available
- **WHEN** the app boots and a valid persisted state snapshot exists on device
- **THEN** the runtime loads that snapshot before showing the main Breakdex shell

#### Scenario: No snapshot is available
- **WHEN** the app boots and there is no persisted state on device
- **THEN** the runtime starts from the seeded sample state

#### Scenario: Snapshot cannot be decoded
- **WHEN** the app boots and the persisted snapshot is invalid or incompatible
- **THEN** the runtime ignores the snapshot and starts from the seeded sample state

### Requirement: User changes are persisted automatically
The system SHALL persist the current app state after user actions that change moves, review progress, or settings.

#### Scenario: Move is created
- **WHEN** the user saves a new move
- **THEN** the new move is included in the persisted app state

#### Scenario: Review progress changes
- **WHEN** the user rates a due move or changes a move level
- **THEN** the updated move data and review session are persisted

#### Scenario: Theme changes
- **WHEN** the user toggles dark mode
- **THEN** the chosen appearance setting is persisted

### Requirement: User can reset local data
The system SHALL allow the user to clear the persisted snapshot and restore the seeded Breakdex library.

#### Scenario: Reset is confirmed
- **WHEN** the user triggers the reset action
- **THEN** the runtime replaces the current state with the seeded sample state and persists the reset snapshot
