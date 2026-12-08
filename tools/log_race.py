"""Writes the HyperFrames project of the race in src/log/README.md (decision 91 as amended on
2026-12-07: a race in lanes, with a fifth lane for the strategy with a buffer).

    python3 tools/log_race.py           writes the project in tools/log_race/
    python3 tools/log_race.py --check   fails where a file of the project differs

The race replays the trace of a report of bench-log that a hosted runner wrote, and each number
of the picture comes from that trace:

- Five lanes answer the same calls to log on one clock: the capture, then the strategies `into a
  buffer`, `flush when full` and `flush each record`, and `std.log`. A lane's bar is the count of
  its calls, and its text gives the count, then the time at which the lane ends. A capture that
  drops its record still ends its call, so the race counts calls, not records.
- Between two rows of the trace, a lane moves on the straight line between the two rows.
- The clock runs at `SECONDS_PER_MS` seconds of the picture for each ms of the trace. So the
  picture keeps the ratio of each two times.
- Each frame of the picture is a frame of the GIF, at `FPS` frames a second. The tool computes
  the state of each frame, and the scene only sets it.
- A gauge gives what the capture's ring holds, and a mark on it the most that the ring held. A
  counter gives the captures that dropped.

Render the picture with these commands:

    npx hyperframes check tools/log_race --json
    npx hyperframes render tools/log_race --format gif --fps 15 --gif-loop 0 --output log-race.gif
"""
import json
import math
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPORT = os.path.join("bench", "results", "2026-12-08-log-v0.9.0-x86_64.md")
RUNNER = "GitHub's x86-64 runner"
PROJECT = os.path.join(ROOT, "tools", "log_race")
README = os.path.join("src", "log", "README.md")
# The name of the picture, the README's section that shows it, and its alt text.
NAME = "log-race"
SECTION = "## Capture and drain"
ALT = ("A race of five lanes on one clock: a capture into stdx's ring, a record into a buffer, a "
       "writer that flushes when full, a writer that flushes each record, and std.log. In a burst "
       "the capture ends first, while its ring fills and drops records")
MEDIA = "https://raw.githubusercontent.com/c4milo/stdx/charts/media/"

# The heading of the trace in a report of bench-log, and the columns that the race reads.
TRACE = "## The ring under load: a trace of "
RECORDS = "Records"
PHASE = "Phase"
RING = "ring KiB"
DROPPED = "dropped"
# Each lane: its name on the picture, and the column of its times.
LANES = (("capture", "capture, ms"), ("into a buffer", "into a buffer, ms"),
         ("flush when full", "flush when full, ms"), ("flush each record", "flush each record, ms"),
         ("std.log", "std.log, ms"))
CAPTURE = 0

FPS = 15
SECONDS_PER_MS = 0.2
# The picture holds the last frame of the race for `HOLD`, then goes dark for `FADE_LENGTH`, and
# the loop ends `TAIL` after that.
HOLD = 2.5
FADE_LENGTH = 0.5
TAIL = 0.2

# The canvas, in pixels: the left edge and the width of each track, the top of the first lane and
# the distance between two lanes.
WIDTH = 800
HEIGHT = 536
TRACK_LEFT = 220
TRACK_WIDTH = 400
LANE_TOP = 172
LANE_STEP = 40
# The colors of the dark palette of tools/charts.py: a GIF cannot follow the reader's mode.
SURFACE = "#1a1a19"
INK = "#f0efec"
INK2 = "#c3c2b7"
MUTED = "#8f8e86"
GRID = "#33332f"
STDX = "#3987e5"
# The bars of the other strategies: lighter than the chart's gray, so that a bar shows over the
# burst's band.
OTHER = "#9e9d96"
LOSE = "#e0663b"


class Refused(Exception):
    """A report that the race cannot replay."""


def fields(text):
    """The rows of the report's table of fields, by name."""
    return dict(re.findall(r"^\| ([^|]+?) \| ([^|]+?) \|$", text.split("\n## ", 1)[0], flags=re.M))


def section(text):
    """The heading's name of the payload, the paragraph and the table of the trace."""
    start = text.find("\n" + TRACE)
    if start < 0:
        raise Refused(f"the report holds no section `{TRACE}...`")
    body = text[start + 1:].split("\n## ", 1)[0]
    lines = body.split("\n")
    payload = lines[0][len(TRACE):].strip()
    paragraph = next((line for line in lines[1:] if line and not line.startswith("|")), "")
    table = [line for line in lines if line.startswith("|")]
    return payload, paragraph, table


def cells(line):
    return [cell.strip() for cell in line.strip().strip("|").split("|")]


def trace(text):
    """The trace's rows, each a dict of its columns, with the counts as numbers."""
    _, _, table = section(text)
    if len(table) < 3:
        raise Refused("the trace has no rows")
    names = cells(table[0])
    for name in [RECORDS, PHASE, RING, DROPPED] + [column for _, column in LANES]:
        if name not in names:
            raise Refused(f"the trace has no column `{name}`")
    rows = []
    for line in table[2:]:
        row = dict(zip(names, cells(line)))
        for name in names:
            if name != PHASE:
                row[name] = float(row[name])
        rows.append(row)
    check(rows)
    return rows


def check(rows):
    """Refuses a trace whose counts go down or whose times go back."""
    if rows[0][RECORDS] != 0 or any(rows[0][column] != 0 for _, column in LANES):
        raise Refused("the trace does not start at 0 records and 0 ms")
    for before, after in zip(rows, rows[1:]):
        if after[RECORDS] <= before[RECORDS] or after[DROPPED] < before[DROPPED]:
            raise Refused(f"the trace's counts go down after {int(before[RECORDS])} records")
        for _, column in LANES:
            if after[column] < before[column]:
                raise Refused(f"`{column}` goes back after {int(before[RECORDS])} records")


def place(times, values, at):
    """The value at the time `at`, on the straight line between the two rows around it. Past two
    rows of one time, the line starts at the later row. The loop reaches a row only past the time
    of the row before it, so the two times of a line differ."""
    if at <= times[0]:
        return values[0]
    for index in range(1, len(times)):
        if at <= times[index]:
            start, end = times[index - 1], times[index]
            return values[index - 1] + (values[index] - values[index - 1]) * (at - start) / (end - start)
    return values[-1]


def phases(rows):
    """The phases of the trace in order, each with the records that it logs."""
    out = []
    for row in rows[1:]:
        if out and out[-1][0] == row[PHASE]:
            out[-1][1] = row[RECORDS]
        else:
            out.append([row[PHASE], row[RECORDS]])
    counts, before = [], 0
    for name, last in out:
        counts.append((name, int(last - before)))
        before = last
    return counts


def facts(text):
    """What the trace's heading and paragraph state: the payload, the KiB of the ring and the count
    of runs whose median each lane replays."""
    payload, paragraph, _ = section(text)
    capacity = re.search(r"ring holds (\d+) KiB", paragraph)
    runs = re.search(r"the median of (\d+)", paragraph)
    if not capacity or not runs:
        raise Refused("the trace's paragraph states no size of the ring or no count of runs")
    return payload, float(capacity.group(1)), int(runs.group(1))


def frames(rows, capacity):
    """The state of each frame of the race: the time in ms, and for each lane its share of the
    records, its text and whether it ended, the ring's share now and at most, its text, and the
    dropped count."""
    total = rows[-1][RECORDS]
    ends = [rows[-1][column] for _, column in LANES]
    last = max(ends)
    count = frame_count(last)
    captures = [row[LANES[CAPTURE][1]] for row in rows]
    out = []
    for index in range(count + 1):
        at = min(index / FPS / SECONDS_PER_MS, last)
        shares, texts, ended = [], [], []
        for (_, column), end in zip(LANES, ends):
            records = place([row[column] for row in rows], [row[RECORDS] for row in rows], at)
            shares.append(round(records / total, 4))
            ended.append(at >= end)
            texts.append(f"done, {end:.3f} ms" if at >= end else f"{math.floor(records):,} calls")
        ring = place(captures, [row[RING] for row in rows], at)
        most = max(row[RING] for row in rows if row[LANES[CAPTURE][1]] <= at)
        dropped = math.floor(place(captures, [row[DROPPED] for row in rows], at))
        out.append({"time": round(index / FPS, 4), "clock": f"{at:.3f} ms", "shares": shares, "texts": texts,
                    "ended": ended,
                    "ring": round(ring / capacity, 4), "most": round(most / capacity, 4),
                    "ring_text": f"{ring:,.0f} KiB", "dropped": f"{dropped:,}"})
    return out


def frame_count(last):
    """The frames after the first that the race takes to reach `last` ms. The product is rounded
    first, since 6 * 0.2 * 15 gives 18.000000000000004 in floating point."""
    return math.ceil(round(last * SECONDS_PER_MS * FPS, 6))


def duration(rows):
    """The seconds of the race, of the hold and of the fade."""
    race = frame_count(max(rows[-1][column] for _, column in LANES)) / FPS
    return race, race + HOLD, round(race + HOLD + FADE_LENGTH + TAIL, 4)


INDEX = """<!doctype html>
<!-- Written by tools/log_race.py: the canvas of the race of src/log/README.md. -->
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width={width}, height={height}" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>
      * {{
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }}
      html,
      body {{
        width: {width}px;
        height: {height}px;
        overflow: hidden;
        background: {surface};
      }}
    </style>
  </head>
  <body>
    <div
      id="root"
      data-composition-id="main"
      data-start="0"
      data-duration="{duration}"
      data-width="{width}"
      data-height="{height}"
    >
      <div
        id="race"
        data-composition-id="race"
        data-composition-src="compositions/race.html"
        data-start="0"
        data-duration="{duration}"
        data-track-index="1"
        data-track-kind="graphics"
        data-width="{width}"
        data-height="{height}"
      ></div>
    </div>
    <script>
      window.__timelines["main"] = gsap.timeline({{ paused: true }});
    </script>
  </body>
</html>
"""

SCENE = """<!-- Written by tools/log_race.py from the trace of {report}. Run the tool again after a
     new trace. -->
<template>
  <style>
    #root {{
      position: absolute;
      inset: 0;
      background: {surface};
      color: {ink};
      font-family: "Inter", sans-serif;
    }}
    .text {{
      position: absolute;
      white-space: nowrap;
    }}
    .number {{
      font-family: "JetBrains Mono", monospace;
    }}
    .track {{
      position: absolute;
      left: {track_left}px;
      width: {track_width}px;
      height: 14px;
      background: {grid};
      border-radius: 2px;
    }}
    .band {{
      position: absolute;
      top: 0;
      bottom: 0;
      background: #45453f;
    }}
    .bar {{
      position: absolute;
      left: 0;
      top: 0;
      width: {track_width}px;
      height: 14px;
      border-radius: 2px;
      transform-origin: left center;
    }}
  </style>
  <div id="root" data-composition-id="race" data-width="{width}" data-height="{height}">
    <div id="race-all" style="position: absolute; inset: 0">
    <div id="race-title" class="text" style="left: 24px; top: 18px; font-size: 19px; font-weight: 700">{title}</div>
    <div id="race-clock" class="text number" style="right: 24px; top: 16px; font-size: 22px; color: {ink}">0.000 ms</div>
    <div id="race-subtitle" class="text" style="left: 24px; top: 48px; font-size: 14px; color: {muted}">{subtitle}</div>
    <div id="race-caption" class="text" style="left: 24px; top: 74px; width: 752px; font-size: 14px; line-height: 20px; white-space: normal; color: {ink2}">{caption}</div>
    <div id="race-burst" class="text" style="left: {burst_left}px; width: {burst_width}px; top: {burst_top}px; font-size: 14px; text-align: center; color: {muted}">{burst}</div>
{lanes}
    <div id="race-footer" class="text" style="left: 24px; top: {footer_top}px; width: 752px; font-size: 14px; line-height: 20px; white-space: normal; color: {muted}">{footer}</div>
    </div>
  </div>
  <script>
    // The state of each frame of the GIF, which tools/log_race.py computes from the trace.
    const frames = [
{frames}
    ];
    const tl = gsap.timeline({{ paused: true }});
    for (const frame of frames) {{
      tl.set("#race-clock", {{ textContent: frame.clock }}, frame.time);
      frame.shares.forEach((share, lane) => {{
        tl.set(`#race-bar-${{lane}}`, {{ scaleX: share }}, frame.time);
        tl.set(`#race-count-${{lane}}`, {{ textContent: frame.texts[lane], color: frame.ended[lane] ? "{ink}" : "{muted}" }}, frame.time);
      }});
      tl.set("#race-ring-bar", {{ scaleX: frame.ring }}, frame.time);
      tl.set("#race-ring-most", {{ x: frame.most * {track_width} }}, frame.time);
      tl.set("#race-ring-text", {{ textContent: frame.ring_text }}, frame.time);
      tl.set("#race-dropped", {{ textContent: frame.dropped }}, frame.time);
    }}
    tl.fromTo("#race-all", {{ opacity: 1 }}, {{ opacity: 0, duration: {fade_length}, ease: "power1.in" }}, {fade});
    window.__timelines["race"] = tl;
  </script>
</template>
"""

LANE = """    <div id="race-name-{index}" class="text" style="left: 24px; top: {top}px; font-size: 15px; color: {color}">{name}</div>
    <div class="track" style="top: {track_top}px">
      <div class="band" style="left: {band_left}px; width: {band_width}px"></div>
      <div id="race-bar-{index}" class="bar" style="background: {fill}; transform: scaleX(0)"></div>
    </div>
    <div id="race-count-{index}" class="text number" style="left: 636px; top: {top}px; font-size: 14px; color: {muted}">0 calls</div>"""

GAUGE = """    <div id="race-ring-name" class="text" style="left: 24px; top: {top}px; font-size: 15px; color: {ink2}">capture's ring</div>
    <div class="track" style="top: {track_top}px">
      <div id="race-ring-bar" class="bar" style="background: {stdx}; opacity: 0.55; transform: scaleX(0)"></div>
      <div id="race-ring-most" style="position: absolute; left: 0; top: -3px; width: 2px; height: 20px; background: {ink}"></div>
    </div>
    <div id="race-ring-text" class="text number" style="left: 636px; top: {top}px; font-size: 14px; color: {muted}">0 KiB</div>
    <div id="race-dropped-name" class="text" style="left: 24px; top: {dropped_top}px; font-size: 15px; color: {ink2}">captures dropped</div>
    <div id="race-dropped" class="text number" style="left: {track_left}px; top: {dropped_number_top}px; font-size: 18px; font-weight: 700; color: {lose}">0</div>"""


def escape(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def scene(text):
    """The text of compositions/race.html for the report's text."""
    rows = trace(text)
    payload, capacity, runs = facts(text)
    known = fields(text)
    for name in ("CPU model", "Run URL", "Version"):
        if name not in known:
            raise Refused(f"the report's fields name no `{name}`")
    counts = phases(rows)
    if [name for name, _ in counts] != ["steady", "burst", "steady again"]:
        raise Refused(f"the trace's phases are {[name for name, _ in counts]}, not steady, burst and steady again")
    total = rows[-1][RECORDS]
    (_, bodies), (_, burst), (_, again) = counts
    band_left = round(bodies / total * TRACK_WIDTH, 1)
    band_width = round(burst / total * TRACK_WIDTH, 1)
    lanes = []
    for index, (name, _) in enumerate(LANES):
        top = LANE_TOP + index * LANE_STEP
        lanes.append(LANE.format(index=index, top=top, track_top=top + 3, name=escape(name), muted=MUTED,
                                 color=INK if index == CAPTURE else INK2, fill=STDX if index == CAPTURE else OTHER,
                                 band_left=band_left, band_width=band_width))
    gauge_top = LANE_TOP + len(LANES) * LANE_STEP + 14
    lanes.append(GAUGE.format(top=gauge_top, track_top=gauge_top + 3, dropped_top=gauge_top + LANE_STEP,
                              dropped_number_top=gauge_top + LANE_STEP - 3, capacity=f"{capacity:,.0f}", ink=INK,
                              ink2=INK2, muted=MUTED, stdx=STDX, lose=LOSE, track_left=TRACK_LEFT))
    _, hold_end, _ = duration(rows)
    run = known["Run URL"].rsplit("/", 1)[-1]
    caption = (f"Each strategy gets a call to log a record after each of {bodies:,} bodies of {escape(payload)} that "
               f"gzip decodes, then {burst:,} calls with nothing between them, then {again:,} bodies again. Each lane replays "
               f"its median run of {runs}, and the clock runs {1 / SECONDS_PER_MS:g} times slower than the trace.")
    footer = (f"A drain thread on another CPU empties the capture's ring of {capacity:,.0f} KiB. When the ring is "
              "full, a capture drops the record. Each other strategy keeps its thread until the record is out. The "
              "white mark gives the most that the ring held.")
    lines = ",\n".join("      " + json.dumps(frame, ensure_ascii=False) for frame in frames(rows, capacity))
    body = SCENE.format(report=REPORT, surface=SURFACE, ink=INK, ink2=INK2, muted=MUTED, grid=GRID,
                        track_left=TRACK_LEFT, track_width=TRACK_WIDTH, width=WIDTH, height=HEIGHT,
                        title=f"Five strategies answer {int(total):,} calls to log, on one clock",
                        subtitle=escape(f"{known['CPU model']}, {RUNNER}, run {run}, stdx {known['Version']}"),
                        caption=caption, burst_left=TRACK_LEFT + band_left - 40, burst_width=band_width + 80,
                        burst_top=LANE_TOP - 24, burst=f"burst: {burst:,} calls with nothing between them",
                        lanes="\n".join(lanes), footer=footer, footer_top=gauge_top + 2 * LANE_STEP + 10,
                        frames=lines, fade_length=f"{FADE_LENGTH:g}", fade=f"{hold_end:g}")
    return body


def project(text):
    """Each file of the project, as a path under tools/log_race/ and a text, for the report's text."""
    _, _, total = duration(trace(text))
    return {"index.html": INDEX.format(width=WIDTH, height=HEIGHT, surface=SURFACE, duration=f"{total:g}"),
            os.path.join("compositions", "race.html"): scene(text)}


def image():
    """The image of the race that the README shows."""
    return f"![{ALT}]({MEDIA}{NAME}.gif)"


def readme_problems(text):
    """Where the README does not show the race in its section."""
    sections = re.split(r"^(?=## )", text, flags=re.M)
    places = [part for part in sections if part.startswith(SECTION + "\n")]
    if not any(image() in place for place in places):
        return [f"{README}: shows no {image()} in {SECTION}"]
    return []


def differs(folder, files):
    """The files of `files` that the folder lacks or holds with another text, and the files of the
    folder that the project does not hold."""
    out = [name for name, text in files.items()
           if not os.path.exists(os.path.join(folder, name))
           or open(os.path.join(folder, name), encoding="utf-8").read() != text]
    if os.path.isdir(folder):
        for base, folders, names in os.walk(folder):
            folders[:] = [entry for entry in folders if not entry.startswith(".")]
            for name in names:
                relative = os.path.relpath(os.path.join(base, name), folder)
                if not name.startswith(".") and relative not in files:
                    out.append(relative)
    return sorted(out)


def write(folder, files):
    for name, text in files.items():
        os.makedirs(os.path.dirname(os.path.join(folder, name)), exist_ok=True)
        open(os.path.join(folder, name), "w", encoding="utf-8").write(text)


def main(arguments, folder=PROJECT):
    """Writes the project in `folder`, or with `--check` fails where a file there differs."""
    check_only = arguments == ["--check"]
    if arguments not in ([], ["--check"]):
        sys.exit("usage: python3 tools/log_race.py [--check]")
    try:
        files = project(open(os.path.join(ROOT, REPORT), encoding="utf-8").read())
    except Refused as refused:
        sys.exit(f"log_race.py: {REPORT}: {refused}")
    found = []
    if check_only:
        found += [f"tools/log_race/{name}: differs from what log_race.py writes" for name in differs(folder, files)]
    else:
        write(folder, files)
    found += readme_problems(open(os.path.join(ROOT, README), encoding="utf-8").read())
    if found:
        sys.exit("log_race.py:\n  " + "\n  ".join(found))


if __name__ == "__main__":
    main(sys.argv[1:])
