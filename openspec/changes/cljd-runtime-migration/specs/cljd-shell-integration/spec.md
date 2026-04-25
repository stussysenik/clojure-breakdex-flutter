## ADDED Requirements

### Requirement: Flutter shell consumes CLJD-generated runtime APIs
The production Breakdex Flutter shell SHALL execute against CLJD-generated runtime APIs for state and theme behavior while preserving the current user-visible product flow across Arsenal, Drill, Flow, Stats, and Settings.

#### Scenario: App boot uses CLJD-owned runtime behavior
- **WHEN** the app starts through the CLJD entrypoint
- **THEN** the shell SHALL use CLJD-generated runtime modules for state initialization and theme decisions

#### Scenario: Existing product flow remains available
- **WHEN** a user navigates through the current product tabs and settings controls
- **THEN** the shell SHALL preserve the existing flows while consuming CLJD-generated runtime behavior

### Requirement: Handwritten Dart is limited to adapter seams
For this milestone, handwritten Dart retained in the runtime path MUST be limited to Flutter/package integration, persistence adapters, and thin interop layers rather than primary business logic.

#### Scenario: Business-rule changes target CLJD first
- **WHEN** a reducer, selector, codec, or theme rule needs to change
- **THEN** that change SHALL be made in CLJD-authored modules rather than adapter-only Dart files
