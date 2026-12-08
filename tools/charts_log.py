"""Draws the chart of `log`: what one record costs the thread that logs it, by strategy (decision
91 as amended on 2026-12-07, twice: the form of the chart, then the chart after a review; and on
2026-12-08, the names of the strategies).

charts.py calls `draw` with itself as `kit`: its report reader, its marks and its style. This file
states the rules that differ from charts.py's.

- The chart draws the table `One record alone, ns` of each report. Each strategy of ORDER that
  each report holds has a row. Each report must hold the capture, `level off` and `std.fmt`.
- The reports of v0.8.0 and before name three strategies by the call of that release: `format`,
  `format, write each 4 KiB` and `format and write`. The chart reads them as the strategies of the
  same work, `into a buffer`, `flush when full` and `flush each record` (decision 91 as amended on
  2026-12-08).
- A row is a dot at the strategy's ns, on a logarithmic axis with ticks at 1, 2 and 5 of each power
  of 10. A dot gives a value at its true place, where a bar on that axis would start at its edge. A
  dot further left is better. The capture's dot is in stdx's color, and each other dot is gray.
- `level off` writes nothing, but each strategy pays its cost too: the loop, the record and its
  stamp. A dashed line marks it as the floor, and each strategy's multiple of the capture is net
  of it.
- With one job, the whisker is the cell's spread. With several jobs, a dot is their median, and
  the whisker spans the lowest job to the highest.
- The reports must name one CPU model.
- A change since the previous release is a ratio inside one job (decision 20): the ns of the
  capture or of `into a buffer` over the ns of `std.fmt` in its job, the median of the jobs. Only
  those two strategies of stdx's are marked. The chart compares two releases whose reports name
  one CPU model and one Zig version, since `std.fmt` is part of Zig. A dashed tick marks the ratio
  at the previous release, at its place over this release's `std.fmt`.

`python3 tools/charts_log_test.py` runs the tests of these rules.
"""
import math
import statistics
import sys

import chart_change

SECTION = "One record alone, ns"
COLUMN = "ns a record"
CAPTURE, FLOOR, REFERENCE = "capture", "level off", "std.fmt"
# The strategies the chart draws, in the order of its rows: the capture, then stdx's strategies
# with a writer, then std's.
ORDER = [CAPTURE, "into a buffer", "flush when full", "flush each record", REFERENCE, "std.log"]
# The strategies whose change since the previous release the chart marks: stdx's own.
MARKED = [CAPTURE, "into a buffer"]
# The name of each strategy of ORDER in the reports of v0.8.0 and before.
RENAMED = {"format": "into a buffer", "format, write each 4 KiB": "flush when full", "format and write": "flush each record"}
TITLE = "One record alone, ns a record: a dot further left is better"
# The x of the axis's left edge, and the room at the right for a dot's label.
LEFT, RIGHT = 190, 200
ROW, DOT = 26, 5
# The room past the lowest and the highest value, as a factor of the axis.
PAD = 1.3
# The ticks of each power of 10.
STEPS = (1, 2, 5)


class Strategy:
    """One row, or one ratio: the median of its jobs' values (`ns`), the jobs' lowest and highest
    (`jobs`), its noise as a share of `ns`, and its change since the previous release."""

    def __init__(self, name, cells):
        values = [ns for ns, _ in cells]
        self.name, self.ns = name, statistics.median(values)
        self.jobs = (min(values), max(values)) if len(cells) > 1 else None
        spread = statistics.median(s for _, s in cells)
        self.noise = max(spread, (max(values) - min(values)) / 2 / self.ns)
        self.change = None

    def reach(self):
        """The whisker: the jobs' range, or the cell's spread for one job."""
        return self.jobs or (self.ns * (1 - self.noise), self.ns * (1 + self.noise))


def cells_of(kit, reports):
    """Each strategy's (ns, spread) in each report, for the strategies that each report holds. A report that
    lacks the capture, `level off` or `std.fmt` exits."""
    found = []
    for report in reports:
        if SECTION not in report:
            sys.exit(f"charts_log.py: a report holds no table `{SECTION}`")
        head, rows = report[SECTION]
        cells = {RENAMED.get(row[0], row[0]): (kit.value(row[head.index(COLUMN)]), kit.spread(row[head.index(COLUMN)])) for row in rows}
        for name in (CAPTURE, FLOOR, REFERENCE):
            if not cells.get(name, (None,))[0] or cells[name][0] <= 0:
                sys.exit(f"charts_log.py: a report gives no ns for the strategy `{name}`")
        found.append(cells)
    return found


def strategies_of(kit, reports):
    """The floor, then each strategy of ORDER that each report holds."""
    found = cells_of(kit, reports)
    names = [FLOOR] + [name for name in ORDER if all(cells.get(name, (None,))[0] for cells in found)]
    return [Strategy(name, [cells[name] for cells in found]) for name in names]


def ratios_of(kit, reports):
    """Each strategy of MARKED as its ns over `std.fmt`'s in each job, by name."""
    found = cells_of(kit, reports)
    out = {}
    for name in MARKED:
        if all(cells.get(name, (None,))[0] for cells in found):
            out[name] = Strategy(name, [(cells[name][0] / cells[REFERENCE][0], math.hypot(cells[name][1], cells[REFERENCE][1]))
                                   for cells in found])
    return out


def ticks_of(low, high):
    """The ticks at 1, 2 and 5 of each power of 10, from the last at or below `low` to the first at
    or above `high`."""
    out, power = [], 10 ** math.floor(math.log10(low))
    while not out or out[-1] < high:
        out += [step * power for step in STEPS]
        power *= 10
    first = max(t for t in out if t <= low)
    last = min(t for t in out if t >= high)
    return [t for t in out if first <= t <= last]


def axis(floor, strategies, reference):
    """The axis's ticks: from the lowest whisker or the floor, over PAD, to the highest, past PAD,
    with each ratio at the previous release placed over this release's `std.fmt`."""
    values = [floor.ns] + [x for strategy in strategies for x in strategy.reach()]
    values += [reference / strategy.change.was for strategy in strategies if strategy.change and strategy.change.was]
    return ticks_of(min(values) / PAD, max(values) * PAD)


def times(factor):
    """A multiple at the precision that one job gives: 6.1× under 10, and 15× from 10."""
    return f"{factor:.1f}×" if factor < 10 else f"{factor:,.0f}×"


def net(strategy, floor, capture):
    """A strategy's multiple of the capture, each less the floor. A capture no costlier than the floor
    exits, since its multiple would mean nothing."""
    if capture.ns <= floor.ns:
        sys.exit(f"charts_log.py: the capture takes {capture.ns} ns, no more than `{FLOOR}`'s {floor.ns}")
    return (strategy.ns - floor.ns) / (capture.ns - floor.ns)


def label(strategy, floor, capture):
    """A dot's label: its ns, and its multiple of the capture, net of the floor."""
    if strategy.name == CAPTURE:
        return f"{strategy.ns:,.1f} ns: {strategy.ns - floor.ns:,.1f} ns over {FLOOR}"
    return f"{strategy.ns:,.1f} ns: {times(net(strategy, floor, capture))} the capture"


def claim_lines(floor, strategies):
    """What the panel shows, in two lines: the capture's ns over the floor, and each strategy's multiple
    of the capture, net of the floor."""
    capture = strategies[0]
    others = "; ".join(f"{w.name} {times(net(w, floor, capture))}" for w in strategies[1:])
    return [f"the capture takes {capture.ns:,.1f} ns, {capture.ns - floor.ns:,.1f} ns over {FLOOR}",
            f"net of {FLOOR}, each strategy takes this many times the capture: {others}"]


def claim(floor, strategies):
    """The two lines of `claim_lines` as one."""
    return "; ".join(claim_lines(floor, strategies))


def floor_line(kit, floor, sx, top, height):
    x = sx(floor.ns)
    return [f'<line x1="{x:.1f}" y1="{top - 14}" x2="{x:.1f}" y2="{top + height}" stroke="var(--ink2)" stroke-width="1.2" stroke-dasharray="4 3"/>',
            f'<text class="tick" x="{x + 4:.1f}" y="{top - 6}">{kit.esc(FLOOR)}, {floor.ns:,.1f} ns: a call that writes nothing</text>']


def row_svg(kit, strategy, floor, capture, sx, cy, reference):
    mark = strategy.change.mark() if strategy.change else ""
    out = [f'<text class="row" x="{LEFT - 8}" y="{cy + 4:.1f}" text-anchor="end">{kit.esc(strategy.name)}{mark}</text>',
           f'<line x1="{LEFT}" y1="{cy:.1f}" x2="{kit.WIDTH - RIGHT}" y2="{cy:.1f}" stroke="var(--grid)" stroke-dasharray="1 3"/>']
    if strategy.change:
        out.append(strategy.change.line(lambda speed: sx(reference / speed), cy, DOT))
    a, b = strategy.reach()
    out.append(f'<line x1="{sx(a):.1f}" y1="{cy:.1f}" x2="{sx(b):.1f}" y2="{cy:.1f}" stroke="var(--ink)" stroke-width="1.2"/>')
    for e in (a, b):
        out.append(f'<line x1="{sx(e):.1f}" y1="{cy - 3:.1f}" x2="{sx(e):.1f}" y2="{cy + 3:.1f}" stroke="var(--ink)" stroke-width="1.2"/>')
    fill = "var(--stdx)" if strategy.name == CAPTURE else "var(--tie)"
    out.append(f'<circle cx="{sx(strategy.ns):.1f}" cy="{cy:.1f}" r="{DOT}" fill="{fill}" stroke="var(--surface)" stroke-width="1.5"/>')
    out.append(f'<text class="val" x="{max(sx(strategy.ns) + DOT, sx(b)) + 6:.1f}" y="{cy + 4:.1f}">{kit.esc(label(strategy, floor, capture))}</text>')
    return out


def panel(kit, floor, strategies, reference, y):
    """The panel's SVG, and the y below it."""
    ticks = axis(floor, strategies, reference)
    low, high = math.log(ticks[0]), math.log(ticks[-1])
    plot = kit.WIDTH - LEFT - RIGHT
    sx = lambda ns: LEFT + plot * (min(max(math.log(ns), low), high) - low) / (high - low)
    out = [f'<text class="panel" x="16" y="{y + 16}">{kit.esc(TITLE)}</text>']
    out += [f'<text class="sub" x="16" y="{y + 33 + 16 * k}">{kit.esc(line)}</text>' for k, line in enumerate(claim_lines(floor, strategies))]
    top = y + 78
    height = ROW * len(strategies)
    for t in ticks:
        out.append(f'<line x1="{sx(t):.1f}" y1="{top}" x2="{sx(t):.1f}" y2="{top + height}" stroke="var(--grid)"/>')
        out.append(f'<text class="tick" x="{sx(t):.1f}" y="{top + height + 13}" text-anchor="middle">{t:,g}</text>')
    out.append(f'<text class="tick" x="{sx(ticks[-1]):.1f}" y="{top + height + 27}" text-anchor="end">ns a record</text>')
    out += floor_line(kit, floor, sx, top, height)
    for k, strategy in enumerate(strategies):
        out += row_svg(kit, strategy, floor, strategies[0], sx, top + k * ROW + ROW / 2, reference)
    return out, top + height + 44


def legend(kit, y, jobs, note):
    """The chart's foot: the marks, the whisker, the names of the strategies, the drops, and the
    comparison."""
    whisker = "the jobs, lowest to highest" if jobs > 1 else "the cell's spread"
    out = [f'<circle cx="22" cy="{y + 5}" r="{DOT}" fill="var(--stdx)"/>',
           f'<text class="legend" x="33" y="{y + 9}">the capture into stdx\'s ring, with no drain thread in this table</text>',
           f'<circle cx="426" cy="{y + 5}" r="{DOT}" fill="var(--tie)"/>',
           f'<text class="legend" x="437" y="{y + 9}">a strategy that formats on the thread that logs</text>']
    lines = [f"|—| {whisker}. Each multiple is net of {FLOOR}. into a buffer and both flush strategies are stdx's log with a writer.",
             "std.fmt is std.fmt.bufPrint of the same line. std.log is std.log's default logFn, which writes a shorter line.",
             "A capture drops a record when the ring is full. The other strategies drop none here, but the thread waits for each."]
    lines += [note] if note else []
    for k, line in enumerate(lines):
        out.append(f'<text class="legend" x="16" y="{y + 27 + 18 * k}">{kit.esc(line)}</text>')
    return out, y + 18 + 18 * len(lines)


def set_changes(strategies, now, then):
    """Sets the change of each strategy of MARKED: the change of its ratio to `std.fmt`, as a speed."""
    for strategy in strategies:
        if strategy.name in now and strategy.name in then:
            a, b = now[strategy.name], then[strategy.name]
            strategy.change = chart_change.Change(1 / a.ns, 1 / b.ns, chart_change.noise(a.noise, b.noise))


def one_of(kit, paths, key):
    """The one value of `key` that the reports name, or exits."""
    found = {kit.field(p, key) for p in paths}
    if len(found) != 1:
        sys.exit(f"charts_log.py: the reports name more than one {key}: {sorted(found)}")
    return found


def comparison_of(kit, paths, previous):
    """How the chart compares with the previous release: by CPU model, then by Zig version."""
    comparison = chart_change.comparison_of(one_of(kit, paths, "CPU model"), {kit.field(p, "CPU model") for p in previous})
    if comparison == chart_change.COMPARED and {kit.field(p, "Zig version") for p in paths} != {kit.field(p, "Zig version") for p in previous}:
        return chart_change.OTHER_ZIG
    return comparison


def draw(kit, benchmark, paths, previous=None, previous_tag=None, tag=None):
    """The chart of `log` from the reports at `paths`, of the release `tag`. `previous` lists the
    previous release's reports of the same chart, which `previous_tag` names."""
    model = one_of(kit, paths, "CPU model").pop()
    reports = [kit.tables(p) for p in paths]
    floor, *strategies = strategies_of(kit, reports)
    reference = next(w.ns for w in strategies if w.name == REFERENCE)
    comparison = comparison_of(kit, paths, previous or []) if previous_tag else None
    if comparison == chart_change.COMPARED:
        before = [kit.tables(p) for p in previous]
        if all(SECTION in r for r in before):
            set_changes(strategies, ratios_of(kit, reports), ratios_of(kit, before))
    runs = ", ".join(kit.field(p, "Run URL").rsplit("/", 1)[-1] for p in paths)
    jobs = f"The median of {len(paths)} jobs, runs {runs}." if len(paths) > 1 else f"One job of run {runs}."
    subs = [kit.version_line(paths, tag),
            f"{jobs} The records follow one another with nothing between them, and no capture drops."]
    body, y = panel(kit, floor, strategies, reference, 46 + 16 * len(subs))
    foot, y = legend(kit, y, len(paths), chart_change.note(previous_tag, comparison))
    height = y + 12
    title = f"What one record of stdx's {benchmark} costs the thread that logs it, on {model}"
    desc = f"{TITLE}: {claim(floor, strategies)}"
    head = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {kit.WIDTH} {height}" width="{kit.WIDTH}" height="{height}" role="img" aria-labelledby="t d">',
            f'<title id="t">{kit.esc(title)}</title>', f'<desc id="d">{kit.esc(desc)}.</desc>', kit.STYLE,
            f'<rect width="{kit.WIDTH}" height="{height}" fill="var(--surface)"/>',
            f'<text class="title" x="16" y="26">{kit.esc(title)}</text>']
    head += [f'<text class="sub" x="16" y="{46 + 16 * k}">{kit.esc(sub)}</text>' for k, sub in enumerate(subs)]
    listed = [(TITLE, strategy.name, strategy.change) for strategy in strategies if strategy.name in MARKED] if comparison == chart_change.COMPARED else ()
    return kit.Chart("\n".join(head + body + foot + ["</svg>", ""]), title, [desc], listed, comparison)
