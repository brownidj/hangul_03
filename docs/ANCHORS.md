# Anchoring

This document describes how anchor toggles work in the Hangul UI and how they interact with scope, controls, and persisted settings.

## Overview

There are three anchor toggles:

- leading consonant anchor
- Vertical vowel anchor
- Horizontal vowel anchor

At any moment, anchoring determines which panel controls are active for stepping through glyphs.

## Core State Rules

Anchor state is managed by `AnchorToggleState`:

- Turning on the leading consonant anchor forces both vowel anchors off.
- Toggling either vowel anchor forces the leading consonant anchor off.
- Both vowel anchors can be on at the same time.

This creates a mutually exclusive split between:

- Consonant-anchored mode (`leading consonant anchor = true`)
- Vowel-anchored mode (`leading consonant anchor = false` and at least one vowel anchor selected)

## Scope Synchronization

`ControlScopeController` keeps control scope and anchors aligned in both directions.

### Scope -> Anchors

When scope is set from dropdown or restored settings:

- `consonant` scope sets `leading consonant anchor = true`, vowel anchors off.
- `vowel` scope sets `leading consonant anchor = false` and preserves current vowel anchor selections.

### Anchors -> Scope

When anchors change:

- `leading consonant anchor = true` implies `ControlScope.consonant`
- `vertical || horizontal` implies `ControlScope.vowel`
- No implied scope when none are selected

When implied scope changes, scope is saved and stage navigation reset.

## UI Behavior

Anchors are shown as icon buttons in each relevant panel.

- Selected anchor is rendered as a dark/black-filled icon button.
- Unselected anchor is light.
- Long press shows tooltip guidance.

Control visibility:

- Leading consonant panel controls are shown when the leading consonant anchor is selected.
- Vertical/horizontal vowel controls are shown when at least one vowel anchor is selected.

Guard rails for vowel anchor buttons:

- A vowel anchor can be disabled when the opposite vowel panel is active and current state would create an invalid mixed interaction.

## What `<` and `>` Do in Each Anchor State

From the user perspective, `<` and `>` only appear on panels that are currently allowed to drive navigation.

### Leading consonant anchor selected (`leading consonant anchor = true`)

- `<` and `>` are shown on the leading consonant panel.
- Clicking them steps the leading consonant backward/forward.
- Both vowel panel `<` and `>` controls are hidden.

### Vowel-anchored (`leading consonant anchor = false`, at least one vowel anchor selected)

- `<` and `>` are shown on active vowel panel(s):
- Vertical panel controls are shown when the vertical panel is active.
- Horizontal panel controls are shown when the horizontal panel is active.
- Clicking vowel `<` or `>` steps vowel selection backward/forward.
- Leading consonant panel `<` and `>` controls are hidden.

### No anchors selected (`leading consonant anchor = false`, vertical vowel = false, horizontal vowel = false)

- No panel shows `<` or `>` controls.
- The user still sees anchor icons and can re-enable anchoring by clicking an anchor.

### Notes on what users observe while stepping

- Each click updates the composed Hangul glyph and pronunciation hints according to the new selection.
- In vowel-anchored states, stepping also resets play progression so playback sequencing stays aligned with the new vowel-driven navigation.

## Play and Coordination Side Effects

When anchor toggles change:

- UI is notified and refreshed.
- If a vowel anchor is selected, play state is reset (`StageFlowController.resetPlayState()`), ensuring sequence playback state stays consistent with vowel-anchored navigation.

## Terminating Anchor (Proposed Spec)

This section defines the intended behavior for adding an anchor to the terminating consonant panel.

### Availability

- Terminating anchor is shown only in Batchim basics stages (9 and 10).
- Leading anchor is disabled in `9) Batchim basics (1)` and enabled again in `10) Batchim basics (2)`.
- Vowel anchors are off and disabled in both Batchim basics stages.
- It is enabled only when the terminating panel is active.

### Anchor exclusivity

- Vowel anchors and consonant-family anchors are mutually exclusive.
- Consonant family allows one or both anchors at once:
- leading only, terminating only, or leading + terminating.
- Existing behavior where both vowel anchors can be selected together is preserved.

### `<` and `>` behavior when terminating is anchored

- Only the terminating panel shows `<` and `>` controls.
- Clicking `<` or `>` steps the final consonant selection backward/forward.
- Leading and vowel panel controls are hidden while terminating is the active anchor family.

### Scope interaction

- Terminating anchor does not introduce a new control scope.
- `ControlScope` remains consonant/vowel only.
- Terminating anchoring is treated as navigation mode, not scope mode.

### Play/state interaction

- Selecting terminating anchor resets play progression (same intent as vowel anchor reset).
- Stepping finals while terminating-anchored also resets play progression.

### Persistence

- Persist as `terminating_anchor_selected`.
- Default on first launch: `false`.
- Auto-clear when leaving Batchim basics stages or when terminating panel is deactivated.

## Persistence

Anchor selections are persisted in `SettingsStore`:

- `leading_anchor_selected`
- `vertical_vowel_anchor_selected`
- `horizontal_vowel_anchor_selected`

On app startup, settings are loaded and applied through `HangulPresenter.applySettings(...)`. Defaults are:

- `leading consonant anchor = true`
- `vertical vowel = false`
- `horizontal vowel = false`

After applying anchors from settings, scope is synchronized from anchors so scope reflects the restored anchor state.
