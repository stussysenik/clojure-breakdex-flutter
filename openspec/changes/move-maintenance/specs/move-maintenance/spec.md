## ADDED Requirements

### Requirement: Dancers can edit saved moves
The app SHALL let the user update the name, category, and notes of an existing saved move from the move detail flow.

#### Scenario: Saved move details are updated
- **WHEN** the user edits a move and saves valid details
- **THEN** the move detail and Arsenal list reflect the updated move data

### Requirement: Dancers can delete saved moves
The app SHALL let the user remove an existing move from the saved library after explicit confirmation.

#### Scenario: Move deletion is confirmed
- **WHEN** the user confirms deletion for a saved move
- **THEN** the move is removed from the library and no longer appears in Arsenal or Drill-derived state
