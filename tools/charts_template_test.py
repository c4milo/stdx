"""The tests of the template chart's rules: `python3 tools/charts_template_test.py`.

Each test holds one rule that tools/charts_template.py states to the numbers the rule must give."""
import os
import sys
import tempfile

# The tool runs from a checkout, which keeps no compiled copy of the files it imports.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import chart_change  # noqa: E402
import charts  # noqa: E402
from charts_template import LIBRARIES, PAGES, SECTION  # noqa: E402

COLUMNS = [library.column for library in LIBRARIES]
# The µs of each library for the page `order`, in the order of LIBRARIES. zt is ahead of stdx, and
# askama is level with it.
MICROS = [0.1, 0.08, 5.2, 2.0, 0.103, 2.2, 5.5, 12.5, 1.9, 0.5, 0.4]
ORDER = PAGES[0]


def changed(**micros):
    """MICROS with other µs for the libraries named, `stdx=0.2`."""
    return [micros.get(column, value) for column, value in zip(COLUMNS, MICROS)]


def report(folder, name, micros, model="Neoverse-N2", without=None, run=1):
    """A report of bench-template. The pages past the first take ten times the µs of the first."""
    path = os.path.join(folder, name)
    columns = [column for column in COLUMNS if column != without]
    lines = ["# bench-template", "", "| Field | Value |", "|---|---|", "| Commit | 459b7350 |", "| Version | v0.14.0 |",
             f"| CPU model | {model} |", f"| Run URL | https://github.com/c4milo/stdx/actions/runs/{run} |",
             "| askama | 0.16.1, rustc 1.100.0 |", "", f"## {SECTION}", "",
             "| Page | Bytes | " + " | ".join(columns) + " | one copy |", "| --- |" * (len(columns) + 3)]
    for k, page in enumerate(PAGES):
        cells = [f"{value * (10 if k else 1):.4f} ± 0.2%" for column, value in zip(COLUMNS, micros) if column != without]
        lines.append(f"| {page.name} | 1026 | " + " | ".join(cells) + " | 0.0200 ± 0.1% |")
    open(path, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    return path


def drawn(*jobs, previous=(), previous_tag=None, previous_model="Neoverse-N2"):
    with tempfile.TemporaryDirectory() as folder:
        paths = [report(folder, f"{k}.md", micros) for k, micros in enumerate(jobs)]
        before = [report(folder, f"was-{k}.md", micros, model=previous_model) for k, micros in enumerate(previous)]
        return charts.draw("template", paths, before, previous_tag)


def marks(svg):
    """The SVG after its style sheet, which names each class once."""
    return svg.split("</style>")[1]


def dots(svg):
    """The (kind, x) of each dot of the first panel, from the top."""
    parts = [part.split("/>")[0] for part in marks(svg).split('<circle class="')[1:]]
    return [(part.split('"')[0], float(part.split('cx="')[1].split('"')[0])) for part in parts][:len(LIBRARIES)]


def test_order_and_kinds():
    found = dots(drawn(MICROS).svg)
    assert [x for _, x in found] == sorted(x for _, x in found), "the fastest library is first"
    assert [kind for kind, _ in found[:4]] == ["ahead", "stdx", "level", "compared"], found
    assert {kind for kind, _ in found[4:]} == {"behind"}


def test_labels():
    svg = marks(drawn(MICROS).svg)
    assert ">0.80× · 0.08 µs</text>" in svg and ">125× · 12.5 µs</text>" in svg, "the ratio over stdx, then the time"
    assert ">0.1 µs</text>" in svg, "stdx's own row holds no ratio"
    assert ">askama 0.16.1 (Rust)</text>" in svg and ">std's print, no library</text>" in svg
    assert "one copy" not in svg


def test_claims():
    chart = drawn(MICROS)
    assert chart.claims[0] == f"{ORDER.title}: stdx is faster than 7 of 9 libraries, level with askama, slower than zt"
    assert len(chart.claims) == len(PAGES)
    assert drawn(changed(zt=0.2, askama=0.2)).claims[0].endswith("stdx is faster than 9 of 9 libraries")


def test_ratios_of_one_job():
    # The second machine is twice as slow for every library, so no ratio moves (decision 20).
    chart = drawn(MICROS, [2 * micros for micros in MICROS])
    assert ">0.80× · 0.12 µs</text>" in chart.svg and "The median of 2 jobs, in run 1." in chart.svg
    assert dots(chart.svg) == dots(drawn(MICROS).svg)


def test_noise():
    # zt is ahead by 10% at the median, and its jobs range by 40%: that is no lead.
    noisy = drawn(changed(zt=0.07), changed(zt=0.09), changed(zt=0.11))
    assert "level with zt and askama" in noisy.claims[0], noisy.claims[0]
    assert marks(noisy.svg).count('<line class="job"') == 3 * (len(LIBRARIES) - 1) * len(PAGES), "a tick for each job, but for stdx"
    assert '<line class="job"' not in drawn(MICROS).svg


def test_change():
    slower = drawn(changed(stdx=0.125), previous=[MICROS], previous_tag="v0.13.0")
    assert slower.comparison == chart_change.COMPARED
    assert [(panel, row, change.kind) for panel, row, change in slower.changes] == [(page.title, "stdx", "slower") for page in PAGES]
    assert '<tspan class="worse">▼20%</tspan>' in slower.svg, "a page that takes 25% longer has 20% less speed"
    # A machine that is slower for each library is no change of stdx.
    same = drawn([1.5 * micros for micros in MICROS], previous=[MICROS], previous_tag="v0.13.0")
    assert all(change.kind is None for _, _, change in same.changes) and len(same.changes) == len(PAGES)
    faster = drawn(changed(stdx=0.05), previous=[MICROS], previous_tag="v0.13.0")
    assert '<tspan class="better">▲2.0×</tspan>' in faster.svg


def test_no_change():
    other = drawn(changed(stdx=0.2), previous=[MICROS], previous_tag="v0.13.0", previous_model="EPYC 9V74")
    assert other.comparison == chart_change.OTHER_MODEL and other.changes == [] and "another CPU model" in other.svg
    first = drawn(MICROS, previous_tag="v0.13.0")
    assert first.comparison == chart_change.NO_REPORTS and "v0.13.0 left no reports of this chart" in first.svg
    assert drawn(MICROS).comparison is None


def test_models():
    with tempfile.TemporaryDirectory() as folder:
        paths = [report(folder, "a.md", changed(stdx=9), model="EPYC 9V74", run=1),
                 report(folder, "b.md", MICROS, run=2), report(folder, "c.md", MICROS, run=3)]
        svg = charts.draw("template", paths).svg
    assert "on Neoverse-N2" in svg and ">0.1 µs</text>" in svg, "the model that the most jobs drew"
    assert "The median of 2 jobs, in runs 2, 3. Not drawn: 1 of other CPU models." in svg


def test_refusals():
    with tempfile.TemporaryDirectory() as folder:
        for column in COLUMNS:
            try:
                charts.draw("template", [report(folder, "c.md", MICROS, without=column)])
            except SystemExit as error:
                assert f"no µs of `{column}`" in str(error)
            else:
                raise AssertionError(f"a report with no column {column} was drawn")


def main():
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for test in tests:
        test()
    print(f"charts_template_test.py: {len(tests)} tests passed")


if __name__ == "__main__":
    main()
