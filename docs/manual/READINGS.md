# READINGS.md — the evidence ledger

A claim with no reachable source is a defect. Each entry: source, mechanism-level
takeaway, spec-impact line. A caveat line is mandatory when the source was not
actually consumed.

## R1 · Sibling CLAUDE.md — the source contract

- **Source:** `~/Desktop/breakdex-flutter/CLAUDE.md` (read 2026-08-01)
- **Takeaway:** Breakdex's product atom model is move → combo → set with
  beats/counts as metadata; state architecture is `Machine<S,E>` (sealed classes,
  zero-dep); canonical backend Appwrite, local source Drift/SQLite, record-level
  LWW sync; the released surface is Flutter Web; design tokens in
  `docs/design/TOKENS.md`, Inter type, 8pt grid.
- **Spec-impact:** this repo's canon (immutable state, pure reducers, snapshot
  contract) is the same shape as the sibling's state architecture, in CLJD form.
  The sibling is the visual contract whenever design work continues.

## R2 · CLJD_MILESTONE.md — the migration contract

- **Source:** `CLJD_MILESTONE.md` (this repo, read 2026-08-01)
- **Takeaway:** definition of done is: no duplicated product logic in Dart,
  running app consumes CLJD-generated runtime APIs, snapshot compatibility
  intact, all four validation commands green.
- **Spec-impact:** it is the permanent working contract; the active OpenSpec
  change must stay consistent with it.

## R3 · FACTORY.md (valoric) — the workflow source

- **Source:** `~/Desktop/valoric/DOCS/FACTORY.md` (read 2026-08-01)
- **Takeaway:** six interlocking records, four roles never mixed, one commit per
  unit with one session.log line, gates print what they did not prove, queue
  doctrine (next = agent-workable; parked = user sittings).
- **Spec-impact:** this repo's FACTORY.md is a port of that mechanism, resized to
  this repo's gates and scale.

## R4 · Valoric VALORIC.mdx — the one-document pattern

- **Source:** `~/Desktop/valoric/DOCS/VALORIC.mdx` (read 2026-08-01)
- **Takeaway:** one live document (thesis, canon, evidence, decisions, roadmap,
  open gates) supersedes all other prose; superseded files stay as evidence.
- **Spec-impact:** `docs/manual/BREAKDEX.mdx` follows the same shape for this
  repo.
