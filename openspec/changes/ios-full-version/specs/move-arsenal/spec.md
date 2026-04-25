## ADDED Requirements

### Requirement: Dancers can browse and search moves
The app SHALL show the move collection and filter visible moves from a user-provided search query.

#### Scenario: Search narrows results
- **WHEN** the user enters text into the search control
- **THEN** only moves matching the query remain visible

### Requirement: Dancers can create moves in-app
The app SHALL let the user add a move with at least a name and optional category and notes.

#### Scenario: Valid move is saved
- **WHEN** the user submits a non-empty move name
- **THEN** the new move is added to the immutable collection and becomes visible in Arsenal

### Requirement: Dancers can inspect and advance a move
The app SHALL show move details and let the user update the learning state through explicit progression actions.

#### Scenario: Learning state changes
- **WHEN** the user selects a new learning state for a move
- **THEN** the move detail and derived summaries update to reflect the new state
