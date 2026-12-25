#!/usr/bin/env python3
"""Draw the README's figure: each checker's speed-up over TLC, on one worker
and on many workers on all 64 hardware threads (64 on design_core, 32 on
design_fork), for the search of the whole state space (design_core) and for
the first counterexample (design_fork).

  bench/plot.py [--oracle oracle/oubliette.json] [-o DIR] RECORDS.jsonl...

The README's figure is drawn from every timed run on the rig, the records
of exp-003, exp-004, exp-007 and exp-009, pooled per cell. Of a checker
and mode with runs of several versions, only the version of its most recent
run is drawn; the others are named on stderr.

Writes DIR/speedup-light.svg and DIR/speedup-dark.svg (default DIR:
figures), one per colour scheme, for a <picture> element. The speed-up is
TLC tuned's median wall time over the checker's, in the same cell
(bench/summary.py's medians). A run stopped by the timeout gives a bound
(TLC's median over the timeout), drawn as an arrow; a refusal is written
out. Standard library only.
"""
import argparse
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from summary import cells  # noqa: E402

PANELS = [  # (config, few workers, many workers, title)
    ("design_core", 1, 64, "Whole state space (design_core)"),
    ("design_fork", 1, 32, "First counterexample (design_fork)"),
]
NAMES = {  # checker:mode -> row label; TLC's own modes are not rows
    "meharee:generated": "Méharée",
    "tla-mc:compile": "tla-mc -compile",
    "veil:checker": "Veil (Quint)",
    "manyan:jit": "Manyan -jit",
    "manyan:default": "Manyan",
    "tla-mc:default": "tla-mc",
    "everystate:default": "everystate",
    "tlx:tlc": "tlx -tlc",
    "tlx:default": "tlx",
    "warpspec:tlc": "warpspec",
    "diodor:exact": "Diodor",
    "diodor:fingerprint": "Diodor --fingerprint",
}
# The reference palette of the dataviz method: chrome, and one blue in two
# steps (validated as an ordinal pair in each mode), the lighter for one
# worker, the stronger for many.
THEMES = {
    "light": dict(surface="#fcfcfb", primary="#0b0b0b", secondary="#52514e",
                  muted="#898781", grid="#e1e0d9", base="#c3c2b7",
                  few="#5598e7", many="#1c5cab"),
    "dark": dict(surface="#1a1a19", primary="#f0efec", secondary="#c3c2b7",
                 muted="#898781", grid="#2c2c2a", base="#383835",
                 few="#256abf", many="#9ec5f4"),
}
LO, HI = 0.02, 24.0                      # x domain, log scale
TICKS = [0.03, 0.1, 0.3, 1, 3, 10]
W, ROW, TOP = 920, 26, 132               # width, row height, first row's y
LABEL_X, PX, PW, GAP = 24, 200, 316, 44  # labels, first panel's x and width, gap
FONT = 'system-ui, -apple-system, "Segoe UI", sans-serif'


def speedups(table):
    """{(config, workers): {checker:mode: (kind, value)}}: kind "value",
    "bound" (stopped by the timeout: at most this fast) or "refused"."""
    out = {}
    for config, few, many, _ in PANELS:
        for w in (few, many):
            cell = table[(config, w)]
            base = cell["tlc:tuned"][0]
            row = out[(config, w)] = {}
            for cm in NAMES:
                v = cell.get(cm)
                if isinstance(v, tuple):
                    row[cm] = ("value", base / v[0])
                elif isinstance(v, str) and v.startswith(">"):
                    row[cm] = ("bound", base / float(v[1:]))
                elif v == "refused":
                    row[cm] = ("refused", None)
    return out


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def fmt(x):
    return f"{x:.1f}×" if x >= 1 else f"{x:.2g}×"


def svg(sp, order, t):
    n = len(order)
    plot_bottom = TOP + n * ROW - ROW // 2
    h = plot_bottom + 70
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {h}" '
           f'width="{W}" height="{h}" role="img" aria-labelledby="t d" '
           f'font-family=\'{FONT}\'>',
           '<title id="t">Speed-up over TLC on Oubliette\'s Quint model</title>',
           '<desc id="d">For each checker, its speed over TLC tuned (log scale), on '
           'one worker and on many workers on all 64 hardware threads (64 workers on '
           'the whole state space, 32 on the counterexample), for the search of the whole '
           'state space and for the first counterexample. The README\'s tables give '
           'every value.</desc>',
           f'<rect width="{W}" height="{h}" rx="8" fill="{t["surface"]}"/>',
           f'<text x="{LABEL_X}" y="34" font-size="16" font-weight="600" '
           f'fill="{t["primary"]}">Speed-up over TLC, on Oubliette\'s Quint model</text>',
           f'<text x="{LABEL_X}" y="55" font-size="12.5" fill="{t["secondary"]}">'
           'Median wall time; TLC tuned = 1×, log scale. AMD EPYC 7502P, 32 cores, '
           '64 threads.</text>']
    # legend
    lx, ly = LABEL_X, 80
    out.append(f'<circle cx="{lx + 6}" cy="{ly - 4}" r="4.5" fill="{t["surface"]}" '
               f'stroke="{t["few"]}" stroke-width="2.5"/>')
    out.append(f'<text x="{lx + 18}" y="{ly}" font-size="12.5" fill="{t["secondary"]}">'
               '1 worker</text>')
    lx += 92
    out.append(f'<circle cx="{lx + 6}" cy="{ly - 4}" r="5.5" fill="{t["many"]}" '
               f'stroke="{t["surface"]}" stroke-width="2"/>')
    out.append(f'<text x="{lx + 18}" y="{ly}" font-size="12.5" fill="{t["secondary"]}">'
               'all 64 threads (64 workers; 32 for the counterexample)</text>')
    lx += 382
    out.append(arrow(lx + 22, ly - 4, t["muted"]))
    out.append(f'<text x="{lx + 30}" y="{ly}" font-size="12.5" fill="{t["secondary"]}">'
               'stopped at 1 h: at most this fast</text>')
    # row labels and row hairlines
    for i, cm in enumerate(order):
        y = TOP + i * ROW
        out.append(f'<text x="{LABEL_X}" y="{y + 4.5}" font-size="13" '
                   f'fill="{t["primary"]}">{esc(NAMES[cm])}</text>')
    for k, (config, few, many, title) in enumerate(PANELS):
        x0 = PX + k * (PW + GAP)

        def x(v, x0=x0):
            return x0 + PW * math.log(v / LO) / math.log(HI / LO)
        out.append(f'<text x="{x0}" y="{TOP - 24}" font-size="13" font-weight="600" '
                   f'fill="{t["primary"]}">{esc(title)}</text>')
        for i in range(n):
            y = TOP + i * ROW
            out.append(f'<line x1="{x0}" x2="{x0 + PW}" y1="{y}" y2="{y}" '
                       f'stroke="{t["grid"]}" stroke-width="1"/>')
        for v in TICKS:
            xv = x(v)
            colour = t["base"] if v == 1 else t["grid"]
            out.append(f'<line x1="{xv:.1f}" x2="{xv:.1f}" y1="{TOP - ROW // 2}" '
                       f'y2="{plot_bottom}" stroke="{colour}" '
                       f'stroke-width="{1.5 if v == 1 else 1}"/>')
            out.append(f'<text x="{xv:.1f}" y="{plot_bottom + 18}" font-size="12" '
                       f'text-anchor="middle" fill="{t["muted"]}">{v:g}×</text>')
        out.append(f'<text x="{x(1):.1f}" y="{TOP - 7}" font-size="11.5" '
                   f'text-anchor="middle" fill="{t["secondary"]}">TLC</text>')
        out.append(f'<text x="{x(1) - 8:.1f}" y="{plot_bottom + 40}" font-size="12" '
                   f'text-anchor="end" fill="{t["muted"]}">← slower than TLC</text>')
        out.append(f'<text x="{x(1) + 8:.1f}" y="{plot_bottom + 40}" font-size="12" '
                   f'fill="{t["muted"]}">faster →</text>')
        a, b = sp[(config, few)], sp[(config, many)]

        def fastest(series):
            return max(order, key=lambda cm: series[cm][1]
                       if series.get(cm, ("",))[0] == "value" else 0)
        best_a, best_b = fastest(a), fastest(b)  # labelled at their markers
        for i, cm in enumerate(order):
            y = TOP + i * ROW
            fa, fb = a.get(cm), b.get(cm)
            if (fa and fa[0] == "refused") or (fb and fb[0] == "refused"):
                out.append(f'<text x="{x(1) + 8:.1f}" y="{y + 4.5}" font-size="12" '
                           f'font-style="italic" fill="{t["muted"]}">refused the spec</text>')
                continue
            if fa and fb:
                out.append(f'<line x1="{x(fa[1]):.1f}" x2="{x(fb[1]):.1f}" y1="{y}" '
                           f'y2="{y}" stroke="{t["base"]}" stroke-width="2" '
                           'stroke-linecap="round"/>')
            for f, many_ in ((fa, False), (fb, True)):
                if not f:
                    continue
                xv = x(f[1])
                if f[0] == "bound":
                    out.append(arrow(xv, y, t["few"] if not many_ else t["many"]))
                if many_:
                    out.append(f'<circle cx="{xv:.1f}" cy="{y}" r="5.5" fill="{t["many"]}" '
                               f'stroke="{t["surface"]}" stroke-width="2"/>')
                else:
                    out.append(f'<circle cx="{xv:.1f}" cy="{y}" r="4.5" fill="{t["surface"]}" '
                               f'stroke="{t["few"]}" stroke-width="2.5"/>')
            for f, other, label in ((fa, fb, cm == best_a), (fb, fa, cm == best_b)):
                if label:  # right of the row's rightmost marker, else left
                    right = not other or other[1] <= f[1]
                    out.append(f'<text x="{x(f[1]) + (10 if right else -10):.1f}" '
                               f'y="{y + 4.5}" font-size="12" '
                               f'text-anchor="{"start" if right else "end"}" '
                               f'fill="{t["secondary"]}">{fmt(f[1])}</text>')
    out.append("</svg>")
    return "\n".join(out) + "\n"


def arrow(xv, y, colour):
    """A short arrow pointing left from xv: the value is at most this."""
    return (f'<path d="M{xv - 4:.1f} {y} h-12 m5 -4.5 l-5 4.5 l5 4.5" fill="none" '
            f'stroke="{colour}" stroke-width="2" stroke-linecap="round" '
            'stroke-linejoin="round"/>')


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--oracle", default="oracle/oubliette.json")
    p.add_argument("-o", default="figures")
    p.add_argument("records", nargs="+")
    a = p.parse_args()
    with open(a.oracle) as f:
        oracle = json.load(f)
    sp = speedups(cells(a.records, oracle, newest=True))
    core = sp[("design_core", 64)]
    # rows: fastest on the whole state space with all threads first; the
    # refusals last
    order = sorted(NAMES, key=lambda cm: -core[cm][1] if core.get(cm, ("",))[0] == "value"
                   else float("inf"))
    os.makedirs(a.o, exist_ok=True)
    for name, theme in THEMES.items():
        path = os.path.join(a.o, f"speedup-{name}.svg")
        with open(path, "w") as f:
            f.write(svg(sp, order, theme))
        print("wrote", path)
    for config, few, many, _ in PANELS:
        for w in (few, many):
            print(config, w, ", ".join(f"{NAMES[cm]} {k} {'' if v is None else f'{v:.3g}'}"
                                       for cm, (k, v) in sp[(config, w)].items()))


if __name__ == "__main__":
    main()
