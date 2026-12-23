"""The tests of the trace chart's rules: `python3 tools/charts_trace_test.py`.

Each test holds one rule that tools/charts_trace.py states to the numbers the rule must give."""
import os
import sys
import tempfile

# The tool runs from a checkout, which keeps no compiled copy of the files it imports.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import chart_change  # noqa: E402
import charts  # noqa: E402
import charts_release  # noqa: E402
from charts_trace import ENCODES, MAKES, ROWS  # noqa: E402

# The ns of each row of ROWS on the Neoverse N2 of run 51371434067.
NS = [4.7, 11.3, 12.0, 17.1, 6.1, 472.6, 19.8, 67.0]


def report(folder, name, ns, model="Neoverse-N2", spread=0.2, without=None):
    """A report of bench-trace that holds each row of ROWS but `without`."""
    path = os.path.join(folder, name)
    lines = ["# bench-trace", "", "| Field | Value |", "|---|---|", "| Commit | 459b7350 |", "| Version | v0.13.0+11 |",
             f"| CPU model | {model} |", "| Run URL | https://github.com/c4milo/stdx/actions/runs/51371434067 |", ""]
    for section in (MAKES, ENCODES):
        lines += [f"## {section}", "", "| Strategy | ns |", "| --- | --- |"]
        lines += [f"| {row.strategy} | {value} ± {spread}% |" for row, value in zip(ROWS, ns) if row.section == section and row is not without]
        lines.append("")
    open(path, "w", encoding="utf-8").write("\n".join(lines))
    return path


def drawn(*jobs, previous_tag=None, **fields):
    with tempfile.TemporaryDirectory() as folder:
        paths = [report(folder, f"{k}.md", ns, **fields) for k, ns in enumerate(jobs)]
        return charts.draw("trace", paths, [], previous_tag)


def marks(svg):
    """The SVG after its style sheet, which names each class once."""
    return svg.split("</style>")[1]


def dots(svg):
    """The (x, fill) of each dot of the panel: each has an edge, and no mark of the legend has one."""
    circles = [part.split("/>")[0] for part in marks(svg).split("<circle ")[1:]]
    return [(float(c.split('cx="')[1].split('"')[0]), c.split('fill="')[1].split('"')[0]) for c in circles if 'stroke="var(--surface)"' in c]


def refused(paths):
    try:
        charts.draw("trace", paths)
    except SystemExit as error:
        return str(error)
    return None


def test_rows():
    chart = drawn(NS)
    svg = marks(chart.svg)
    places = [svg.find(f">{row.label}</text>") for row in ROWS]
    assert -1 not in places and places == sorted(places), "each row of ROWS, in order"
    fills = [fill for _, fill in dots(chart.svg)]
    assert fills == ["var(--stdx)"] * 4 + ["var(--tie)"] * 4, "the thread that makes spans alone is in stdx's color"
    for ns in NS:
        assert f">{ns:,.1f} ns</text>" in svg, ns
    assert chart.title == "What one span of stdx's trace costs the thread that makes it, on Neoverse-N2"
    assert ">stdx v0.13.0+11, commit 459b7350<" in chart.svg


def test_axis():
    x = [place for place, _ in dots(drawn(NS).svg)]
    order = sorted(range(len(NS)), key=NS.__getitem__)
    assert sorted(range(len(x)), key=x.__getitem__) == order, "a dot further left took less time"
    # The axis is logarithmic: the same factor is the same distance.
    even = [place for place, _ in dots(drawn([5, 10, 20, 40, 80, 160, 320, 640]).svg)]
    steps = [b - a for a, b in zip(even, even[1:])]
    assert max(steps) - min(steps) < 0.3, steps


def test_claim():
    assert drawn(NS).claims == ["One span alone, ns a span: a dot further left is better: a child span with 4 attributes takes 17.1 ns; "
                                "the two reads of the clock it needs take 27.6× that, and its encoding on another thread 3.9×"]


def test_jobs():
    chart = drawn(NS, [2 * ns for ns in NS], [3 * ns for ns in NS])
    assert ">34.2 ns</text>" in chart.svg, "the median of three jobs"
    assert "the jobs, lowest to highest" in chart.svg and "The median of 3 jobs" in chart.svg
    assert "the cell's spread" in drawn(NS).svg


def test_wide_spread():
    assert ">67.0 ns</text>" in drawn(NS, spread=120).svg, "a whisker that reaches zero still draws"


def test_no_change():
    chart = drawn(NS, previous_tag="v0.13.0")
    assert chart.comparison == chart_change.NO_REFERENCE and chart.changes == ()
    assert "so it marks no change since v0.13.0." in chart.svg
    assert "marks no change" not in drawn(NS).svg, "a chart with no previous release says nothing of it"
    only = [("trace-aarch64", chart)]
    assert charts_release.compared_none(only), "a chart that never compares is no comparison"


def test_refusals():
    with tempfile.TemporaryDirectory() as folder:
        two = [report(folder, "a.md", NS), report(folder, "b.md", NS, model="Neoverse-V3")]
        assert "more than one CPU model" in refused(two)
        for row in ROWS:
            assert f"no ns for `{row.strategy}`" in refused([report(folder, "c.md", NS, without=row)])
        zero = report(folder, "d.md", [0] + NS[1:])
        assert f"no ns for `{ROWS[0].strategy}`" in refused([zero]), "a logarithmic axis has no place for 0"


def main():
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for test in tests:
        test()
    print(f"charts_trace_test.py: {len(tests)} tests passed")


if __name__ == "__main__":
    main()
