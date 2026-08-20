# clojure-breakdex-flutter — Working Agreement

This repo is a factory copy: the workflow is ported from `~/Desktop/valoric`
and `~/Desktop/breakdex-flutter` (CLAUDE.md is the law — what must be true;
`docs/manual/FACTORY.md` is the mechanism — how the law is executed and verified.
Where they disagree, this file wins and FACTORY.md is the bug).

## What this repo is

A minimal Breakdex product built as a **CLJD-first rewrite**: authored source is
ClojureDart under `src/`, compiled to generated Dart under `lib/cljd-out/`, booted
through thin Dart adapter seams. The visual contract is the sibling source app at
`~/Desktop/breakdex-flutter` — when design work continues, that app is the contract,
never invented locally.

## Session start (mandatory)

1. Read `docs/manual/BREAKDEX.mdx` first — the one document: thesis, canon,
   evidence, decisions, roadmap, open gates. Never make the user re-say direction.
2. Read `docs/manual/FACTORY.md` if this is your first session in the factory.
3. Run `./status.sh`, then `./verify.sh --quick` if anything will be edited.
4. Read `CLJD_MILESTONE.md` + the active OpenSpec change's `tasks.md`; execute
   exactly the next unticked task. Tick the box in the same commit that lands it.
5. Append one line to `docs/manual/session.log` and one record to `SESSION.json`.

## Session types — never mixed

- **Scholar** — reads sources (sibling app, CLJD docs, Flutter docs) → writes
  `docs/manual/READINGS.md` entries. No opinions without a source. No spec text.
- **Teacher** — brainstorm → converge → write ONE OpenSpec change. Zero
  implementation code. Every non-obvious claim cites a READINGS entry.
- **Student** — implements exactly one approved spec. Ambiguity in the spec is a
  bug in the spec, fixed there — never improvised around in code.

## Instruments

- **`./status.sh`** — the derived board: active change, next unticked task, gate
  state, queue. Derived from `tasks/state.json` + openspec + git. Run at session
  start; when it disagrees with an assumption, the board wins.
- **`./verify.sh`** — the cumulative binary-truth gate: `openspec validate
  --changes --strict`, `clojure -M:cljd compile`, `flutter analyze`, `flutter
  test`, `./repro.sh`. `--quick` skips tests for the edit loop. A done-claim
  requires the full run, exit 0.
- **Every gate prints what it did NOT prove.** A green run is a claim about
  exactly the listed layers, nothing more (device runtime, visual review stay
  owner-verified).
- Commit boundaries: gate passed, task closed, bug fixed — never every file saved.

## Canonical stack — LOCKED

| Concern | Ruling |
| --- | --- |
| Authored source | **ClojureDart** (`src/breakdex/*.cljd`) — product logic lives here |
| Generated Dart | `lib/cljd-out/` is build output — never hand-edited source |
| Dart seams | `store.dart`, `persistence.dart`, `ui.dart` — package/Flutter adapter boundaries only |
| State shape | Immutable domain maps, pure reducers/selectors, thin notifier store |
| Persistence | `shared_preferences` snapshot JSON; legacy `darkMode` shape migrates |
| Design system | Inter font, palette/spacing/typography inherited from the sibling app |
| Specs | OpenSpec (`openspec/changes/`, `openspec/specs/`) |
| Validation | `clojure -M:cljd compile` · `./repro.sh` · `flutter analyze` · `flutter test` · `flutter build ios --simulator --no-codesign` · `flutter build web` |

## Non-goals

- A full port of every sibling production feature (sync, Appwrite, review
  engine) — this repo preserves the Breakdex look and control model, not the
  whole backend.
- New state-management libraries or router changes while the migration is live.
- Hand-editing generated output.

## Decision ledger

- Every non-trivial decision lives in `docs/manual/DECISIONS.md`: status
  `proposed | contested | agreed`; **only the user promotes to `agreed`**; veto
  is binding and reverts dependent text the same turn.
- A decision a future session would need is written to disk the same session,
  dated — or it does not exist. Disk is the only memory.

## Naming & voice

- Short, searchable names; one concept one word; no hyphens in IDs.
- Comments state mechanism and constraint — no rhetoric, no first person.
- Communication: answer first in one sentence; bullets and numbers beat prose;
  every reply ends with the user's next move, one fork, recommendation first.

## Standing bars

- **Surgical minimalism** — every line justified or absent; no scaffolding,
  placeholders, or temporary code.
- **Displayed means ready** — a control that renders but does not dispatch fails.
- **No visual gate is self-certified** — the face is judged by the user looking
  at it (FlowDeck simulator review is the user's instrument).
