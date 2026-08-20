# DECISIONS.md — the decision ledger

Status: `proposed | contested | agreed`. **Only the user promotes to `agreed`.**
Veto is binding and reverts dependent text the same turn. Confidence 0–1, stated
with a one-line why. Append-only; a dated entry is never rewritten.

| # | Date | Decision | Status | Confidence |
| --- | --- | --- | --- | --- |
| D1 | 2026-04-25 | CLJD-first rewrite: authored product source in ClojureDart under `src/`, compiled to Dart | **agreed** (user) | 0.9 — evidence: migration landed green |
| D2 | 2026-04-25 | Generated `lib/cljd-out/` is build output, never hand-edited source | **agreed** (user) | 0.9 |
| D3 | 2026-04-28 | Dart seams `store.dart` / `persistence.dart` / `ui.dart` remain as Flutter/package adapter boundaries | agreed | 0.7 — mechanism: adapter seams, not product logic |
| D4 | 2026-04-25 | Persistence: `shared_preferences` snapshot JSON; legacy `darkMode` shape migrates | **agreed** (user) | 0.9 |
| D5 | 2026-04-28 | Design system inherited from sibling app (Inter, palette, spacing, accent model) | **agreed** (user) | 0.9 — visual contract is the sibling |
| D6 | 2026-08-01 | Factory workflow ported (roles, six records, state.json, gates) | **agreed** (user, 2026-08-01) | 0.7 — mechanism proven in valoric + sibling; install reviewed, gates green |
| D7 | 2026-08-01 | Post-migration product scope: minimal preservation, not sibling feature port | **agreed** (user, 2026-08-01) | 0.6 — promoted; scope stays minimal, non-goals hold |
| D8 | 2026-08-01 | Full sibling port is the direction — sync (Appwrite), review engine, drill surface, web parity — all CLJD-authored; supersedes D7 | **agreed** (user) | 0.8 — mechanism: architecture held at migration; the full-load proof is this port. Two-fold exercise: full-potential proof + the factory (D6) generating a complete product |
