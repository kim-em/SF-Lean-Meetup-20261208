#!/usr/bin/env python3
"""Data charts: the quality-metrics bar chart and the Formal Frontier dependency graph.
Ported from QualityMetrics.lean / quality-metrics.css and FrontierGraph.lean."""
from svgkit import *

C_INK = "#1e293b"
C_AXIS = "#cbd5e1"
C_LABEL = "#64748b"
CATEGORY = {"human": "#1e293b", "library": RUST, "project": "#94a3b8"}


# ── Quality metrics ────────────────────────────────────────────────────

QM_LIBRARIES = [
    ("Mathlib", "human"), ("Tau Ceti", "library"), ("Formal Frontier", "library"),
    ("Lean Pool", "project"), ("FLT (Anthropic)", "project"), ("OpenAI Math", "project"),
    ("Finite simple groups (Axiom)", "project"),
    ("PaperLib (DeepMind)", "library"), ("Formal Papers (DeepMind)", "project"),
]


def _m(label, percent, lower, upper):
    return ("measured", label, percent, lower, upper)


def _na(reason):
    return ("unavailable", reason)


# Percentages and 95% intervals from Adam Topaz's October 2026 slide.
# Interval endpoints were read from the plotted coordinates and rounded to two decimals.
# The last two rows (DeepMind, n = 100 Sonnet samples) are from the 2026-12-07 edit of
# https://taucetiproject.org/blog/2026-10-28-simple-quality-indicators-for-lean-libraries/
# with Wilson 95% intervals.
QM_PANELS = [
    ("Theorems with an unnecessary hypothesis", 30, 5,
     [_m("2.0", 2.0, 0.92, 4.29), _m("4.0", 4.0, 2.30, 6.86),
      _m("4.0", 4.0, 2.30, 6.86), _m("13.0", 13.0, 9.66, 17.28),
      _m("17.3", 17.3, 13.47, 22.02), _m("16.0", 16.0, 12.29, 20.57),
      _m("23.3", 23.3, 18.90, 28.44),
      _m("8.0", 8.0, 4.11, 15.00), _m("6.0", 6.0, 2.78, 12.48)], "%"),
    ("Theorems whose result Mathlib already has", 15, 5,
     [_na("the reference"), _m("3.5", 3.5, 2.53, 4.83),
      _m("4.5", 4.5, 3.38, 5.97), _m("5.8", 5.8, 4.51, 7.42),
      _m("11.8", 11.8, 9.95, 13.95), _m("2.7", 2.7, 1.36, 5.17),
      _m("5.0", 5.0, 3.05, 8.08),
      _m("3.0", 3.0, 1.03, 8.45), _m("3.0", 3.0, 1.03, 8.45)], "%"),
    # Sonnet findings per 1,000 lines, with bootstrap 95% intervals over files (same blog post).
    # Per-file rates mostly measure file length, and DeepMind's files are about five times longer.
    ("Repeated proof machinery per 1,000 lines", 4, 1,
     [_m("0.82", 0.82, 0.63, 1.00), _m("1.11", 1.11, 0.85, 1.38),
      _m("2.10", 2.10, 1.83, 2.40), _m("1.93", 1.93, 1.59, 2.33),
      _m("2.27", 2.27, 2.06, 2.50), _m("2.96", 2.96, 2.49, 3.51),
      _m("3.48", 3.48, 3.15, 3.83),
      _m("2.11", 2.11, 1.88, 2.34), _m("2.43", 2.43, 2.22, 2.63)], ""),
    ("Definitions incorrect or needlessly narrow*", 15, 5,
     [_m("1.0", 1.0, 0.49, 1.89), _m("1.2", 1.2, 0.67, 2.15),
      _m("3.8", 3.8, 2.64, 5.36), _m("8.3", 8.3, 5.95, 11.50),
      _na("no docstrings to check against"), _na("not measured"),
      _na("not measured"),
      _na("not measured"), _na("not measured")], "%"),
]

QM_W = 1800
QM_LABEL_W = 330   # row-label column, left panels only
QM_INSET = 80      # room right of each track for the value labels
QM_GAP = 70        # between the two panel columns
QM_TRACK = (QM_W - QM_LABEL_W - 2 * QM_INSET - QM_GAP) // 2
QM_ROW = 27
QM_BAR = 17
QM_TITLE_H = 40    # title baseline to first row top
QM_PANEL_GAP = 34


def _qm_panel(x0, y0, title, maximum, step, observations, unit, labels):
    """A panel whose track starts at x0 and whose title baseline is at y0; returns (body, bottom)."""
    out = [text(x0, y0, escape(title), size=26, weight=600, fill=C_INK, anchor="start")]
    top = y0 + QM_TITLE_H - 26
    scale = lambda p: x0 + QM_TRACK * p / maximum
    for i, ((name, category), obs) in enumerate(zip(QM_LIBRARIES, observations)):
        ry = top + i * QM_ROW
        cy = ry + QM_ROW / 2
        if labels:
            out.append(text(x0 - 14, cy + 8, escape(name), size=24, fill=C_INK, anchor="end"))
        if obs[0] == "unavailable":
            out.append(text(x0 + 10, cy + 7, escape("– " + obs[1]), size=22, fill=C_LABEL, anchor="start"))
            continue
        _, label, percent, lower, upper = obs
        color = CATEGORY[category]
        out.append(f'<rect x="{x0}" y="{cy - QM_BAR / 2}" width="{scale(percent) - x0:.1f}" '
                   f'height="{QM_BAR}" fill="{color}"/>')
        lo, hi = scale(lower), scale(upper)
        out.append(f'<path d="M{lo:.1f} {cy} H{hi:.1f} M{lo:.1f} {cy - 4} V{cy + 4} '
                   f'M{hi:.1f} {cy - 4} V{cy + 4}" stroke="{C_INK}" stroke-width="1.5" fill="none"/>')
        out.append(text(f"{hi + 8:.1f}", cy + 7, f"{label}{unit}", size=22, weight=600, fill=C_INK, anchor="start"))
    bottom = top + len(observations) * QM_ROW
    # Axis: the left spine, the baseline, ticks and labels.
    out.append(f'<path d="M{x0} {top} V{bottom} H{x0 + QM_TRACK}" stroke="{C_AXIS}" stroke-width="1.5" fill="none"/>')
    for k in range(maximum // step + 1):
        tx = scale(k * step)
        out.append(f'<line x1="{tx:.1f}" y1="{bottom}" x2="{tx:.1f}" y2="{bottom + 6}" stroke="{C_AXIS}" stroke-width="1.5"/>')
        out.append(text(f"{tx:.1f}", bottom + 28, f"{k * step}{unit}", size=20, fill=C_LABEL))
    return out, bottom + 28


def quality_metrics():
    body = []
    xs = [QM_LABEL_W, QM_LABEL_W + QM_TRACK + QM_INSET + QM_GAP]
    y = 26
    for r in range(2):
        bottoms = []
        for c in range(2):
            title, maximum, step, obs, unit = QM_PANELS[2 * r + c]
            out, b = _qm_panel(xs[c], y, title, maximum, step, obs, unit, labels=(c == 0))
            body += out
            bottoms.append(b)
        y = max(bottoms) + QM_PANEL_GAP + 26
    # Legend, centred.
    # Label widths in px at 24px Source Sans 3, measured from a rendering.
    legend = [("Written by people", "human", 176), ("AI, built as a library", "library", 190),
              ("AI, one result at a time", "project", 223)]
    size, sq, gap = 24, 18, 56
    widths = [sq + 10 + w for _, _, w in legend]
    lx = (QM_W - sum(widths) - gap * (len(legend) - 1)) / 2
    ly = y - 4
    for (s, cat, _), w in zip(legend, widths):
        body.append(f'<rect x="{lx:.1f}" y="{ly - sq + 2}" width="{sq}" height="{sq}" fill="{CATEGORY[cat]}"/>')
        body.append(text(f"{lx + sq + 10:.1f}", ly, s, size=size, fill=C_INK, anchor="start"))
        lx += w + gap
    return svg(QM_W, ly + 10, "Quality metrics of Lean libraries written by people and by AI", body)


# ── Formal Frontier dependency graph ───────────────────────────────────

# Repository names, labels, and (column, row) placement for the October 29 snapshot.
FF_LIBRARIES = [
    ("complex-analysis", "Complex analysis", 0, 22),
    ("coherent-modules", "Coherent modules", 0, 108),
    ("algebraic-direct-limits", "Algebraic direct\nlimits", 0, 180),
    ("ringed-spaces", "Ringed spaces", 1, 22),
    ("graded-rings", "Graded rings", 1, 52),
    ("finite-etale-algebras", "Finite étale\nalgebras", 1, 101),
    ("minimal-primes", "Minimal primes", 1, 143),
    ("multivariate-polynomials", "Multivariate\npolynomials", 1, 180),
    ("group-theory", "Group theory", 1, 332),
    ("ideal-completion", "Ideal completion", 1, 456),
    ("scheme-properties", "Scheme\nproperties", 2, 82),
    ("toric-ideals", "Toric ideals", 2, 133),
    ("formal-power-series", "Formal power\nseries", 2, 189),
    ("adic-modules", "Adic modules", 2, 273),
    ("finite-group-tate-cohomology", "Finite-group\nTate cohomology", 2, 327),
    ("supernatural-numbers", "Supernatural\nnumbers", 2, 375),
    ("profinite-groups", "Profinite groups", 2, 416),
    ("spectral-stone-duality", "Spectral Stone\nduality", 2, 456),
    ("projective-space", "Projective space", 3, 65),
    ("general-linear-groups", "General linear\ngroups", 3, 272),
    ("continuous-group-cohomology", "Continuous group\ncohomology", 3, 332),
    ("valuation-integers", "Valuation\nintegers", 3, 402),
    ("sheaf-cohomology", "Sheaf cohomology", 3, 456),
    ("sequence-growth", "Sequence growth", 4, 128),
    ("algebraic-groups", "Algebraic groups", 4, 221),
    ("stable-range", "Stable range", 4, 281),
    ("norm-forms", "Norm forms", 5, 154),
    ("projective-modules", "Projective\nmodules", 5, 295),
    ("metrization", "Metrization", 5, 342),
    ("simplicial-objects", "Simplicial\nobjects", 6, 295),
    ("vector-bundles", "Vector bundles", 6, 342),
    ("fundamental-groupoids", "Fundamental\ngroupoids", 6, 410),
    ("sphere-topology", "Sphere topology", 7, 378),
]

FF_CHAIN = [
    "algebraic-direct-limits", "multivariate-polynomials", "adic-modules",
    "general-linear-groups", "stable-range", "projective-modules",
    "simplicial-objects", "sphere-topology",
]

# Each pair (A, B) says that B pins a release of A in its Lake manifest.
FF_OTHER_EDGES = [
    ("adic-modules", "valuation-integers"),
    ("algebraic-groups", "norm-forms"),
    ("coherent-modules", "algebraic-groups"),
    ("coherent-modules", "graded-rings"),
    ("coherent-modules", "multivariate-polynomials"),
    ("coherent-modules", "scheme-properties"),
    ("complex-analysis", "ringed-spaces"),
    ("finite-etale-algebras", "scheme-properties"),
    ("finite-group-tate-cohomology", "continuous-group-cohomology"),
    ("fundamental-groupoids", "sphere-topology"),
    ("general-linear-groups", "algebraic-groups"),
    ("general-linear-groups", "projective-modules"),
    ("graded-rings", "projective-space"),
    ("graded-rings", "scheme-properties"),
    ("group-theory", "adic-modules"),
    ("group-theory", "algebraic-groups"),
    ("group-theory", "fundamental-groupoids"),
    ("group-theory", "profinite-groups"),
    ("group-theory", "projective-modules"),
    ("group-theory", "supernatural-numbers"),
    ("ideal-completion", "spectral-stone-duality"),
    ("metrization", "vector-bundles"),
    ("minimal-primes", "scheme-properties"),
    ("minimal-primes", "toric-ideals"),
    ("multivariate-polynomials", "formal-power-series"),
    ("multivariate-polynomials", "norm-forms"),
    ("multivariate-polynomials", "scheme-properties"),
    ("multivariate-polynomials", "toric-ideals"),
    ("profinite-groups", "continuous-group-cohomology"),
    ("projective-modules", "vector-bundles"),
    ("scheme-properties", "algebraic-groups"),
    ("scheme-properties", "projective-space"),
    ("sequence-growth", "norm-forms"),
    ("spectral-stone-duality", "sheaf-cohomology"),
    ("spectral-stone-duality", "valuation-integers"),
]

# Longer edges use an intermediate row to avoid obscuring other nodes.
FF_BRIDGE_ROW = {
    ("coherent-modules", "algebraic-groups"): 227,
    ("group-theory", "algebraic-groups"): 245,
    ("group-theory", "fundamental-groupoids"): 433,
    ("group-theory", "projective-modules"): 307,
    ("multivariate-polynomials", "norm-forms"): 158,
    ("general-linear-groups", "projective-modules"): 255,
}

# Geometry is kept in the units of FrontierGraph.lean (a 1160 x 484 box) and scaled by FF_S.
FF_S = 1.5
FF_TOP = 6  # trim the empty band above the first row


def _ff_transitive_reduction(edges):
    """Drop each edge (a, b) for which some other path already leads from a to b."""
    adj = {}
    for a, b in edges:
        adj.setdefault(a, set()).add(b)

    def reachable(a, skip):
        seen, stack = set(), [x for x in adj.get(a, ()) if (a, x) != skip]
        while stack:
            x = stack.pop()
            if x not in seen:
                seen.add(x)
                stack += adj.get(x, ())
        return seen

    return [e for e in edges if e[1] not in reachable(e[0], e)]


def _ff_geom(lib):
    repo, label, col, row = lib
    lines = label.split("\n")
    x = 83 + 142 * col
    w = 19 + 7 * max(len(l) for l in lines)
    h = 10 + 15 * len(lines)
    return x, row, w, h, lines


def frontier_graph():
    libs = {lib[0]: lib for lib in FF_LIBRARIES}

    def edge(a, b, highlight):
        xa, ya, wa, _, _ = _ff_geom(libs[a])
        xb, yb, wb, _, _ = _ff_geom(libs[b])
        start = xa + wa // 2 + 2
        stop = xb - wb // 2 - 2
        mid = (start + stop) // 2
        row = FF_BRIDGE_ROW.get((a, b))
        if row is not None:
            first = start + (stop - start) // 5
            last = stop - (stop - start) // 5
            d = f"M{start} {ya} C{first} {ya} {first} {row} {mid} {row} S{last} {yb} {stop} {yb}"
        else:
            d = f"M{start} {ya} C{mid} {ya} {mid} {yb} {stop} {yb}"
        color = TEAL if highlight else LINE
        marker = "ff-arrow-hl" if highlight else "ff-arrow"
        sw = "2.2" if highlight else "1.15"
        return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{sw}" marker-end="url(#{marker})"/>'

    def node(lib):
        repo = lib[0]
        x, y, w, h, lines = _ff_geom(lib)
        on = repo in FF_CHAIN
        color = TEAL if on else LINE
        weight = 600 if on else 400
        spans = "".join(f'<tspan x="{x}" y="{y - 7 * (len(lines) - 1) + 15 * i}">{escape(l)}</tspan>'
                        for i, l in enumerate(lines))
        return (f'<a href="https://github.com/FormalFrontier/{repo}">'
                f'<rect x="{x - w // 2}" y="{y - h // 2}" width="{w}" height="{h}" rx="8" fill="white" '
                f'stroke="{color}" stroke-width="1.25"/>'
                f'<text text-anchor="middle" dominant-baseline="central" font-weight="{weight}">{spans}</text></a>')

    def marker(mid, color):
        return (f'<marker id="{mid}" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto" '
                f'markerUnits="userSpaceOnUse"><path d="M0 0 L8 4 L0 8 Z" fill="{color}"/></marker>')

    body = ["<defs>" + marker("ff-arrow", LINE) + marker("ff-arrow-hl", TEAL) + "</defs>",
            f'<g transform="scale({FF_S}) translate(0 {-FF_TOP})" font-size="14" fill="{C_INK}">']
    # Draw only the transitive reduction: an arrow implied by a longer path is left out.
    chain = list(zip(FF_CHAIN, FF_CHAIN[1:]))
    shown = set(_ff_transitive_reduction(FF_OTHER_EDGES + chain))
    body += [edge(a, b, False) for a, b in FF_OTHER_EDGES if (a, b) in shown]
    body += [edge(a, b, True) for a, b in chain if (a, b) in shown]
    body += [node(lib) for lib in FF_LIBRARIES]
    body.append("</g>")
    out = svg(int(1160 * FF_S), int((484 - FF_TOP) * FF_S),
              "Formal Frontier library dependencies on October 29, 2026", body)
    # It contains links, so it is a group rather than an image.
    return out.replace('role="img"', 'role="group"', 1)


FIGURES = {
    "quality-metrics.svg": quality_metrics,
    "frontier-graph.svg": frontier_graph,
}
