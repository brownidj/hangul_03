#!/usr/bin/env python3
from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

import yaml

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = PROJECT_ROOT / "flutter_app" / "assets" / "data"
AUDIO_DIR = PROJECT_ROOT / "flutter_app" / "assets" / "audio"

DEFAULT_VOICE = "ko-KR-Wavenet-A"
DEFAULT_WPM_BUCKETS = [40, 80, 120, 160]


def _wpm_to_rate(wpm: int) -> float:
    # Map 40..160 WPM -> ~0.6..1.6 speaking_rate.
    w = max(40, min(160, int(wpm)))
    return round(0.6 + (w - 40) * (1.0 / 120.0), 2)


def _client_from_env():
    # Prefer GOOGLE_APPLICATION_CREDENTIALS; fall back to HANGUEL_APPLICATION_CREDENTIALS.
    from google.cloud import texttospeech
    from google.oauth2 import service_account

    gac = os.environ.get("GOOGLE_APPLICATION_CREDENTIALS")
    hac = os.environ.get("HANGUEL_APPLICATION_CREDENTIALS")
    try:
        if gac:
            return texttospeech.TextToSpeechClient()  # ADC will pick it up.
        if hac and os.path.exists(hac):
            creds = service_account.Credentials.from_service_account_file(hac)
            return texttospeech.TextToSpeechClient(credentials=creds)
        return texttospeech.TextToSpeechClient()
    except Exception as e:
        print(f"Failed to create TTS client: {e}", file=sys.stderr)
        sys.exit(1)


def synthesize_ko(
    text: str,
    outfile: Path,
    voice_name: str,
    speaking_rate: float,
    quiet: bool = False,
) -> None:
    from google.cloud import texttospeech

    client = _client_from_env()
    synthesis_input = texttospeech.SynthesisInput(text=text)
    voice = texttospeech.VoiceSelectionParams(
        language_code="ko-KR",
        name=voice_name,
    )
    audio_config = texttospeech.AudioConfig(
        audio_encoding=texttospeech.AudioEncoding.LINEAR16,
        speaking_rate=float(speaking_rate),
    )
    response = client.synthesize_speech(
        input=synthesis_input,
        voice=voice,
        audio_config=audio_config,
    )

    outfile.parent.mkdir(parents=True, exist_ok=True)
    outfile.write_bytes(response.audio_content)
    if not quiet:
        print(f"Wrote WAV to: {outfile}")


def _extract_glyphs(obj) -> set[str]:
    out: set[str] = set()
    if isinstance(obj, dict):
        glyph = obj.get("glyph")
        if isinstance(glyph, str) and glyph.strip():
            out.add(glyph.strip())
        hangul = obj.get("hangul")
        if isinstance(hangul, str) and hangul.strip():
            out.add(hangul.strip())
        for value in obj.values():
            out.update(_extract_glyphs(value))
    elif isinstance(obj, list):
        for item in obj:
            out.update(_extract_glyphs(item))
    return out


def _load_yaml(path: Path):
    if not path.exists():
        return None
    return yaml.safe_load(path.read_text(encoding="utf-8"))


def _glyphs_from_yaml(path: Path) -> list[str]:
    doc = _load_yaml(path)
    if doc is None:
        print(f"[WARN] Missing file: {path}")
        return []
    glyphs = sorted(_extract_glyphs(doc))
    return glyphs


def _stage9_batchim_glyphs() -> list[str]:
    consonants_doc = _load_yaml(DATA_DIR / "consonants.yaml") or {}
    vowels_doc = _load_yaml(DATA_DIR / "vowels.yaml") or {}
    finals_doc = _load_yaml(DATA_DIR / "finals.yaml") or {}
    syllables_doc = _load_yaml(DATA_DIR / "syllables.yaml") or {}

    stage9_vowel_stages = {
        "1",
        "2",
        "brightened",
        "y_vowels_1",
        "y_vowels_2",
        "w_compounds_1",
        "w_compounds_2",
    }
    stage9_consonant_stages = {"base", "aspirated"}

    consonants: set[str] = set()
    for row in consonants_doc.get("consonants", []):
        if not isinstance(row, dict):
            continue
        if str(row.get("teaching_stage", "")).strip() in stage9_consonant_stages:
            glyph = str(row.get("glyph", "")).strip()
            if glyph:
                consonants.add(glyph)

    vowels: set[str] = set()
    for row in vowels_doc.get("vowels", []):
        if not isinstance(row, dict):
            continue
        if str(row.get("teaching_stage", "")).strip() in stage9_vowel_stages:
            glyph = str(row.get("glyph", "")).strip()
            if glyph:
                vowels.add(glyph)

    finals: set[str] = set()
    for row in finals_doc.get("finals", []):
        if not isinstance(row, dict):
            continue
        if str(row.get("teaching_stage", "")).strip() == "batchim_basics":
            glyph = str(row.get("glyph", "")).strip()
            if glyph:
                finals.add(glyph)

    targets: set[str] = set()
    for row in syllables_doc.get("syllables", []):
        if not isinstance(row, dict):
            continue
        consonant = str(row.get("consonant", "")).strip()
        vowel = str(row.get("vowel", "")).strip()
        final = str(row.get("final_consonant", "")).strip()
        glyph = str(row.get("glyph", "")).strip()
        if not glyph or not final:
            continue
        if consonant in consonants and vowel in vowels and final in finals:
            targets.add(glyph)

    return sorted(targets)


def _output_path(glyph: str, voice: str, wpm: int) -> Path:
    return AUDIO_DIR / voice / str(wpm) / f"{glyph}.wav"


def generate_assets(
    glyphs: list[str],
    voice_name: str,
    wpm_list: list[int],
    force: bool,
    offset: int,
    limit: int | None,
    quiet: bool,
) -> None:
    work = glyphs[offset:]
    if limit is not None:
        work = work[:limit]
    total = len(work) * len(wpm_list)
    print(f"Generating {len(work)} glyphs x {len(wpm_list)} WPM = {total} files")
    for glyph in work:
        for wpm in wpm_list:
            rate = _wpm_to_rate(wpm)
            outfile = _output_path(glyph, voice_name, wpm)
            if not force and outfile.exists():
                continue
            synthesize_ko(glyph, outfile, voice_name, rate, quiet=quiet)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate Korean WAV assets via Google Cloud Text-to-Speech.",
    )
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--voice", default=DEFAULT_VOICE)
    parser.add_argument(
        "--wpm",
        default="40,80,120,160",
        help="Comma-separated WPM list (for example: 120 or 40,80,120,160).",
    )
    parser.add_argument("--limit", type=int)
    parser.add_argument("--offset", type=int, default=0)

    parser.add_argument("--vowels", action="store_true")
    parser.add_argument("--consonants", action="store_true")
    parser.add_argument("--syllables", action="store_true")
    parser.add_argument("--examples", action="store_true")
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--stage9-batchim", action="store_true")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print targets only; do not call TTS.",
    )
    parser.add_argument(
        "--quiet",
        action="store_true",
        help="Suppress per-file write logs.",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    try:
        wpm_list = [int(x.strip()) for x in args.wpm.split(",") if x.strip()]
    except ValueError:
        print("Invalid --wpm value. Expected comma-separated integers.", file=sys.stderr)
        return 2
    if not wpm_list:
        print("No WPM values provided.", file=sys.stderr)
        return 2

    kinds_selected = any(
        [
            args.vowels,
            args.consonants,
            args.syllables,
            args.examples,
            args.all,
            args.stage9_batchim,
        ]
    )

    glyphs: set[str] = set()
    if args.stage9_batchim:
        glyphs.update(_stage9_batchim_glyphs())
    if args.all or (not kinds_selected):
        glyphs.update(_glyphs_from_yaml(DATA_DIR / "vowels.yaml"))
        glyphs.update(_glyphs_from_yaml(DATA_DIR / "consonants.yaml"))
        glyphs.update(_glyphs_from_yaml(DATA_DIR / "syllables.yaml"))
        glyphs.update(_glyphs_from_yaml(DATA_DIR / "examples.yaml"))
    else:
        if args.vowels:
            glyphs.update(_glyphs_from_yaml(DATA_DIR / "vowels.yaml"))
        if args.consonants:
            glyphs.update(_glyphs_from_yaml(DATA_DIR / "consonants.yaml"))
        if args.syllables:
            glyphs.update(_glyphs_from_yaml(DATA_DIR / "syllables.yaml"))
        if args.examples:
            glyphs.update(_glyphs_from_yaml(DATA_DIR / "examples.yaml"))

    sorted_glyphs = sorted(glyphs)
    if args.dry_run:
        selected = sorted_glyphs[args.offset :]
        if args.limit is not None:
            selected = selected[: args.limit]
        print(
            f"Dry run: {len(selected)} glyphs, voice={args.voice}, wpm={wpm_list}, "
            "layout=structured"
        )
        for glyph in selected[:100]:
            print(glyph)
        if len(selected) > 100:
            print(f"... ({len(selected) - 100} more)")
        return 0

    generate_assets(
        glyphs=sorted_glyphs,
        voice_name=args.voice,
        wpm_list=wpm_list,
        force=args.force,
        offset=args.offset,
        limit=args.limit,
        quiet=args.quiet,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
