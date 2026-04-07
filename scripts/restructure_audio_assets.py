#!/usr/bin/env python3
from __future__ import annotations

import argparse
import shutil
from pathlib import Path


def parse_args() -> argparse.Namespace:
    repo_root = Path(__file__).resolve().parent.parent
    default_audio_root = repo_root / "flutter_app" / "assets" / "audio"
    parser = argparse.ArgumentParser(
        description="Move legacy flat audio files into voice/wpm/glyph.wav folders.",
    )
    parser.add_argument("--audio-root", type=Path, default=default_audio_root)
    parser.add_argument("--dry-run", action="store_true")
    return parser.parse_args()


def parse_legacy_name(path: Path) -> tuple[str, str, str] | None:
    if path.suffix.lower() != ".wav":
        return None
    # Legacy format: <glyph>__<voice>__<wpm>.wav
    try:
        glyph, voice, wpm = path.stem.rsplit("__", 2)
    except ValueError:
        return None
    if not glyph or not voice or not wpm:
        return None
    return glyph, voice, wpm


def main() -> int:
    args = parse_args()
    audio_root = args.audio_root.resolve()
    if not audio_root.exists():
        raise FileNotFoundError(f"Audio root does not exist: {audio_root}")

    moved = 0
    skipped = 0
    for src in sorted(audio_root.glob("*.wav")):
        parsed = parse_legacy_name(src)
        if parsed is None:
            skipped += 1
            continue
        glyph, voice, wpm = parsed
        dst = audio_root / voice / wpm / f"{glyph}.wav"
        if src == dst:
            continue
        if dst.exists():
            raise FileExistsError(f"Destination already exists: {dst}")
        if not args.dry_run:
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(str(src), str(dst))
        moved += 1

    mode = "Dry run" if args.dry_run else "Done"
    print(f"{mode}. moved={moved}, skipped={skipped}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
