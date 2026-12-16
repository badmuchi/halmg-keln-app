import json
import re
from pathlib import Path
from typing import Any

FRONT_VOWELS = set("эәөүиеёюя")
BACK_VOWELS = set("аоуы")
VOICELESS_CONSONANTS = set("пткчцсшщфх")
ALLOWED_CYRILLIC_RE = re.compile(r"^[а-яёәөүңһҗА-ЯЁӘӨҮҢҺҖ\s\-.,!?;:«»\"'()]+$")


def detect_harmony(word: str) -> str:
    lower = word.strip().lower()
    for ch in reversed(lower):
        if ch in FRONT_VOWELS:
            return "feminine"
        if ch in BACK_VOWELS:
            return "masculine"
    return "neutral"


def decline_noun_9_cases(lemma: str, declension_type: str = "consonant") -> dict[str, str]:
    clean = lemma.strip()
    is_front = detect_harmony(clean) == "feminine"
    last_char = clean[-1].lower() if clean else ""

    if declension_type == "unstable_n" and clean.endswith("н"):
        stem = clean[:-1]
        return {
            "nominative": clean,
            "genitive": f"{stem}{'ин' if is_front else 'ын'}",
            "dative": f"{stem}д",
            "accusative": f"{stem}{'иг' if is_front else 'ыг'}",
            "instrumental": f"{stem}{'әр' if is_front else 'ар'}",
            "comitative": f"{stem}{'лә' if is_front else 'ла'}",
            "ablative": f"{stem}{'әс' if is_front else 'ас'}",
            "directive": f"{stem}{'үр' if is_front else 'ур'}",
            "possessive": f"{clean}хн",
        }

    if declension_type == "vowel":
        return {
            "nominative": clean,
            "genitive": f"{clean}һ{'ин' if is_front else 'ын'}",
            "dative": f"{clean}д",
            "accusative": f"{clean}һ{'иг' if is_front else 'ыг'}",
            "instrumental": f"{clean}һ{'әр' if is_front else 'ар'}",
            "comitative": f"{clean}{'лә' if is_front else 'ла'}",
            "ablative": f"{clean}һ{'әс' if is_front else 'ас'}",
            "directive": f"{clean}{'үр' if is_front else 'ур'}",
            "possessive": f"{clean}хн",
        }

    dative_suffix = "т" if last_char in VOICELESS_CONSONANTS else "д"
    return {
        "nominative": clean,
        "genitive": f"{clean}{'ин' if is_front else 'ын'}",
        "dative": f"{clean}{dative_suffix}",
        "accusative": f"{clean}{'иг' if is_front else 'ыг'}",
        "instrumental": f"{clean}{'әр' if is_front else 'ар'}",
        "comitative": f"{clean}{'лә' if is_front else 'ла'}",
        "ablative": f"{clean}{'әс' if is_front else 'ас'}",
        "directive": f"{clean}{'үр' if is_front else 'ур'}",
        "possessive": f"{clean}хн",
    }


def validate_text_field(value: str, field_name: str, entry_id: str) -> None:
    if not value or not value.strip():
        raise ValueError(f"[{entry_id}] Пустое обязательное поле: {field_name}")
    if not ALLOWED_CYRILLIC_RE.match(value.strip()):
        raise ValueError(f"[{entry_id}] Недопустимые символы в {field_name}: {value}")


def build_corpus(raw_dir: Path, dist_file: Path) -> None:
    lexicon_raw: list[dict[str, Any]] = json.loads(
        (raw_dir / "lexicon_seed.json").read_text(encoding="utf-8")
    )
    phrases_raw: list[dict[str, Any]] = json.loads(
        (raw_dir / "phrasebook_seed.json").read_text(encoding="utf-8")
    )
    reading_raw: list[dict[str, Any]] = json.loads(
        (raw_dir / "reading_texts.json").read_text(encoding="utf-8")
    )

    seen_ids: set[str] = set()
    validated_lexicon: list[dict[str, Any]] = []

    for item in lexicon_raw:
        entry_id = item["id"].strip()
        if entry_id in seen_ids:
            raise ValueError(f"Дубликат ID: {entry_id}")
        seen_ids.add(entry_id)

        lemma = item["lemmaCyrillic"].strip()
        validate_text_field(lemma, "lemmaCyrillic", entry_id)

        harmony = detect_harmony(lemma)
        decl_type = item.get("declensionType", "consonant")
        cases = (
            decline_noun_9_cases(lemma, decl_type)
            if item.get("partOfSpeech") == "noun"
            else {}
        )

        validated_lexicon.append(
            {
                **item,
                "lemmaCyrillic": lemma,
                "harmonyGroup": harmony,
                "cases9": cases,
                "audioStatus": item.get("audioStatus", "pending"),
            }
        )

    bundle = {
        "meta": {
            "language": "xal",
            "title": "Хальмг келн — Открытый корпус",
            "version": "1.1.0",
            "lexiconCount": len(validated_lexicon),
            "phrasebookCount": len(phrases_raw),
            "readingCount": len(reading_raw),
        },
        "lexicon": validated_lexicon,
        "phrasebook": phrases_raw,
        "reading": reading_raw,
    }

    dist_file.parent.mkdir(parents=True, exist_ok=True)
    dist_file.write_text(
        json.dumps(bundle, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(
        f"OK: собрано {len(validated_lexicon)} слов, "
        f"{len(phrases_raw)} фраз, {len(reading_raw)} текстов -> {dist_file}"
    )


if __name__ == "__main__":
    base = Path(__file__).resolve().parents[1]
    build_corpus(base / "raw", base / "dist" / "kalmyk_corpus.v1.json")
