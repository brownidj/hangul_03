#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-flutter_app}"
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="${ROOT_DIR}/${TARGET}"

fail() {
  printf 'ERROR: %s\n' "$1" >&2
  exit 1
}

[[ -d "$APP_DIR" ]] || fail "Target app directory not found: ${APP_DIR}"

PUBSPEC="${APP_DIR}/pubspec.yaml"
IOS_PBXPROJ="${APP_DIR}/ios/Runner.xcodeproj/project.pbxproj"
MACOS_PBXPROJ="${APP_DIR}/macos/Runner.xcodeproj/project.pbxproj"
IOS_PLIST="${APP_DIR}/ios/Runner/Info.plist"
MACOS_PLIST="${APP_DIR}/macos/Runner/Info.plist"
ANDROID_GRADLE="${APP_DIR}/android/app/build.gradle.kts"

for f in "$PUBSPEC" "$IOS_PBXPROJ" "$MACOS_PBXPROJ" "$IOS_PLIST" "$MACOS_PLIST" "$ANDROID_GRADLE"; do
  [[ -f "$f" ]] || fail "Required file missing: $f"
done

VERSION_LINE="$(rg -n '^version:\s+[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$' "$PUBSPEC" | head -n1 || true)"
[[ -n "$VERSION_LINE" ]] || fail "pubspec.yaml must contain exactly one semantic version+build line (e.g. version: 0.4.0+213)."

check_pbxproj() {
  local file="$1"
  rg -q 'CURRENT_PROJECT_VERSION = "\$\(FLUTTER_BUILD_NUMBER\)";' "$file" \
    || fail "${file} must set CURRENT_PROJECT_VERSION to \$(FLUTTER_BUILD_NUMBER)."
  rg -q 'MARKETING_VERSION = "\$\(FLUTTER_BUILD_NAME\)";' "$file" \
    || fail "${file} must set MARKETING_VERSION to \$(FLUTTER_BUILD_NAME)."
  if rg -q 'CURRENT_PROJECT_VERSION = [0-9]+;' "$file"; then
    fail "${file} contains hardcoded CURRENT_PROJECT_VERSION."
  fi
  if rg -q 'MARKETING_VERSION = [0-9]+\.[0-9]+\.[0-9]+;' "$file"; then
    fail "${file} contains hardcoded MARKETING_VERSION."
  fi
}

check_pbxproj "$IOS_PBXPROJ"
check_pbxproj "$MACOS_PBXPROJ"

rg -q '\$\(FLUTTER_BUILD_NAME\)' "$IOS_PLIST" \
  || fail "iOS Info.plist must reference \$(FLUTTER_BUILD_NAME)."
rg -q '\$\(FLUTTER_BUILD_NUMBER\)' "$IOS_PLIST" \
  || fail "iOS Info.plist must reference \$(FLUTTER_BUILD_NUMBER)."
rg -q '\$\(FLUTTER_BUILD_NAME\)' "$MACOS_PLIST" \
  || fail "macOS Info.plist must reference \$(FLUTTER_BUILD_NAME)."
rg -q '\$\(FLUTTER_BUILD_NUMBER\)' "$MACOS_PLIST" \
  || fail "macOS Info.plist must reference \$(FLUTTER_BUILD_NUMBER)."

rg -q 'versionCode = flutter\.versionCode' "$ANDROID_GRADLE" \
  || fail "Android build.gradle.kts must use versionCode = flutter.versionCode."
rg -q 'versionName = flutter\.versionName' "$ANDROID_GRADLE" \
  || fail "Android build.gradle.kts must use versionName = flutter.versionName."

if rg -q 'versionCode\s*=\s*[0-9]+' "$ANDROID_GRADLE"; then
  fail "Android build.gradle.kts contains hardcoded versionCode."
fi
if rg -q 'versionName\s*=\s*"[0-9]+\.[0-9]+\.[0-9]+' "$ANDROID_GRADLE"; then
  fail "Android build.gradle.kts contains hardcoded versionName."
fi

printf 'OK: version/build single-source checks passed for %s\n' "$TARGET"
