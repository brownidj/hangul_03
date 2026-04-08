# CURRENT_STATE

## Code prompt

### Architecture & Separation of Concerns
- Establish an architecture that sets explicit boundaries between UI, domain, and infrastructure layers. This should be reflected in the directory structure.
- Avoid dumping new files in the project root; just keep main.py there.
- `main.py` or `main.dart` must not contain any wiring, domain logic, or infrastructure.
- Keep UI wiring, domain logic, and infrastructure separated. Domain must not import infra or UI.
- Prefer thin orchestrators and small, focused services. Use explicit service helpers for UI side effects.
- Avoid direct dialog/widget mutations across layers; use adapters/services (for example, `CategoryManagerUIService`, `AddEditStateService`).
- Keep init/builders as composition roots; do not leak logic into UI builders.
- Prefer explicit dependencies via small dataclasses/services rather than hidden attribute reach-through.

### Readability & Maintainability
- Use clear, short functions with a single responsibility. Extract helpers when logic grows.
- Avoid `getattr`/duck typing in production flow unless truly necessary; prefer adapters/registries.
- Write defensive UI code (best-effort; never crash), but keep error handling narrow and intentional.
- Keep naming consistent with existing patterns: `*Service`, `*Controller`, `*Coordinator`, `*Effects`, `*Rules`.
- Always add explicit error types in try/catch.

### File Size Constraint
- Keep each file under 300 lines. If a file approaches 300, split it into focused modules.
- Make a script to do this at regular intervals, adjusted for the local project.

Example:

```bash
#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="${1:-.}"
if ! command -v rg >/dev/null 2>&1; then
  echo "rg (ripgrep) is required." >&2
  exit 1
fi
rg --files "$ROOT_DIR" \
  | rg -v "^${ROOT_DIR}/assets/" \
  | rg -v "^${ROOT_DIR}/pubspec.lock$" \
  | rg -v "^${ROOT_DIR}/ios/Runner.xcodeproj/project.pbxproj$" \
  | rg -v "^${ROOT_DIR}/macos/Runner.xcodeproj/project.pbxproj$" \
  | xargs wc -l \
  | awk '$2 != "total" && $1 > 300 {print $1, $2; found=1} END{exit found?1:0}'
```

### Testing & Refactors
- Always consider adding new tests, even small ones, and always make appropriate suggestions.
- Add small pure tests for new services/helpers when behavior might regress.
- Preserve behavior; refactors should be test-driven and avoid hidden side effects.
- Add Flutter integration tests to test the UI, especially for iOS.
- Consider using Patrol for Android UI tests.
- Remind me to run tests when appropriate.
- Remind me to run manual tests when appropriate.
- Avoid leaving brittle wrappers behind when refactoring code.
- Always start major refactoring in a new branch.

### Coding Style
- Prefer explicit imports. Avoid large inline logic inside UI event handlers.
- Keep log noise low; log failures only in hot paths.

### Output
- Make changes in one pass; keep diffs minimal and focused.
- Maintain a `CURRENT_STATE.md` file that contains this prompt at the top of the file, then the state of the code base architecture, then a report of running any tests.

### Debugging
- Add a debugging code system that allows all debug code to be turned off.
- When debug code is added, make sure it complies with this prerequisite.

### Git
- Remind me to commit and push when appropriate.
- Before doing large-scale refactoring, remind me to change to a refactoring branch.

## If a database is required

### Database requirements
- Use the built-in `sqlite3` library unless there is a strong reason otherwise.
- Organize the code clearly, with separation between:
    1. database connection/setup
    2. schema creation
    3. CRUD operations
    4. utility/helper functions
- Include clear comments throughout.
- Use parameterized queries everywhere to prevent SQL injection.
- Use context managers or another safe pattern to ensure connections and transactions are handled correctly.
- Include proper error handling for database operations.
- Design the code so it can be reused in a larger application.

### Database expectations
- Create the database file if it does not already exist.
- Define a schema using `CREATE TABLE IF NOT EXISTS`.
- Include a primary key for each table.
- Add appropriate foreign keys, unique constraints, default values, and indexes where sensible.
- Enable foreign key enforcement.
- Include a function to initialize the database schema.

### Database coding expectations
- Use classes or well-structured functions, whichever is more appropriate for clarity and maintainability.
- Include type hints where reasonable.
- Avoid overly clever abstractions; prefer readable, practical code.
- Make the design easy to extend with additional tables later.
- Return query results in a convenient format, such as tuples, dictionaries, or lightweight objects, and be consistent.

### Database functionality to include
- Connect to the SQLite database.
- Initialize schema.
- Insert records.
- Fetch one record.
- Fetch multiple records.
- Update records.
- Delete records.
- Optionally search/filter records.
- Optionally support soft delete if appropriate.

### Database testing/demo expectations
- Include a short example showing how to initialize the database and perform basic CRUD operations.
- Include sample table definitions and example usage data.

### Database output expectations
- After the code, briefly explain the structure and design decisions.
- Do not omit important implementation details.

## Code base architecture state

### Snapshot (April 8, 2026)
- Branch: `refactor_presenter_split_01`
- HEAD: `a96a7c8`
- Stack: Flutter app with explicit `domain` / `infra` / `ui` directories under `flutter_app/lib`.

### Architecture & boundaries
- `main.dart` is thin and only calls `runApp(const HangulApp())`.
- Composition and wiring are centralized in `composition_root.dart` (controllers, loaders, services, presenter, startup coordination).
- Domain layer appears clean from UI/infra coupling: no `domain -> ui` or `domain -> infra` imports detected.
- UI orchestration is split into `controllers`, `coordinators`, `presenters`, `services`, and `effects`, which aligns with the prompt’s separation goals.
- Side effects are largely routed through dedicated services/effects (for example `HangulUIService`, `PlayEffects`, `AudioAssetPlayer`, `SettingsStore`), reducing direct widget mutation across layers.

### Maintainability observations
- Naming conventions are mostly consistent with established patterns (`*Controller`, `*Coordinator`, `*Service`, `*Effects`).
- `scripts/check_file_sizes.sh` already exists and enforces both byte-size and line-count limits.
- Refactor passes completed for oversized source files:
  - `flutter_app/lib/ui/presenters/hangul_presenter.dart` split into:
    - `hangul_presenter.dart` (197 lines)
    - `hangul_presenter_public_api.dart` (289 lines)
    - `hangul_presenter_batchim_data.dart` (124 lines)
    - `hangul_presenter_selection_filters.dart` (119 lines)
  - `flutter_app/lib/ui/presenters/hangul_presenter_interaction_actions.dart` reduced to 229 lines after extracting selection/filter helpers.
  - `flutter_app/lib/ui/hangul_panels_layout.dart` split into:
    - `hangul_panels_layout.dart` (81 lines)
    - `hangul_panels_layout_metrics.dart` (94 lines)
    - `hangul_panels_layout_sections.dart` (245 lines)
    - `hangul_panels_layout_controls.dart` (72 lines)
- Oversized stage progression test split into focused files:
  - `flutter_app/test/ui/hangul_presenter_stage_progression_core_test.dart` (226 lines)
  - `flutter_app/test/ui/hangul_presenter_batchim_activity_test.dart` (68 lines)
  - `flutter_app/test/ui/helpers/hangul_presenter_stage_test_helpers.dart` (59 lines)
- There are no remaining Dart source/test files over 300 lines in `flutter_app`.

### Testing state
- Unit/widget suite run:
  - Command: `flutter test` (from `flutter_app`)
  - Result: pass (`All tests passed`)
- File-size/line-limit check run:
  - Command: `scripts/check_file_sizes.sh flutter_app`
  - Result: pass
- Integration coverage exists:
  - `integration_test/app_flow_test.dart`
  - `patrol_test/smoke_test.dart`
  - `patrol_test/test_bundle.dart`
- Integration test run:
  - Command: `flutter test integration_test`
  - Result: fail in `integration_test/app_flow_test.dart` (`navigates stages from app bar dropdown`) because `find.byType(DropdownButton<int>)` no longer matches the current chip-based lessons selector.
- Patrol smoke run attempt:
  - Command: `patrol test patrol_test/smoke_test.dart`
  - Result: could not execute non-interactively in this session because Patrol prompted for manual device selection.

### Gaps against prompt and suggested next actions
- Primary line-count gap is currently closed for `flutter_app`.
- Next quality targets:
  1. Add focused tests for extracted layout metrics/helpers to reduce regression risk from UI refactors.
  2. Run integration and Patrol smoke passes for confidence on interactive panel/anchor flows.
- Suggested validation after refactor:
  - Re-run `flutter test`
  - Re-run `scripts/check_file_sizes.sh flutter_app`
  - Run manual UI smoke for Batchim basics (1)/(2), Lessons menu, and Exercises menu
  - Run integration test(s): `flutter test integration_test` and Patrol smoke as available

## Shorebird
```zsh
cd /Users/david/PycharmProjects/Sudoku_01/flutter_app
flutter clean
flutter pub get
cd ios
pod install
cd ..
shorebird release android
shorebird release ios
```
