#!/usr/bin/env bash
# Local read-only preflight: no signing, upload, paid CI, or website deployment.
set -euo pipefail
case "${1:-}" in
  ""|--source-only) ;;
  *) echo "Usage: bash scripts/check_bidirectional_chords.sh [--source-only]" >&2; exit 2 ;;
esac
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
appsrc=ios/TuCuatroChordsApp
bundle="$appsrc/chords-bundled.json"
expected=2907e1aae14b5690c37f712cbc71607392b560bc
actual="$(git hash-object "$bundle")"
test "$actual" = "$expected" || { echo "FAIL: bundle hash $actual != $expected" >&2; exit 1; }
echo "PASS: exact canonical QA bundle $actual"
swiftc "$appsrc/ExactFingering.swift" tests/ExactFingeringTests.swift -o "$work/exact"
"$work/exact"
swiftc "$appsrc/ExactFingering.swift" "$appsrc/ChordModels.swift" tests/ReviewedLibraryTests.swift -o "$work/library"
"$work/library" "$bundle"
if [[ "${1:-}" == --source-only ]]; then
  echo "Source-only PASS; Apple build, resource packaging, and device QA NOT verified."
  exit 0
fi
if [[ "$(uname -s)" != Darwin ]] || ! command -v xcodebuild >/dev/null; then
  echo "BLOCKED: macOS with compatible Xcode and iOS Simulator SDK required." >&2
  exit 3
fi
xcodebuild -version
xcodebuild -list -project ios/TuCuatroChords.xcodeproj
xcodebuild -resolvePackageDependencies -project ios/TuCuatroChords.xcodeproj
# Explicit target avoids reliance on a locally auto-generated scheme.
xcodebuild -project ios/TuCuatroChords.xcodeproj -target TuCuatroChords \
  -configuration Debug -sdk iphonesimulator CODE_SIGNING_ALLOWED=NO \
  CONFIGURATION_BUILD_DIR="$work/build" build
app="$work/build/TuCuatroChords.app"
test -d "$app"
cmp "$bundle" "$app/chords-bundled.json"
test "$(git hash-object "$app/chords-bundled.json")" = "$expected"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")" = com.tucuatro.chords
echo "PASS: unsigned simulator build and exact packaged snapshot; bundle identifier unchanged."
echo "Manual simulator/device QA remains required; see BIDIRECTIONAL_CHORDS_QA.md."
