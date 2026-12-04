"""Tests of the version line of each chart: python3 -I tools/charts_version_test.py.

Each chart's first line under its title names stdx's version and the commit it measured, as
`stdx v0.6.0, commit 0dd2e97` (decision 85 as amended on 2026-12-04). The reports are the committed
runs of bench/results/, with a row `Version` added where a test needs one.
"""
import os
import re
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import charts  # noqa: E402

ROOT = os.path.dirname(TOOLS)
RESULTS = os.path.join(ROOT, "bench", "results")
# One chart that charts.py draws, of one job, and one that charts_wide.py draws, of 18 jobs.
DEFLATE = ["2026-11-20-deflate-aarch64.md"]
REGEX = [f"2026-11-24-regex-places-{ordinal}aarch64.md" for ordinal in
         ["", "second-", "third-", "fourth-", "fifth-", "sixth-", "seventh-", "eighth-", "ninth-", "tenth-",
          "eleventh-", "twelfth-", "thirteenth-", "fourteenth-", "fifteenth-", "sixteenth-", "seventeenth-",
          "eighteenth-"]]
CHARTS = (("deflate", DEFLATE, "0dd2e97"), ("regex", REGEX, "b49e0f9"))


def reports(folder, names, versions=None):
    """Copies of the committed reports, each with the row `Version` that `versions` gives it, or
    none where it gives None. Each copy is a new file, so no call overwrites an earlier one's."""
    paths = []
    for index, name in enumerate(names):
        text = open(os.path.join(RESULTS, name), encoding="utf-8").read()
        version = versions[index] if versions else None
        if version is not None:
            text = re.sub(r"^(\| Commit \| [0-9a-f]+ \|)$", rf"\1\n| Version | {version} |", text, count=1, flags=re.M)
        path = os.path.join(folder, f"{len(os.listdir(folder))}-{name}")
        open(path, "w", encoding="utf-8").write(text)
        paths.append(path)
    return paths


def headings(svg):
    """The texts of a chart's title and of the lines under it, in order."""
    return re.findall(r'<text class="(?:title|sub)" [^>]*>([^<]*)</text>', svg)


def refused(call):
    try:
        call()
    except SystemExit as error:
        return str(error)
    return None


def test_line():
    with tempfile.TemporaryDirectory() as folder:
        for benchmark, names, commit in CHARTS:
            svg = charts.draw(benchmark, reports(folder, names, ["v0.6.0"] * len(names))).svg
            assert headings(svg)[1] == f"stdx v0.6.0, commit {commit}", (benchmark, headings(svg))
            assert svg.count(commit) == 1, (benchmark, "the commit shows once")
            # The release the reports name draws the same chart.
            assert charts.draw(benchmark, reports(folder, names, ["v0.6.0"] * len(names)), tag="v0.6.0").svg == svg
            # A report from before the amendment takes the release's tag.
            assert charts.draw(benchmark, reports(folder, names), tag="v0.6.0").svg == svg, benchmark
            # A version past a tag.
            later = charts.draw(benchmark, reports(folder, names, ["v0.6.0+4"] * len(names))).svg
            assert headings(later)[1] == f"stdx v0.6.0+4, commit {commit}", (benchmark, headings(later))


def test_refused():
    with tempfile.TemporaryDirectory() as folder:
        for benchmark, names, _ in CHARTS:
            count = len(names)
            cases = {
                "no version": (reports(folder, names), None),
                "unknown": (reports(folder, names, ["unknown"] * count), None),
                "a commit": (reports(folder, names, ["0dd2e97"] * count), None),
                "another release": (reports(folder, names, ["v0.6.0"] * count), "v0.7.0"),
            }
            if count > 1:
                cases["two versions"] = (reports(folder, names, ["v0.6.0"] * (count - 1) + ["v0.6.1"]), None)
            for name, (paths, tag) in cases.items():
                error = refused(lambda: charts.draw(benchmark, paths, tag=tag))
                assert error and "version" in error or error and "release" in error, (benchmark, name, error)


def checkout_version(folder):
    script = os.path.join(ROOT, "bench", "version.sh")
    return subprocess.run(["bash", "-c", f'source "{script}"; stdx_version "$0"', folder],
                          capture_output=True, text=True, check=True).stdout.strip()


def test_version_script():
    """bench/version.sh names a release tag, a tag and the commits after it, or `unknown`."""
    with tempfile.TemporaryDirectory() as folder:
        assert checkout_version(folder) == "unknown"
        git = ["git", "-C", folder, "-c", "user.name=t", "-c", "user.email=t@t", "-c", "commit.gpgsign=false",
               "-c", "tag.gpgsign=false"]
        subprocess.run(["git", "init", "-q", folder], check=True)
        subprocess.run(git + ["commit", "-q", "--allow-empty", "-m", "a"], check=True)
        assert checkout_version(folder) == "unknown"
        subprocess.run(git + ["tag", "v0.6.0"], check=True)
        assert checkout_version(folder) == "v0.6.0"
        for _ in range(3):
            subprocess.run(git + ["commit", "-q", "--allow-empty", "-m", "b"], check=True)
        assert checkout_version(folder) == "v0.6.0+3" and charts.VERSION.fullmatch(checkout_version(folder))
        # A tag that is no release does not name the version.
        subprocess.run(git + ["tag", "nightly"], check=True)
        assert checkout_version(folder) == "v0.6.0+3"
    # bench/run.sh writes the version into each report's table of fields.
    run = open(os.path.join(ROOT, "bench", "run.sh"), encoding="utf-8").read()
    assert 'echo "| Version | $(stdx_version .) |"' in run and "source bench/version.sh" in run


if __name__ == "__main__":
    tests = [test_line, test_refused, test_version_script]
    for test in tests:
        test()
    print(f"charts_version_test.py: {len(tests)} tests passed")
