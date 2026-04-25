## Context

The current runtime already supports creating moves, changing levels, rating review cards, and persisting the full immutable app state. Once a move enters the local library, however, its details are fixed forever and the only recovery path is a full-library reset. The next slice should make individual moves maintainable without changing the existing store/persistence architecture.

## Goals / Non-Goals

**Goals:**
- Let the user edit a saved move's core fields from the existing move detail flow.
- Let the user delete an individual move with an explicit confirmation step.
- Reuse the immutable reducer + `ValueNotifier` store split so widgets remain thin and persistence keeps working automatically.
- Keep the UI additions compact and consistent with the current shell.

**Non-Goals:**
- Bulk editing, reordering, or archive/trash semantics.
- Editing derived training fields like `focusScore`, timestamps, or combo hints.
- Introducing a second persistence layer or a more complex navigation structure.

## Decisions

### Move maintenance stays in the same domain/store boundary
Editing and deletion will be implemented as pure `AppState` reducers plus matching store intents.

Why:
- It preserves the current data-oriented architecture.
- It lets local persistence continue to run from the existing post-mutation callback path.

Alternative considered:
- Performing edits directly in widgets and patching state imperatively. Rejected because it would split business logic across presentation code and risk persistence drift.

### The detail screen owns maintenance actions
The existing move detail page will expose edit and delete actions, and the actual field editing will happen in a modal sheet that reuses the add-move form shape.

Why:
- Maintenance belongs on the record-specific surface the user already reaches from Arsenal.
- Reusing the form layout keeps the change small and visually consistent.

Alternative considered:
- Inline editable fields on the detail page. Rejected because it expands widget complexity and mixes read/write states into the same surface.

### Delete is confirm-first and terminal
Deleting a move will require confirmation and remove it from the library immediately.

Why:
- It avoids accidental loss from a persisted library.
- It keeps the domain model simple by not introducing archived or soft-deleted states.

Alternative considered:
- Soft delete with restore. Rejected because it adds state-model surface without being the next smallest product step.

## Risks / Trade-offs

- A deleted move detail route can outlive the record briefly -> Mitigation: keep the existing “Move not found” fallback and pop after confirmed deletion from the active detail page.
- Reusing a modal form for both create and edit can blur intent -> Mitigation: vary titles and submit labels so each mode is explicit.
- Editing only core text fields may feel partial -> Mitigation: leave progression controls on the detail page and keep this slice focused on library maintenance.

## Migration Plan

1. Add the `move-maintenance` spec and task artifacts.
2. Introduce pure reducers and store intents for editing and deleting moves.
3. Reuse the existing move form flow for editing from the detail page and add confirmed deletion.
4. Expand unit and widget tests for edit/delete behavior.
5. Re-verify with `flutter analyze`, `flutter test`, `./repro.sh`, and an iOS simulator build.

## Open Questions

- None for this slice. Undo, archive, and richer form fields remain intentionally out of scope.
