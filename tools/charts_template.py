"""Draws the chart of `template`: how long stdx and other template libraries take to write the same
three pages (decision 102 as amended on 2026-12-23).

charts.py calls `draw` with itself as `kit`: its report reader, its marks and its style. This file
states the rules that differ from charts.py's.

- The chart draws the one table of each report of bench-template, a panel for each page. LIBRARIES
  names each library's column, its label and its language. Each report must hold each of them.
- A row is a dot at the library's time over stdx's time in the same job, since decision 20 compares
  only numbers of one job. A dot further left is faster. Every panel shares one logarithmic axis,
  with ticks at 1, 2 and 5 of each power of 10, and a line at 1 for stdx.
- The rows of a panel go from the fastest library to the slowest. A library that is ahead of stdx
  stands above it, in the color of a loss. It is ahead where its ratio is below 1 by 5% or more, and
  by more than half the range of the jobs. A library inside that is level.
- A dot is the median of the jobs, and each job is a tick on the line from the lowest to the
  highest. One job has no line. The label is the ratio, and then the median of the library's µs.
- The chart draws the CPU model that the most jobs drew, as the regex charts do (charts_wide.py),
  and names the count of the jobs of other models.
- stdx's row marks its change since the previous release, by chart_change.py's rules: stdx's speed
  over that of REFERENCE in the same job, at this release and at the previous one.
- The report's column `one copy` is not drawn. It is a floor for the reader of the report, and no
  library writes a page that way.

`python3 tools/charts_template_test.py` runs the tests of these rules.
"""
import collections
import math
import statistics
import sys

import chart_change
from charts_log import ticks_of
from charts_wide import models_of

SECTION = "One page, µs"
# A library: the report's column and the record's row that names its version, and its language. One
# with no language is no library, and its row is there to compare.
Library = collections.namedtuple("Library", "column language")
STDX = Library("stdx", "Zig")
LIBRARIES = [
    STDX,
    Library("zt", "Zig"), Library("zmpl", "Zig"), Library("ztl", "Zig"),
    Library("askama", "Rust"), Library("MiniJinja", "Rust"), Library("Handlebars", "Rust"),
    Library("Go html/template", "Go"), Library("templ", "Go"), Library("quicktemplate", "Go"),
    Library("std print", None),
]
# The library that stdx's change since the previous release is measured by: the most downloaded of
# those that turn a page into code when the program is built, as stdx does.
REFERENCE = "askama"
# A page: its row in the table, and what the panel's title says of it.
Page = collections.namedtuple("Page", "name title")
PAGES = [
    Page("order", "A small page with a few values, 1 KB"),
    Page("table", "A table of 1,000 rows, 139 KB"),
    Page("text", "One long text, 67 KB"),
]
# The x of the axis's left edge, and the space at the right for a dot's label.
LEFT, RIGHT = 226, 128
ROW, DOT = 20, 5
# Half the height of a job's tick.
TICK = 4
# The space past the lowest and the highest value, as a factor of the axis.
PAD = 1.1


class Row:
    """One library's time for one page: its ratio over stdx's in each job, and its median µs."""

    def __init__(self, library, micros, stdx):
        self.library = library
        self.jobs = [mine / own for mine, own in zip(micros, stdx)]
        self.ratio, self.micros = statistics.median(self.jobs), statistics.median(micros)
        self.change = None

    def noise(self):
        return (max(self.jobs) - min(self.jobs)) / 2 / self.ratio

    def kind(self):
        if self.library is STDX:
            return "stdx"
        if self.library.language is None:
            return "compared"
        if abs(self.ratio - 1) < max(chart_change.THRESHOLD, self.noise()):
            return "level"
        return "ahead" if self.ratio < 1 else "behind"


def micros_of(kit, report, page, library):
    """A library's µs for a page in one report. A report that lacks it exits."""
    head, rows = report.get(SECTION, ([], []))
    for cells in rows:
        if cells[0] == page.name and library.column in head:
            micros = kit.value(cells[head.index(library.column)])
            if micros:
                return micros
    sys.exit(f"charts_template.py: a report gives no µs of `{library.column}` for the page `{page.name}`")


def rows_of(kit, reports, page):
    """The page's rows, the fastest first."""
    stdx = [micros_of(kit, report, page, STDX) for report in reports]
    rows = [Row(library, [micros_of(kit, report, page, library) for report in reports], stdx) for library in LIBRARIES]
    return sorted(rows, key=lambda row: row.ratio)


def names(rows, kind):
    return [row.library.column for row in rows if row.kind() == kind]


def claim(rows):
    """What a panel shows: how many libraries stdx beats, and the name of each that it does not."""
    behind, level, ahead = (names(rows, kind) for kind in ("behind", "level", "ahead"))
    out = f"stdx is faster than {len(behind)} of {len(behind) + len(level) + len(ahead)} libraries"
    if level:
        out += f", level with {' and '.join(level)}"
    if ahead:
        out += f", slower than {' and '.join(ahead)}"
    return out


def speed(rows):
    """stdx's speed over REFERENCE's, and its noise."""
    row = next(row for row in rows if row.library.column == REFERENCE)
    return row.ratio, row.noise()


def previous_reports(kit, model, previous):
    """The previous release's reports of the drawn CPU model, and how the chart compares with it."""
    previous = [path for path in previous or [] if SECTION in kit.tables(path)]
    if not previous:
        return [], chart_change.NO_REPORTS
    then_model, paths, _ = models_of(kit, previous, jobs_min=1)
    comparison = chart_change.comparison_of({model}, {then_model})
    return ([kit.tables(path) for path in paths] if comparison == chart_change.COMPARED else []), comparison


def set_changes(kit, panels, then):
    """Sets the change of stdx's row in each panel, from the reports `then`."""
    for page, rows in panels:
        (now, noise_now), (was, noise_was) = speed(rows), speed(rows_of(kit, then, page))
        own = next(row for row in rows if row.library is STDX)
        own.change = chart_change.Change(now, was, chart_change.noise(noise_now, noise_was))


def label_of(kit, row, paths):
    if row.library is STDX:
        return "stdx (Zig)"
    if row.library.language is None:
        return "std's print, no library"
    version = " ".join(kit.versions(paths, row.library.column)).split(",")[0]
    # The standard library of Go has the version of Go, and a commit's ID names no version.
    return f"{row.library.column} {version} ({row.library.language})".replace("  ", " ")


FILLS = {"stdx": "var(--stdx)", "ahead": "var(--lose)", "level": "var(--tie)", "behind": "var(--tie)", "compared": "var(--surface)"}


def row_svg(kit, row, label, sx, cy):
    kind = row.kind()
    low, high = sx(min(row.jobs)), sx(max(row.jobs))
    weight = ' font-weight="600"' if kind == "stdx" else ""
    out = [f'<text class="row" x="{LEFT - 8}" y="{cy + 4:.1f}" text-anchor="end"{weight}>{kit.esc(label)}</text>',
           f'<line x1="{LEFT}" y1="{cy:.1f}" x2="{kit.WIDTH - RIGHT}" y2="{cy:.1f}" stroke="var(--grid)" stroke-dasharray="1 3"/>']
    if len(row.jobs) > 1 and kind != "stdx":
        out.append(f'<line x1="{low:.1f}" y1="{cy:.1f}" x2="{high:.1f}" y2="{cy:.1f}" stroke="var(--ink)" stroke-width="1.2"/>')
        out += [f'<line class="job" x1="{sx(ratio):.1f}" y1="{cy - TICK:.1f}" x2="{sx(ratio):.1f}" y2="{cy + TICK:.1f}" stroke="var(--ink)" stroke-width="1.2"/>'
                for ratio in row.jobs]
    edge = "var(--muted)" if kind == "compared" else "var(--surface)"
    out.append(f'<circle class="{kind}" cx="{sx(row.ratio):.1f}" cy="{cy:.1f}" r="{DOT}" fill="{FILLS[kind]}" stroke="{edge}" stroke-width="1.5"/>')
    value = f"{row.micros:,.3g} µs" if row.micros < 1000 else f"{row.micros:,.0f} µs"
    ratio = "" if kind == "stdx" else (f"{row.ratio:.2f}× · " if row.ratio < 10 else f"{row.ratio:,.0f}× · ")
    mark = row.change.mark() if row.change else ""
    out.append(f'<text class="val" x="{max(sx(row.ratio) + DOT, high) + 6:.1f}" y="{cy + 4:.1f}">{ratio}{value}{mark}</text>')
    return out


def panel(kit, page, rows, paths, ticks, sx, y):
    """A page's panel, and the y below it."""
    top = y + 40
    bottom = top + ROW * len(rows)
    out = [f'<text class="panel" x="16" y="{y + 14}">{kit.esc(page.title)}</text>',
           f'<text class="sub" x="16" y="{y + 31}">{kit.esc(claim(rows))}</text>']
    for t in ticks:
        out.append(f'<line x1="{sx(t):.1f}" y1="{top}" x2="{sx(t):.1f}" y2="{bottom}" stroke="var(--{"muted" if t == 1 else "grid"})"/>')
        out.append(f'<text class="tick" x="{sx(t):.1f}" y="{bottom + 13}" text-anchor="middle">{t:,g}×</text>')
    for k, row in enumerate(rows):
        out += row_svg(kit, row, label_of(kit, row, paths), sx, top + ROW * (k + 0.5))
    return out, bottom + 34


def legend(kit, y, jobs, note):
    """The chart's foot: the marks, the jobs, and the comparison."""
    out = []
    for x, kind, words in ((22, "stdx", "stdx"), (90, "behind", "slower than stdx, or level"), (290, "ahead", "faster than stdx")):
        out += [f'<circle cx="{x}" cy="{y + 5}" r="{DOT}" fill="{FILLS[kind]}"/>', f'<text class="legend" x="{x + 11}" y="{y + 9}">{words}</text>']
    spread = "Each tick is one job, on a machine of its own, and a dot hides the ticks close to it." if jobs > 1 else "One job, so the chart does not show how far jobs differ."
    lines = [f"{spread} The axis is logarithmic, and 1 is the time of stdx.",
             "Each library writes the same page from the same data, and escapes each value. The time to read a page file is not in it.",
             "MiniJinja, Handlebars and zmpl first turn the data into values of their own, and that time is in it.",
             "stdx keeps its safety checks on, as its users get it. The other libraries are in their release builds."]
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


def scale(kit, panels):
    """The axis's ticks, and the x of a ratio."""
    values = [1.0] + [ratio for _, rows in panels for row in rows for ratio in row.jobs]
    ticks = ticks_of(min(values) / PAD, max(values) * PAD)
    low, high = math.log(ticks[0]), math.log(ticks[-1])
    return ticks, lambda ratio: LEFT + (kit.WIDTH - LEFT - RIGHT) * (math.log(ratio) - low) / (high - low)


def draw(kit, benchmark, paths, previous=None, previous_tag=None, tag=None):
    """The chart of `template` from the reports at `paths`, of the release `tag`. `previous` lists the
    previous release's reports of the same benchmark, which `previous_tag` names."""
    model, paths, others = models_of(kit, paths, jobs_min=1)
    reports = [kit.tables(p) for p in paths]
    panels = [(page, rows_of(kit, reports, page)) for page in PAGES]
    then, comparison = previous_reports(kit, model, previous) if previous_tag else ([], None)
    if then:
        set_changes(kit, panels, then)
    subs = [kit.version_line(paths, tag), jobs_line(kit, paths, others),
            "The time to write a page, as a multiple of the time that stdx takes: a dot further left is better."]
    ticks, sx = scale(kit, panels)
    body, y = [], 46 + 16 * len(subs)
    for page, rows in panels:
        part, y = panel(kit, page, rows, paths, ticks, sx, y)
        body += part
    note = chart_change.note(previous_tag, comparison)
    if comparison == chart_change.COMPARED:
        note = f"▲ or ▼ marks a page where stdx's speed over {REFERENCE}'s moved {chart_change.THRESHOLD:.0%} or more since {previous_tag}, past the noise of both."
    foot, y = legend(kit, y, len(paths), note)
    height = y + 12
    title = f"stdx's {benchmark} against libraries in Zig, Rust and Go, on {model}"
    claims = [f"{page.title}: {claim(rows)}" for page, rows in panels]
    head = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {kit.WIDTH} {height}" width="{kit.WIDTH}" height="{height}" role="img" aria-labelledby="t d">',
            f'<title id="t">{kit.esc(title)}</title>', f'<desc id="d">{kit.esc(". ".join(claims))}.</desc>', kit.STYLE,
            f'<rect width="{kit.WIDTH}" height="{height}" fill="var(--surface)"/>',
            f'<text class="title" x="16" y="26">{kit.esc(title)}</text>']
    head += [f'<text class="sub" x="16" y="{46 + 16 * k}">{kit.esc(sub)}</text>' for k, sub in enumerate(subs)]
    listed = [(page.title, "stdx", row.change) for page, rows in panels for row in rows if row.change]
    return kit.Chart("\n".join(head + body + foot + ["</svg>", ""]), title, claims, listed, comparison)
