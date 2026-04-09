# Air Prompt for Software Architecture and Air Tasks

```md
# Project Instructions

## Purpose
These instructions define the default engineering rules for this repository. Treat them as the standing constraints for all refactors, features, and bug fixes unless a task explicitly overrides them.

## Instruction Priority
Apply these in this order:
1. repo-wide invariants in this file
2. task-specific constraints in the active Air task brief
3. preferred patterns in this file where they do not conflict with higher-priority instructions
4. optional suggestions only when they improve the design without increasing architectural drift

If two instructions appear to conflict, stop and report rather than guessing.

## Architecture

- Enforce explicit boundaries between UI, domain, application/orchestration, and infrastructure.
- Reflect those boundaries in the directory structure.
- Do not dump new files into the project root. Keep only `main.py` or `main.dart` at the root entry point.
- `main.py` / `main.dart` must remain a composition root only.
- `main.py` / `main.dart` must not contain domain logic, infrastructure logic, or feature-specific UI wiring beyond bootstrap/composition.
- Domain code must not import UI or infrastructure.
- Application/orchestration code may coordinate domain and infrastructure, but should remain thin and explicit.
- Infrastructure must depend on stable boundaries or interfaces where appropriate rather than pulling the core toward concrete implementation details.
- Prefer thin orchestrators and small, focused services.
- Use explicit service helpers for UI side effects.
- Avoid direct dialog/widget mutation across layers; use adapters, services, or explicit state helpers instead.
- Keep init/builders as composition roots; do not leak business logic into UI builders.
- Prefer explicit dependencies via small services, dataclasses, repositories, adapters, or interfaces rather than hidden attribute reach-through.

## Domain-Centred Design

- Make the domain model the stable centre of the system.
- Prefer explicit domain concepts, rules, invariants, transformations, and state transitions over scattered procedural logic.
- Keep business rules in domain or application code, not in widgets, dialogs, persistence helpers, or bootstrap files.
- For rule-heavy projects, prefer pure domain functions or focused domain services.
- If a project has a specialised rule system, keep that logic cohesive and central rather than distributing it through unrelated helpers.

## Cohesion and Coupling

- Prefer high cohesion and low coupling.
- Group code by responsibility, feature, or stable concept, not by convenience.
- Do not create arbitrary helper bins or split files only to satisfy size limits.
- A module should contain closely related responsibilities and expose a small, clear surface to the rest of the system.
- Prefer local change: organise code so common feature changes are confined to a small number of modules.

## Interfaces and Encapsulation

- Define narrow public interfaces between layers and components.
- Hide implementation details where possible.
- Keep internal helpers internal unless there is a clear cross-module need.
- Do not leak internal state, toolkit-specific objects, or persistence details across architectural boundaries.
- Prefer stable contracts at seams such as repositories, adapters, state services, controllers, or domain interfaces.

## Readability and Maintainability

- Prefer short, clear functions with a single responsibility.
- Extract helpers when logic grows, but only when the extraction improves responsibility boundaries and readability.
- Avoid `getattr`, duck typing, or hidden runtime reach-through in production flow unless there is a strong reason.
- Prefer explicit adapters, registries, or typed interfaces.
- Write defensive UI code on a best-effort basis so the app does not crash unnecessarily.
- Keep error handling narrow and intentional.
- Keep naming consistent with existing patterns, such as:
  - `*Service`
  - `*Controller`
  - `*Coordinator`
  - `*Effects`
  - `*Rules`
  - `*Repository`
  - `*Adapter`
- Use explicit error types in exception handling; do not catch broadly unless required at a boundary.

## State Ownership and Event Flow

- Keep state ownership explicit.
- Prefer a single clear owner for mutable state within a feature or flow.
- Make state transitions and event flow easy to trace.
- Keep async orchestration and lifecycle-sensitive state changes out of widgets/dialogs where practical.
- Do not mix rendering concerns with nontrivial state-transition logic.

## Replaceability and Dependency Direction

- Design volatile details so they can be replaced with minimal impact on the core.
- Storage, network clients, TTS providers, external tools, UI services, and platform integrations should be swappable behind clear boundaries where practical.
- Prefer dependency inversion where it materially improves stability and testability.
- The stable core should not depend directly on volatile implementation details unless there is a strong, explicit reason.

## File Size

- Keep each source file under 300 lines where practical.
- If a file approaches 300 lines, split it into focused modules.
- Do not split purely to reduce line count; split by responsibility, interface, or feature boundary.

## File Size Check Script

Use a local project script to flag oversized files.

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

## Testing and Refactoring

- Preserve behavior during refactors.
- Prefer test-driven refactors when practical.
- Add focused tests for extracted helpers, services, or rules when behavior could regress.
- Avoid leaving brittle compatibility wrappers behind after refactors unless they are required by external callers.
- For Flutter projects, add integration tests for important UI flows when appropriate.
- Consider Patrol for Android UI testing where it adds value.
- At the end of a task, report:
    - tests run
    - tests not run
    - recommended manual checks

## Coding Style

- Prefer explicit imports.
- Avoid large inline logic inside UI event handlers.
- Keep logs quiet in normal flow.
- Log failures or important boundary events, especially in hot paths or failure-prone integrations.

## Debugging

- Any debug system added to the project must be centrally switchable off.
- Do not scatter always-on debug prints through production code.
- New debug code must comply with the project’s debug toggle system.

## Git Workflow

- For major refactors, prefer a dedicated refactoring branch.
- At the end of a task, report suggested git next steps:
    - branch recommendation if relevant
    - commit recommendation
    - push recommendation

## Current State File

- Maintain a `CURRENT_STATE.md` file.
- It should contain:
    1. a concise architecture summary
    2. key module boundaries
    3. known technical debt or active refactor notes
    4. a report of tests run for the latest significant task

Do not paste full standing instructions into `CURRENT_STATE.md` unless explicitly requested.

## Database Rules

Use the built-in `sqlite3` library unless there is a strong reason not to.

### Database Structure

Organize database code with clear separation between:
- connection and setup
- schema creation or migrations
- CRUD operations
- helper or utility functions

Design database code so it can be reused in a larger application.

### Database Safety

- Use parameterized queries everywhere.
- Use context managers or another safe pattern for connection and transaction handling.
- Enable foreign key enforcement.
- Include narrow, intentional database error handling.
- Avoid overly clever abstractions; prefer readability and maintainability.

### Database Schema

- Create the database file if it does not already exist.
- Define schema with `CREATE TABLE IF NOT EXISTS`.
- Include a primary key for each table.
- Add foreign keys, unique constraints, default values, and indexes where sensible.
- Make the design easy to extend with additional tables later.

### Database API Design

- Use classes or well-structured functions, whichever is clearer.
- Include type hints where reasonable.
- Return results in one consistent format, such as tuples, dictionaries, or lightweight objects.

### Database Functionality

Where relevant, support:
- connect
- initialize schema
- insert
- fetch one
- fetch many
- update
- delete
- optional search/filter
- optional soft delete if appropriate

### Database Output Expectations

When implementing database work:
- include a short example of initialization and basic CRUD usage
- include sample table definitions and example usage data where appropriate
- briefly explain structure and design decisions after the code
- do not omit important implementation details

## Agent Behavior for Risky Changes

Stop and report instead of guessing when:
- a required architecture boundary is unclear
- a refactor appears to require behavior changes not requested
- a database change appears destructive or ambiguous
- existing schema or ownership of a module is unclear
- the requested change conflicts with these standing instructions
```

---

## Reusable Air task brief template

```md
# Task Brief

## Objective
[State exactly what should change.]

Example:
Refactor the category manager flow to enforce UI/domain/infrastructure separation without changing user-visible behavior.

## Scope
You may modify only:
- [folder/file 1]
- [folder/file 2]
- [tests folder]

Do not modify:
- [protected folder/file 1]
- [protected folder/file 2]

## Standing Rules
Follow the repository instructions in `AGENTS.md`.

In particular:
- keep `main.py` / `main.dart` as a composition root only
- domain must not import UI or infrastructure
- keep files under 300 lines where practical
- use focused services/adapters instead of cross-layer widget mutation
- preserve behavior

## Required Deliverables
- minimal, focused diff
- updated code structure in the scoped area
- added/updated tests for extracted logic where appropriate
- updated `CURRENT_STATE.md` with:
  - architecture note
  - files/modules affected
  - tests run
  - recommended manual checks

## Database Constraints
[Include this section only if the task touches persistence.]

- Use built-in `sqlite3` unless explicitly told otherwise.
- Keep separation between connection/setup, schema, CRUD, and helpers.
- Use parameterized queries everywhere.
- Enable foreign key enforcement.
- Use `CREATE TABLE IF NOT EXISTS` for schema initialization.
- Do not make destructive schema changes unless explicitly authorized.
- Do not rename or drop tables/columns unless explicitly authorized.
- If schema changes are needed, keep them explicit and easy to review.
- Preserve existing behavior unless the task explicitly requests a behavior change.

## Acceptance Criteria
- [criterion 1]
- [criterion 2]
- [criterion 3]

Example:
- category manager UI behavior remains unchanged
- domain logic is extracted from UI classes
- no domain module imports UI or infrastructure
- all touched files remain under 300 lines where practical
- focused tests cover extracted pure logic

## Verification
Run or recommend the smallest relevant verification set.

Example:
- unit tests for touched domain/services modules
- existing integration tests for the affected feature
- file-size check script
- manual smoke checks for the affected UI flow

## Output Format
At the end, provide:
1. summary of changes
2. list of files changed
3. tests run
4. tests not run
5. recommended manual checks
6. git next steps

## Stop Conditions
Stop and report instead of guessing if:
- the architecture boundary is unclear
- a protected file needs to change
- a destructive DB change appears necessary
- the requested behavior conflicts with the existing app behavior
- there is no safe way to preserve behavior within scope
```

---

## Example Air task brief for a refactor with SQLite work

```md
# Task Brief

## Objective
Refactor the persistence layer for saved study sessions so that database setup, schema definition, and CRUD operations are separated into focused modules, without changing user-visible behavior.

## Scope
You may modify only:
- `lib/features/study_sessions/**`
- `lib/shared/db/**`
- `test/**` related to study sessions and database helpers
- `CURRENT_STATE.md`

Do not modify:
- `main.dart`
- unrelated feature folders
- platform project files unless required for an existing test harness

## Standing Rules
Follow `AGENTS.md`.

In particular:
- keep `main.dart` as composition root only
- domain must not import UI or infrastructure
- prefer small services/helpers over large orchestrators
- keep files under 300 lines where practical
- preserve behavior

## Required Deliverables
- separate modules for:
  - database connection/setup
  - schema initialization
  - CRUD operations
  - small database helpers
- minimal diff
- focused tests for extracted pure logic and DB helpers
- updated `CURRENT_STATE.md`

## Database Constraints
- Use built-in `sqlite3`.
- Create the database file if it does not already exist.
- Enable foreign key enforcement.
- Use `CREATE TABLE IF NOT EXISTS`.
- Use parameterized queries everywhere.
- Use safe connection/transaction handling.
- Include primary keys and sensible indexes/constraints.
- Do not introduce destructive schema changes.
- Return rows in one consistent format.
- Keep the design easy to extend with additional tables later.

## Acceptance Criteria
- persistence code is split into clear modules
- session save/load/update/delete behavior remains unchanged
- schema initialization is explicit and reusable
- all SQL uses parameterized queries
- tests cover key CRUD behavior and schema initialization
- touched files remain under 300 lines where practical

## Verification
- run relevant unit tests for persistence and domain helpers
- run feature tests for saved study sessions if present
- run the file-size check script
- recommend manual checks for save, reopen, edit, and delete flows

## Output Format
At the end, provide:
1. summary of changes
2. files changed
3. tests run
4. tests not run
5. recommended manual checks
6. git next steps

## Stop Conditions
Stop and report if:
- existing schema is ambiguous
- preserving behavior requires destructive schema changes
- unrelated modules outside scope appear necessary
- there is no safe consistent row format already established
```

## How I would use this in practice

Put the first block into `AGENTS.md`.

Then, for each Air run, use a task brief like the template or example above, narrowed to one feature or one refactor slice at a time.

For large work, start with a planning brief such as:

```md
Produce a refactor plan only. Do not edit files yet.
Map the current architecture for [feature/module], identify violations of `AGENTS.md`, propose a minimal-step refactor sequence, and list the exact files that should change.
```

That will fit Air much better than asking it to absorb one giant mixed policy-and-task prompt.
# Air Prompt Split Tailored for Hangul and Flutter Projects

This version adapts the earlier split specifically for your PyQt Hangul projects and your Flutter mobile projects.

## Option A: `AGENTS.md` for Hangul / PyQt Projects

```md
# Project Instructions

## Purpose
These instructions define the standing engineering rules for this Hangul / PyQt repository. Apply them to refactors, features, and bug fixes unless a task explicitly overrides them.

## Architecture

- Enforce explicit boundaries between UI, domain, application/orchestration, and infrastructure.
- Reflect those boundaries in the directory structure.
- Keep only the entry point at the project root where practical; do not dump new modules into the root.
- `main.py` must not contain domain logic, infrastructure logic, or detailed UI wiring beyond the composition root.
- Domain code must not import UI code.
- Domain code must not import infrastructure directly.
- Prefer thin orchestrators and small focused services.
- UI widgets and dialogs should delegate behavior to helpers, services, presenters, or controllers instead of carrying large inline logic.
- Avoid direct cross-layer mutation of widgets or dialog state; use explicit UI services, adapters, or state services.
- Keep builders/bootstrap code as composition roots only.
- Prefer explicit dependencies via small services, dataclasses, or adapters instead of hidden attribute reach-through.

## Recommended Repository Shape

Use or move toward a structure like:

- `app/` for UI composition, window wiring, and UI-facing services
- `domain/` for pure rules, classification, composition, validation, and other business logic
- `infra/` for persistence, file IO, path helpers, external integrations, and other infrastructure concerns
- `tests/` for unit, integration, and UI tests

If an `application/` layer exists, use it for orchestration/state transitions between UI and domain.

## Readability and Maintainability

- Prefer short, clear functions with a single responsibility.
- Extract helpers when logic grows.
- Avoid `getattr`, duck typing, and hidden runtime reach-through in production flow unless there is a strong reason.
- Prefer explicit adapters, registries, or typed interfaces.
- Write defensive UI code on a best-effort basis so the app fails gracefully rather than crashing unnecessarily.
- Keep error handling narrow and intentional.
- Keep naming consistent with existing patterns such as:
  - `*Service`
  - `*Controller`
  - `*Coordinator`
  - `*Effects`
  - `*Rules`
  - `*Adapter`
- Use explicit error types in exception handling where practical.

## File Size

- Keep each source file under 300 lines where practical.
- If a file approaches 300 lines, split it into focused modules.
- Large UI files should be split by responsibility rather than by arbitrary helper dumping.

## File Size Check Script

Use a local project script to flag oversized files.

```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-.}"

if ! command -v rg >/dev/null 2>&1; then
  echo "rg (ripgrep) is required." >&2
  exit 1
fi

rg --files "$ROOT_DIR" \
  | rg -v "^.*/\.venv/" \
  | rg -v "^.*/__pycache__/" \
  | rg -v "^.*/\.pytest_cache/" \
  | xargs wc -l \
  | awk '$2 != "total" && $1 > 300 {print $1, $2; found=1} END{exit found?1:0}'
```

## Testing and Refactoring

- Preserve behavior during refactors.
- Prefer test-driven refactors when practical.
- Add focused pure tests for extracted helpers, services, rules, and reducers when behavior could regress.
- Keep UI tests focused on real user-facing behavior, not incidental implementation detail.
- Prefer pure-domain extraction before adding more UI complexity.
- Avoid leaving brittle wrappers behind after refactors unless they are required for compatibility.
- At the end of a task, report:
  - tests run
  - tests not run
  - recommended manual checks

## PyQt / UI-Specific Guidance

- Keep widget construction, signal wiring, rendering helpers, and behavioral logic separated where practical.
- Prefer reusable UI helpers for repeated widget setup.
- Avoid burying business rules in slots or signal handlers.
- Keep dialog/window code thin; move logic into services, controllers, or state helpers.
- Where possible, keep Qt-specific objects out of pure domain code.
- Prefer deterministic UI text and flows when tests rely on exact behavior.

## Coding Style

- Prefer explicit imports.
- Avoid large inline logic inside signal handlers or button callbacks.
- Keep logs quiet in normal flow.
- Log failures and important boundary events, especially around IO, UI loading, persistence, and external tools.

## Debugging

- Any debug system added to the project must be centrally switchable off.
- Do not scatter always-on debug prints through production code.
- New debug code must comply with the project’s debug toggle system.

## Git Workflow

- For major refactors, prefer a dedicated refactoring branch.
- At the end of a task, report suggested git next steps:
  - branch recommendation if relevant
  - commit recommendation
  - push recommendation

## Current State File

- Maintain a `CURRENT_STATE.md` file.
- It should contain:
  1. a concise architecture summary
  2. key module boundaries
  3. known technical debt or active refactor notes
  4. a report of tests run for the latest significant task

Do not paste full standing instructions into `CURRENT_STATE.md` unless explicitly requested.

## Agent Behavior for Risky Changes

Stop and report instead of guessing when:
- a required architecture boundary is unclear
- a refactor appears to require behavior changes not requested
- test expectations appear tightly coupled to current implementation details
- UI/resource ownership is unclear
- the requested change conflicts with these standing instructions
```

---

## Option B: `AGENTS.md` for Flutter Projects

```md
# Project Instructions

## Purpose
These instructions define the standing engineering rules for this Flutter repository. Apply them to refactors, features, and bug fixes unless a task explicitly overrides them.

## Architecture

- Enforce explicit boundaries between presentation/UI, domain, application/orchestration, and infrastructure/data layers.
- Reflect those boundaries in the directory structure.
- Do not dump new files into the project root.
- `main.dart` must remain a composition root and app bootstrap only.
- `main.dart` must not contain business logic, persistence logic, or feature-specific UI wiring beyond bootstrap/composition.
- Domain code must not import Flutter UI.
- Domain code must not import infrastructure directly.
- Prefer thin coordinators/orchestrators and small focused services.
- Keep widgets lean; move nontrivial behavior out of widget classes where practical.
- Avoid direct cross-layer mutation; prefer explicit services, controllers, view models, or state notifiers appropriate to the existing project style.
- Keep feature boundaries explicit.

## Recommended Repository Shape

Use or move toward a structure like:

- `lib/features/...` for feature-specific presentation/application/domain/data code
- `lib/shared/...` for shared infrastructure, shared widgets, helpers, and cross-cutting services
- `test/` for unit/widget/integration tests
- `integration_test/` for end-to-end or flow-level tests where used

If the project already uses a feature-first structure, preserve it.

## Readability and Maintainability

- Prefer short, clear functions with a single responsibility.
- Extract helpers when logic grows.
- Avoid hidden reach-through and overly dynamic patterns in production flow unless there is a strong reason.
- Prefer explicit dependencies.
- Keep error handling narrow and intentional.
- Keep naming consistent with existing patterns such as:
  - `*Service`
  - `*Controller`
  - `*Coordinator`
  - `*Notifier`
  - `*Repository`
  - `*Effects`
  - `*Rules`
- Use explicit exception/error types where practical.

## File Size

- Keep each source file under 300 lines where practical.
- If a file approaches 300 lines, split it into focused modules.
- Large widgets should be split by responsibility rather than by arbitrary helper dumping.

## File Size Check Script

Use a local project script to flag oversized files.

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
  | rg -v "^${ROOT_DIR}/build/" \
  | rg -v "^${ROOT_DIR}/pubspec.lock$" \
  | rg -v "^${ROOT_DIR}/ios/Runner.xcodeproj/project.pbxproj$" \
  | rg -v "^${ROOT_DIR}/macos/Runner.xcodeproj/project.pbxproj$" \
  | xargs wc -l \
  | awk '$2 != "total" && $1 > 300 {print $1, $2; found=1} END{exit found?1:0}'
```

## Testing and Refactoring

- Preserve behavior during refactors.
- Prefer test-driven refactors when practical.
- Add focused unit tests for extracted services, rules, repositories, and pure helpers when behavior could regress.
- Add widget tests for important UI behavior when practical.
- Add integration tests for important end-to-end flows when practical.
- For Android UI testing, consider Patrol when it materially improves confidence.
- At the end of a task, report:
  - tests run
  - tests not run
  - recommended manual checks, including device/platform-specific checks if relevant

## Flutter-Specific Guidance

- Keep build methods lean.
- Avoid large inline callback logic inside widgets.
- Extract repeated UI sections into focused widgets.
- Move business rules out of widgets and into services, controllers, notifiers, repositories, or domain rules.
- Keep platform concerns isolated.
- Be careful with async UI flows, mounted checks, and lifecycle-sensitive state changes.
- Preserve existing project state-management style unless the task explicitly calls for changing it.

## Database Rules

Use the built-in `sqlite3` library only if this project genuinely uses a Python-side SQLite toolchain. For normal Flutter app persistence, preserve the project’s existing persistence approach unless the task explicitly requires a change.

If SQLite is being implemented directly for the Flutter-side architecture, keep clear separation between:
- connection/setup
- schema creation or migrations
- CRUD operations
- helper/utility functions

If a repository pattern already exists, keep DB-specific details behind repository or data-source boundaries.

## Coding Style

- Prefer explicit imports.
- Avoid large inline logic inside widget callbacks.
- Keep logs quiet in normal flow.
- Log failures and important boundary events, especially around storage, network, audio, TTS, routing, and platform channels.

## Debugging

- Any debug system added to the project must be centrally switchable off.
- Do not scatter always-on debug prints through production code.
- New debug code must comply with the project’s debug toggle system.

## Git Workflow

- For major refactors, prefer a dedicated refactoring branch.
- At the end of a task, report suggested git next steps:
  - branch recommendation if relevant
  - commit recommendation
  - push recommendation

## Current State File

- Maintain a `CURRENT_STATE.md` file.
- It should contain:
  1. a concise architecture summary
  2. key module boundaries
  3. known technical debt or active refactor notes
  4. a report of tests run for the latest significant task

Do not paste full standing instructions into `CURRENT_STATE.md` unless explicitly requested.

## Agent Behavior for Risky Changes

Stop and report instead of guessing when:
- a required architecture boundary is unclear
- a refactor appears to require behavior changes not requested
- state-management ownership is unclear
- platform-specific behavior may be affected without a safe way to verify it
- the requested change conflicts with these standing instructions
```

---

## Reusable Air Task Brief Template for Hangul / PyQt

```md
# Task Brief

## Objective
[State exactly what should change.]

Example:
Refactor the Hangul classification flow so that block classification and syllable composition logic live in `domain/`, while UI windows and dialogs remain thin and user-visible behavior stays unchanged.

## Scope
You may modify only:
- [folder/file 1]
- [folder/file 2]
- [tests folder]
- `CURRENT_STATE.md`

Do not modify:
- [protected folder/file 1]
- [protected folder/file 2]

## Standing Rules
Follow the repository instructions in `AGENTS.md`.

In particular:
- keep `main.py` as a composition root only
- domain must not import UI or infrastructure
- keep files under 300 lines where practical
- keep dialog/window code thin
- preserve behavior

## Required Deliverables
- minimal, focused diff
- extracted pure logic moved into `domain/` or another appropriate non-UI layer
- added/updated tests for extracted logic where appropriate
- updated `CURRENT_STATE.md` with:
  - architecture note
  - files/modules affected
  - tests run
  - recommended manual checks

## Acceptance Criteria
- user-visible behavior remains unchanged
- domain logic is extracted from UI classes where in scope
- no new cross-layer imports violate architecture boundaries
- touched files remain under 300 lines where practical
- focused tests cover extracted pure logic

## Verification
- run relevant unit tests for touched domain/services modules
- run relevant UI tests where present
- run the file-size check script
- recommend manual checks for the affected window/dialog/flow

## Output Format
At the end, provide:
1. summary of changes
2. list of files changed
3. tests run
4. tests not run
5. recommended manual checks
6. git next steps

## Stop Conditions
Stop and report instead of guessing if:
- the architecture boundary is unclear
- a protected file needs to change
- UI/resource ownership is unclear
- preserving behavior appears unsafe within the requested scope
```

---

## Reusable Air Task Brief Template for Flutter

```md
# Task Brief

## Objective
[State exactly what should change.]

Example:
Refactor the TTS playback flow so that widget code remains thin, playback orchestration is isolated in services/controllers, and user-visible behavior on iOS and Android remains unchanged.

## Scope
You may modify only:
- [folder/file 1]
- [folder/file 2]
- [tests folder]
- `CURRENT_STATE.md`

Do not modify:
- [protected folder/file 1]
- [protected folder/file 2]

## Standing Rules
Follow the repository instructions in `AGENTS.md`.

In particular:
- keep `main.dart` as a composition root only
- domain must not import UI or infrastructure directly
- keep files under 300 lines where practical
- keep widgets lean
- preserve behavior

## Required Deliverables
- minimal, focused diff
- extracted non-UI logic moved into appropriate services/controllers/notifiers/repositories
- added/updated tests for extracted logic where appropriate
- updated `CURRENT_STATE.md` with:
  - architecture note
  - files/modules affected
  - tests run
  - recommended manual checks

## Acceptance Criteria
- user-visible behavior remains unchanged
- widget code is thinner in the scoped area
- business logic is extracted from widgets where in scope
- no new architecture-boundary violations are introduced
- touched files remain under 300 lines where practical
- focused tests cover extracted logic

## Verification
- run relevant unit tests for touched services/helpers/notifiers/repositories
- run relevant widget tests and integration tests where present
- run the file-size check script
- recommend manual checks for affected iOS/Android flows

## Output Format
At the end, provide:
1. summary of changes
2. list of files changed
3. tests run
4. tests not run
5. recommended manual checks
6. git next steps

## Stop Conditions
Stop and report instead of guessing if:
- the architecture boundary is unclear
- a protected file needs to change
- platform-specific behavior may change without a safe verification path
- preserving behavior appears unsafe within the requested scope
```

---

## Example Hangul / PyQt Air Task Brief

```md
# Task Brief

## Objective
Refactor the main window flow so that Hangul block classification, vowel branching rules, and syllable composition logic live outside the UI layer, without changing current user-visible behavior.

## Scope
You may modify only:
- `app/**`
- `domain/**`
- `tests/**` related to classification/composition/ui behavior
- `CURRENT_STATE.md`

Do not modify:
- project packaging files
- unrelated assets
- unrelated experiments or legacy folders

## Standing Rules
Follow `AGENTS.md`.

In particular:
- keep `main.py` as composition root only
- domain must not import UI or infrastructure
- keep files under 300 lines where practical
- keep UI classes thin
- preserve behavior

## Required Deliverables
- extract pure Hangul classification/composition logic into non-UI modules
- reduce inline logic in UI classes in the scoped area
- keep diffs minimal and focused
- add focused tests for extracted logic
- update `CURRENT_STATE.md`

## Acceptance Criteria
- user-visible behavior remains unchanged
- classification/composition logic is no longer embedded in UI classes where in scope
- tests cover extracted pure logic
- no new architecture boundary violations are introduced
- touched files remain under 300 lines where practical

## Verification
- run relevant unit tests for domain logic
- run relevant UI tests if present
- run the file-size check script
- recommend manual checks for the affected flow

## Output Format
At the end, provide:
1. summary of changes
2. files changed
3. tests run
4. tests not run
5. recommended manual checks
6. git next steps

## Stop Conditions
Stop and report if:
- existing UI behavior is more tightly coupled than expected
- moving logic safely would require broader architectural changes outside scope
- a reliable verification path is missing
```

---

## Example Flutter Air Task Brief

```md
# Task Brief

## Objective
Refactor the audio/TTS playback flow so that widget code remains thin, TTS orchestration and delays are handled in dedicated services/controllers, and user-visible behavior remains unchanged on iOS and Android.

## Scope
You may modify only:
- `lib/features/**` in the affected feature area
- `lib/shared/**` in the affected helper/service area
- `test/**` and `integration_test/**` related to playback/TTS
- `CURRENT_STATE.md`

Do not modify:
- `main.dart`
- unrelated feature folders
- platform project files unless required for an existing test harness

## Standing Rules
Follow `AGENTS.md`.

In particular:
- keep `main.dart` as composition root only
- keep widgets lean
- preserve existing project state-management style
- preserve behavior

## Required Deliverables
- extract non-UI playback/TTS orchestration into focused services/controllers/notifiers
- keep diffs minimal and focused
- add focused tests for extracted logic where appropriate
- update `CURRENT_STATE.md`

## Acceptance Criteria
- user-visible behavior remains unchanged
- playback/delay logic is no longer embedded in widgets where in scope
- no new architecture-boundary violations are introduced
- touched files remain under 300 lines where practical
- focused tests cover extracted logic

## Verification
- run relevant unit tests
- run relevant widget/integration tests where present
- run the file-size check script
- recommend manual checks on affected iOS/Android flows

## Output Format
At the end, provide:
1. summary of changes
2. files changed
3. tests run
4. tests not run
5. recommended manual checks
6. git next steps

## Stop Conditions
Stop and report if:
- platform-specific behavior may change without a safe verification path
- existing flow ownership is too unclear for a safe bounded refactor
- broader unrelated architectural change appears necessary
```

---

## How I Would Use This

For a Hangul / PyQt repo:
- use the Hangul / PyQt `AGENTS.md`
- run small, bounded task briefs against one flow, dialog, or domain slice at a time

For a Flutter repo:
- use the Flutter `AGENTS.md`
- run small, bounded task briefs against one feature flow at a time

For either project type, start major work with a planning-only brief such as:

```md
Produce a refactor plan only. Do not edit files yet.
Map the current architecture for [feature/module], identify violations of `AGENTS.md`, propose a minimal-step refactor sequence, and list the exact files that should change.
```

That will fit Air much better than a single giant mixed policy-and-task prompt.