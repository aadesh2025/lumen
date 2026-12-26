#!/usr/bin/env python3
"""Generate sddm/lumen/Catalog.qml from themes/catalog.json (single source of truth)."""
import json
from pathlib import Path

root = Path(__file__).resolve().parent.parent
catalog = json.loads((root / "themes" / "catalog.json").read_text())
out = root / "sddm" / "lumen" / "Catalog.qml"
# QML accepts JSON object/array literals directly in property initializers.
out.write_text(
    "// Generated from themes/catalog.json by tools/gen_catalog.py. Do not edit by hand.\n"
    "import QtQml\n"
    "QtObject {\n"
    "    readonly property var themes: " + json.dumps(catalog, ensure_ascii=False, indent=2) + "\n"
    "}\n"
)
print(f"wrote {out} ({len(catalog)} designs)")
