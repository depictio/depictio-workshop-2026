#!/usr/bin/env python3
"""Regenerates the closing map and the QR codes.

Edit AREAS or LINKS below, then run `python3 tools/make_graphics.py` from the
repository root. Needs `segno` (pip install segno) for the QR codes.
"""
import base64, math, mimetypes, pathlib

LOGOS = pathlib.Path("assets/logos")
OUT = pathlib.Path("assets/diagrams")
DARK = {"galaxy", "wdl"}

# name, colour, logos
AREAS = [
    ("Engines", "#007B53", ["snakemake", "nextflow-mark", "galaxy", "cwl", "wdl", "toil"]),
    ("Communities", "#1F8787", ["nf-core-icon", "workflowhub", "dockstore", "bioconda", "biocontainers", "workflows-club"]),
    ("Compute", "#3B6FB6", ["slurm", "kubernetes", "aws", "googlecloud", "azure"]),
    ("Software", "#7A5AB8", ["docker", "apptainer", "eessi"]),
    ("Imaging", "#C2410C", ["omero", "napari", "fiji", "cellprofiler"]),
    ("Results", "#B97204", ["multiqc", "jupyter", "quarto", "shiny", "streamlit", "depictio"]),
    ("FAIR", "#D41645", ["rocrate", "edam", "zenodo", "github"]),
    ("Data", "#5C6462", ["labid", "ebi", "biotools"]),
]
# Connections across areas
LINKS = [
    ("nextflow-mark", "nf-core-icon"), ("snakemake", "bioconda"), ("bioconda", "biocontainers"),
    ("biocontainers", "docker"), ("nf-core-icon", "multiqc"), ("workflowhub", "rocrate"),
    ("edam", "biotools"), ("snakemake", "labid"), ("eessi", "slurm"),
    ("depictio", "multiqc"), ("zenodo", "github"),
]
W, H = 900, 800


def href(name):
    for ext in (".svg", ".png"):
        path = LOGOS / f"{name}{ext}"
        if path.exists():
            mime = mimetypes.guess_type(path.name)[0] or "image/svg+xml"
            return f"data:{mime};base64," + base64.b64encode(path.read_bytes()).decode()
    raise SystemExit(f"Missing logo: {name}")


def layout():
    """Hubs on an inner ring, logos spread evenly on two outer rings."""
    pos, hubs = {}, {}
    total = sum(len(logos) for _, _, logos in AREAS)
    total += total % 2  # an even count keeps the two rings alternating
    k = 0
    for area, colour, logos in AREAS:
        start = k
        for name in logos:
            a = -math.pi / 2 + (k + .5 - total / 2 / len(AREAS)) * 2 * math.pi / total
            rx, ry = (405, 355) if k % 2 else (318, 268)
            pos[name] = (W / 2 + rx * math.cos(a), H / 2 + ry * math.sin(a), colour)
            k += 1
        mid = -math.pi / 2 + ((start + k) / 2 - total / 2 / len(AREAS)) * 2 * math.pi / total
        hubs[area] = (W / 2 + 212 * math.cos(mid), H / 2 + 176 * math.sin(mid), colour)
    return pos, hubs


def packet(path, colour, i, r=5, dur=3.2):
    """A dot travelling along an edge, looping. `i` staggers the start."""
    return (f'<circle r="{r}" fill="{colour}" stroke="#fff" stroke-width="1.5" opacity="0">'
            f'<animateMotion dur="{dur}s" begin="{i * .23 % dur:.2f}s" repeatCount="indefinite" path="{path}"/>'
            f'<animate attributeName="opacity" values="0;1;1;0" keyTimes="0;.12;.88;1" dur="{dur}s" begin="{i * .23 % dur:.2f}s" repeatCount="indefinite"/></circle>\n')


def head():
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
            'font-family="Inter, Helvetica, Arial, sans-serif" text-anchor="middle">\n')


def main():
    pos, hubs = layout()
    base, extra, nodes = [head()], [head()], [head()]
    extra.append('<style>.link{stroke-dasharray:12 9;animation:flow 1.1s linear infinite}@keyframes flow{to{stroke-dashoffset:-21}}</style>\n')
    cx, cy = W / 2, H / 2
    n = 0
    for x, y, colour in hubs.values():
        n += 1
        base.append(f'<line x1="{cx}" y1="{cy}" x2="{x:.0f}" y2="{y:.0f}" stroke="{colour}" stroke-width="4" stroke-opacity=".55"/>\n')
        base.append(packet(f"M{cx} {cy}L{x:.0f} {y:.0f}", colour, n * 3, 6, 2.4))
    for area, colour, logos in AREAS:
        hx, hy, _ = hubs[area]
        for name in logos:
            x, y, _ = pos[name]
            n += 1
            base.append(f'<line x1="{hx:.0f}" y1="{hy:.0f}" x2="{x:.0f}" y2="{y:.0f}" stroke="{colour}" stroke-width="2" stroke-opacity=".5"/>\n')
            base.append(packet(f"M{hx:.0f} {hy:.0f}L{x:.0f} {y:.0f}", colour, n, 4.5, 2.6))
    for a, b in LINKS:
        (x1, y1, _), (x2, y2, _) = pos[a], pos[b]
        qx, qy = cx + (x1 + x2 - 2 * cx) * .3, cy + (y1 + y2 - 2 * cy) * .3
        d = f"M{x1:.0f} {y1:.0f}Q{qx:.0f} {qy:.0f} {x2:.0f} {y2:.0f}"
        extra.append(f'<path class="link" d="{d}" fill="none" stroke="#00402B" stroke-width="3" stroke-opacity=".5"/>\n')
        n += 1
        extra.append(packet(d, "#00402B", n, 5, 3.6))
    nodes.append(f'<circle cx="{cx}" cy="{cy}" r="74" fill="#00402B"/><text x="{cx}" y="{cy - 4}" fill="#fff" font-size="23" font-weight="700">Scientific</text><text x="{cx}" y="{cy + 24}" fill="#fff" font-size="23" font-weight="700">workflows</text>\n')
    for area, (x, y, colour) in hubs.items():
        w = 22 + 12.5 * len(area)
        nodes.append(f'<rect x="{x - w / 2:.0f}" y="{y - 20:.0f}" width="{w:.0f}" height="40" rx="20" fill="{colour}"/><text x="{x:.0f}" y="{y + 8:.0f}" fill="#fff" font-size="21" font-weight="700">{area}</text>\n')
    for name, (x, y, colour) in pos.items():
        fill = "#12233A" if name in DARK else "#fff"
        nodes.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="34" fill="{fill}" stroke="{colour}" stroke-width="2.5"/>'
                    f'<image href="{href(name)}" x="{x - 26:.0f}" y="{y - 26:.0f}" width="52" height="52"/>\n')
    (OUT / "ecosystem-1.svg").write_text("".join(base) + "</svg>\n")
    (OUT / "ecosystem-2.svg").write_text("".join(extra) + "</svg>\n")
    (OUT / "ecosystem-3.svg").write_text("".join(nodes) + "</svg>\n")
    qr("https://weber8thomas.github.io/scientific-workflows-2026/", "assets/img/qr.svg")
    qr("https://github.com/depictio/depictio", "assets/img/qr-depictio.svg")
    qr("https://datascience.embl-community.io/workflows-club-website", "assets/img/qr-club.svg")
    qr("https://jupyterhub.embl.de", "assets/img/qr-jupyterhub.svg")


def qr(url, path):
    """QR code with rounded modules and rounded finder patterns."""
    import segno
    m = [list(r) for r in segno.make(url, error="m", boost_error=False).matrix]
    n = len(m)
    finder = lambda r, c: (r < 7 and c < 7) or (r < 7 and c >= n - 7) or (r >= n - 7 and c < 7)
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-1 -1 {n + 2} {n + 2}"><rect x="-1" y="-1" width="{n + 2}" height="{n + 2}" rx="3" fill="#fff"/>']
    for r in range(n):
        for c in range(n):
            if m[r][c] and not finder(r, c):
                o.append(f'<rect x="{c + .06}" y="{r + .06}" width=".88" height=".88" rx=".34" fill="#00402B"/>')
    for x, y in ((0, 0), (n - 7, 0), (0, n - 7)):
        o.append(f'<rect x="{x + .5}" y="{y + .5}" width="6" height="6" rx="1.9" fill="none" stroke="#007B53" stroke-width="1"/>'
                 f'<rect x="{x + 2}" y="{y + 2}" width="3" height="3" rx="1" fill="#007B53"/>')
    o.append("</svg>")
    pathlib.Path(path).write_text("".join(o))


if __name__ == "__main__":
    main()
