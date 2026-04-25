## 1. Entrypoint restoration

- [x] 1.1 Normalize the CLJD compiler output path and restore `lib/main.dart` to export the generated CLJD main.
- [x] 1.2 Replace the placeholder CLJD `breakdex.main` with a bridge that boots the real Breakdex Flutter shell.

## 2. Workflow support

- [x] 2.1 Update docs and smoke validation so CLJD compilation is part of the supported contribution loop.
- [x] 2.2 Run `clojure -M:cljd compile` and `./repro.sh`.
