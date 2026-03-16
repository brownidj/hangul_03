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

try:
    import yaml
except ImportError as exc:  # pragma: no cover
    raise SystemExit("PyYAML is required. Install with: pip install pyyaml") from exc

SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent
DEFAULT_VOWELS = REPO_ROOT / "flutter_app/assets/data/vowels.yaml"
DEFAULT_SYLLABLES = REPO_ROOT / "flutter_app/assets/data/syllables.yaml"
DEFAULT_MODEL = "gpt-5-mini"
ACCENTS = ("british", "american", "australian")

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate 음역_eum-yeok for a teaching stage using ChatGPT."
    )
    parser.add_argument("--vowels", type=Path, default=DEFAULT_VOWELS)
    parser.add_argument("--syllables", type=Path, default=DEFAULT_SYLLABLES)
    parser.add_argument("--teaching-stage", help="Vowel teaching stage (e.g. 1, 2, brightened, compounds, y_vowels)")
    parser.add_argument("--model", default=os.getenv("OPENAI_MODEL", DEFAULT_MODEL), help="OpenAI model")
    parser.add_argument(
        "--api-key",
        default=os.getenv("OPENAI_API_KEY"),
        help="Defaults to OPENAI_API_KEY env var",
    )
    parser.add_argument("--ca-bundle", type=Path, help="Path to CA bundle PEM file for HTTPS verification")
    parser.add_argument("--batch-size", type=int, default=40)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--output-json", type=Path)
    return parser.parse_args()

def load_yaml(path: Path) -> dict:
    if not path.exists():
        raise FileNotFoundError(f"File not found: {path}")
    with path.open("r", encoding="utf-8") as fh:
        doc = yaml.safe_load(fh)
    if not isinstance(doc, dict):
        raise ValueError(f"Expected map at top level of {path}")
    return doc

def resolve_input_path(path: Path) -> Path:
    if path.is_absolute():
        return path
    cwd_candidate = path.resolve()
    if cwd_candidate.exists():
        return cwd_candidate
    return (REPO_ROOT / path).resolve()

def find_stage_vowels(vowels_doc: dict, stage: str) -> set[str]:
    entries = vowels_doc.get("vowels")
    if not isinstance(entries, list):
        raise ValueError("vowels.yaml missing list: vowels")
    stage_value = stage.strip()
    out = set()
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        if str(entry.get("teaching_stage", "")).strip() == stage_value:
            glyph = str(entry.get("glyph", "")).strip()
            if glyph:
                out.add(glyph)
    if not out:
        raise ValueError(f"No vowels found for teaching_stage='{stage_value}'")
    return out

def collect_targets(syllables_doc: dict, stage_vowels: set[str]) -> list[dict]:
    entries = syllables_doc.get("syllables")
    if not isinstance(entries, list):
        raise ValueError("syllables.yaml missing list: syllables")
    out: list[dict] = []
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        if str(entry.get("vowel", "")).strip() not in stage_vowels:
            continue
        target = {
            "glyph": str(entry.get("glyph", "")).strip(),
            "consonant": str(entry.get("consonant", "")).strip(),
            "vowel": str(entry.get("vowel", "")).strip(),
            "ipa": str(entry.get("ipa", "")).strip(),
            "block_type": str(entry.get("block_type", "")).strip(),
            "tag": str(entry.get("tag", "")).strip(),
        }
        if target["glyph"] and target["consonant"] and target["vowel"]:
            out.append(target)
    if not out:
        raise ValueError("No syllables found for selected stage vowels")
    return out

def chunks(items: list[dict], size: int) -> list[list[dict]]:
    return [items[i : i + size] for i in range(0, len(items), size)]

def build_ssl_context(ca_bundle: Path | None) -> ssl.SSLContext:
    if ca_bundle is not None:
        resolved = ca_bundle.expanduser().resolve()
        if not resolved.exists():
            raise FileNotFoundError(f"CA bundle not found: {resolved}")
        return ssl.create_default_context(cafile=str(resolved))
    cert_file_env = os.getenv("SSL_CERT_FILE")
    if cert_file_env:
        cert_path = Path(cert_file_env).expanduser().resolve()
        if cert_path.exists():
            return ssl.create_default_context(cafile=str(cert_path))
    try:
        import certifi  # type: ignore
        return ssl.create_default_context(cafile=certifi.where())
    except Exception:
        return ssl.create_default_context()

def call_chatgpt(
    api_key: str,
    model: str,
    batch: list[dict],
    ssl_context: ssl.SSLContext,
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
                "content": (
                    "Generate learner-friendly Korean pronunciation hints. "
                    "Return british, american, australian strings for each glyph. "
                    "No markdown."
                ),
            },
            {
                "role": "user",
                "content": (
                    "Generate 음역_eum-yeok for these syllables:\n"
                    + json.dumps(batch, ensure_ascii=False)
                ),
            },
        ],
        "text": {
            "format": {
                "type": "json_schema",
                "name": "eum_yeok_entries",
                "schema": schema,
                "strict": True,
            }
        },
    }
    req = urllib.request.Request(
        "https://api.openai.com/v1/responses",
        data=json.dumps(body).encode("utf-8"),
        method="POST",
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=180, context=ssl_context) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"OpenAI API error {exc.code}: {detail}") from exc
    except ssl.SSLCertVerificationError as exc:
        raise RuntimeError("TLS verification failed. Install/update trusted certificates or pass --ca-bundle /path/to/cacert.pem (or set SSL_CERT_FILE).") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"OpenAI API connection failed: {exc}") from exc

    output_text = payload.get("output_text")
    if not isinstance(output_text, str) or not output_text.strip():
        parts: list[str] = []
        for item in payload.get("output", []):
            for content in item.get("content", []):
                text = content.get("text")
                if isinstance(text, str) and text.strip():
                    parts.append(text)
        output_text = "\n".join(parts).strip()
    if not output_text:
        raise RuntimeError("OpenAI response missing text payload")
    parsed = json.loads(output_text)
    rows = parsed.get("entries")
    if not isinstance(rows, list):
        raise RuntimeError("Model output missing entries list")

    result: dict[str, dict[str, str]] = {}
    for row in rows:
        if not isinstance(row, dict):
            continue
        glyph = str(row.get("glyph", "")).strip()
        if not glyph:
            continue
        result[glyph] = {}
        for accent in ACCENTS:
            value = str(row.get(accent, "")).strip()
            if not value:
                raise RuntimeError(f"Missing {accent} for {glyph}")
            result[glyph][accent] = value
    return result

def apply_to_syllables(syllables_doc: dict, generated: dict[str, dict[str, str]]) -> int:
    entries = syllables_doc.get("syllables")
    if not isinstance(entries, list):
        raise ValueError("syllables.yaml missing list: syllables")
    updated = 0
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        glyph = str(entry.get("glyph", "")).strip()
        if glyph in generated:
            entry["음역_eum-yeok"] = generated[glyph]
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
            stage = input("Enter teaching stage (e.g. 1, 2, brightened): ").strip()  # noqa: T201
        except EOFError:
            stage = ""
        if not stage:
            print("Missing teaching stage. Enter one at prompt or pass --teaching-stage.", file=sys.stderr)
            return 2

    vowels_path = resolve_input_path(args.vowels)
    syllables_path = resolve_input_path(args.syllables)

    vowels_doc = load_yaml(vowels_path)
    syllables_doc = load_yaml(syllables_path)
    ssl_context = build_ssl_context(args.ca_bundle)
    stage_vowels = find_stage_vowels(vowels_doc, stage)
    targets = collect_targets(syllables_doc, stage_vowels)

    generated: dict[str, dict[str, str]] = {}
    for i, batch in enumerate(chunks(targets, args.batch_size), start=1):
        print(f"Generating batch {i} ({len(batch)} syllables)...", file=sys.stderr)
        generated.update(call_chatgpt(args.api_key, args.model, batch, ssl_context))

    missing = [s["glyph"] for s in targets if s["glyph"] not in generated]
    if missing:
        print(f"Model omitted syllables: {', '.join(missing)}", file=sys.stderr)
        return 1

    if args.output_json:
        args.output_json.parent.mkdir(parents=True, exist_ok=True)
        args.output_json.write_text(
            json.dumps(generated, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        print(f"Wrote {args.output_json}", file=sys.stderr)

    if args.apply:
        updated = apply_to_syllables(syllables_doc, generated)
        syllables_path.write_text(
            yaml.safe_dump(syllables_doc, allow_unicode=True, sort_keys=False, width=120),
            encoding="utf-8",
        )
        print(f"Updated {updated} syllables in {syllables_path}", file=sys.stderr)
    else:
        print(json.dumps(generated, ensure_ascii=False, indent=2))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
