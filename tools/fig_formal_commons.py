#!/usr/bin/env python3
"""The Formal Commons workflow diagram, plain and with the pilot projects tagged.

fc-workflow.svg: "How the Formal Commons works".
fc-pilots.svg:   "It has already started" (same diagram, Tau Ceti and Formal Frontier tags).
"""
from svgkit import *

FC_INK = "#1e293b"
W, H = 1800, 600

WORKFLOW_LABEL = ("Mathematicians write field guides at workshops. AI agents use the guides to build "
                  "interdependent theory libraries. Mature material moves into the Formal Commons core, "
                  "and Mathlib maintainers choose what to adopt.")
PILOTS_LABEL = ("The PDEs and Symplectic Geometry workshops at SLMath are the first field workshops. "
                "Tau Ceti's roadmaps are a starting point for field guides. Tau Ceti and Formal Frontier both run AI "
                "formalization pipelines; Formal Frontier has interdependent theory libraries. Tau Ceti contributes "
                "experience maintaining a coherent library built on Mathlib.")

DASH = ' stroke-dasharray="10 7"'


def _tag(right, top, label, color, min_left=None):
    """A small label sitting on the top border of a box, right-aligned, on a white patch.

    `label` may be a list of lines; extra lines stack upwards, so the last sits on the border.
    `min_left` keeps a wide tag from running past the box's left edge."""
    size, line_h = 22, 26
    lines = [label] if isinstance(label, str) else label
    tw = max(len(l) for l in lines) * size * 0.5 + 18
    left = right - 22 - tw
    if min_left is not None:
        left = max(left, min_left)
    extra = line_h * (len(lines) - 1)
    out = [rect(left, top - 16 - extra, tw, 30 + extra, rx=4, fill="#ffffff")]
    for i, l in enumerate(lines):
        out.append(text(left + tw / 2, top + 7 - extra + i * line_h, escape(l), size=size, weight=600,
                        fill=color))
    return out


def _node(x, y, w, h, label, sub=None, stroke=LINE, sw=2, fill_text=FC_INK, weight=400, dash=False, size=30):
    out = [rect(x, y, w, h, rx=8, fill="#ffffff", stroke=stroke, sw=sw, extra=DASH if dash else "")]
    if sub:
        out.append(text(x + w / 2, y + h / 2 - 4, escape(label), size=size, weight=weight, fill=fill_text))
        out.append(text(x + w / 2, y + h / 2 + 28, escape(sub), size=22, fill=MUTED))
    else:
        out.append(text(x + w / 2, y + h / 2 + 10, escape(label), size=size, weight=weight, fill=fill_text))
    return out


def _down(cx, y, label):
    """Blue down-arrow with a muted caption to its right."""
    return [arrow(cx - 150, y, cx - 150, y + 50, color=BLUE, sw=4, head=16),
            text(cx - 120, y + 34, escape(label), size=24, fill=MUTED, anchor="start")]


def _diagram(pilots):
    out = []
    # ── right column: library network, core, Mathlib ──
    NX, NY, NW, NH = 1080, 22, 710, 262
    cx = NX + NW / 2
    net_stroke = TEAL if pilots else LINE
    out.append(rect(NX, NY, NW, NH, rx=10, fill="none", stroke=net_stroke, sw=2.5 if pilots else 2, extra=DASH))
    out.append(text(cx, NY + 46, "Interdependent theory libraries", size=28, fill=FC_INK))
    LW, LH, LG = 160, 58, 80
    lx0 = cx - (3 * LW + 2 * LG) / 2
    rows = [NY + 76, NY + 76 + LH + 52]
    # A plausible slice of a formal PDE ecosystem. Each arrow points from a library to one that
    # builds on it: Sobolev → Elliptic PDE → Navier–Stokes, Semigroups → Parabolic PDE →
    # Allen–Cahn, plus Sobolev → Parabolic PDE and Parabolic PDE → Navier–Stokes.
    names = [["Sobolev", "Elliptic PDE", "Navier–Stokes"],
             ["Semigroups", "Parabolic PDE", "Allen–Cahn"]]
    for r, ry in enumerate(rows):
        for c in range(3):
            out += _node(lx0 + c * (LW + LG), ry, LW, LH, names[r][c], size=24)
        for c in range(2):
            x1 = lx0 + c * (LW + LG) + LW + 8
            out.append(arrow(x1, ry + LH / 2, x1 + LG - 16, ry + LH / 2, color=LINE, sw=3, head=12))
    # the two diagonal arrows between rows
    # corner to corner: Sobolev's bottom-right to Parabolic PDE's top-left, and Parabolic PDE's
    # top-right to Navier–Stokes's bottom-left (a small gap off each corner).
    g = 5
    r1b, r2t = rows[0] + LH + g, rows[1] - g
    out.append(arrow(lx0 + LW + g, r1b, lx0 + LW + LG - g, r2t, color=LINE, sw=3, head=12))
    out.append(arrow(lx0 + 2 * LW + LG + g, r2t, lx0 + 2 * (LW + LG) - g, r1b, color=LINE, sw=3, head=12))
    if pilots:
        out += _tag(NX + NW, NY, "Formal Frontier", TEAL)

    y = NY + NH + 12
    out += _down(cx, y, "Upstreamed as it matures")
    CW, CH = 440, 70
    cy = y + 62
    out += _node(cx - CW / 2, cy, CW, CH, "Formal Commons core", stroke=FC_INK if pilots else BLUE,
                 sw=2.5, fill_text=BLUE, weight=600, dash=pilots)
    if pilots:
        out += _tag(cx + CW / 2, cy, "Tau Ceti", FC_INK)
    y = cy + CH + 12
    out += _down(cx, y, "Selected by Mathlib maintainers")
    MW, MH = 440, 92
    out += _node(cx - MW / 2, y + 62, MW, MH, "Mathlib", sub="Shared foundation", stroke=FC_INK, sw=3.5,
                 weight=700)

    # ── left row: Mathematicians → Field guides → AI formalization → network ──
    BH = 104
    # "AI formalization" feeds both the library network and the core: two diagonal arrows into
    # the left edges of the two boxes, with equal and opposite slopes. The network arrow lands
    # low on its box's left edge (NET_Y); the pipeline row sits at the height that makes the
    # slopes match.
    boxes = [(0, 240, "Mathematicians", "Field workshops"),
             (290, 330, "Field guides", "Sources, results, dependencies"),
             (670, 240, "AI formalization", None)]
    src_x = boxes[-1][0] + 4 + boxes[-1][1] + 8
    net = (NX - 8, NY + NH - 84)
    core = (cx - CW / 2 - 8, cy + CH / 2)
    dn, dc = net[0] - src_x, core[0] - src_x
    src_y = (net[1] * dc + core[1] * dn) / (dn + dc)
    by = src_y - BH / 2
    for i, (bx, bw, label, sub) in enumerate(boxes):
        bx += 4
        if i == 0 and pilots:
            out += _node(bx, by, bw, BH, label, sub=sub, stroke=RUST, sw=2.5, dash=True)
            out += _tag(bx + bw, by, "PDEs/Symplectic Geometry", RUST, min_left=bx + 6)
        elif i == 1 and pilots:
            out += _node(bx, by, bw, BH, label, sub=sub, stroke=FC_INK, dash=True)
            out += _tag(bx + bw, by, "Tau Ceti’s roadmaps", FC_INK)
        elif i == 2 and pilots:
            out += _node(bx, by, bw, BH, label, sub=sub, stroke=TEAL, sw=2.5, dash=True)
            out += _tag(bx + bw, by, "TC + FF", TEAL)
        else:
            out += _node(bx, by, bw, BH, label, sub=sub)
        if i + 1 < len(boxes):
            out.append(arrow(bx + bw + 8, by + BH / 2, boxes[i + 1][0] + 4 - 8, by + BH / 2,
                             color=MUTED, sw=3, head=14))
        else:
            for tx, ty in (net, core):
                out.append(arrow(bx + bw + 8, by + BH / 2, tx, ty, color=MUTED, sw=3, head=14))
    return svg(W, H, PILOTS_LABEL if pilots else WORKFLOW_LABEL, out)


FIGURES = {
    "fc-workflow.svg": lambda: _diagram(False),
    "fc-pilots.svg": lambda: _diagram(True),
}
