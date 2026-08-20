# The Factory

How clojure-breakdex-flutter is built. Read this to operate the system, audit it,
or pick it up cold.

`CLAUDE.md` is the law — what must be true. This file is the mechanism — how the
law is executed and how to verify it was. Where the two disagree, `CLAUDE.md` wins
and this file is the bug.

## The one-paragraph version

The repo is built by a loop of four roles working from disk, not from memory. A
**scholar** reads sources (the sibling app, CLJD docs) and writes evidence. A
**teacher** turns evidence into one spec. A **student** implements exactly one
approved spec. The **user** holds every creative and one-way-door decision and is
the only one who promotes a decision to `agreed`. Each pass writes its result to
disk before it ends, so the next pass — human or agent, hours or weeks later —
resumes from files alone. Nothing important lives in a conversation.

## The records

Six files carry the whole story. Each answers a different question, and they
interlock — that interlock is the provenance system.

| Record | Answers | Written by |
| --- | --- | --- |
| `docs/manual/BREAKDEX.mdx` | What are we building and why | teacher, from user direction |
| `docs/manual/DECISIONS.md` | Who decided what, when, at what confidence | any role; **only the user** promotes to `agreed` |
| `docs/manual/READINGS.md` | What evidence a claim rests on | scholar |
| `openspec/changes/*/` | What exactly gets built | teacher |
| `tasks/state.json` | Where the build stands right now | every pass |
| `docs/manual/session.log` | What happened, in order | every pass |

Plus git: one commit per completed unit, and the diff is the proof.

### The trace

Any line of code answers "why do you exist?" by walking backwards:

```
line of code
  → the task in openspec/changes/<change>/tasks.md that required it
  → the requirement in that change's spec/
  → the proposal that framed it
  → the DECISIONS.md entry the proposal cites
  → the READINGS.md entry that decision rests on
  → the source itself
```

A claim with no reachable source is a defect, not a style problem. An honest gap
is a record; a confident gap is a lie.

## The roles

Never mixed in one session. Mixing them is how specs acquire implementation bias
and implementations acquire scope.

**Scholar** — reads literature and reference tools (the sibling app's source and
docs, ClojureDart/Flutter documentation), writes `READINGS.md` entries: source,
mechanism-level takeaway, spec-impact line. No opinions without a source. No spec
text.

**Teacher** — brainstorm → converge → write ONE spec. Zero implementation code.
Every non-obvious claim cites a `READINGS.md` entry. Output is a change under
`openspec/changes/`: proposal, spec deltas, tasks.

**Student** — implements exactly one approved spec. If the spec is ambiguous, stop
and flag it. Never improvise around a spec — ambiguity is a bug in the spec, fixed
there.

**User** — holds product shape, the visual face, and every one-way door. Promotes
decisions to `agreed`. Runs the live visual review (FlowDeck simulator). Merges.

## The loop

### Attended

`CLAUDE.md` applies unchanged. A session: read the one document → run the
instruments → take the next unticked task from the active change → land it → tick
it → write the records → commit (the user commits; the agent never commits or
stages unless explicitly asked).

### Unattended

Not configured in this repo. `tasks/state.json` carries a `parked` queue instead;
anything an unattended runner would need first is a decision (the user's), not a
script.

### Reading the result

```sh
tasks/dispatcher.sh   # what's next
status.sh             # the full board
tasks/timeline.sh     # the whole story
git log --oneline
```

## Gates

A gate is a script that exits non-zero, not a sentence that says "done".
`verify.sh` runs the cumulative suite:

1. `openspec validate --changes --strict` — the specs parse
2. `clojure -M:cljd compile` — authored source compiles
3. `flutter analyze` — the generated tree stays clean
4. `flutter test` — behavior holds
5. `./repro.sh` — the smoke path holds

Two rules that keep gates honest:

- **A gate that only passes because a sentence exists is a defective gate.** Fix
  the gate before the surface.
- **Gates print what they did *not* prove.** A green run proves exactly the
  listed layers: it does not prove the device runtime, the look of the face, or
  parity with the sibling app. Those stay owner-verified.

### The queue and the sittings

`tasks/state.json` carries two lists and they are not the same kind of thing.

- **`next`** is the work queue: only units an agent can actually close. A session
  reads it, takes one, and ends. It is never a place to leave a question.
- **`parked`** is what is open to the user, filed by **sitting** — the one
  occasion that can close it: `DEVICE` (the built binary on the user's machine),
  `REVIEW` (eyes on a served surface or simulator), `DECIDE` (a `DECISIONS.md`
  promotion), `SCHOLAR` (sources a human must consume). `status.sh` groups open
  gates by sitting.

A verdict is written down once, with its date, and re-read by the next session.
Re-deriving a settled verdict is how a queue turns into a stream of questions.

**No visual gate is ever self-certified.** The face is judged by the user looking
at it (FlowDeck simulator review is the user's instrument). An agent may build the
surface, run it, and stop — never assert that it looks right.

## Failure modes this system is built against

| Failure | The mechanism that prevents it |
| --- | --- |
| Work lost when a session ends | Every unit is resumable from disk alone |
| A decision quietly reversed | `DECISIONS.md` status + binding veto, user-only promotion |
| A confident claim with no source | `READINGS.md` citation requirement + explicit caveat lines |
| A spec that only its author can implement | Specs must be self-contained; ambiguity is a spec bug |
| A green board that doesn't match reality | `status.sh` reads `state.json`; gates print their own gaps |
| An agent asserting the face looks right | No visual gate is self-certifiable |
| A queue that grows into a stream of questions | `next` holds only agent-workable units |
| The same verdict re-derived every session | Verdicts written to disk with a date and re-read, never recomputed |
| Hand-edited generated Dart | `lib/cljd-out/` is gated as build output, never authored |
