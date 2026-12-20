#!/usr/bin/env bash
set -euo pipefail
plugin=$(cd "$(dirname "$0")/.." && pwd)
omarchy_path=${OMARCHY_PATH:-/usr/share/omarchy}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for item in "$omarchy_path"/shell/*; do
  [[ $(basename "$item") == shell.qml ]] || ln -s "$item" "$work/$(basename "$item")"
done
ln -s "$plugin" "$work/plugin"
cp "$plugin/tests/${BAR_TEST_CASE:-ui}.qml" "$work/shell.qml"
printf '%s\n' "${BAR_TEST_LANGUAGE:-en}" > "$work/language"
OMARCHY_LANGUAGE_FILE="$work/language" QT_QPA_PLATFORM="${BAR_TEST_PLATFORM:-offscreen}" QT_QUICK_BACKEND=software QT_QPA_PLATFORMTHEME= QT_STYLE_OVERRIDE= \
  timeout 20 quickshell -p "$work" --no-color >"$work/log" 2>&1
cat "$work/log"
! grep -Eq 'FAIL!|UI_TEST_FAILED|UI_TEST_TIMEOUT|ERROR|ReferenceError|TypeError|Binding loop' "$work/log"
grep -q 'UI_TEST_PASS' "$work/log"
