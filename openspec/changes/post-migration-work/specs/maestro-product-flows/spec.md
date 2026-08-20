## ADDED Requirements

### Requirement: Persisted settings round-trip through Maestro
The automation suite SHALL drive a persisted settings flow on the CLJD-owned runtime: an appearance control toggled in Settings SHALL survive a re-hydration pass, proving the persistence adapter and store work end to end on a real runtime.

#### Scenario: Toggle survives re-hydration
- **WHEN** a Maestro flow opens Settings, toggles a persisted appearance control, and then re-hydrates the app (restart or equivalent boot path)
- **THEN** the flow SHALL assert the toggled control still holds its new value

#### Scenario: Fixture data keeps runs deterministic
- **WHEN** the flow starts the app
- **THEN** it SHALL load the deterministic fixture data used by the existing smoke/parity flows so screenshots remain comparable

### Requirement: Move maintenance flows through Maestro
The automation suite SHALL drive the move lifecycle on the CLJD-owned runtime: add a move through Arsenal, edit it through the move sheet, delete it with confirmation, and assert the list reflects each change.

#### Scenario: Add then edit then delete
- **WHEN** a Maestro flow adds a move, edits it via the move sheet, and confirms deletion from move detail
- **THEN** the flow SHALL assert the Arsenal list shows the move after add, the edited value after edit, and no move after delete

### Requirement: Review cycle is covered by a Maestro flow
The automation suite SHALL drive the local review state transitions far enough to prove the review surfaces dispatch and render on the CLJD-owned runtime, scoped per the change's open question Q1.

#### Scenario: Review surfaces dispatch
- **WHEN** a Maestro flow walks the drill/flow surfaces through the review-cycle transitions
- **THEN** each transition SHALL dispatch and render without throwing on the running app

### Requirement: Maestro proves interaction, not the face
The flows SHALL assert interaction and state behavior only; visual appearance SHALL remain owner-verified on the simulator.

#### Scenario: A flow never asserts aesthetics
- **WHEN** a Maestro flow completes
- **THEN** its assertions SHALL be limited to controls, state, and navigation, never to how the surface looks
