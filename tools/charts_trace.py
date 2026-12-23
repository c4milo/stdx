"""Draws the chart of `trace`: what one span costs the thread that makes it, beside a capture of
`log`, the clock and the thread that encodes (decision 100 as amended on 2026-12-23).

charts.py calls `draw` with itself as `kit`: its report reader, its marks and its style. This file
states the rules that differ from charts.py's.

- The chart draws the two tables of each report of bench-trace. ROWS names each row's table, its
  strategy there, its label and its group. Each report must hold each of them.
- A row is a dot at the strategy's ns, on the axis of the log chart (charts_log.py): logarithmic,
  with ticks at 1, 2 and 5 of each power of 10. A dot further left is better.
- The work of the thread that makes spans is in stdx's color. The other rows are gray: a capture
  of `log`, the clock's two reads, and the work of the thread that encodes.
- With one job, the whisker is the cell's spread. With several jobs, a dot is their median, and
  the whisker spans the lowest job to the highest.
- The reports must name one CPU model.
- The chart marks no change since the previous release. Such a change is a ratio to other work
  of the same job (decision 20), and the tables hold no work of another library.

`python3 tools/charts_trace_test.py` runs the tests of these rules.
"""
import collections
import math
import statistics
import sys

import chart_change
from charts_log import ticks_of

MAKES, ENCODES = "One span on the thread that makes it, ns", "One span on the thread that encodes it, ns"
COLUMN = "ns"
# A row: the table and the strategy it reads, its label, and whether it is the work of the thread
# that makes spans.
Row = collections.namedtuple("Row", "section strategy label makes")
ROWS = [
    Row(MAKES, "a span of a trace that is not sampled", "a span that is not sampled", True),
    Row(MAKES, "a child span, no attributes", "a child span", True),
    Row(MAKES, "a span that starts a trace, no attributes", "a span that starts a trace", True),
    Row(MAKES, "a child span, 4 attributes and a constant one", "a child span with 4 attributes", True),
    Row(MAKES, "a capture of `stdx.log`, 4 fields", "a log record with 4 fields", False),
    Row(MAKES, "two reads of the clock alone", "the clock, read twice", False),
    Row(ENCODES, "a child span, no attributes", "encode a child span", False),
    Row(ENCODES, "a child span, 4 attributes and a constant one", "encode one with 4 attributes", False),
]
# The rows that the claim compares: the span with 4 attributes, the clock, and that span's encoding.
FULL, CLOCK, ENCODED = 3, 5, 7
TITLE = "One span alone, ns a span: a dot further left is better"
# The x of the axis's left edge, and the space at the right for a dot's label.
LEFT, RIGHT = 220, 90
ROW, DOT = 26, 5
# The space past the lowest and the highest value, as a factor of the axis.
PAD = 1.3


class Cost:
    """One row's cost: the median of its jobs' values (`ns`), and its whisker (`reach`), which is the
    jobs' lowest and highest, or the cell's spread for one job."""

    def __init__(self, row, cells):
        values = [ns for ns, _ in cells]
        self.row, self.ns = row, statistics.median(values)
        spread = cells[0][1]
        self.reach = (min(values), max(values)) if len(cells) > 1 else (self.ns * (1 - spread), self.ns * (1 + spread))


def cell_of(kit, report, row):
    """A row's (ns, spread) in one report. A report that lacks it exits."""
    head, rows = report.get(row.section, ([], []))
    for cells in rows:
        if cells[0] == row.strategy and COLUMN in head:
            cell = cells[head.index(COLUMN)]
            if kit.value(cell):
                return kit.value(cell), kit.spread(cell)
    sys.exit(f"charts_trace.py: a report gives no ns for `{row.strategy}` in the table `{row.section}`")


def costs_of(kit, reports):
    return [Cost(row, [cell_of(kit, report, row) for report in reports]) for row in ROWS]


def claim(costs):
    """What the panel shows: the span with 4 attributes, over it the clock's two reads, and its
    encoding on the other thread."""
    full = costs[FULL].ns
    return (f"a child span with 4 attributes takes {full:,.1f} ns; the two reads of the clock it needs take "
            f"{costs[CLOCK].ns / full:.1f}× that, and its encoding on another thread {costs[ENCODED].ns / full:.1f}×")


def row_svg(kit, cost, sx, cy):
    a, b = (sx(x) for x in cost.reach)
    fill = "var(--stdx)" if cost.row.makes else "var(--tie)"
    out = [f'<text class="row" x="{LEFT - 8}" y="{cy + 4:.1f}" text-anchor="end">{kit.esc(cost.row.label)}</text>',
           f'<line x1="{LEFT}" y1="{cy:.1f}" x2="{kit.WIDTH - RIGHT}" y2="{cy:.1f}" stroke="var(--grid)" stroke-dasharray="1 3"/>',
           f'<line x1="{a:.1f}" y1="{cy:.1f}" x2="{b:.1f}" y2="{cy:.1f}" stroke="var(--ink)" stroke-width="1.2"/>']
    out += [f'<line x1="{e:.1f}" y1="{cy - 3:.1f}" x2="{e:.1f}" y2="{cy + 3:.1f}" stroke="var(--ink)" stroke-width="1.2"/>' for e in (a, b)]
    out.append(f'<circle cx="{sx(cost.ns):.1f}" cy="{cy:.1f}" r="{DOT}" fill="{fill}" stroke="var(--surface)" stroke-width="1.5"/>')
    out.append(f'<text class="val" x="{max(sx(cost.ns) + DOT, b) + 6:.1f}" y="{cy + 4:.1f}">{cost.ns:,.1f} ns</text>')
    return out


def panel(kit, costs, y):
    """The panel's SVG, and the y below it."""
    # A spread of 100% or more reaches zero, which a logarithmic axis cannot place: the dot stands in.
    lowest = min(cost.reach[0] if cost.reach[0] > 0 else cost.ns for cost in costs)
    ticks = ticks_of(lowest / PAD, max(cost.reach[1] for cost in costs) * PAD)
    low, high = math.log(ticks[0]), math.log(ticks[-1])
    plot = kit.WIDTH - LEFT - RIGHT
    sx = lambda ns: LEFT + plot * (min(max(math.log(ns) if ns > 0 else low, low), high) - low) / (high - low)
    out = [f'<text class="panel" x="16" y="{y + 16}">{kit.esc(TITLE)}</text>',
           f'<text class="sub" x="16" y="{y + 33}">{kit.esc(claim(costs))}</text>']
    top, height = y + 46, ROW * len(costs)
    for t in ticks:
        out.append(f'<line x1="{sx(t):.1f}" y1="{top}" x2="{sx(t):.1f}" y2="{top + height}" stroke="var(--grid)"/>')
        out.append(f'<text class="tick" x="{sx(t):.1f}" y="{top + height + 13}" text-anchor="middle">{t:,g}</text>')
    for k, cost in enumerate(costs):
        out += row_svg(kit, cost, sx, top + k * ROW + ROW / 2)
    return out, top + height + 30


def legend(kit, y, jobs, note):
    """The chart's foot: the marks, the whisker, what the gray rows are, and the comparison."""
    whisker = "the jobs, lowest to highest" if jobs > 1 else "the cell's spread"
    out = [f'<circle cx="22" cy="{y + 5}" r="{DOT}" fill="var(--stdx)"/>',
           f'<text class="legend" x="33" y="{y + 9}">the start and the end of a span, on the thread that makes it</text>',
           f'<circle cx="426" cy="{y + 5}" r="{DOT}" fill="var(--tie)"/>',
           f'<text class="legend" x="437" y="{y + 9}">other work, to compare</text>']
    lines = [f"|—| {whisker}. The log record is a capture of stdx's log with the same 4 values.",
             "The program reads the clock, once for the start and once for the end. No row of a span includes those reads.",
             "Another thread encodes the spans as an OpenTelemetry request."]
    lines += [note] if note else []
    for k, line in enumerate(lines):
        out.append(f'<text class="legend" x="16" y="{y + 27 + 18 * k}">{kit.esc(line)}</text>')
    return out, y + 18 + 18 * len(lines)


def draw(kit, benchmark, paths, previous_tag=None, tag=None):
    """The chart of `trace` from the reports at `paths`, of the release `tag`."""
    models = {kit.field(p, "CPU model") for p in paths}
    if len(models) != 1:
        sys.exit(f"charts_trace.py: the reports name more than one CPU model: {sorted(models)}")
    costs = costs_of(kit, [kit.tables(p) for p in paths])
    comparison = chart_change.NO_REFERENCE if previous_tag else None
    runs = ", ".join(kit.field(p, "Run URL").rsplit("/", 1)[-1] for p in paths)
    jobs = f"The median of {len(paths)} jobs, runs {runs}." if len(paths) > 1 else f"One job of run {runs}."
    subs = [kit.version_line(paths, tag), f"{jobs} The spans follow one another with nothing between them, and none drops."]
    body, y = panel(kit, costs, 46 + 16 * len(subs))
    foot, y = legend(kit, y, len(paths), chart_change.note(previous_tag, comparison))
    height = y + 12
    title = f"What one span of stdx's {benchmark} costs the thread that makes it, on {models.pop()}"
    desc = f"{TITLE}: {claim(costs)}"
    head = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {kit.WIDTH} {height}" width="{kit.WIDTH}" height="{height}" role="img" aria-labelledby="t d">',
            f'<title id="t">{kit.esc(title)}</title>', f'<desc id="d">{kit.esc(desc)}.</desc>', kit.STYLE,
            f'<rect width="{kit.WIDTH}" height="{height}" fill="var(--surface)"/>',
            f'<text class="title" x="16" y="26">{kit.esc(title)}</text>']
    head += [f'<text class="sub" x="16" y="{46 + 16 * k}">{kit.esc(sub)}</text>' for k, sub in enumerate(subs)]
    return kit.Chart("\n".join(head + body + foot + ["</svg>", ""]), title, [desc], (), comparison)
