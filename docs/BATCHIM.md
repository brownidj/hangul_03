# Hangul Flutter Project

## Implementation Plan (Batchim Basics)

### 1. Lock Scope + Stage Numbering
- Decide whether 받침 basics is:
- `9) 받침 basics` (recommended, minimal churn), or
- a true new `8)` (requires renumbering current `8) W-compounds (2)` and all tests/scripts).
- Update stage labels in `stage_flow_controller.dart` and any hardcoded stage-name expectations in tests/scripts.

### 2. Add a First-Class 받침 Data Model
- Introduce a small curated finals dataset (for this stage only): `ㄱ ㄴ ㄷ ㄹ ㅁ ㅂ ㅇ`.
- Add a new YAML file (e.g. `assets/data/finals.yaml`) containing:
- glyph
- final-sound bucket (`ㄱ/ㄴ/ㄷ/ㄹ/ㅁ/ㅂ/ㅇ`)
- IPA (`k̚ n t̚ l m p̚ ŋ`)
- learner hint text
- neutralization examples (`ㅅ/ㅈ/ㅊ/ㅌ/ㅎ -> ㄷ bucket`).
- Create an infra loader parallel to existing loaders (same style as `consonant_yaml_loader.dart`).

### 3. Extend Syllable Schema from CV to CVC
- Current system is CV-only (`consonant|vowel`) in `syllable_catalog.dart`.
- Add optional `final_consonant` to syllable rows and evolve keying to `consonant|vowel|final`.
- Keep backward compatibility for existing CV rows during migration.
- Add a focused set of CVC rows in `syllables.yaml` for the new stage rather than full combinatorial expansion.

### 4. Teach Final-Sound Neutralization Explicitly
- Add a normalization helper/service in domain:
- input: written final consonant
- output: audible final bucket (7 outcomes)
- include “ㄷ covers many spellings” mapping (`ㄷ, ㅌ, ㅅ, ㅆ, ㅈ, ㅊ, ㅎ`).
- Use this service for:
- display hint text in UI
- pronunciation metadata generation path (if present).

### 5. UI Flow Changes for C+V+(Final)
- Add a third selector/controller for final consonant (active only in batchim stage).
- Update presenter/coordinator flow to support selecting final consonant and composing CVC glyphs.
- Preserve current behavior outside batchim stage.
- Touchpoints likely include:
- `hangul_presenter.dart`
- `hangul_presenter_interaction_actions.dart`
- `hangul_state_coordinator.dart`

### 6. Stage Gating and Data Loading
- Wire stage scope so batchim stage loads:
- prior vowel/consonant scope (as today)
- plus new finals scope.
- Update stage/profile references in:
- `vowel_yaml_loader.dart` (if numbering changes)
- `generate_eum_yeok.py` stage profiles.

### 7. Tests (Must Update with Feature)
- Add/adjust tests for:
- final neutralization mapping (ㄷ bucket coverage)
- stage progression with new batchim stage label/index
- CVC catalog lookup behavior and backward compatibility with CV.
- Update existing stage-bound expectations in:
- `hangul_presenter_stage_progression_test.dart`
- `yaml_loader_test.dart`
- `syllable_yaml_loader_test.dart`
- `run_everything.sh` (plain-name stage test string).

### 8. Verification Pass
- Run:
- `flutter test test/ui/hangul_presenter_stage_progression_test.dart`
- `flutter test test/infra/yaml_loader_test.dart test/infra/syllable_yaml_loader_test.dart`
- `./scripts/check_file_sizes.sh flutter_app`
- Then update `CURRENT_STATE.md` with architecture/test results.

## Exercises (Short, High-Yield)

### A) Same Sound, Different Spelling (The “ㄷ bucket” reveal)
Have learners listen and choose: “Do these end the same?”

1. `옷 / 낮 / 꽃 / 빛`
- `옷` (`ㅅ`)
- `낮` (`ㅈ`)
- `꽃` (`ㅊ`)
- `빛` (`ㅊ`)
- Answer: yes — in isolation/end position they all end with a clipped t-like stop (`[t̚]`).

2. `끝 / 있 / 좋` (if you include `ㅎ` early)
- Answer: ends are still in the ㄷ-final family (though `ㅎ` has extra rules later; keep it as “often t-like at the end” for now).

UI hint: “Different letters at the bottom, but your mouth closes the same way: a cut-off ‘t’.”

### B) Contrast Sets (Teach the 7 outcomes by feel)
Pick one word for each bucket and drill: “Which ending do you hear?”

- ㄱ-final: `국` (`…[k̚]`)
- ㄴ-final: `눈` (`…[n]`)
- ㄷ-final: `옷` (`…[t̚]`)
- ㄹ-final: `발` (`…[l]`)
- ㅁ-final: `밤` (`…[m]`)
- ㅂ-final: `밥` (`…[p̚]`)
- ㅇ-final: `강` (`…[ŋ]`)

Task: play audio → learner taps one of 7 buttons: `ㄱ/ㄴ/ㄷ/ㄹ/ㅁ/ㅂ/ㅇ`.

### C) Minimal Pairs (Very app-friendly)
These pairs are great because only the 받침 changes:

- `밤 / 밥` (`ㅁ vs ㅂ`)
- `발 / 밤` (`ㄹ vs ㅁ`)
- `국 / 굴` (`ㄱ vs ㄹ`)
- `눈 / 눋` (rare) (better: `눈 / 눙` not standard)

So instead, use near-minimal common pairs:

- `강 / 감` (`ㅇ vs ㅁ`)
- `밥 / 박` (`ㅂ vs ㄱ`)
- `옷 / 온` (ㄷ-bucket vs ㄴ)

Task: “Which one ends with ‘m’ / ‘p’ / ‘ng’ / clipped ‘t’?”

### D) The One Rule You Teach Explicitly at Stage-8
A single, memorable rule before any liaison:

`받침 ㅅ/ㅆ/ㅈ/ㅊ/ㅌ/ㄷ/ㅎ → 끝소리 ㄷ (clipped ‘t’)`

Then immediately reinforce with A/B.
