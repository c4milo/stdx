"""Draws the chart of `trace`: what one span costs, on the thread that makes it and on the thread
that encodes it, beside the clock and a capture of `log` (decision 100 as amended on 2026-12-23).

charts.py calls `draw` with itself as `kit`: its report reader, its marks and its style. This file
states the rules that differ from charts.py's.

- The chart draws the tables of each report of bench-trace. ROWS names each row's group, its table,
  its strategy there and its label. Each report must hold each of them.
- A row is a dot at the strategy's ns, on the axis of the log chart (charts_log.py): logarithmic,
  with ticks at 1, 2 and 5 of each power of 10. A dot further left is better.
- A row that holds a span on the thread that makes it is in stdx's color. The other rows are gray.
- A dot is the median of the jobs, and each job is a tick on the line from the lowest to the
  highest. One job has no line. The spread of a cell says how the runs of one job differ, and it
  does not show how jobs differ: of three jobs on one CPU model, one ran 30% slower.
- The chart draws the CPU model that the most jobs drew, as the regex charts do (charts_wide.py),
  and names the count of the jobs of other models.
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
from charts_wide import models_of

MAKES, ENCODES = "One span on the thread that makes it, ns", "One span on the thread that encodes it, ns"
LIBC = "One span in a program that links libc, ns"
COLUMN = "ns"
# The groups of rows, each with its heading.
SPAN = "A span, without the clock that your program reads"
CLOCKED = "The clock, read at the start and at the end"
OTHER = "Other work"
# A row: its group, the table and the strategy it reads, its label, and whether it holds a span on
# the thread that makes it.
Row = collections.namedtuple("Row", "group section strategy label makes")
ROWS = [
    Row(SPAN, MAKES, "a span of a trace that is not sampled", "a span that is not sampled", True),
    Row(SPAN, MAKES, "a child span, no attributes", "a child span", True),
    Row(SPAN, MAKES, "a span that starts a trace, no attributes", "a span that starts a trace", True),
    Row(SPAN, MAKES, "a child span, 4 attributes and a constant one", "a child span with 4 attributes", True),
    Row(CLOCKED, LIBC, "a child span, 4 attributes, and its two reads of the clock", "that span and the clock, with libc", True),
    Row(CLOCKED, LIBC, "two reads of the clock alone", "the clock alone, with libc", False),
    Row(CLOCKED, MAKES, "two reads of the clock alone", "the clock alone, without libc", False),
    Row(OTHER, MAKES, "a capture of `stdx.log`, 4 fields", "a log record with 4 fields", False),
    Row(OTHER, ENCODES, "a child span, no attributes", "encode a child span", False),
    Row(OTHER, ENCODES, "a child span, 4 attributes and a constant one", "encode one with 4 attributes", False),
]
# The rows that the claim names: the span with 4 attributes, and that span with the clock's reads.
FULL, WITH_CLOCK = 3, 4
TITLE = "One span, ns: a dot further left is better"
# The x of the axis's left edge, and the space at the right for a dot's label.
LEFT, RIGHT = 240, 90
ROW, HEADING, DOT = 24, 24, 5
# Half the height of a job's tick.
TICK = 4
# The space past the lowest and the highest value, as a factor of the axis.
PAD = 1.3


class Cost:
    """One row's cost: the ns of each job, and their median."""

    def __init__(self, row, jobs):
        self.row, self.jobs, self.ns = row, jobs, statistics.median(jobs)


def ns_of(kit, report, row):
    """A row's ns in one report. A report that lacks it exits."""
    head, rows = report.get(row.section, ([], []))
    for cells in rows:
        if cells[0] == row.strategy and COLUMN in head:
            ns = kit.value(cells[head.index(COLUMN)])
            if ns:
                return ns
    sys.exit(f"charts_trace.py: a report gives no ns for `{row.strategy}` in the table `{row.section}`")


def costs_of(kit, reports):
    return [Cost(row, [ns_of(kit, report, row) for report in reports]) for row in ROWS]


def claim(costs):
    """What the panel shows: the span with 4 attributes, without the clock and with it."""
    return (f"a child span with 4 attributes takes {costs[FULL].ns:,.1f} ns, and {costs[WITH_CLOCK].ns:,.1f} ns with the "
            f"two reads of the clock that it needs")


def row_svg(kit, cost, sx, cy):
    low, high = sx(min(cost.jobs)), sx(max(cost.jobs))
    fill = "var(--stdx)" if cost.row.makes else "var(--tie)"
    out = [f'<text class="row" x="{LEFT - 8}" y="{cy + 4:.1f}" text-anchor="end">{kit.esc(cost.row.label)}</text>',
           f'<line x1="{LEFT}" y1="{cy:.1f}" x2="{kit.WIDTH - RIGHT}" y2="{cy:.1f}" stroke="var(--grid)" stroke-dasharray="1 3"/>']
    if len(cost.jobs) > 1:
        out.append(f'<line x1="{low:.1f}" y1="{cy:.1f}" x2="{high:.1f}" y2="{cy:.1f}" stroke="var(--ink)" stroke-width="1.2"/>')
        out += [f'<line class="job" x1="{sx(ns):.1f}" y1="{cy - TICK:.1f}" x2="{sx(ns):.1f}" y2="{cy + TICK:.1f}" stroke="var(--ink)" stroke-width="1.2"/>'
                for ns in cost.jobs]
    out.append(f'<circle cx="{sx(cost.ns):.1f}" cy="{cy:.1f}" r="{DOT}" fill="{fill}" stroke="var(--surface)" stroke-width="1.5"/>')
    out.append(f'<text class="val" x="{max(sx(cost.ns) + DOT, high) + 6:.1f}" y="{cy + 4:.1f}">{cost.ns:,.1f} ns</text>')
    return out


def rows_svg(kit, costs, sx, y):
    """The rows under the headings of their groups, and the y below them."""
    out, group = [], None
    for cost in costs:
        if cost.row.group != group:
            group = cost.row.group
            out.append(f'<text class="legend" x="16" y="{y + 16}" font-weight="600">{kit.esc(group)}</text>')
            y += HEADING
        out += row_svg(kit, cost, sx, y + ROW / 2)
        y += ROW
    return out, y


def panel(kit, costs, y):
    """The panel's SVG, and the y below it."""
    values = [ns for cost in costs for ns in cost.jobs]
    ticks = ticks_of(min(values) / PAD, max(values) * PAD)
    low, high = math.log(ticks[0]), math.log(ticks[-1])
    plot = kit.WIDTH - LEFT - RIGHT
    sx = lambda ns: LEFT + plot * (min(max(math.log(ns), low), high) - low) / (high - low)
    top = y + 42
    rows, bottom = rows_svg(kit, costs, sx, top)
    out = [f'<text class="panel" x="16" y="{y + 16}">{kit.esc(TITLE)}</text>',
           f'<text class="sub" x="16" y="{y + 33}">{kit.esc(claim(costs))}</text>']
    for t in ticks:
        out.append(f'<line x1="{sx(t):.1f}" y1="{top + HEADING}" x2="{sx(t):.1f}" y2="{bottom}" stroke="var(--grid)"/>')
        out.append(f'<text class="tick" x="{sx(t):.1f}" y="{bottom + 13}" text-anchor="middle">{t:,g}</text>')
    return out + rows, bottom + 30


def legend(kit, y, jobs, note):
    """The chart's foot: the marks, the jobs, what a row leaves out, and the comparison."""
    out = [f'<circle cx="22" cy="{y + 5}" r="{DOT}" fill="var(--stdx)"/>',
           f'<text class="legend" x="33" y="{y + 9}">a span, on the thread that makes it</text>',
           f'<circle cx="306" cy="{y + 5}" r="{DOT}" fill="var(--tie)"/>',
           f'<text class="legend" x="317" y="{y + 9}">other work, to compare</text>']
    spread = "Each tick is one job, on a machine of its own, and a dot hides the ticks close to it." if jobs > 1 else "One job, so the chart does not show how far jobs differ."
    lines = [f"{spread} The axis is logarithmic.",
             "Without libc, Zig 0.16's std reads the clock with a system call where the kernel's vDSO has no DT_HASH, as on arm64.",
             "The log record holds the same 4 values. Another thread encodes the spans as an OpenTelemetry request."]
    lines += [note] if note else []
    for k, line in enumerate(lines):
        out.append(f'<text class="legend" x="16" y="{y + 27 + 18 * k}">{kit.esc(line)}</text>')
    return out, y + 18 + 18 * len(lines)


def jobs_line(kit, paths, others):
    """The jobs that the chart draws, and the count of those of other CPU models."""
    runs = ", ".join(dict.fromkeys(kit.field(p, "Run URL").rsplit("/", 1)[-1] for p in paths))
    line = f"The median of {len(paths)} jobs, in {'runs' if ', ' in runs else 'run'} {runs}." if len(paths) > 1 else f"One job of run {runs}."
    count = sum(len(of_model) for of_model in others.values())
    return line + (f" Not drawn: {count} of other CPU models." if count else "")


def draw(kit, benchmark, paths, previous_tag=None, tag=None):
    """The chart of `trace` from the reports at `paths`, of the release `tag`."""
    model, paths, others = models_of(kit, paths, jobs_min=1)
    costs = costs_of(kit, [kit.tables(p) for p in paths])
    comparison = chart_change.NO_REFERENCE if previous_tag else None
    subs = [kit.version_line(paths, tag), jobs_line(kit, paths, others),
            "The spans follow one another with nothing between them, their memory is in the cache, and none drops."]
    body, y = panel(kit, costs, 46 + 16 * len(subs))
    foot, y = legend(kit, y, len(paths), chart_change.note(previous_tag, comparison))
    height = y + 12
    title = f"What one span of stdx's {benchmark} costs, on {model}"
    desc = f"{TITLE}: {claim(costs)}"
    head = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {kit.WIDTH} {height}" width="{kit.WIDTH}" height="{height}" role="img" aria-labelledby="t d">',
            f'<title id="t">{kit.esc(title)}</title>', f'<desc id="d">{kit.esc(desc)}.</desc>', kit.STYLE,
            f'<rect width="{kit.WIDTH}" height="{height}" fill="var(--surface)"/>',
            f'<text class="title" x="16" y="26">{kit.esc(title)}</text>']
    head += [f'<text class="sub" x="16" y="{46 + 16 * k}">{kit.esc(sub)}</text>' for k, sub in enumerate(subs)]
    return kit.Chart("\n".join(head + body + foot + ["</svg>", ""]), title, [desc], (), comparison)
