#!/usr/bin/env python3
from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path
from typing import Dict

import yaml


@dataclass(frozen=True)
class AudioEntry:
    glyph: str
    voice: str
    wpm: int
    relative_asset_path: str

    @property
    def key(self) -> str:
        return f"{self.glyph}|{self.wpm}"


def parse_args() -> argparse.Namespace:
    repo_root = Path(__file__).resolve().parent.parent
    default_assets_root = repo_root / "flutter_app" / "assets"
    default_audio_root = default_assets_root / "audio"
    default_output = default_assets_root / "data" / "audio_index.yaml"
    parser = argparse.ArgumentParser(
        description="Generate assets/data/audio_index.yaml from audio assets.",
    )
    parser.add_argument("--assets-root", type=Path, default=default_assets_root)
    parser.add_argument("--audio-root", type=Path, default=default_audio_root)
    parser.add_argument("--output", type=Path, default=default_output)
    parser.add_argument("--prefer-voice", default="ko-KR-Wavenet-A")
    return parser.parse_args()


def parse_entry(path: Path, assets_root: Path) -> AudioEntry | None:
    if path.suffix.lower() != ".wav":
        return None
    try:
        rel = path.relative_to(assets_root).as_posix()
    except ValueError:
        return None
    stem = path.stem
    glyph: str | None = None
    voice: str | None = None
    wpm: int | None = None

    # Legacy flat format: audio/<glyph>__<voice>__<wpm>.wav
    if "__" in stem:
        try:
            glyph, voice, wpm_raw = stem.rsplit("__", 2)
            wpm = int(wpm_raw)
        except ValueError:
            return None
    else:
        # Structured format: audio/<voice>/<wpm>/<glyph>.wav
        rel_parts = Path(rel).parts
        if len(rel_parts) < 4:
            return None
        try:
            voice = rel_parts[-3]
            wpm = int(rel_parts[-2])
            glyph = stem
        except ValueError:
            return None
    if not glyph or not voice or wpm is None:
        return None
    return AudioEntry(
        glyph=glyph,
        voice=voice,
        wpm=wpm,
        relative_asset_path=rel,
    )


def choose_entry(
    existing: AudioEntry,
    candidate: AudioEntry,
    prefer_voice: str,
) -> AudioEntry:
    if existing.voice == prefer_voice and candidate.voice != prefer_voice:
        return existing
    if candidate.voice == prefer_voice and existing.voice != prefer_voice:
        return candidate
    return min(existing, candidate, key=lambda e: e.relative_asset_path)


def collect_index(
    assets_root: Path,
    audio_root: Path,
    prefer_voice: str,
) -> tuple[Dict[str, str], int, int]:
    selected: Dict[str, AudioEntry] = {}
    parsed_count = 0
    skipped_count = 0
    for path in sorted(audio_root.rglob("*.wav")):
        entry = parse_entry(path, assets_root)
        if entry is None:
            skipped_count += 1
            continue
        parsed_count += 1
        existing = selected.get(entry.key)
        if existing is None:
            selected[entry.key] = entry
        else:
            selected[entry.key] = choose_entry(
                existing=existing,
                candidate=entry,
                prefer_voice=prefer_voice,
            )
    output: Dict[str, str] = {}
    for key in sorted(selected):
        output[key] = selected[key].relative_asset_path
    deduplicated = parsed_count - len(output)
    return output, skipped_count, deduplicated


def write_yaml(path: Path, index: Dict[str, str]) -> None:
    payload = {
        "audio_index": index,
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as f:
        yaml.safe_dump(
            payload,
            f,
            allow_unicode=True,
            sort_keys=True,
            width=120,
        )


def main() -> int:
    args = parse_args()
    assets_root = args.assets_root.resolve()
    audio_root = args.audio_root.resolve()
    output = args.output.resolve()
    if not assets_root.exists():
        raise FileNotFoundError(f"Assets root does not exist: {assets_root}")
    if not audio_root.exists():
        raise FileNotFoundError(f"Audio root does not exist: {audio_root}")

    index, skipped, deduplicated = collect_index(
        assets_root=assets_root,
        audio_root=audio_root,
        prefer_voice=args.prefer_voice,
    )
    write_yaml(output, index)
    print(f"Wrote {len(index)} entries to {output}")
    print(f"Skipped unparsable files: {skipped}")
    print(f"Duplicate key collisions resolved: {deduplicated}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
