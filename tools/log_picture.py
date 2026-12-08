"""Writes the HyperFrames projects of the animated pictures of src/log/README.md (decision 88 as
amended on 2026-12-07).

    python3 tools/log_picture.py           writes a project for each picture in tools/log_picture/
    python3 tools/log_picture.py --check   fails where a file of a project differs

The tests of src/log/examples/demo.zig require the bytes of each record of each picture, but the
picture of `std.log`'s messages. The program tools/consumer/std_log_picture.zig requires the bytes
of that one, since its root sets the `logFn` of `std.log`. This tool reads the lines of each
picture there and writes them as HTML, so a picture shows the bytes that a check requires:

- A line is a caption, which the picture shows as a comment, or the bytes of a record.
- Each SGR sequence of ECMA-48 becomes the style of a span. The tool knows the sequences that the
  profiles write (decision 94): bold, faint, a color of the 16 or of the 256, and the end of a
  style. SGR 0, which the `logFn` of Zig writes, ends a style too. The byte RS, 0x1E, of
  `.json_sequence` shows as a box. Another sequence or another control byte stops the tool.
- A terminal prints each line in turn, and the picture loops. A record of `.text` that holds a
  line feed takes a line of the screen for each of its lines, and these lines come together.
- The README shows each picture in the section that the picture shows, from the folder `media/`
  of the branch `charts`. HyperFrames renders each picture, and `tools/charts_release.sh media`
  adds it there. main holds no picture.

Render each picture with these commands, for each name of `PICTURES`:

    npx hyperframes check tools/log_picture/<name> --json
    npx hyperframes render tools/log_picture/<name> --format gif --fps 15 --gif-loop 0 --output <name>.gif
"""
import collections
import html
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# The tool runs from a checkout, which keeps no compiled copy of the files it imports, and
# `python3 -I` puts no folder of the script on the path.
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(ROOT, "tools"))
import log_race  # noqa: E402
SOURCE = os.path.join("src", "log", "examples", "demo.zig")
STD_LOG_SOURCE = os.path.join("tools", "consumer", "std_log_picture.zig")
PROJECT = os.path.join(ROOT, "tools", "log_picture")
README = os.path.join("src", "log", "README.md")
# Where the README reads each picture: the folder `media/` of the branch `charts`.
MEDIA = "https://raw.githubusercontent.com/c4milo/stdx/charts/media/"

# A picture: the name of its file and of its project, the constant that holds its lines, the
# heading of the README's section that shows it, its alt text, and the file of the constant,
# demo.zig if none. The first picture goes before the first section.
Picture = collections.namedtuple("Picture", "name lines section alt source", defaults=(SOURCE,))
PICTURES = (
    Picture("log", "picture_server", None,
            "A terminal in which a server writes five text records of log, in the styles of .ansi256"),
    Picture("log-levels", "picture_levels", "## Levels", "Text records of log at each level, and one at always"),
    Picture("log-scopes", "picture_scopes", "## A level that changes while the program runs",
            "Text records of two scopes, http and db, each with its own LevelCell: debug turns on for http, "
            "then for db alone"),
    Picture("log-fields", "picture_fields", "## Fields", "Text records of log with a field of each kind of value"),
    Picture("log-lists", "picture_lists", "## Lists and blocks",
            "Text records of log with a list of hosts, a body of two lines and a list of methods, each a block"),
    Picture("log-children", "picture_children", "## Loggers that add fields",
            "Text records of a logger and of its children, each child with its own fields"),
    Picture("log-formats", "picture_formats", "## JSON",
            "One record of log in logfmt, in JSON, in a JSON text sequence and in text"),
    Picture("log-profiles", "picture_profiles", "## Colors", "Two text records of log in each color profile"),
    Picture("log-network", "picture_network", "## Values from the network",
            "Text records of log whose values hold a line feed, a control sequence and a byte outside UTF-8"),
    Picture("log-masks", "picture_masks", "## Masks for personal data",
            "Text records of log with a redacted card, and an email as the same keyed hash in two records"),
    Picture("log-std-log", "picture_std_log", "## Messages of std.log",
            "Five messages of std.log through the logFn of Zig, where a line feed forges a line, then as text "
            "records of the adapter", STD_LOG_SOURCE),
)

# The canvas is this wide, in pixels, and a line holds at most this many columns.
WIDTH = 800
COLUMNS = 69
# The heights of the title bar, of the space above the first line and below the cursor's line,
# and of a line of text, in pixels.
BAR_HEIGHT = 34
PAD_TOP = 18
PAD_BOTTOM = 30
LINE_HEIGHT = 28
# When the first line comes and the time between two lines, in seconds. The screen starts to go
# dark `HOLD` after the last line, for `FADE_LENGTH`, and the loop ends `TAIL` after that start.
FIRST = 0.5
STEP = 0.8
HOLD = 4.6
FADE_LENGTH = 0.5
TAIL = 0.7
# The cursor shows and hides each half second.
BLINK = 0.5
# The screen is black: on it, the color 63 of `DEBUG` has a contrast of 4.57 to 1, over the 4.5 of
# WCAG 2.2 AA. A faint text shows at an opacity of 0.6, which gives 5.24 to 1.

# The escapes of a Zig string literal that the tool decodes, but `\x` and `\u{...}`.
ESCAPES = {"n": b"\n", "r": b"\r", "t": b"\t", "\\": b"\\", "'": b"'", '"': b'"'}
# The first 16 colors differ from terminal to terminal. The tool shows them in the Tango palette
# of GNOME Terminal: the 8 colors of SGR 30 to 37, then the 8 bright colors of SGR 90 to 97.
TANGO = ("#2e3436", "#cc0000", "#4e9a06", "#c4a000", "#3465a4", "#75507b", "#06989a", "#d3d7cf",
         "#555753", "#ef2929", "#8ae234", "#fce94f", "#729fcf", "#ad7fa8", "#34e2e2", "#eeeeec")
FOREGROUND_FIRST = 30
BRIGHT_FIRST = 90
BASE_COUNT = 8
# The 6 levels of each primary in the cube of the 256 colors, and the first color of the grays.
CUBE_LEVELS = (0, 95, 135, 175, 215, 255)
CUBE_FIRST = 16
GRAY_FIRST = 232
GRAY_STEP = 10
GRAY_BASE = 8
COLOR_COUNT = 256
DEL = 0x7F
RS = 0x1E
# The columns of the box that shows RS.
RS_COLUMNS = 2


class Refused(Exception):
    """A line that the tool cannot draw as the bytes require."""


def zig_string(literal):
    """The bytes of the text of a Zig string literal, between its quotes."""
    out = bytearray()
    index = 0
    while index < len(literal):
        char = literal[index]
        if char != "\\":
            out += char.encode("utf-8")
            index += 1
            continue
        escape = literal[index + 1:index + 2]
        if escape in ESCAPES:
            out += ESCAPES[escape]
            index += 2
        elif escape == "x" and re.fullmatch(r"[0-9a-fA-F]{2}", literal[index + 2:index + 4]):
            out.append(int(literal[index + 2:index + 4], 16))
            index += 4
        elif escape == "u" and (match := re.match(r"\{([0-9a-fA-F]{1,6})\}", literal[index + 2:])):
            out += chr(int(match.group(1), 16)).encode("utf-8")
            index += 2 + len(match.group(0))
        else:
            raise Refused(f"an escape that the tool does not know: {literal[index:index + 2]!r}")
    return bytes(out)


def picture_lines(source, name, path=SOURCE):
    """The lines of the constant `name` in `source`, the text of the file `path`: a kind,
    `caption` or `record`, and bytes each."""
    found = re.search(rf"^const {name} = \[_\]Line\{{\n(.*?)^\}};\n", source, re.S | re.M)
    if not found:
        raise Refused(f"{path} holds no `const {name}`")
    if not re.search(rf"records\(&{name}\)", source[found.end():]):
        raise Refused(f"no check of {path} requires the records of `{name}`")
    lines = []
    for row in found.group(1).splitlines():
        line = re.fullmatch(r'\s*\.\{ \.(caption|record) = "((?:[^"\\]|\\.)*)" \},', row)
        if not line:
            raise Refused(f"a row of `{name}` that is not one caption or one record: {row!r}")
        lines.append((line.group(1), zig_string(line.group(2))))
    if not any(kind == "record" for kind, _ in lines):
        raise Refused(f"`{name}` holds no record")
    return lines


def color(number):
    """The color of a number of the 256, as xterm defines it, with the first 16 of `TANGO`."""
    if not 0 <= number < COLOR_COUNT:
        raise Refused(f"a color outside the 256: {number}")
    if number < CUBE_FIRST:
        return TANGO[number]
    if number >= GRAY_FIRST:
        level = GRAY_BASE + GRAY_STEP * (number - GRAY_FIRST)
        return f"#{level:02x}{level:02x}{level:02x}"
    index = number - CUBE_FIRST
    red, green, blue = (CUBE_LEVELS[index // 36], CUBE_LEVELS[index // 6 % 6], CUBE_LEVELS[index % 6])
    return f"#{red:02x}{green:02x}{blue:02x}"


def apply(state, parameters):
    """The style after the SGR sequence of `parameters`, from the style `state`."""
    if parameters in ("", "0"):
        return {}
    state = dict(state)
    codes = parameters.split(";")
    while codes:
        code = codes.pop(0)
        number = int(code) if re.fullmatch(r"[0-9]{1,3}", code) else -1
        if code == "1":
            state["bold"] = True
        elif code == "2":
            state["faint"] = True
        elif FOREGROUND_FIRST <= number < FOREGROUND_FIRST + BASE_COUNT:
            state["color"] = color(number - FOREGROUND_FIRST)
        elif BRIGHT_FIRST <= number < BRIGHT_FIRST + BASE_COUNT:
            state["color"] = color(number - BRIGHT_FIRST + BASE_COUNT)
        elif code == "38" and len(codes) >= 2 and codes[0] == "5" and re.fullmatch(r"[0-9]{1,3}", codes[1]):
            state["color"] = color(int(codes[1]))
            del codes[:2]
        else:
            raise Refused(f"an SGR parameter that no profile writes: {parameters!r}")
    return state


def span(state, text):
    """The HTML of `text` in the style `state`."""
    escaped = html.escape(text, quote=False)
    if not state:
        return escaped
    classes = " ".join(name for name, key in (("b", "bold"), ("f", "faint")) if state.get(key))
    attributes = f' class="{classes}"' if classes else ""
    if "color" in state:
        attributes += f' style="color: {state["color"]}"'
    return f"<span{attributes}>{escaped}</span>"


def line_html(line):
    """The HTML of the bytes of one record, and its columns."""
    out = []
    columns = 0
    state = {}
    for part in re.split(rb"(\x1b(?:\[[0-9;]*m)?|\x1e)", line):
        if part == bytes([RS]):
            out.append('<span class="rs"><span>RS</span></span>')
            columns += RS_COLUMNS
            continue
        if part.startswith(b"\x1b"):
            if len(part) == 1:
                raise Refused(f"an ESC byte that starts no SGR sequence: {line!r}")
            state = apply(state, part[2:-1].decode("ascii"))
            continue
        if any(byte < 0x20 or byte == DEL for byte in part):
            raise Refused(f"a control byte in the text of a line: {line!r}")
        if part:
            text = part.decode("utf-8")
            out.append(span(state, text))
            columns += len(text)
    if state:
        raise Refused(f"a style that no sequence ends: {line!r}")
    return "".join(out), columns


def caption_html(caption):
    """The HTML of the bytes of a caption, and its columns."""
    text = caption.decode("utf-8")
    if any(ord(char) < 0x20 or ord(char) == DEL for char in text):
        raise Refused(f"a control byte in a caption: {caption!r}")
    return html.escape(text, quote=False), len(text)


def screen_lines(kind, text):
    """The lines of the screen that a line of a picture takes: a line for each line of a record,
    and one line for a caption."""
    if kind == "caption":
        return [text]
    lines = text.split(b"\n")
    if b"" in lines:
        raise Refused(f"a record with an empty line: {text!r}")
    return lines


def screen_count(lines):
    """The lines of the screen that the lines of a picture take."""
    return sum(len(screen_lines(kind, text)) for kind, text in lines)


def starts(count):
    """The time at which each of `count` lines comes."""
    return [round(FIRST + STEP * index, 2) for index in range(count)]


def timing(count):
    """When the screen starts to go dark, and the length of the loop, for `count` lines."""
    fade = round(starts(count)[-1] + HOLD, 2)
    return fade, round(fade + TAIL, 2)


def height(count):
    """The height of the canvas for `count` lines of the screen and the line of the cursor."""
    return BAR_HEIGHT + PAD_TOP + (count + 1) * LINE_HEIGHT + PAD_BOTTOM


INDEX = """<!doctype html>
<!-- Written by tools/log_picture.py: the canvas of a picture of src/log/README.md. -->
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
        background: #000000;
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
        id="terminal"
        data-composition-id="terminal"
        data-composition-src="compositions/terminal.html"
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

SCENE = """<!-- Written by tools/log_picture.py from `{lines_name}` of {source}: a terminal prints
     each line in turn. Change the lines there, and run the tool again. -->
<template>
  <style>
    #root {{
      position: absolute;
      inset: 0;
      background: #000000;
      font-family: "JetBrains Mono", monospace;
    }}
    #terminal-bar {{
      position: absolute;
      left: 0;
      top: 0;
      right: 0;
      height: {bar_height}px;
      background: #1b1d22;
    }}
    .terminal-dot {{
      position: absolute;
      top: 11px;
      width: 12px;
      height: 12px;
      border-radius: 50%;
    }}
    #terminal-title {{
      position: absolute;
      left: 0;
      right: 0;
      top: 0;
      line-height: {bar_height}px;
      text-align: center;
      font-size: 13px;
      color: #8b919c;
    }}
    #terminal-screen {{
      position: absolute;
      left: 24px;
      top: {screen_top}px;
      right: 24px;
      bottom: 18px;
      font-size: 18px;
      line-height: {line_height}px;
      color: #d0d4dc;
    }}
    .terminal-line {{
      position: absolute;
      left: 0;
      white-space: pre;
    }}
    .terminal-caption {{
      color: #8b919c;
      font-style: italic;
    }}
    .b {{
      font-weight: 700;
    }}
    .f {{
      opacity: 0.6;
    }}
    .rs {{
      display: inline-block;
      width: 1.2em;
      text-align: center;
      opacity: 0.6;
    }}
    .rs span {{
      font-size: 10px;
      line-height: 14px;
      padding: 0 2px;
      border: 1px solid currentColor;
      border-radius: 3px;
      vertical-align: 2px;
    }}
    #terminal-cursor {{
      position: absolute;
      left: 0;
      top: 0;
      width: 0.6em;
      height: {line_height}px;
      background: #d0d4dc;
    }}
  </style>
  <div id="root" data-composition-id="terminal" data-width="{width}" data-height="{height}">
    <div id="terminal-bar">
      <div class="terminal-dot" style="left: 14px; background: #ff5f56"></div>
      <div class="terminal-dot" style="left: 34px; background: #ffbd2e"></div>
      <div class="terminal-dot" style="left: 54px; background: #27c93f"></div>
      <div id="terminal-title">server</div>
    </div>
    <div id="terminal-screen">
{lines}
      <div id="terminal-cursor"></div>
    </div>
  </div>
  <script>
    const tl = gsap.timeline({{ paused: true }});
    // The cursor shows and hides each half second, and goes down a line with each line.
    for (let time = 0; time < {duration}; time += {blink}) {{
      tl.set("#terminal-cursor", {{ opacity: Math.round(time / {blink}) % 2 === 0 ? 1 : 0 }}, time);
    }}
{moves}
    tl.fromTo("#terminal-screen", {{ opacity: 1 }}, {{ opacity: 0, duration: {fade_length}, ease: "power1.in" }}, {fade});
    window.__timelines["terminal"] = tl;
  </script>
</template>
"""


def scene(lines_name, lines, source=SOURCE):
    """The text of compositions/terminal.html for the lines of the constant `lines_name` of the
    file `source`."""
    rows = []
    moves = []
    fade, duration = timing(len(lines))
    for (kind, text), start in zip(lines, starts(len(lines))):
        # Each line of a record comes at the start of the record.
        for screen_line in screen_lines(kind, text):
            content, columns = line_html(screen_line) if kind == "record" else caption_html(screen_line)
            if columns > COLUMNS:
                raise Refused(f"a line of `{lines_name}` of {columns} columns, over the {COLUMNS} of the canvas")
            classes = "clip terminal-line" + (" terminal-caption" if kind == "caption" else "")
            rows.append(f'      <div id="terminal-line-{len(rows) + 1}" class="{classes}"'
                        f' style="top: {len(rows) * LINE_HEIGHT}px" data-start="{start:g}"'
                        f' data-duration="{round(duration - start, 2):g}">{content}</div>')
        moves.append(f'    tl.set("#terminal-cursor", {{ y: {len(rows) * LINE_HEIGHT} }}, {start:g});')
    return SCENE.format(lines_name=lines_name, source=source, bar_height=BAR_HEIGHT, screen_top=BAR_HEIGHT + PAD_TOP,
                        line_height=LINE_HEIGHT, width=WIDTH, height=height(len(rows)), lines="\n".join(rows),
                        duration=f"{duration:g}", blink=f"{BLINK:g}", moves="\n".join(moves),
                        fade_length=f"{FADE_LENGTH:g}", fade=f"{fade:g}")


def sources():
    """The text of each file that holds the lines of a picture, by its path."""
    paths = sorted({picture.source for picture in PICTURES})
    return {path: open(os.path.join(ROOT, path), encoding="utf-8").read() for path in paths}


def project(texts):
    """Each file of the projects, as a path under tools/log_picture/ and a text, for `texts`, the
    text of each file of `sources()`."""
    files = {}
    for picture in PICTURES:
        lines = picture_lines(texts[picture.source], picture.lines, picture.source)
        _, duration = timing(len(lines))
        files[os.path.join(picture.name, "index.html")] = INDEX.format(width=WIDTH, height=height(screen_count(lines)),
                                                                       duration=f"{duration:g}")
        files[os.path.join(picture.name, "compositions", "terminal.html")] = scene(picture.lines, lines, picture.source)
    return files


def image(picture):
    """The image of `picture` that the README shows."""
    return f"![{picture.alt}]({MEDIA}{picture.name}.gif)"


def readme_problems(text):
    """Where the README does not show each picture in its section, or shows another picture."""
    sections = re.split(r"^(?=## )", text, flags=re.M)
    out = []
    for picture in PICTURES:
        if picture.section is None:
            places = sections[:1]
        else:
            places = [section for section in sections if section.startswith(picture.section + "\n")]
        if not any(image(picture) in place for place in places):
            out.append(f"{README}: shows no {image(picture)} in {picture.section or 'its first lines'}")
    # tools/log_race.py draws the race, and checks its place in the README.
    names = {picture.name for picture in PICTURES} | {log_race.NAME}
    for name in re.findall(re.escape(MEDIA) + r"([^)]+)\.gif", text):
        if name not in names:
            out.append(f"{README}: shows {name}.gif, which neither log_picture.py nor log_race.py draws")
    return out


def differs(folder, files):
    """The files of `files` that the folder lacks or holds with another text, and the entries of
    the folder that hold no picture."""
    out = []
    for name, text in files.items():
        path = os.path.join(folder, name)
        if not os.path.exists(path) or open(path, encoding="utf-8").read() != text:
            out.append(name)
    names = {picture.name for picture in PICTURES}
    if os.path.isdir(folder):
        out += sorted(entry for entry in os.listdir(folder) if not entry.startswith(".") and entry not in names)
    return out


def write(folder, files):
    for name, text in files.items():
        os.makedirs(os.path.dirname(os.path.join(folder, name)), exist_ok=True)
        open(os.path.join(folder, name), "w", encoding="utf-8").write(text)


def main(arguments, folder=PROJECT):
    """Writes the projects in `folder`, or with `--check` fails where a file there differs."""
    check = arguments == ["--check"]
    if arguments not in ([], ["--check"]):
        sys.exit("usage: python3 tools/log_picture.py [--check]")
    try:
        files = project(sources())
    except Refused as refused:
        sys.exit(f"log_picture.py: {refused}")
    found = []
    if check:
        found += [f"tools/log_picture/{name}: differs from what log_picture.py writes" for name in differs(folder, files)]
    else:
        write(folder, files)
    found += readme_problems(open(os.path.join(ROOT, README), encoding="utf-8").read())
    if found:
        sys.exit("log_picture.py:\n  " + "\n  ".join(found))


if __name__ == "__main__":
    main(sys.argv[1:])
