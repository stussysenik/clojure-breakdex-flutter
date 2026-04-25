#!/usr/bin/env bash
set -euo pipefail

clojure -M:cljd compile
flutter pub get
flutter analyze
flutter test
