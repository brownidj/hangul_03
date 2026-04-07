#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import ssl
import sys
import urllib.error
import urllib.request
from pathlib import Path

import yaml

SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent
DEFAULT_VOWELS = REPO_ROOT / "flutter_app/assets/data/vowels.yaml"
DEFAULT_CONSONANTS = REPO_ROOT / "flutter_app/assets/data/consonants.yaml"
DEFAULT_SYLLABLES = REPO_ROOT / "flutter_app/assets/data/syllables.yaml"
DEFAULT_MODEL = "gpt-5-mini"
ACCENTS = ("british", "american", "australian")
STAGE_PROFILES = {
    "1": (["1"], ["base"]),
    "2": (["1", "2"], ["base"]),
    "3": (["1", "2", "brightened"], ["base"]),
    "4": (["1", "2", "brightened"], ["base", "aspirated"]),
    "9": (["1", "2", "brightened", "y_vowels_1", "y_vowels_2", "w_compounds_1", "w_compounds_2"], ["base", "aspirated"]),
    "lets start": (["1"], ["base"]),
    "let's start": (["1"], ["base"]),
    "more stems": (["1", "2"], ["base"]),
    "brightened vowels": (["1", "2", "brightened"], ["base"]),
    "more base consonants": (["1", "2", "brightened"], ["base", "aspirated"]),
    "batchim basics": (["1", "2", "brightened", "y_vowels_1", "y_vowels_2", "w_compounds_1", "w_compounds_2"], ["base", "aspirated"]),
    "brightened": (["1", "2", "brightened"], ["base"]),
}

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate 음역_eum-yeok for a stage profile using ChatGPT."
    )
    parser.add_argument("--vowels", type=Path, default=DEFAULT_VOWELS)
    parser.add_argument("--consonants", type=Path, default=DEFAULT_CONSONANTS)
    parser.add_argument("--syllables", type=Path, default=DEFAULT_SYLLABLES)
    parser.add_argument(
        "--teaching-stage",
        help="Stage profile: 1/2/3/4 or stage name. Prompted if omitted.",
    )
    parser.add_argument("--model", default=os.getenv("OPENAI_MODEL", DEFAULT_MODEL))
    parser.add_argument("--api-key", default=os.getenv("OPENAI_API_KEY"))
    parser.add_argument("--ca-bundle", type=Path)
    parser.add_argument("--batch-size", type=int, default=40)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--output-json", type=Path)
    return parser.parse_args()

def load_yaml(path: Path) -> dict:
    if not path.exists():
        raise FileNotFoundError(f"File not found: {path}")
    doc = yaml.safe_load(path.read_text(encoding="utf-8"))
    if not isinstance(doc, dict):
        raise ValueError(f"Expected map at top level of {path}")
    return doc

def resolve_input_path(path: Path) -> Path:
    if path.is_absolute():
        return path
    return path.resolve() if path.resolve().exists() else (REPO_ROOT / path).resolve()

def resolve_stage_scope(raw: str) -> tuple[list[str], list[str], str]:
    value = raw.strip()
    key = value.lower()
    if key in STAGE_PROFILES:
        vowels, consonants = STAGE_PROFILES[key]
        return vowels, consonants, value
    if ";" in key and "vowels=" in key and "consonants=" in key:
        parts = dict(
            p.split("=", 1) for p in [t.strip() for t in key.split(";")] if "=" in p
        )
        vowel_stages = [s.strip() for s in parts.get("vowels", "").split(",") if s.strip()]
        consonant_stages = [
            s.strip() for s in parts.get("consonants", "").split(",") if s.strip()
        ]
        if vowel_stages and consonant_stages:
            return vowel_stages, consonant_stages, value
    return [value], ["base"], value

def glyphs_by_teaching_stages(doc: dict, key: str, stages: list[str]) -> set[str]:
    entries = doc.get(key)
    if not isinstance(entries, list):
        raise ValueError(f"YAML missing list: {key}")
    wanted = {s.strip() for s in stages}
    out = set()
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        stage = str(entry.get("teaching_stage", "")).strip()
        glyph = str(entry.get("glyph", "")).strip()
        if stage in wanted and glyph:
            out.add(glyph)
    return out

def collect_targets(syllables_doc: dict, vowels: set[str], consonants: set[str]) -> list[dict]:
    rows = syllables_doc.get("syllables")
    if not isinstance(rows, list):
        raise ValueError("syllables.yaml missing list: syllables")
    out: list[dict] = []
    for row in rows:
        if not isinstance(row, dict):
            continue
        vowel = str(row.get("vowel", "")).strip()
        consonant = str(row.get("consonant", "")).strip()
        if vowel not in vowels or consonant not in consonants:
            continue
        glyph = str(row.get("glyph", "")).strip()
        if not glyph or isinstance(row.get("음역_eum-yeok"), dict):
            continue
        out.append(
            {
                "glyph": glyph,
                "consonant": consonant,
                "vowel": vowel,
                "ipa": str(row.get("ipa", "")).strip(),
                "block_type": str(row.get("block_type", "")).strip(),
                "tag": str(row.get("tag", "")).strip(),
            }
        )
    return out

def chunks(items: list[dict], size: int) -> list[list[dict]]:
    return [items[i : i + size] for i in range(0, len(items), size)]

def build_ssl_context(ca_bundle: Path | None) -> ssl.SSLContext:
    if ca_bundle:
        if not ca_bundle.exists():
            raise FileNotFoundError(f"CA bundle not found: {ca_bundle}")
        return ssl.create_default_context(cafile=str(ca_bundle))
    cert_file = os.getenv("SSL_CERT_FILE")
    if cert_file and Path(cert_file).expanduser().exists():
        return ssl.create_default_context(cafile=cert_file)
    try:
        import certifi  # type: ignore

        return ssl.create_default_context(cafile=certifi.where())
    except Exception:
        return ssl.create_default_context()

def read_output_text(payload: dict) -> str:
    text = payload.get("output_text")
    if isinstance(text, str) and text.strip():
        return text
    parts: list[str] = []
    for item in payload.get("output", []):
        for content in item.get("content", []):
            value = content.get("text")
            if isinstance(value, str) and value.strip():
                parts.append(value)
    joined = "\n".join(parts).strip()
    if not joined:
        raise RuntimeError("OpenAI response missing text payload")
    return joined

def call_chatgpt(
    api_key: str, model: str, batch: list[dict], ssl_context: ssl.SSLContext
) -> dict[str, dict[str, str]]:
    schema = {
        "type": "object",
        "properties": {
            "entries": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "glyph": {"type": "string"},
                        "british": {"type": "string"},
                        "american": {"type": "string"},
                        "australian": {"type": "string"},
                    },
                    "required": ["glyph", "british", "american", "australian"],
                    "additionalProperties": False,
                },
            }
        },
        "required": ["entries"],
        "additionalProperties": False,
    }
    body = {
        "model": model,
        "input": [
            {
                "role": "system",
                "content": "Generate learner-friendly Korean pronunciation hints. Return british, american, australian per glyph. No markdown.",
            },
            {
                "role": "user",
                "content": "Generate 음역_eum-yeok for these syllables:\n"
                + json.dumps(batch, ensure_ascii=False),
            },
        ],
        "text": {"format": {"type": "json_schema", "name": "eum_yeok_entries", "schema": schema, "strict": True}},
    }
    req = urllib.request.Request(
        "https://api.openai.com/v1/responses",
        data=json.dumps(body).encode("utf-8"),
        method="POST",
        headers={"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=180, context=ssl_context) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        raise RuntimeError(f"OpenAI API error {exc.code}: {exc.read().decode('utf-8', errors='replace')}") from exc
    except ssl.SSLCertVerificationError as exc:
        raise RuntimeError("TLS verification failed. Install/update certificates or use --ca-bundle/SSL_CERT_FILE.") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"OpenAI API connection failed: {exc}") from exc

    parsed = json.loads(read_output_text(payload))
    rows = parsed.get("entries")
    if not isinstance(rows, list):
        raise RuntimeError("Model output missing entries list")
    out: dict[str, dict[str, str]] = {}
    for row in rows:
        if not isinstance(row, dict):
            continue
        glyph = str(row.get("glyph", "")).strip()
        if not glyph:
            continue
        out[glyph] = {}
        for accent in ACCENTS:
            value = str(row.get(accent, "")).strip()
            if not value:
                raise RuntimeError(f"Missing {accent} for {glyph}")
            out[glyph][accent] = value
    return out

def apply_to_syllables(doc: dict, generated: dict[str, dict[str, str]]) -> int:
    rows = doc.get("syllables")
    if not isinstance(rows, list):
        raise ValueError("syllables.yaml missing list: syllables")
    updated = 0
    for row in rows:
        if isinstance(row, dict) and str(row.get("glyph", "")).strip() in generated:
            row["음역_eum-yeok"] = generated[str(row["glyph"]).strip()]
            updated += 1
    return updated

def main() -> int:
    args = parse_args()
    if not args.api_key:
        print("Missing API key. Set OPENAI_API_KEY or use --api-key.", file=sys.stderr)
        return 2
    if args.batch_size <= 0:
        print("--batch-size must be > 0", file=sys.stderr)
        return 2
    stage = (args.teaching_stage or "").strip()
    if not stage:
        try:
            stage = input("Enter teaching stage/profile (1/2/3/4 or name): ").strip()  # noqa: T201
        except EOFError:
            stage = ""
    if not stage:
        print("Missing teaching stage. Enter one at prompt or pass --teaching-stage.", file=sys.stderr)
        return 2

    vowel_stages, consonant_stages, stage_label = resolve_stage_scope(stage)
    vowels_doc = load_yaml(resolve_input_path(args.vowels))
    consonants_doc = load_yaml(resolve_input_path(args.consonants))
    syllables_path = resolve_input_path(args.syllables)
    syllables_doc = load_yaml(syllables_path)
    stage_vowels = glyphs_by_teaching_stages(vowels_doc, "vowels", vowel_stages)
    stage_consonants = glyphs_by_teaching_stages(consonants_doc, "consonants", consonant_stages)
    targets = collect_targets(syllables_doc, stage_vowels, stage_consonants)
    if not targets:
        print(f"Stage '{stage_label}': no new syllables to generate.", file=sys.stderr)
        return 0
    print(f"Stage '{stage_label}': {len(stage_consonants)} consonants x {len(stage_vowels)} vowels -> {len(targets)} syllables", file=sys.stderr)

    ssl_context = build_ssl_context(args.ca_bundle)
    generated: dict[str, dict[str, str]] = {}
    for i, batch in enumerate(chunks(targets, args.batch_size), start=1):
        print(f"Generating batch {i} ({len(batch)} syllables)...", file=sys.stderr)
        generated.update(call_chatgpt(args.api_key, args.model, batch, ssl_context))
    missing = [row["glyph"] for row in targets if row["glyph"] not in generated]
    if missing:
        print(f"Model omitted syllables: {', '.join(missing)}", file=sys.stderr)
        return 1

    if args.output_json:
        args.output_json.parent.mkdir(parents=True, exist_ok=True)
        args.output_json.write_text(json.dumps(generated, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"Wrote {args.output_json}", file=sys.stderr)
    if args.apply:
        updated = apply_to_syllables(syllables_doc, generated)
        syllables_path.write_text(yaml.safe_dump(syllables_doc, allow_unicode=True, sort_keys=False, width=120), encoding="utf-8")
        print(f"Updated {updated} syllables in {syllables_path}", file=sys.stderr)
    if not args.apply and not args.output_json:
        print(json.dumps(generated, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
