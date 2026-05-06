#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_REPO="${SOURCE_REPO:-$HOME/Desktop/breakdex-flutter}"
DEVICE_ID="${MAESTRO_DEVICE_ID:-}"

if [[ ! -d "$SOURCE_REPO" ]]; then
  echo "Source repo not found: $SOURCE_REPO" >&2
  exit 1
fi

ARTIFACT_ROOT="$ROOT_DIR/.maestro-artifacts"
LOCAL_DIR="$ARTIFACT_ROOT/local"
SOURCE_DIR="$ARTIFACT_ROOT/source"
DIFF_DIR="$ARTIFACT_ROOT/diff"
REPORT_PATH="$ARTIFACT_ROOT/parity-report.txt"

rm -rf "$LOCAL_DIR" "$SOURCE_DIR" "$DIFF_DIR"
mkdir -p "$LOCAL_DIR" "$SOURCE_DIR" "$DIFF_DIR"

maestro_args=()
if [[ -n "$DEVICE_ID" ]]; then
  maestro_args=(-p ios --device "$DEVICE_ID")
fi

(
  cd "$ROOT_DIR"
  maestro test "${maestro_args[@]}" .maestro/parity-local.yaml
  maestro test "${maestro_args[@]}" .maestro/parity-source.yaml
)

: >"$REPORT_PATH"

shopt -s nullglob
for local_path in "$LOCAL_DIR"/*.png; do
  name="$(basename "$local_path")"
  source_path="$SOURCE_DIR/$name"
  side_by_side_path="$DIFF_DIR/${name%.png}-side-by-side.png"
  diff_path="$DIFF_DIR/${name%.png}-diff.png"

  if [[ ! -f "$source_path" ]]; then
    echo "$name missing source screenshot" | tee -a "$REPORT_PATH"
    continue
  fi

  magick "$local_path" "$source_path" +append "$side_by_side_path"

  set +e
  metric="$(compare -metric RMSE "$local_path" "$source_path" "$diff_path" 2>&1 >/dev/null)"
  compare_status=$?
  set -e

  if [[ $compare_status -gt 1 ]]; then
    echo "$name compare failed" | tee -a "$REPORT_PATH"
    continue
  fi

  echo "$name RMSE $metric" | tee -a "$REPORT_PATH"
done

echo
echo "Parity artifacts written to $ARTIFACT_ROOT"
