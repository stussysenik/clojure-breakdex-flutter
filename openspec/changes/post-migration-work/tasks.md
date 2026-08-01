## 1. Maestro product flows

- [x] 1.1 Extend `.maestro/` with a settings persistence flow: toggle persisted appearance controls, re-hydrate, assert the toggle held.
- [x] 1.2 Extend `.maestro/` with a moves maintenance flow: add via Arsenal, edit via the move sheet, delete with confirmation, assert the list updates.
- [ ] 1.3 Extend `.maestro/` with a review-cycle flow covering the local review state transitions (scope per Q1).
- [ ] 1.4 Keep every flow deterministic (fixture data) and verify smoke + product flows together on the simulator.

## 2. Seam verdicts

- [ ] 2.1 Verdict: persistence adapter stays Dart or tightens into a CLJD seam — decision written to `docs/manual/DECISIONS.md` D3, dated.
- [ ] 2.2 Verdict: `lib/breakdex/ui.dart` stays a stable Dart seam or gets a tracked reduction plan — decision written to D3, dated.

## 3. Verification

- [ ] 3.1 All code-touching tasks green: `clojure -M:cljd compile`, `flutter analyze`, `flutter test`, `./repro.sh`.
- [ ] 3.2 Product flows proven on the simulator by the user (FlowDeck review); Maestro proves interaction, never the face.
