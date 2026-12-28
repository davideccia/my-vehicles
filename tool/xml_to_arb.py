#!/usr/bin/env python3
"""Convert the Kotlin app's Android strings.xml files to Flutter ARB files.

Run once (Step 3.2 of docs/00-roadmap.md), from the repo root:

    python3 -I tool/xml_to_arb.py \
        ~/Downloads/my-vehicles-an/app/src/main/res/values/strings.xml \
        ~/Downloads/my-vehicles-an/app/src/main/res/values-en/strings.xml \
        lib/l10n

Rules: docs/03-backup-settings-i18n.md section 3.1.
"""

import json
import keyword
import os
import re
import sys
import xml.etree.ElementTree as ET

# Prefixes of keys that are out of scope for v1 (Android Auto, attachments).
SKIPPED_PREFIXES = (
    "car_",
    "attachment",
    "cd_add_attachment",
    "cd_remove_attachment",
    "cd_attachment",
)

# Semantic placeholder names per key, in positional order (%1$, %2$, ...).
# Keys not listed here get arg1, arg2, ...
PLACEHOLDER_NAMES = {
    "error_odometer_too_low": ["minKm"],
    "reminder_every_km": ["km"],
    "reminder_next_due": ["km"],
    "reminder_remaining": ["km"],
    "reminder_overdue_by": ["km"],
    "settings_backup_ping_ok": ["timestamp"],
    "settings_backup_ping_error": ["message"],
    "settings_backup_ok": ["count"],
    "settings_backup_error": ["message"],
    "settings_backup_step_upload_ok": ["count"],
    "settings_backup_stats_error": ["message"],
    "settings_restore_step_import_ok": ["count"],
    "settings_version": ["version", "schema"],
    "reports_km_in_range": ["km"],
    "reports_avg_interval_days": ["days"],
    "reports_avg_interval_sample": ["count"],
    "reports_services_last_odometer": ["km"],
    "attachments_title": ["section"],
    "error_backup_server": ["code"],
    "cd_tank_status": ["percent"],
    "cd_select_icon": ["icon"],
    "vehicle_label_with_plate": ["brand", "model", "plate"],
    "vehicle_label": ["brand", "model"],
    "vehicle_stat_value": ["value"],
    "unit_km": ["value"],
    "unit_cost_per_km": ["value", "currency"],
    "unit_distance_per_fuel": ["value", "fuelUnit"],
    "unit_fuel_per_100km": ["value", "fuelUnit"],
    "unit_price_per_fuel": ["value", "currency", "fuelUnit"],
}

DART_TYPES = {"s": "String", "d": "int", "f": "double"}

# %% | %N$x | %x
FORMAT_RE = re.compile(r"%%|%(?:(\d+)\$)?([sdf])")


def to_camel(snake):
    head, *rest = snake.split("_")
    return head + "".join(p[:1].upper() + p[1:] for p in rest)


def unescape(text):
    # Android escapes; XML entities are already decoded by ElementTree.
    text = text.replace("\\'", "'").replace('\\"', '"')
    return text.replace("\\n", "\n").replace("\\t", "\t").replace("\\@", "@")


def convert_value(key, text):
    """Return (arb_value, {name: dart_type})."""
    names = PLACEHOLDER_NAMES.get(key, [])
    placeholders = {}
    auto_index = 0

    def repl(match):
        nonlocal auto_index
        if match.group(0) == "%%":
            return "%"
        if match.group(1):
            index = int(match.group(1))
        else:
            auto_index += 1
            index = auto_index
        name = names[index - 1] if index <= len(names) else f"arg{index}"
        placeholders[name] = DART_TYPES[match.group(2)]
        return "{" + name + "}"

    value = FORMAT_RE.sub(repl, unescape(text or ""))
    return value, placeholders


def read_strings(path):
    root = ET.parse(path).getroot()
    if root.findall("plurals") or root.findall("string-array"):
        sys.exit(f"{path}: plurals/string-array are not supported")
    entries = []
    for node in root.findall("string"):
        key = node.get("name")
        if key.startswith(SKIPPED_PREFIXES):
            continue
        if len(node):
            sys.exit(f"{path}: {key} has markup children, convert manually")
        entries.append((key, node.text or ""))
    return entries


def build_arb(locale, entries, with_metadata):
    arb = {"@@locale": locale}
    placeholder_sets = {}
    seen = set()
    for key, text in entries:
        arb_key = to_camel(key)
        if arb_key in seen:
            sys.exit(f"key collision: {arb_key}")
        if keyword.iskeyword(arb_key) or arb_key in DART_RESERVED:
            sys.exit(f"reserved word as key: {arb_key}")
        seen.add(arb_key)
        value, placeholders = convert_value(key, text)
        if re.search(r"%(?:\d+\$)?[sdf]", value):
            sys.exit(f"{key}: leftover format specifier in {value!r}")
        arb[arb_key] = value
        placeholder_sets[arb_key] = placeholders
        if with_metadata and placeholders:
            arb["@" + arb_key] = {
                "placeholders": {n: {"type": t} for n, t in placeholders.items()}
            }
    return arb, placeholder_sets


DART_RESERVED = {
    "assert", "break", "case", "catch", "class", "const", "continue",
    "default", "do", "else", "enum", "extends", "false", "final", "finally",
    "for", "if", "in", "is", "new", "null", "rethrow", "return", "super",
    "switch", "this", "throw", "true", "try", "var", "void", "while", "with",
    "localeName", "delegate", "of",
}


def write_arb(path, arb):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(arb, f, ensure_ascii=False, indent=2)
        f.write("\n")


def main(argv):
    if len(argv) != 4:
        sys.exit(__doc__)
    it_xml, en_xml, out_dir = argv[1:]
    it_entries = read_strings(it_xml)
    en_entries = read_strings(en_xml)

    it_arb, it_ph = build_arb("it", it_entries, with_metadata=True)
    en_arb, en_ph = build_arb("en", en_entries, with_metadata=False)

    # Validation: same keys, same placeholder sets (names and types).
    if set(it_ph) != set(en_ph):
        sys.exit(f"key sets differ: {sorted(set(it_ph) ^ set(en_ph))}")
    for key in it_ph:
        if it_ph[key] != en_ph[key]:
            sys.exit(f"{key}: placeholders differ {it_ph[key]} vs {en_ph[key]}")

    os.makedirs(out_dir, exist_ok=True)
    write_arb(os.path.join(out_dir, "app_it.arb"), it_arb)
    write_arb(os.path.join(out_dir, "app_en.arb"), en_arb)
    with_args = sum(1 for p in it_ph.values() if p)
    print(f"{len(it_ph)} keys per locale ({with_args} with placeholders)")


if __name__ == "__main__":
    main(sys.argv)
