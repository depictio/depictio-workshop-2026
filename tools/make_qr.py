"""Round-dot QR code in the deck style: python3 tools/make_qr.py <url> <out.svg>
Run with: uv run --with segno tools/make_qr.py <url> <out.svg>"""
import sys
import segno

url, out = sys.argv[1], sys.argv[2]
qr = segno.make(url, error="m", micro=False)
n = qr.symbol_size(border=0)[0]
dark = "#0B0B2B"
accent = "#7F5FEE"
finders = [(0, 0), (n - 7, 0), (0, n - 7)]


def in_finder(x, y):
    return any(fx <= x < fx + 7 and fy <= y < fy + 7 for fx, fy in finders)


parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-1 -1 {n + 2} {n + 2}" shape-rendering="geometricPrecision">']
for y, row in enumerate(qr.matrix):
    for x, bit in enumerate(row):
        if bit and not in_finder(x, y):
            parts.append(f'<rect x="{x + .08:g}" y="{y + .08:g}" width=".84" height=".84" rx=".38" fill="{dark}"/>')
for fx, fy in finders:
    parts.append(f'<rect x="{fx + .5}" y="{fy + .5}" width="6" height="6" rx="1.9" fill="none" stroke="{accent}" stroke-width="1"/>')
    parts.append(f'<rect x="{fx + 2}" y="{fy + 2}" width="3" height="3" rx="1" fill="{dark}"/>')
parts.append("</svg>")
open(out, "w").write("".join(parts))
print(f"{out}: {n}x{n} modules")
