"""Writes the HyperFrames project of the animated picture of src/log/README.md (decision 88 as
amended on 2026-12-07).

    python3 tools/log_picture.py           writes the project in tools/log_picture/
    python3 tools/log_picture.py --check   fails where a file of the project differs

A test of src/log/examples/server.zig requires the bytes of each line of `picture_lines`. This
tool reads those lines and writes each one as HTML, so the picture shows the bytes that the test
requires:

- Each SGR sequence of ECMA-48 becomes the style of a span. The tool knows the sequences that
  `.ansi256` writes (decision 94): bold, faint, a color of the 256, and the end of a style.
  Another sequence or another control byte stops the tool.
- A terminal prints each line in turn, and the picture loops.
- The README shows the picture from the folder `media/` of the branch `charts`. HyperFrames
  renders it, and `tools/charts_release.sh media` adds it there. main holds no picture.

Render the picture with these commands:

    npx hyperframes check tools/log_picture --json
    npx hyperframes render tools/log_picture --format gif --fps 15 --gif-loop 0 --output log.gif
"""
import html
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join("src", "log", "examples", "server.zig")
PROJECT = os.path.join(ROOT, "tools", "log_picture")
README = os.path.join("src", "log", "README.md")
# The image that the README shows, from the branch `charts`.
IMAGE = ("![A terminal in which a server writes five text records of log, in the styles of .ansi256]"
         "(https://raw.githubusercontent.com/c4milo/stdx/charts/media/log.gif)")

# The canvas, in pixels, and the length of the loop, in seconds.
WIDTH = 800
HEIGHT = 250
DURATION = 9.0
# When the first line comes, the time between two lines, and when the screen starts to go dark.
FIRST = 0.5
STEP = 0.8
FADE = 8.3
FADE_LENGTH = 0.5
# The cursor shows and hides each half second.
BLINK = 0.5
# The height of a line of text, in pixels.
LINE_HEIGHT = 28
# The screen is black: on it, the color 63 of `DEBUG` has a contrast of 4.57 to 1, over the 4.5 of
# WCAG 2.2 AA. A faint text shows at an opacity of 0.6, which gives 5.24 to 1.

# The escapes of a Zig string literal that the tool decodes, but `\x` and `\u{...}`.
ESCAPES = {"n": b"\n", "r": b"\r", "t": b"\t", "\\": b"\\", "'": b"'", '"': b'"'}
# The 6 levels of each primary in the cube of the 256 colors, and the first color of the grays.
CUBE_LEVELS = (0, 95, 135, 175, 215, 255)
CUBE_FIRST = 16
GRAY_FIRST = 232
GRAY_STEP = 10
GRAY_BASE = 8
COLOR_COUNT = 256
ESC = 0x1B
DEL = 0x7F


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


def picture_lines(source):
    """The bytes of each line of `picture_lines` in the text of server.zig."""
    found = re.search(r"^const picture_lines = \[_\]\[\]const u8\{\n(.*?)^\};\n", source, re.S | re.M)
    if not found:
        raise Refused(f"{SOURCE} holds no `const picture_lines`")
    if "for (picture_lines)" not in source[found.end():]:
        raise Refused(f"no test of {SOURCE} requires the bytes of `picture_lines`")
    lines = []
    for row in found.group(1).splitlines():
        literal = re.fullmatch(r'\s*"((?:[^"\\]|\\.)*)",', row)
        if not literal:
            raise Refused(f"a row of `picture_lines` that is not one string literal: {row!r}")
        lines.append(zig_string(literal.group(1)))
    return lines


def color(number):
    """The color of a number of the 256, as xterm defines it. The first 16 differ from terminal to
    terminal, so the tool refuses them."""
    if not CUBE_FIRST <= number < COLOR_COUNT:
        raise Refused(f"a color outside the cube and the grays of the 256: {number}")
    if number >= GRAY_FIRST:
        level = GRAY_BASE + GRAY_STEP * (number - GRAY_FIRST)
        return f"#{level:02x}{level:02x}{level:02x}"
    index = number - CUBE_FIRST
    red, green, blue = (CUBE_LEVELS[index // 36], CUBE_LEVELS[index // 6 % 6], CUBE_LEVELS[index % 6])
    return f"#{red:02x}{green:02x}{blue:02x}"


def apply(state, parameters):
    """The style after the SGR sequence of `parameters`, from the style `state`."""
    if parameters == "":
        return {}
    state = dict(state)
    codes = parameters.split(";")
    while codes:
        code = codes.pop(0)
        if code == "1":
            state["bold"] = True
        elif code == "2":
            state["faint"] = True
        elif code == "38" and len(codes) >= 2 and codes[0] == "5" and re.fullmatch(r"[0-9]{1,3}", codes[1]):
            state["color"] = color(int(codes[1]))
            del codes[:2]
        else:
            raise Refused(f"an SGR parameter that `.ansi256` does not write: {parameters!r}")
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
    """The HTML of the bytes of one line."""
    out = []
    state = {}
    for part in re.split(rb"(\x1b(?:\[[0-9;]*m)?)", line):
        if part.startswith(b"\x1b"):
            if len(part) == 1:
                raise Refused(f"an ESC byte that starts no SGR sequence: {line!r}")
            state = apply(state, part[2:-1].decode("ascii"))
            continue
        if any(byte < 0x20 or byte == DEL for byte in part):
            raise Refused(f"a control byte in the text of a line: {line!r}")
        if part:
            out.append(span(state, part.decode("utf-8")))
    if state:
        raise Refused(f"a style that no sequence ends: {line!r}")
    return "".join(out)


def starts(count):
    """The time at which each of `count` lines comes."""
    return [round(FIRST + STEP * index, 2) for index in range(count)]


INDEX = f"""<!doctype html>
<!-- Written by tools/log_picture.py: the canvas of the picture of src/log/README.md. -->
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width={WIDTH}, height={HEIGHT}" />
    <script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
    <style>
      * {{
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }}
      html,
      body {{
        width: {WIDTH}px;
        height: {HEIGHT}px;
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
      data-duration="{DURATION:g}"
      data-width="{WIDTH}"
      data-height="{HEIGHT}"
    >
      <div
        id="terminal"
        data-composition-id="terminal"
        data-composition-src="compositions/terminal.html"
        data-start="0"
        data-duration="{DURATION:g}"
        data-track-index="1"
        data-track-kind="graphics"
        data-width="{WIDTH}"
        data-height="{HEIGHT}"
      ></div>
    </div>
    <script>
      window.__timelines["main"] = gsap.timeline({{ paused: true }});
    </script>
  </body>
</html>
"""

SCENE = """<!-- Written by tools/log_picture.py from `picture_lines` of {source}: a terminal prints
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
      height: 34px;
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
      line-height: 34px;
      text-align: center;
      font-size: 13px;
      color: #8b919c;
    }}
    #terminal-screen {{
      position: absolute;
      left: 24px;
      top: 52px;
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
    .b {{
      font-weight: 700;
    }}
    .f {{
      opacity: 0.6;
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


def scene(lines):
    """The text of compositions/terminal.html for the bytes of `lines`."""
    rows = []
    moves = []
    for index, (line, start) in enumerate(zip(lines, starts(len(lines)))):
        rows.append(f'      <div id="terminal-line-{index + 1}" class="clip terminal-line" style="top: {index * LINE_HEIGHT}px"'
                    f' data-start="{start:g}" data-duration="{round(DURATION - start, 2):g}">{line_html(line)}</div>')
        moves.append(f'    tl.set("#terminal-cursor", {{ y: {(index + 1) * LINE_HEIGHT} }}, {start:g});')
    return SCENE.format(source=SOURCE, line_height=LINE_HEIGHT, width=WIDTH, height=HEIGHT, lines="\n".join(rows),
                        duration=f"{DURATION:g}", blink=f"{BLINK:g}", moves="\n".join(moves),
                        fade_length=f"{FADE_LENGTH:g}", fade=f"{FADE:g}")


def project(source):
    """Each file of the project, as a path in it and a text, for the text of server.zig."""
    return {"index.html": INDEX, os.path.join("compositions", "terminal.html"): scene(picture_lines(source))}


def differs(folder, files):
    """The files of `files` that the folder lacks or holds with another text."""
    out = []
    for name, text in files.items():
        path = os.path.join(folder, name)
        if not os.path.exists(path) or open(path, encoding="utf-8").read() != text:
            out.append(name)
    return out


def write(folder, files):
    for name, text in files.items():
        os.makedirs(os.path.dirname(os.path.join(folder, name)), exist_ok=True)
        open(os.path.join(folder, name), "w", encoding="utf-8").write(text)


def main(arguments, folder=PROJECT):
    """Writes the project in `folder`, or with `--check` fails where a file there differs."""
    check = arguments == ["--check"]
    if arguments not in ([], ["--check"]):
        sys.exit("usage: python3 tools/log_picture.py [--check]")
    source = open(os.path.join(ROOT, SOURCE), encoding="utf-8").read()
    try:
        files = project(source)
    except Refused as refused:
        sys.exit(f"log_picture.py: {refused}")
    found = []
    if check:
        found += [f"tools/log_picture/{name}: differs from what log_picture.py writes" for name in differs(folder, files)]
    else:
        write(folder, files)
    if IMAGE not in open(os.path.join(ROOT, README), encoding="utf-8").read():
        found.append(f"{README}: shows no {IMAGE}")
    if found:
        sys.exit("log_picture.py:\n  " + "\n  ".join(found))


if __name__ == "__main__":
    main(sys.argv[1:])
