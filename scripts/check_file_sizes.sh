#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-flutter_app}"
MAX_FILE_SIZE_KB="${MAX_FILE_SIZE_KB:-400}"
MAX_FILE_SIZE_BYTES=$((MAX_FILE_SIZE_KB * 1024))
MAX_LINES="${MAX_LINES:-300}"

if ! command -v rg >/dev/null 2>&1; then
  echo "rg (ripgrep) is required." >&2
  exit 1
fi

should_skip_common() {
  local file_path="$1"
  case "$file_path" in
    */assets/*|*/build/*|*/.dart_tool/*|*/ios/Pods/*|*/macos/Pods/*)
      return 0
      ;;
    */ios/Runner/Assets.xcassets/*|*/macos/Runner/Assets.xcassets/*)
      return 0
      ;;
    */pubspec.lock|*/Podfile.lock|*/Runner.xcodeproj/project.pbxproj|*/GeneratedPluginRegistrant.*)
      return 0
      ;;
  esac
  return 1
}

should_count_lines() {
  local file_path="$1"
  case "$file_path" in
    *.dart|*.kt|*.kts|*.java|*.swift|*.m|*.mm|*.h|*.py|*.sh|*.yaml|*.yml|*.md)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

found=0
while IFS= read -r file_path; do
  if should_skip_common "$file_path"; then
    continue
  fi

  file_size_bytes="$(wc -c <"$file_path")"
  if ((file_size_bytes > MAX_FILE_SIZE_BYTES)); then
    printf 'SIZE %sKB %s\n' "$((file_size_bytes / 1024))" "$file_path"
    found=1
  fi

  if should_count_lines "$file_path"; then
    line_count="$(wc -l <"$file_path")"
    if (( line_count > MAX_LINES )); then
      printf 'LINES %s %s\n' "$line_count" "$file_path"
      found=1
    fi
  fi
done < <(
  rg --files "$ROOT_DIR"
)

exit "$found"
