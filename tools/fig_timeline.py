#!/usr/bin/env python3
"""The autoformalization timeline (ported from the old Timeline.lean + timeline.css).

Each milestone is a vertical stem hanging from the axis, with its label at the
bottom end of the stem. Stem heights and label sides are hand-tuned (Kim-approved)
so that no label overlaps another label or crosses a stem; heights are given at the
old 1280x720 scale and multiplied by 1.5 here."""
from datetime import date
from html import escape

from svgkit import *

TL_INK = "#1e293b"
SCALE = 1.6  # 1.5 would match 1280 -> 1920 exactly; 1.6 gives the stacked labels breathing room

# (title lines, detail, url, date, stem height at 1280x720, label side)
MILESTONES = [
    (["GPT-f in Lean"], "OpenAI",
     "https://github.com/jesse-michael-han/lean-gptf", "2021-01-18", 42, "right"),
    (["Olympiad problems"], "OpenAI · Lean",
     "https://openai.com/index/formal-math/", "2022-02-02", 75, "left"),
    (["Autoformalization", "with LLMs"], "Wu et al. · Isabelle/HOL",
     "https://arxiv.org/abs/2205.12615", "2022-05-25", 42, "right"),
    (["Sagredo"], "Kim Morrison · GPT-4 and Lean",
     "https://www.youtube.com/watch?v=CEwRMT0GpKo", "2023-04-10", 75, "right"),
    (["AlphaProof and AlphaGeometry 2"], "DeepMind · IMO silver level",
     "https://deepmind.google/blog/ai-solves-imo-problems-at-silver-medal-level/", "2024-07-25", 120, "left"),
    (["De Bruijn’s abc result"], "Morph Labs · 3.5K lines",
     "https://github.com/ghostofpokemon/lean-abc-true-almost-always", "2025-06-12", 42, "left"),
    (["Aristotle"], "Harmonic · IMO gold level",
     "https://github.com/harmonic-ai/IMO2025", "2025-07-28", 73, "left"),
    (["Strong PNT"], "Math Inc · 25K lines",
     "https://www.math.inc/gauss", "2025-09-11", 104, "left"),
    (["Sphere packing, dim. 8"], "Math Inc",
     "https://github.com/math-inc/Sphere-Packing-Lean", "2026-02-23", 135, "left"),
    (["Unit distances"], "OpenAI · 1.2M lines",
     "https://xenaproject.wordpress.com/2026/07/20/human-mathematicians-are-being-outcounterexampled/",
     "2026-06-26", 166, "left"),
    (["PutnamBench, 672/672"], "Aleph Prover",
     "https://trishullab.github.io/PutnamBench/leaderboard", "2026-08-26", 197, "left"),
    (["Fermat’s Last Theorem"], "Anthropic · 13M lines",
     "https://www.anthropic.com/research/formalizing-fermats-last-theorem", "2026-09-04", 228, "left"),
    (["Finite simple groups"], "Oct 26 · Axiom · 43.1M lines",
     "https://axiommath.ai/research/the-enormous-theorem-formalized/", "2026-10-26", 259, "left"),
    (["The Stacks Project"], "Nov 4 · Axiom · 16M lines",
     "https://axiommath.ai/research/the-stacks-project-formalized/", "2026-11-04", 290, "left"),
    (["RH and Dirichlet GRH"], "Nov 20 · Levent Alpöge and Claude",
     "https://alpo.ge/remark.pdf", "2026-11-20", 321, "left"),
    (["VP ≠ VNP"], "Nov 23–24 · Anthropic and OpenAI",
     "https://github.com/anthropics/formal-math/tree/vp-vnp/vp-vnp", "2026-11-23", 352, "left"),
    (["Matrix exponent ω = 9/4"], "Nov 24 · OpenAI · division-free",
     "https://github.com/openai/math/blob/main/lean/docs/107.md", "2026-11-24", 383, "left"),
    (["Formal Papers"], "Dec 4 · Google DeepMind · collection",
     "https://github.com/google-deepmind/formal-papers", "2026-12-04", 414, "left"),
    (["¬SPC₄"], "Dec 4 · OpenAI · claimed disproof",
     "https://github.com/openai/math/blob/main/lean/docs/381.md", "2026-12-04", 445, "left"),
    (["abc, Vojta, Zilber–Pink?"], "Dec 7 · Levent",
     "https://x.com/__alpoge__/status/2130080183470411888", "2026-12-07", 476, "left"),
]

W, H = 1800, 850
X0, X1 = 30, 1780          # plot extent; X0 leaves room for the centred "2021" label
AXIS_Y = 44
FIRST, LAST = date(2021, 1, 1), date(2026, 12, 8)
TITLE, DETAIL, TICK = 26, 22, 22
GAP = 12                    # horizontal gap between stem and label


def xpos(d):
    return X0 + (d - FIRST).days / (LAST - FIRST).days * (X1 - X0)


def timeline():
    out = []
    # Axis and year ticks.
    out.append(f'<line x1="{X0}" y1="{AXIS_Y}" x2="{X1}" y2="{AXIS_Y}" stroke="{TL_INK}" stroke-width="3"/>')
    for year in range(2021, 2027):
        x = xpos(date(year, 1, 1))
        # Ticks and year labels sit above the axis, so no stem runs through them.
        out.append(f'<line x1="{x:.1f}" y1="{AXIS_Y - 9}" x2="{x:.1f}" y2="{AXIS_Y}" '
                   f'stroke="{TL_INK}" stroke-width="1.5"/>')
        out.append(text(f"{x:.1f}", AXIS_Y - 15, year, size=TICK, fill=MUTED))
    # Stems first, then dots, then labels on top.
    labels, dots = [], []
    for titles, detail, url, when, stem, side in MILESTONES:
        d = date.fromisoformat(when)
        x = xpos(d)
        end = AXIS_Y + stem * SCALE
        out.append(f'<line x1="{x:.1f}" y1="{AXIS_Y}" x2="{x:.1f}" y2="{end:.1f}" '
                   f'stroke="{RUST}" stroke-width="1.5"/>')
        dots.append(f'<circle cx="{x:.1f}" cy="{AXIS_Y}" r="5.5" fill="{RUST}" stroke="#ffffff" stroke-width="1.5"/>')
        lx = x - GAP if side == "left" else x + GAP
        anchor = "end" if side == "left" else "start"
        y = end - 4
        lines = []
        for t in titles:
            lines.append(text(f"{lx:.1f}", f"{y:.1f}", escape(t), size=TITLE, weight=600,
                              fill=TL_INK, anchor=anchor))
            y += 26
        labels.append(f'<a href="{escape(url)}">' + "".join(lines) + "</a>")
        labels.append(text(f"{lx:.1f}", f"{y - 4:.1f}", escape(detail), size=DETAIL,
                           fill=MUTED, anchor=anchor))
    return svg(W, H, "Autoformalization milestones, 2021 to today", out + dots + labels)


FIGURES = {"timeline.svg": timeline}
