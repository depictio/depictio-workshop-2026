#!/usr/bin/env python3
"""The deck's diagrams, drawn with the workshop docs' own figure code
(depictio-docs dev/diagrams), so slides and docs show the same pictures.

    ~/Gits/workspaces/depictio-workspace/depictio/.venv/bin/python tools/deck_diagrams.py

Writes light PNGs (2x) into assets/diagrams/. Episode references are dropped
(the deck says Hands-on, not episode), and each figure loses its own title:
the slide carries it.
"""
import json
import subprocess
import sys
from pathlib import Path

DECK = Path(__file__).resolve().parent.parent
DIAG = Path.home() / "Gits/workspaces/depictio-workspace/depictio-docs-worktrees/workshop/dev/diagrams"
MDI_JSON = Path.home() / "Gits/workspaces/depictio-workspace/depictio/depictio/viewer/node_modules/@iconify-json/mdi/icons.json"
OUT = DECK / "assets/diagrams"
sys.path.insert(0, str(DIAG))

import re  # noqa: E402

import concepts as C  # noqa: E402
import sketch as SK  # noqa: E402
import workshop as W  # noqa: E402

# mdi glyphs the docs set lacks, from the Iconify set the viewer ships (no download)
_mdi = json.loads(MDI_JSON.read_text())["icons"]
for name in ("image-outline", "graph-outline", "dna", "map-marker-radius-outline"):
    if name not in C.MDI:
        C.MDI[name] = re.search(r'd="([^"]+)"', _mdi[name]["body"]).group(1)

# Docs wording -> deck wording
SAY = {
    "Read in place · episode 3": "Read in place",
    "Upload · episode 4": "Upload",
    "your part, in episode 4": "your part",
    "your visit, episode 0": "your visit",
    "episode 3 reads a run where it is; episode 4 uploads two files": "",
}
_text = SK.Sketch.text


def _say(self, x, y, s, *a, **k):
    return _text(self, x, y, SAY.get(s, s), *a, **k)


SK.Sketch.text = _say
TITLE_H = 92  # the figure's own title and subtitle, cropped off


def data_model(theme):
    """Slide 12: the four words, plus the other kinds of data collection."""
    t = theme
    s = W.new(t, 1440, 760, "", "")
    s = W.four_words(t)
    s.height = 760
    y = 640
    s.line(40, y - 14, 1400, y - 14, colour=t.fill("grey"), width=1.5)
    s.text(46, y + 26, "Other data collections, in other projects", size=15, anchor="start", weight="bold", colour=t.dim)
    kinds = (("image-outline", "#e64980", "Image", "a gallery of image files"),
             ("map-marker-radius-outline", "#be4bdb", "GeoJSON", "regions on a map"),
             ("graph-outline", "#be4bdb", "Phylogeny", "a tree"),
             ("dna", "#12b886", "Genomic tracks", "for the genome browser"))
    for i, (ico, col, name, sub) in enumerate(kinds):
        x = 400 + i * 252
        C.rrect(s, x, y, 236, 70, fill=C.white(t), stroke=col, r=10, width=1.4)
        C.rrect(s, x + 12, y + 15, 40, 40, fill=col + "22", r=9, width=0)
        C.icon(s, ico, x + 32, y + 35, 24, col)
        s.text(x + 64, y + 31, name, size=15, anchor="start", weight="bold")
        s.text(x + 64, y + 53, sub, size=13, anchor="start", colour=t.dim)
    return s


def render(build, name, crop=None):
    """crop: (top, bottom) in figure units, after the title is removed."""
    s = build(SK.LIGHT)
    SK.write(s, OUT, name, png=True)
    png = OUT / f"{name}.png"
    top, bottom = crop or (TITLE_H, s.height)
    subprocess.run(["magick", str(png), "-crop", f"{s.width * 2}x{(bottom - top) * 2}+0+{top * 2}", "+repage", str(png)], check=True)
    (OUT / f"{name}.svg").unlink()


if __name__ == "__main__":
    render(data_model, "data-model")
    render(W.your_copy, "your-copy")
    render(W.component_steps, "component-steps")
    render(W.penguin_link, "penguin-link")
    render(W.runs_and_versions, "runs-and-versions")
    render(W.yours_and_shared, "yours-and-shared")
    render(W.two_ways_in, "from-a-run", crop=(TITLE_H, TITLE_H + 300))
    render(W.two_ways_in, "from-files", crop=(TITLE_H + 330, 700))
