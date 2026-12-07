"""The tests of the log chart's rules: `python3 tools/charts_log_test.py`.

Each test holds one rule that tools/charts_log.py states to the numbers the rule must give."""
import os
import sys
import tempfile

# The tool runs from a checkout, which keeps no compiled copy of the files it imports.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import charts  # noqa: E402
from charts_log import ORDER, Way, claim, net, ticks_of, times  # noqa: E402

# The ns of each way in one job of the arm runner, run 47881892911, with a way that writes each
# 4 KiB.
NS = {"level off": 11.3, "capture": 18.2, "format": 84.0, "format and write": 226.1, "format, write each 4 KiB": 98.0,
      "std.fmt": 314.3, "std.log": 247.5}


def report(folder, name, ns, model="Neoverse-V3", spread=0.2, run="47881892911", zig="0.16.0"):
    """A report of bench-log that holds the table of one record alone."""
    path = os.path.join(folder, name)
    lines = ["# bench-log", "", "| Field | Value |", "|---|---|", "| Commit | 992761c |", "| Version | v0.6.1+32 |",
             f"| CPU model | {model} |", f"| Zig version | {zig} |",
             f"| Run URL | https://github.com/c4milo/stdx/actions/runs/{run} |", "",
             "## One record alone, ns", "", "| Way | ns a record | / capture |", "|---|---|---|"]
    lines += [f"| {way} | {value} ± {spread}% | {value / ns['capture']:.2f} |" for way, value in ns.items()]
    open(path, "w", encoding="utf-8").write("\n".join(lines + [""]))
    return path


def marks(svg):
    """The SVG after its style sheet, which names each class once."""
    return svg.split("</style>")[1]


def dots(svg):
    """The fill of each dot of the panel, in the order of the rows: each dot has an edge, and no mark
    of the legend has one."""
    circles = [part.split("/>")[0] for part in marks(svg).split("<circle ")[1:]]
    return [c.split('fill="')[1].split('"')[0] for c in circles if 'stroke="var(--surface)"' in c]


def drawn(ns, previous=None, **fields):
    """The chart of one report of `ns`, compared with one report of `previous` where it is given."""
    with tempfile.TemporaryDirectory() as folder:
        now = [report(folder, "now.md", ns)]
        if previous is None:
            return charts.draw("log", now)
        then = [report(folder, "then.md", previous, run="1", **fields)]
        return charts.draw("log", now, then, "v0.6.0")


def test_ticks():
    assert ticks_of(7.0, 1300) == [5, 10, 20, 50, 100, 200, 500, 1000, 2000]
    assert ticks_of(10, 20) == [10, 20], "a value on a tick is its own edge"
    assert ticks_of(0.3, 0.9) == [0.2, 0.5, 1]


def test_rows():
    chart = drawn(NS)
    svg = marks(chart.svg)
    assert [w for w in ORDER if f">{w}</text>" in svg] == ORDER, "each way of ORDER has a row, in order"
    assert ">level off</text>" not in svg, "level off is the floor's line, not a row"
    assert ">level off, 11.3 ns: a call that writes nothing<" in svg
    assert dots(chart.svg) == ["var(--stdx)"] + ["var(--tie)"] * (len(ORDER) - 1), "the capture alone is in stdx's color"
    assert "<rect x=\"190\"" not in svg, "a dot, not a bar"
    assert ">18.2 ns: 6.9 ns over level off<" in svg
    assert chart.title == "What one record of stdx's log costs the thread that logs it, on Neoverse-V3"
    assert ">stdx v0.6.1+32, commit 992761c<" in chart.svg
    assert chart.changes == () and chart.comparison is None


def test_net():
    # Net of the floor of 11.3 ns, format takes (84.0 - 11.3) / (18.2 - 11.3) = 10.5 times the capture.
    floor, capture, format_ = Way("level off", [(11.3, 0)]), Way("capture", [(18.2, 0)]), Way("format", [(84.0, 0)])
    assert abs(net(format_, floor, capture) - 72.7 / 6.9) < 1e-9
    assert ">84.0 ns: 11× the capture<" in marks(drawn(NS).svg), "the label gives the net multiple"
    assert times(6.14) == "6.1×" and times(10.54) == "11×" and times(121.4) == "121×"
    assert claim(floor, [capture, format_]) == ("the capture takes 18.2 ns, 6.9 ns over level off; "
                                                "net of level off, each way takes this many times the capture: format 11×")


def test_floor_refused():
    try:
        drawn(dict(NS, capture=11.0))
    except SystemExit as exit:
        assert "no more than `level off`" in str(exit)
        return
    raise AssertionError("a capture no costlier than the floor must exit")


def test_jobs():
    way = Way("capture", [(10.0, 0.01), (30.0, 0.02), (12.0, 0.01)])
    assert way.ns == 12.0, "the median of the jobs, not their mean"
    assert way.reach() == (10.0, 30.0), "the whisker spans the lowest job to the highest"
    one = Way("capture", [(20.0, 0.05)])
    assert one.reach() == (19.0, 21.0), "one job's whisker is its cell's spread"


def test_change():
    # At v0.6.0, format took twice its share of std.fmt's time, and std.log 3% more.
    chart = drawn(NS, dict(NS, format=168.0, **{"std.log": 255.0}))
    svg = marks(chart.svg)
    assert 'format <tspan class="better">▲2.0×</tspan>' in svg, svg
    assert svg.count('class="better"') == 1 and svg.count('class="worse"') == 0
    assert svg.count('class="was"') == 2, "a dashed tick for the capture and for format alone"
    assert [row for _, row, _ in chart.changes] == ["capture", "format"], "only stdx's ways are marked"
    assert "past the noise of both" in chart.svg


def test_change_is_a_ratio():
    # A machine 30% slower at v0.6.0 moves each way alike, and stdx did not change.
    chart = drawn(NS, {way: ns * 1.3 for way, ns in NS.items()})
    assert all(change.kind is None for _, _, change in chart.changes), [c.share for _, _, c in chart.changes]
    # std.fmt took twice the ns at v0.6.0, so the capture now takes twice its share, with the same ns.
    chart = drawn(NS, dict(NS, **{"std.fmt": 628.6}))
    assert 'capture <tspan class="worse">▼2.0×</tspan>' in marks(chart.svg), marks(chart.svg)


def test_other_zig():
    chart = drawn(NS, dict(NS, format=168.0), zig="0.15.2")
    assert 'class="was"' not in marks(chart.svg) and chart.changes == ()
    assert chart.comparison == "other zig" and "ran this chart with another Zig version" in chart.svg


def test_other_model():
    chart = drawn(NS, dict(NS, format=168.0), model="Neoverse-N2")
    assert 'class="was"' not in marks(chart.svg) and chart.changes == ()
    assert "ran this chart on another CPU model" in chart.svg


def refused(paths):
    try:
        charts.draw("log", paths)
    except SystemExit as exit:
        return str(exit)
    return None


def test_reports():
    with tempfile.TemporaryDirectory() as folder:
        no_reference = report(folder, "a.md", {k: v for k, v in NS.items() if k != "std.fmt"})
        assert "no ns for the way `std.fmt`" in refused([no_reference])
        two = [report(folder, "b.md", NS), report(folder, "c.md", NS, model="Neoverse-N2")]
        assert "more than one CPU model" in refused(two)
        older = report(folder, "d.md", {k: v for k, v in NS.items() if k != "format, write each 4 KiB"})
        assert refused([older]) is None, "a report from before the way with a buffer draws the other ways"
        assert ">format, write each 4 KiB<" not in charts.draw("log", [older]).svg


def main():
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for test in tests:
        test()
    print(f"charts_log_test.py: {len(tests)} tests passed")


if __name__ == "__main__":
    main()
