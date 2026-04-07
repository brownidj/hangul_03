#!/usr/bin/env python3
from __future__ import annotations

import argparse
import csv
from pathlib import Path
from typing import Any

import yaml

VOWEL_STAGES_STAGE_9 = {
    "1",
    "2",
    "brightened",
    "y_vowels_1",
    "y_vowels_2",
    "w_compounds_1",
    "w_compounds_2",
}
CONSONANT_STAGES_STAGE_9 = {"base", "aspirated"}
FINAL_STAGE_BATCHIM = "batchim_basics"


def parse_args() -> argparse.Namespace:
    repo_root = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(
        description="Check Stage 9 batchim audio coverage against audio_index.yaml.",
    )
    parser.add_argument(
        "--assets-root",
        type=Path,
        default=repo_root / "flutter_app" / "assets",
    )
    parser.add_argument(
        "--wpm",
        type=int,
        default=120,
        help="Target WPM to validate.",
    )
    parser.add_argument(
        "--max-missing",
        type=int,
        default=30,
        help="Maximum missing rows to print.",
    )
    parser.add_argument(
        "--voice",
        default="ko-KR-Wavenet-A",
        help="Voice folder/name used for suggested output paths.",
    )
    parser.add_argument(
        "--write-missing-csv",
        type=Path,
        help="Optional path to write missing Stage 9 targets as CSV.",
    )
    return parser.parse_args()


def load_yaml(path: Path) -> dict[str, Any]:
    if not path.exists():
        raise FileNotFoundError(f"Missing YAML file: {path}")
    doc = yaml.safe_load(path.read_text(encoding="utf-8"))
    if not isinstance(doc, dict):
        raise ValueError(f"Expected mapping at top-level: {path}")
    return doc


def extract_glyphs(
    doc: dict[str, Any],
    root_key: str,
    stage_key: str,
    stages: set[str],
) -> set[str]:
    rows = doc.get(root_key)
    if not isinstance(rows, list):
        raise ValueError(f"Expected list at '{root_key}'")
    glyphs: set[str] = set()
    for row in rows:
        if not isinstance(row, dict):
            continue
        stage = str(row.get(stage_key, "")).strip()
        glyph = str(row.get("glyph", "")).strip()
        if stage in stages and glyph:
            glyphs.add(glyph)
    return glyphs


def extract_batchim_finals(doc: dict[str, Any]) -> set[str]:
    rows = doc.get("finals")
    if not isinstance(rows, list):
        raise ValueError("Expected list at 'finals'")
    out: set[str] = set()
    for row in rows:
        if not isinstance(row, dict):
            continue
        stage = str(row.get("teaching_stage", "")).strip()
        glyph = str(row.get("glyph", "")).strip()
        if stage == FINAL_STAGE_BATCHIM and glyph:
            out.add(glyph)
    return out


def collect_expected_stage9_batchim(
    syllables_doc: dict[str, Any],
    consonants: set[str],
    vowels: set[str],
    finals: set[str],
) -> list[dict[str, str]]:
    rows = syllables_doc.get("syllables")
    if not isinstance(rows, list):
        raise ValueError("Expected list at 'syllables'")
    expected: list[dict[str, str]] = []
    for row in rows:
        if not isinstance(row, dict):
            continue
        consonant = str(row.get("consonant", "")).strip()
        vowel = str(row.get("vowel", "")).strip()
        final = str(row.get("final_consonant", "")).strip()
        glyph = str(row.get("glyph", "")).strip()
        if not final:
            continue
        if consonant not in consonants or vowel not in vowels or final not in finals:
            continue
        expected.append(
            {
                "glyph": glyph,
                "consonant": consonant,
                "vowel": vowel,
                "final": final,
            }
        )
    expected.sort(key=lambda r: (r["consonant"], r["vowel"], r["final"]))
    return expected


def main() -> int:
    args = parse_args()
    assets_root = args.assets_root.resolve()
    data_root = assets_root / "data"
    audio_root = assets_root / "audio"
    consonants_doc = load_yaml(data_root / "consonants.yaml")
    vowels_doc = load_yaml(data_root / "vowels.yaml")
    finals_doc = load_yaml(data_root / "finals.yaml")
    syllables_doc = load_yaml(data_root / "syllables.yaml")
    audio_index_doc = load_yaml(data_root / "audio_index.yaml")

    consonants = extract_glyphs(
        consonants_doc,
        root_key="consonants",
        stage_key="teaching_stage",
        stages=CONSONANT_STAGES_STAGE_9,
    )
    vowels = extract_glyphs(
        vowels_doc,
        root_key="vowels",
        stage_key="teaching_stage",
        stages=VOWEL_STAGES_STAGE_9,
    )
    finals = extract_batchim_finals(finals_doc)
    expected = collect_expected_stage9_batchim(syllables_doc, consonants, vowels, finals)

    audio_index = audio_index_doc.get("audio_index")
    if not isinstance(audio_index, dict):
        raise ValueError("Expected map at 'audio_index'")

    missing: list[dict[str, str]] = []
    broken_path: list[str] = []
    for row in expected:
        key = f"{row['glyph']}|{args.wpm}"
        asset_rel = audio_index.get(key)
        if not isinstance(asset_rel, str) or not asset_rel:
            missing.append(row)
            continue
        file_path = assets_root / asset_rel
        if not file_path.exists():
            broken_path.append(f"{key} -> {asset_rel}")

    print(f"Expected Stage 9 batchim CVC rows: {len(expected)}")
    print(f"Index entries total: {len(audio_index)}")
    print(f"Coverage WPM: {args.wpm}")
    print(f"Missing indexed entries: {len(missing)}")
    print(f"Broken indexed paths: {len(broken_path)}")

    if missing:
        print("\nSample missing rows:")
        for row in missing[: args.max_missing]:
            print(
                f"- {row['glyph']} ({row['consonant']} + {row['vowel']} + {row['final']})"
            )
    if broken_path:
        print("\nSample broken index paths:")
        for item in broken_path[: args.max_missing]:
            print(f"- {item}")

    if args.write_missing_csv:
        csv_path = args.write_missing_csv.resolve()
        csv_path.parent.mkdir(parents=True, exist_ok=True)
        with csv_path.open("w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow(
                [
                    "glyph",
                    "consonant",
                    "vowel",
                    "final",
                    "wpm",
                    "voice",
                    "target_asset_path",
                ]
            )
            for row in missing:
                writer.writerow(
                    [
                        row["glyph"],
                        row["consonant"],
                        row["vowel"],
                        row["final"],
                        args.wpm,
                        args.voice,
                        f"audio/{args.voice}/{args.wpm}/{row['glyph']}.wav",
                    ]
                )
        print(f"\nWrote missing target CSV: {csv_path}")

    if missing or broken_path:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
