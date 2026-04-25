## ADDED Requirements

### Requirement: Persisted appearance preferences drive the active shell theme
The system SHALL store appearance preferences as part of the Breakdex app snapshot and SHALL restore them before rendering the main shell.

#### Scenario: Missing appearance snapshot falls back to defaults
- **WHEN** persisted app data omits appearance preferences or contains no local snapshot
- **THEN** the runtime uses the seeded Breakdex appearance defaults without failing hydration

#### Scenario: Saved appearance snapshot restores the shell
- **WHEN** persisted app data includes valid appearance preferences
- **THEN** the runtime restores those preferences and uses them to configure the active app theme on launch

### Requirement: Settings can update the shell appearance without mutating business logic
The system SHALL expose pure intents for theme setting, viewing mode, font family, and accent selection, and the Settings surface SHALL update the UI through those intents.

#### Scenario: Theme mode changes from Settings
- **WHEN** the user selects a different theme mode in Settings
- **THEN** the shell updates to the selected mode and persists the new preference

#### Scenario: Viewing, font, and accent settings change from Settings
- **WHEN** the user selects a different viewing mode, font family, or accent option in Settings
- **THEN** the shell updates to the selected design preference and persists the new preference
