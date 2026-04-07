code prompt

Last Updated (UTC): 2026-04-07T00:07:18Z


Architecture & Separation of Concerns
• main.py or main.dart must not contain any wiring, domain logic, and infrastructure.
• Keep UI wiring, domain logic, and infrastructure separated. Domain must not import infra or UI.
• Prefer thin orchestrators and small, focused services. Use explicit service helpers for UI side effects.
• Avoid direct dialog/widget mutations across layers; use adapters/services (e.g., CategoryManagerUIService, AddEditStateService).
• Keep init/builders as composition roots; do not leak logic into UI builders.
• Prefer explicit dependencies via small dataclasses/services rather than hidden attribute reach‑through.

Readability & Maintainability
• Use clear, short functions with single responsibility. Extract helpers when logic grows.
• Avoid getattr/duck typing in production flow unless truly necessary; prefer adapters/registries.
• Write defensive UI code (best‑effort; never crash), but keep error handling narrow and intentional.
• Keep naming consistent with existing patterns: *Service, *Controller, *Coordinator, *Effects, *Rules.
• Always add explicit error types in try/catch.

File Size Constraint
• Keep each file under 350 lines. If a file approaches 300, split it into focused modules.
• make a script to do this at regular intervals (this is mine for dart/flutter apps), along the lines of:
```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-flutter_app}"

if ! command -v rg >/dev/null 2>&1; then
echo "rg (ripgrep) is required." >&2
exit 1
fi

rg --files "$ROOT_DIR" \
| rg -v "^${ROOT_DIR}/assets/" \
| rg -v "^${ROOT_DIR}/pubspec.lock$" \
| rg -v "^${ROOT_DIR}/ios/" \
| rg -v "^${ROOT_DIR}/windows/" \
| rg -v "^${ROOT_DIR}/linux/" \
| rg -v "^${ROOT_DIR}/macos/" \
| xargs wc -l \
| awk '$2 != "total" && $1 > 400 {print $1, $2; found=1} END{exit found?1:0}'

```
but adjusted for the local project.

Testing & Refactors
• Always consider adding new tests, even small ones, and always make appropriate suggestions.
• Add small pure tests for new services/helpers when behavior might regress.
• Preserve behavior; refactors should be test‑driven and avoid hidden side effects.
• Add flutter integration tests to test the UI, especially for IOS
• Consider using Patrol for Android UI tests
• Remind me to run tests when appropriate.
• Remind me to run manual tests when appropriate.

Coding Style
• Prefer explicit imports. Avoid large inline logic inside UI event handlers.
• Keep log noise low; log failures only in hot paths.

Output
• Make changes in one pass; keep diffs minimal and focused.
• Maintain a CURRRENT_STATE.md file that contains this prompt at the top of the file, then the state of the code base architecture, then a report of running any tests.

Debugging
• Add a debugging code system that allows all debug code to be turned off.
• When debug code is added, make sure it complies with this prerequisite.

Git
• Remind me to Commit and Push when appropriate
• Before doing large-scale refactoring, remind me to change to a refactoring branch


## Architecture State
- `flutter_app/lib/main.dart` is a thin entrypoint (`runApp` only).
- Composition/wiring currently lives in `flutter_app/lib/composition_root.dart`, where controllers/services/effects are assembled and passed to UI.
- Domain layer resides in `flutter_app/lib/domain/*` and does not import UI/infra.
- UI logic is organized around presenter/controller/coordinator patterns in `flutter_app/lib/ui/*`.
- Infra concerns are in `flutter_app/lib/infra/*` (YAML loaders, settings persistence, audio/tts clients, debug logger/flags).
- Android-only Patrol harness is configured through:
  - `flutter_app/patrol_test/smoke_test.dart`
  - `flutter_app/android/app/src/androidTest/java/com/example/hangul_02/MainActivityTest.java`
  - `flutter_app/android/app/build.gradle.kts`

## Guardrails Added
- Consolidated guardrails into `scripts/check_file_sizes.sh`:
  - max file size (`MAX_FILE_SIZE_KB`, default `400`)
  - max lines per source-like file (`MAX_LINES`, default `300`)
- Added run step in `scripts/run_everything.sh`:
  - `./scripts/check_file_sizes.sh flutter_app`
- Debug logging can now be fully disabled by default via:
  - `AudioDebugFlags.logsEnabled` (`HANGUL_DEBUG_LOGS`, default `false`)
  - `AudioDebugLogger` now logs only when `kDebugMode && logsEnabled`.

## Latest Check/Test Report (2026-03-16)
- `./scripts/check_file_sizes.sh flutter_app`:
  - FAIL
  - `LINES 341 flutter_app/lib/ui/presenters/hangul_presenter.dart`
  - `LINES 310 flutter_app/test/ui/hangul_presenter_stages_test.dart`
- `./scripts/run_everything.sh`:
  - FAIL fast at line-count guard due to the two files above.

## Recommended Next Actions
- Split `hangul_presenter.dart` into smaller focused modules/services to satisfy the 300-line rule while preserving behavior.
- Split `hangul_presenter_stages_test.dart` into scenario-focused test files.
- Re-run:
  - `./scripts/run_everything.sh`
- Also run manual UI validation on iPad/iPhone simulators and Android emulator after refactor.

## Latest Update (2026-03-16)
- Updated stage labels to include numeric prefixes and added next stage label:
  - `1) Let's start!`
  - `2) More stems`
  - `3) Brightened vowels`
  - `4) More base consonants`
  - `5) Y-vowels (1)` (label only, no implementation yet)
  - `6) Y-vowels (2)` (label only, no implementation yet)
- Split Y-vowel data tags in `vowels.yaml`:
  - `ㅑ ㅕ ㅛ ㅠ` -> `teaching_stage: y_vowels_1`
  - `ㅒ ㅖ` -> `teaching_stage: y_vowels_2`
- Wired stage loading for split Y-vowels:
  - Stage 5 (`5) Y-vowels (1)`) now includes teaching stages `[1,2,3,5]` where `5 -> y_vowels_1`.
  - Stage 6 (`6) Y-vowels (2)`) now includes teaching stages `[1,2,3,5,6]` where `6 -> y_vowels_2`.
  - `VowelYamlLoader` aliases updated:
    - `5 -> y_vowels_1`
    - `6 -> y_vowels_2`
    - `7 -> special`
- Updated stage-name-based tooltip check and stage-navigation test expectations to match numbered labels.
- Added auto-updating file timestamp at top of this file:
  - `Last Updated (UTC): ...`
  - `scripts/run_everything.sh` now refreshes it on every run.
- Added/renamed script: `scripts/generate_eum_yeok.py` (alias entrypoint: `scripts/generate_yeok.py`)
  - Uses ChatGPT (OpenAI Responses API) to generate `음역_eum-yeok` for every syllable whose vowel is in the `brightened` stage from `vowels.yaml`.
  - Generates all required accent keys: `british`, `american`, `australian`.
  - Can print JSON output, save JSON (`--output-json`), and apply in place to `syllables.yaml` (`--apply`).
  - Added TLS trust controls: `--ca-bundle` and `SSL_CERT_FILE` support with `certifi` fallback.
  - Generalized stage selection: accepts `--teaching-stage`, or prompts from console when omitted.
  - Stage profile now filters by both vowel and consonant teaching stages:
    - `1` / `Let's start!` -> vowels `[1]`, consonants `[base]`
    - `2` / `More stems` -> vowels `[1,2]`, consonants `[base]`
    - `3` / `Brightened vowels` -> vowels `[1,2,brightened]`, consonants `[base]`
    - `4` / `More base consonants` -> vowels `[1,2,brightened]`, consonants `[base, aspirated]`
  - Generator now skips any syllable that already contains an `음역_eum-yeok` map (no regeneration/overwrite for existing entries).

## Latest Script Validation (2026-03-16)
- `python3 -m py_compile scripts/generate_eum_yeok.py scripts/generate_yeok.py`: PASS
- `wc -l scripts/generate_eum_yeok.py`: `300` lines
- `python3 /Users/david/PycharmProjects/Hangul_02/scripts/generate_brightened_eum_yeok.py` from `/tmp`:
  - File path resolution: PASS (no more `FileNotFoundError`)
  - API call: FAIL in this environment due to TLS certificate trust (`CERTIFICATE_VERIFY_FAILED`)
- `python3.14 scripts/generate_brightened_eum_yeok.py --output-json scripts/brightened_eum_yeok_dry_run.json`:
  - PASS
  - Generated entries for 38 brightened-vowel syllables (all three accents).
- `python3 scripts/generate_brightened_eum_yeok.py --output-json /tmp/out.json` (no stage, non-interactive):
  - PASS (expected validation behavior): exits with `Missing teaching stage. Pass --teaching-stage.`
- Updated stage prompt behavior:
  - Script now always attempts console input when `--teaching-stage` is missing (even when stdin is not a TTY), then fails only if input is empty/unavailable.
- `printf 'brightened\n' | python3.14 scripts/generate_brightened_eum_yeok.py --output-json /tmp/stage_prompt_test.json`:
  - PASS
  - Prompt accepted stage input from stdin and generated output.
- Added stage selection label only (no behavior implementation): `More base consonants`
  - File: `flutter_app/lib/ui/controllers/stage_flow_controller.dart`
- Wired Stage 4 (`More base consonants`) to include aspirated consonants in the leading consonant cycle:
  - Stage index `< 3`: load consonants from `teaching_stage: base`
  - Stage index `>= 3`: load consonants from `teaching_stage: base` + `teaching_stage: aspirated`
  - `ㅎ` remains `teaching_stage: special` and is not included in Stage 4.
  - Files:
    - `flutter_app/lib/infra/consonant_yaml_loader.dart`
    - `flutter_app/lib/ui/controllers/consonant_controller.dart`
    - `flutter_app/lib/ui/presenters/hangul_presenter_interaction_actions.dart`
    - `flutter_app/test/ui/helpers/hangul_presenter_stage_harness.dart`
    - `flutter_app/test/ui/hangul_presenter_stage_progression_test.dart`
    - `flutter_app/test/infra/yaml_loader_test.dart`

## Latest Flutter Test (2026-03-16)
- `flutter test test/ui/hangul_presenter_stage_progression_test.dart`: PASS
- `flutter test test/ui/hangul_presenter_stage_progression_test.dart test/infra/yaml_loader_test.dart`: PASS
- `flutter test integration_test/app_flow_test.dart --plain-name 'navigates stages from app bar controls' -d EE15640B-8124-4792-AA07-96EF86ACF676`: PASS
- `flutter test test/infra/syllable_yaml_loader_test.dart`: PASS
  - Includes new Stage 4 data coverage:
    - every Stage 4 syllable (vowels in `1/2/brightened`, consonants in `base/aspirated`)
    - has viable TTS glyph format (single Hangul syllable block)
    - has `음역_eum-yeok` with non-empty `british`, `american`, `australian`.
- `flutter test test/ui/hangul_presenter_stage_progression_test.dart`: PASS (after numbered stage labels + new stage label)
- `flutter test integration_test/app_flow_test.dart --plain-name 'navigates stages from app bar controls' -d EE15640B-8124-4792-AA07-96EF86ACF676`: PASS (after numbered stage labels)
- `flutter test test/infra/yaml_loader_test.dart test/ui/hangul_presenter_stage_progression_test.dart`: PASS (after split y-vowel stage wiring)
- Added infra tests for full-stage data/backend validation:
  - `test/infra/syllable_yaml_loader_test.dart`
    - now checks highest configured stage scope (currently up to Stage 6 coverage: `1,2,brightened,y_vowels_1,y_vowels_2` with `base+aspirated` consonants)
    - enforces viable Hangul glyph + non-empty `음역_eum-yeok` for all accents.
  - `test/infra/tts_backend_client_live_test.dart`
    - opt-in live backend call (`RUN_LIVE_TTS_TEST=1`) expecting non-empty synthesized bytes.
- `flutter test test/infra/syllable_yaml_loader_test.dart test/infra/tts_backend_client_live_test.dart`: FAIL
  - `Highest configured stage ...` caught missing data: `Missing 음역_eum-yeok for 캬`
- `RUN_LIVE_TTS_TEST=1 flutter test test/infra/tts_backend_client_live_test.dart`: PASS

## Latest iOS Tooling Check (2026-03-16)
- Updated iOS CocoaPods config:
  - `ios/Podfile`: explicit `platform :ios, '13.0'`
  - `ios/Flutter/Release.xcconfig`: include `Pods-Runner.profile.xcconfig`
- `cd ios && pod install`: PASS (no prior platform/custom-base-config warnings shown)

## Latest Update (2026-04-07)
- Kept current `8) W-compounds (2)` unchanged and added:
  - `9) Batchim basics`
  - File: `flutter_app/lib/ui/controllers/stage_flow_controller.dart`
- Added Stage 9 learner guidance tooltip for 받침 basics:
  - Includes C+V+(final), starter finals (`ㄱ ㄴ ㄷ ㄹ ㅁ ㅂ ㅇ`), and the `ㄷ` neutralization bucket summary.
  - File: `flutter_app/lib/ui/stage_app_bar_actions.dart`
- Added new 받침 dataset:
  - `flutter_app/assets/data/finals.yaml`
  - Added to assets in `flutter_app/pubspec.yaml`
- Added new domain and infra foundations for final sound set teaching:
  - `flutter_app/lib/domain/final_sound_set.dart`
  - `flutter_app/lib/infra/final_yaml_loader.dart`
- Updated highest-stage automation selector string:
  - `scripts/run_everything.sh`
  - plain-name now targets: `Stages progress through stage 9 with batchim basics wired`
- Updated tests:
  - `flutter_app/test/ui/hangul_presenter_stage_progression_test.dart` (now verifies progression through Stage 9)
  - `flutter_app/test/infra/yaml_loader_test.dart` (new `FinalYamlLoader` tests)
  - `flutter_app/test/domain/final_sound_set_test.dart` (new rules tests)

## Latest Verification (2026-04-07)
- `flutter test test/domain/final_sound_set_test.dart test/infra/yaml_loader_test.dart test/ui/hangul_presenter_stage_progression_test.dart`: PASS
- `./scripts/check_file_sizes.sh flutter_app`: PASS

## Latest Update (2026-04-07, Stage 9 implementation)
- Implemented first interactive Stage 9 C+V+(final) path (without changing Stage 8 numbering).
- Added final consonant controller and wiring:
  - `flutter_app/lib/ui/controllers/final_consonant_controller.dart`
  - Presenter now syncs finals by stage and auto-enables terminating panel in Stage 9.
- Extended syllable schema and lookup to support optional `final_consonant`:
  - `flutter_app/lib/domain/syllable_catalog.dart`
  - `flutter_app/lib/infra/syllable_yaml_loader.dart`
  - `flutter_app/lib/ui/services/hangul_glyph_service.dart`
  - `flutter_app/lib/ui/coordinators/hangul_state_coordinator.dart`
  - `flutter_app/lib/ui/controllers/pronunciation_hint_controller.dart`
- Updated Stage 9 UI interaction:
  - Terminating panel now shows selected final consonant and supports prev/next controls in Stage 9.
  - File: `flutter_app/lib/ui/hangul_panels_layout.dart`
- Updated play flow so CVC selection can play the displayed composed glyph directly:
  - `flutter_app/lib/ui/controllers/play_flow_controller.dart`
  - `flutter_app/lib/ui/services/hangul_ui_service.dart`
  - `flutter_app/lib/ui/effects/play_effects.dart`
  - `flutter_app/lib/ui/presenters/hangul_presenter_interaction_actions.dart`
- Added focused CVC rows to `syllables.yaml` for the `가` family (`각/간/갇/갈/감/갑/강`) using `final_consonant`.
- Added Stage profile mapping for `9` / `batchim basics` in `scripts/generate_eum_yeok.py`.

## Latest Verification (2026-04-07, Stage 9 implementation)
- `flutter test test/domain/syllable_catalog_test.dart test/infra/yaml_loader_test.dart test/ui/hangul_glyph_service_test.dart test/ui/hangul_presenter_stage_progression_test.dart test/ui/hangul_state_coordinator_test.dart test/ui/hangul_coordinator_panel_activation_test.dart`: PASS
- `./scripts/check_file_sizes.sh flutter_app`: PASS
