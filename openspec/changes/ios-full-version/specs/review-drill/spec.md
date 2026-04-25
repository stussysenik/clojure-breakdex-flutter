## ADDED Requirements

### Requirement: Dancers can review due moves
The app SHALL derive a due queue from the move collection and present the current review card in the Drill surface.

#### Scenario: Due move exists
- **WHEN** at least one move is due for review
- **THEN** the Drill surface shows the current move and available ratings

### Requirement: Ratings update review progression
The app SHALL update the reviewed move through pure rating transitions for Again, Hard, Good, and Easy.

#### Scenario: User rates the current card
- **WHEN** the user taps a rating action
- **THEN** the move state and session counters update from a pure state transition

### Requirement: Drill reflects completion
The app SHALL show an empty-state message when no due moves remain.

#### Scenario: Queue is exhausted
- **WHEN** all due moves have been reviewed out of the queue
- **THEN** the Drill surface presents a completion state instead of an empty card
