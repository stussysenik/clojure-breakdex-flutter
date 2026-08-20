## ADDED Requirements

### Requirement: Seam verdicts are recorded decisions
The persistence adapter and the reusable widget surface SHALL each receive a written verdict — keep as Dart seam, or move/plan movement into CLJD — recorded in `docs/manual/DECISIONS.md` (D3) with a date, so no future session re-derives a settled call.

#### Scenario: Verdict written with date
- **WHEN** a teacher session settles the persistence seam or the widget-surface seam
- **THEN** the decision SHALL be appended to `docs/manual/DECISIONS.md` with its date and status, citing READINGS evidence or recording the gap honestly

#### Scenario: Verdict without code change still closes
- **WHEN** a verdict orders no code change
- **THEN** the task SHALL still tick as completed, because the decision is the deliverable

### Requirement: Verdicts cite evidence
Every non-obvious seam claim SHALL cite a `docs/manual/READINGS.md` entry (sibling state architecture, CLJD interop seam evidence) or record the missing source explicitly.

#### Scenario: Claim without source is a defect
- **WHEN** a seam verdict asserts a cost or benefit of moving a seam
- **THEN** the assertion SHALL trace to a READINGS entry or a named gap
