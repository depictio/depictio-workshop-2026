#!/usr/bin/env python3
"""Append icons to _icons.scss from the Iconify sets installed with the Depictio
viewer (no download): same format as build_icons.py, a CSS mask per icon.

    python3 tools/add_icons.py mdi:penguin simple-icons:python ...
"""
import json, sys
from pathlib import Path
from urllib.parse import quote

NM = Path.home() / "Gits/workspaces/depictio-workspace/depictio/depictio/viewer/node_modules/@iconify-json"
SCSS = Path(__file__).resolve().parent.parent / "_extensions/depictio-deck/_icons.scss"
sets = {}
text = SCSS.read_text()
added = []
if not text.endswith("\n"):
    text += "\n"
for ident in sys.argv[1:]:
    prefix, name = ident.split(":")
    cls = f".i-{prefix}-{name}"
    if cls + " {" in text:
        continue
    if prefix not in sets:
        sets[prefix] = json.loads((NM / prefix / "icons.json").read_text())
    d = sets[prefix]
    ic = d["icons"].get(name) or d["icons"][d["aliases"][name]["parent"]]
    w, h = ic.get("width", d.get("width", 24)), ic.get("height", d.get("height", 24))
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">{ic["body"]}</svg>'
    text += f'{cls} {{ --i: url("data:image/svg+xml,{quote(svg, safe="")}"); }}\n'
    added.append(ident)
SCSS.write_text(text)
print("added:", " ".join(added) or "nothing")
