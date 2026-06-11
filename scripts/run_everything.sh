#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
APP_DIR="${REPO_DIR}/flutter_app"

IOS_INTEGRATION_DEVICE="${IOS_INTEGRATION_DEVICE:-}"
IOS_INTEGRATION_DEVICE_FAMILY="${IOS_INTEGRATION_DEVICE_FAMILY:-iPad}"
PATROL_TARGET="${PATROL_TARGET:-patrol_test/smoke_test.dart}"
INTEGRATION_TARGET="${INTEGRATION_TARGET:-integration_test/app_flow_test.dart}"
PATROL_DEVICES_TIMEOUT_SECONDS="${PATROL_DEVICES_TIMEOUT_SECONDS:-15}"
HIGHEST_STAGE_TEST_TARGET="${HIGHEST_STAGE_TEST_TARGET:-test/ui/hangul_presenter_stage_progression_test.dart}"
LIVE_TTS_TEST_TARGET="${LIVE_TTS_TEST_TARGET:-test/infra/tts_backend_client_live_test.dart}"
RUN_LIVE_TTS_TEST="${RUN_LIVE_TTS_TEST:-0}"

require_command() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Required command not found: $cmd" >&2
    exit 1
  fi
}

detect_android_device() {
  local device
  device="$(adb devices | awk 'NR > 1 && $2 == "device" { print $1; exit }')"
  if [[ -z "$device" ]]; then
    echo "No attached Android device found." >&2
    exit 1
  fi
  printf '%s\n' "$device"
}

detect_ios_simulator() {
  python3 - <<'PY'
import json
import os
import subprocess
import sys

output = subprocess.check_output(
    ["xcrun", "simctl", "list", "devices", "available", "-j"],
    text=True,
)
data = json.loads(output)
candidates = []
wanted_family = os.environ.get("IOS_INTEGRATION_DEVICE_FAMILY", "iPad")

for runtime, devices in data.get("devices", {}).items():
    prefix = "com.apple.CoreSimulator.SimRuntime.iOS-"
    if not runtime.startswith(prefix):
        continue
    version = runtime.replace(prefix, "").replace("-", ".")
    version_tuple = tuple(
        int(part) for part in version.split(".") if part.isdigit()
    )
    for device in devices:
        if not device.get("isAvailable"):
            continue
        name = device.get("name", "")
        if not name.startswith(wanted_family):
            continue
        is_booted = 1 if device.get("state") == "Booted" else 0
        candidates.append((version_tuple, is_booted, device.get("udid", "")))

if not candidates:
    sys.stderr.write(
        f"No available iOS simulator found for family: {wanted_family}.\n"
    )
    sys.exit(1)

candidates.sort()
print(candidates[-1][2])
PY
}

wait_for_patrol_device() {
  local device_id="$1"
  local attempts=30
  local devices_output

  for ((i = 1; i <= attempts; i += 1)); do
    devices_output="$(patrol_devices_with_timeout || true)"
    if grep -Fq "$device_id" <<<"$devices_output"; then
      return 0
    fi
    sleep 2
  done

  echo "Timed out waiting for Patrol device: $device_id" >&2
  patrol_devices_with_timeout || true
  exit 1
}

patrol_devices_with_timeout() {
  python3 - <<'PY'
import os
import subprocess
import sys

timeout = int(os.environ.get("PATROL_DEVICES_TIMEOUT_SECONDS", "15"))
try:
    result = subprocess.run(
        ["patrol", "devices"],
        capture_output=True,
        text=True,
        timeout=timeout,
        check=False,
    )
except subprocess.TimeoutExpired:
    sys.stderr.write(f"patrol devices timed out after {timeout}s\n")
    sys.exit(124)

if result.stdout:
    sys.stdout.write(result.stdout)
if result.stderr:
    sys.stderr.write(result.stderr)
sys.exit(result.returncode)
PY
}

run_step() {
  local description="$1"
  shift
  printf '\n==> %s\n' "$description"
  "$@"
}

update_current_state_timestamp() {
  local state_file="$REPO_DIR/CURRENT_STATE.md"
  if [[ ! -f "$state_file" ]]; then
    return
  fi
  python3 - "$state_file" <<'PY'
import datetime
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
lines = path.read_text(encoding="utf-8").splitlines()
stamp = f"Last Updated (UTC): {datetime.datetime.now(datetime.UTC).strftime('%Y-%m-%dT%H:%M:%SZ')}"

for idx, line in enumerate(lines):
    if line.startswith("Last Updated (UTC):"):
        lines[idx] = stamp
        break
else:
    insert_at = 1 if lines else 0
    lines.insert(insert_at, stamp)
    lines.insert(insert_at + 1, "")

path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
}

require_command flutter
require_command dart
require_command pod
require_command python3

ANDROID_DEVICE="${ANDROID_DEVICE:-$(detect_android_device)}"
if [[ -z "$IOS_INTEGRATION_DEVICE" ]]; then
  require_command xcrun
  IOS_INTEGRATION_DEVICE="$(detect_ios_simulator)"
fi

printf '==> using Android device: %s\n' "$ANDROID_DEVICE"
printf '==> using iOS integration simulator: %s\n' "$IOS_INTEGRATION_DEVICE"

cd "$REPO_DIR"
run_step "update CURRENT_STATE.md timestamp" update_current_state_timestamp
run_step "./scripts/check_file_sizes.sh flutter_app" ./scripts/check_file_sizes.sh flutter_app
run_step "./scripts/check_version_single_source.sh flutter_app" ./scripts/check_version_single_source.sh flutter_app

cd "$APP_DIR"
run_step "flutter clean" flutter clean
run_step "flutter pub get" flutter pub get
run_step "pod install" bash -lc 'cd ios && pod install'
run_step "flutter test" flutter test
if [[ -f "$HIGHEST_STAGE_TEST_TARGET" ]]; then
  run_step "highest stage progression test (${HIGHEST_STAGE_TEST_TARGET})" \
    flutter test "$HIGHEST_STAGE_TEST_TARGET" \
      --plain-name "Stages progress through stage 9 with batchim basics wired"
else
  printf '\n==> skipping highest stage progression test (missing %s)\n' \
    "$HIGHEST_STAGE_TEST_TARGET"
fi

if [[ "$RUN_LIVE_TTS_TEST" == "1" ]]; then
  if [[ -f "$LIVE_TTS_TEST_TARGET" ]]; then
    run_step "live backend TTS test (${LIVE_TTS_TEST_TARGET})" \
      env RUN_LIVE_TTS_TEST=1 flutter test "$LIVE_TTS_TEST_TARGET"
  else
    printf '\n==> skipping live backend TTS test (missing %s)\n' \
      "$LIVE_TTS_TEST_TARGET"
  fi
else
  printf '\n==> skipping live backend TTS test (set RUN_LIVE_TTS_TEST=1 to enable)\n'
fi

if [[ -f "$INTEGRATION_TARGET" ]]; then
  require_command adb
  require_command xcrun
  run_step "flutter integration test on Android (${ANDROID_DEVICE})" \
    flutter test "$INTEGRATION_TARGET" -d "$ANDROID_DEVICE"
  run_step "boot iOS integration simulator (${IOS_INTEGRATION_DEVICE})" \
    bash -lc "xcrun simctl boot '$IOS_INTEGRATION_DEVICE' >/dev/null 2>&1 || true"
  run_step "wait for iOS integration simulator (${IOS_INTEGRATION_DEVICE})" \
    xcrun simctl bootstatus "$IOS_INTEGRATION_DEVICE" -b
  run_step "flutter integration test on iOS (${IOS_INTEGRATION_DEVICE})" \
    flutter test "$INTEGRATION_TARGET" -d "$IOS_INTEGRATION_DEVICE"
else
  printf '\n==> skipping integration tests (missing %s)\n' \
    "$INTEGRATION_TARGET"
fi

if [[ -f "$PATROL_TARGET" ]]; then
  require_command patrol
  wait_for_patrol_device "$ANDROID_DEVICE"
  run_step "patrol test ${PATROL_TARGET} on Android (${ANDROID_DEVICE})" \
    patrol test --target "$PATROL_TARGET" --device "$ANDROID_DEVICE"
else
  printf '\n==> skipping Patrol tests (missing %s)\n' "$PATROL_TARGET"
fi

printf '\n==> all checks passed\n'
