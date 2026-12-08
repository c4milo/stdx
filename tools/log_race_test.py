"""The tests of the race's rules: `python3 tools/log_race_test.py`.

Each test holds one rule that tools/log_race.py states to the numbers of the committed report of
run 48154273469 on `ubuntu-26.04`, or to a trace of its own."""
import os
import sys
import tempfile

# The tool runs from a checkout, which keeps no compiled copy of the files it imports.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import log_race  # noqa: E402

TEXT = open(os.path.join(log_race.ROOT, log_race.REPORT), encoding="utf-8").read()
ROWS = log_race.trace(TEXT)
FRAMES = log_race.frames(ROWS, 1024.0)

# A trace of its own: 2 calls of steady load, 4 of burst and 2 again, with a ring of 8 KiB.
SMALL = """# bench-log

| Field | Value |
|---|---|
| Version | v0.9.0 |
| CPU model | A CPU |
| Run URL | https://github.com/c4milo/stdx/actions/runs/1 |

## The ring under load: a trace of a/payload

The capture's ring holds 8 KiB. Each time is ms since the start of the run whose total time is the median of 5.

| Phase | Records | capture, ms | ring KiB | dropped | into a buffer, ms | flush each record, ms | flush when full, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 | 0.000 |
| steady | 2 | 1.000 | 1.0 | 0 | 1.000 | 1.000 | 1.000 | 1.000 |
| burst | 6 | 1.000 | 8.0 | 1 | 2.000 | 3.000 | 2.000 | 5.000 |
| steady again | 8 | 2.000 | 2.0 | 1 | 3.000 | 4.000 | 3.000 | 6.000 |
"""


def test_trace():
    assert len(ROWS) == 1 + 16 + 16 + 16, len(ROWS)
    assert ROWS[-1][log_race.RECORDS] == 10240 and ROWS[-1]["std.log, ms"] == 49.583
    assert log_race.phases(ROWS) == [("steady", 1024), ("burst", 8192), ("steady again", 1024)]
    assert log_race.facts(TEXT) == ("http/html-16kx64", 1024.0, 5)


def test_place():
    times, values = [0.0, 1.0, 1.0, 3.0], [0.0, 10.0, 20.0, 40.0]
    assert log_race.place(times, values, 0.5) == 5.0, "a straight line between two rows"
    assert log_race.place(times, values, 1.0) == 10.0
    assert log_race.place(times, values, 2.0) == 30.0, "past two rows of one time, the line starts at the later"
    assert log_race.place(times, values, 9.0) == 40.0 and log_race.place(times, values, -1.0) == 0.0


def test_clock():
    # 49.583 ms at 0.2 s a ms is 9.917 s, so 149 frames at 15 a second, and the frame at 0.
    assert len(FRAMES) == 150
    assert [FRAMES[k]["time"] for k in (0, 1, 15)] == [0.0, 0.0667, 1.0]
    assert FRAMES[15]["clock"] == "5.000 ms", "a second of the picture is 5 ms of the trace"
    assert FRAMES[-1]["clock"] == "49.583 ms", "the clock stops at the end of the last lane"


def test_burst():
    # Frame 55 is at 18.333 ms, the first frame after the capture's burst, which ends at 18.128 ms.
    frame = FRAMES[55]
    assert frame["clock"] == "18.333 ms"
    assert frame["texts"][log_race.CAPTURE] == "9,227 calls"
    assert frame["texts"][1:] == ["3,315 calls", "2,917 calls", "1,007 calls", "967 calls"]
    assert frame["most"] == 1.0, "the mark gives the full ring that no frame shows"
    assert frame["ring_text"] == "978 KiB" and frame["dropped"] == "1,650"
    assert FRAMES[54]["most"] < 0.6 and FRAMES[54]["dropped"] == "0", "the ring has not filled before"


def test_end():
    last = FRAMES[-1]
    assert last["texts"] == ["done, 36.062 ms", "done, 37.139 ms", "done, 37.360 ms", "done, 41.979 ms",
                             "done, 49.583 ms"]
    assert all(last["ended"]) and last["shares"] == [1.0] * 5 and last["dropped"] == "1,689"
    # The capture ends at 36.062 ms, and `into a buffer` at 37.139 ms: frame 108 is at 36.000 ms,
    # frame 109 at 36.333 ms, frame 111 at 37.000 ms and frame 112 at 37.333 ms.
    assert FRAMES[108]["ended"] == [False] * 5
    assert FRAMES[109]["ended"] == [True, False, False, False, False]
    assert FRAMES[111]["ended"] == [True, False, False, False, False]
    assert FRAMES[112]["ended"] == [True, True, False, False, False]


def test_small():
    rows = log_race.trace(SMALL)
    assert log_race.facts(SMALL) == ("a/payload", 8.0, 5)
    frames = log_race.frames(rows, 8.0)
    # 6 ms at 0.2 s a ms is 18 frames. Frame 6 is at 2 ms: the capture is done, and std.log is at 3
    # calls, a quarter of the way from 1 ms to 5 ms.
    assert len(frames) == 19
    assert frames[6]["texts"] == ["done, 2.000 ms", "6 calls", "6 calls", "4 calls", "3 calls"]
    assert frames[6]["ring_text"] == "2 KiB" and frames[6]["most"] == 1.0 and frames[6]["dropped"] == "1"
    scene = log_race.scene(SMALL)
    assert "Five strategies answer 8 calls to log, on one clock" in scene
    assert "A CPU, GitHub's x86-64 runner, run 1, stdx v0.9.0" in scene
    assert "burst: 4 calls with nothing between them" in scene and "median run of 5" in scene


def refused(text):
    try:
        log_race.scene(text)
    except log_race.Refused as error:
        return str(error)
    return None


def test_refused():
    assert "no section" in refused(SMALL.replace("## The ring under load", "## Another"))
    assert "no column `std.log, ms`" in refused(SMALL.replace("std.log, ms", "std.log ms"))
    back = SMALL.replace("| burst | 6 | 1.000 | 8.0 | 1 | 2.000 |", "| burst | 6 | 1.000 | 8.0 | 1 | 0.500 |")
    assert "`into a buffer, ms` goes back" in refused(back)
    assert "counts go down" in refused(SMALL.replace("| steady again | 8 |", "| steady again | 5 |"))
    assert "not steady, burst and steady again" in refused(SMALL.replace("| burst | 6 |", "| steady | 6 |"))
    assert "not steady, burst and steady again" in refused(SMALL.replace("| steady again |", "| cool down |"))
    assert "no size of the ring" in refused(SMALL.replace("holds 8 KiB", "holds some KiB"))
    assert "name no `CPU model`" in refused(SMALL.replace("| CPU model | A CPU |\n", ""))
    assert refused(SMALL) is None


def test_check():
    files = log_race.project(TEXT)
    with tempfile.TemporaryDirectory() as folder:
        log_race.write(folder, files)
        assert log_race.differs(folder, files) == []
        os.makedirs(os.path.join(folder, ".hyperframes"))
        open(os.path.join(folder, ".hyperframes", "report.json"), "w").write("{}")
        assert log_race.differs(folder, files) == [], "a hidden folder of HyperFrames is not the project's"
        open(os.path.join(folder, "index.html"), "a").write(" ")
        open(os.path.join(folder, "extra.html"), "w").write("")
        assert log_race.differs(folder, files) == ["extra.html", "index.html"]


def test_readme():
    readme = open(os.path.join(log_race.ROOT, log_race.README), encoding="utf-8").read()
    assert log_race.readme_problems(readme) == []
    elsewhere = readme.replace(log_race.image(), "").replace("## Levels\n", "## Levels\n\n" + log_race.image() + "\n")
    assert log_race.readme_problems(elsewhere), "the race shows in its section alone"


def main():
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for test in tests:
        test()
    print(f"log_race_test.py: {len(tests)} tests passed")


if __name__ == "__main__":
    main()
