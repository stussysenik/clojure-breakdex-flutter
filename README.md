# Breakdex (ClojureDart port)

Breakdex runs on a ClojureDart core while Flutter supplies only the shell and adapters.

**Reviewed 2026-11-27** · 2026-04-25 → 2026-08-20 · 7 commits

- **What it is** — A Flutter app whose reducers, selectors, codecs, and screens are authored in `.cljd`.
- **Focus** — Move product logic out of generated Dart without breaking an already shippable app.
- **Learning outcome** — Ship the same Arsenal, Drill, Flow, and Stats product from Lisp-authored runtime code.
- **Innovation** — Generated Dart is treated as a build artifact; Maestro feeds both apps identical fixtures and diffs the shared slices.
- **Build** — 117 days, 7 commits

## Screenshots / evidence

![Arsenal screen from the local app](.maestro-artifacts/local/01-arsenal.png)
Captured by the Maestro smoke flow on the migrated runtime.

![Local versus source side by side](.maestro-artifacts/diff/01-arsenal-side-by-side.png)
ImageMagick diff artifact from `tool/maestro_parity.sh`.

## Run

```sh
flutter pub get
clojure -M:cljd compile
flutter run
```

## Details

- Use `clojure -M:cljd flutter` for live ClojureDart edits.
- Verify with `./repro.sh`, `flutter build ios --simulator --no-codesign`, and `flutter build web`.
