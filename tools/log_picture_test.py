"""Tests of tools/log_picture.py: python3 -I tools/log_picture_test.py."""
import os
import sys
import tempfile

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import log_picture  # noqa: E402

Refused = log_picture.Refused


def refuses(function, *arguments):
    try:
        function(*arguments)
    except Refused:
        return True
    return False


def test_zig_string():
    assert log_picture.zig_string(r"a\x1b[1mb\x1b[m") == b"a\x1b[1mb\x1b[m"
    assert log_picture.zig_string(r'\"/a b\" \\ \n\t\r\'') == b'"/a b" \\ \n\t\r\''
    assert log_picture.zig_string(r"\u{e9}é") == "éé".encode("utf-8")
    for literal in (r"\q", r"\x1", r"\xzz", r"\u{}", "\\"):
        assert refuses(log_picture.zig_string, literal), literal


def test_color():
    # The four colors of decision 94, and the ends of the cube and of the grays.
    got = [log_picture.color(number) for number in (63, 86, 192, 204, 16, 231, 232, 255)]
    assert got == ["#5f5fff", "#5fffd7", "#d7ff87", "#ff5f87", "#000000", "#ffffff", "#080808", "#eeeeee"], got
    for number in (0, 15, 256):
        assert refuses(log_picture.color, number), number


def test_line_html():
    line = b'1 \x1b[1;38;5;86mINFO\x1b[m \x1b[1;2mapi:\x1b[m \x1b[2m<a.zig:3>\x1b[m "x"'
    got = log_picture.line_html(line)
    assert got == ('1 <span class="b" style="color: #5fffd7">INFO</span> <span class="b f">api:</span> '
                   '<span class="f">&lt;a.zig:3&gt;</span> "x"'), got
    # A style lasts until its end, and a sequence adds to the style before it.
    got = log_picture.line_html(b"\x1b[2ma\x1b[38;5;63mb\x1b[mc")
    assert got == '<span class="f">a</span><span class="f" style="color: #5f5fff">b</span>c', got
    assert log_picture.line_html(b"\x1b[38;5;204mx\x1b[m") == '<span style="color: #ff5f87">x</span>'
    refused = (
        b"\x1b[91mx\x1b[m",  # a color of `.ansi`
        b"\x1b[38;2;1;2;3mx\x1b[m",  # a color of `.true_color`
        b"\x1b[0mx",  # an end that `.ansi256` does not write
        b"\x1b[38;5mx\x1b[m",  # a color with no number
        b"\x1b[1mx",  # a style that no sequence ends
        b"\x1bx",  # an ESC byte that starts no sequence
        b"a\tb",  # a control byte
        b"a\x7fb",
    )
    for line in refused:
        assert refuses(log_picture.line_html, line), line


SOURCE = '''const picture_lines = [_][]const u8{
    "a \\x1b[1mb\\x1b[m",
    "c",
};

test "picture" {
    for (picture_lines) |line| _ = line;
}
'''


def test_picture_lines():
    assert log_picture.picture_lines(SOURCE) == [b"a \x1b[1mb\x1b[m", b"c"]
    # No list, a row that holds more than one string literal, and no test of the lines.
    assert refuses(log_picture.picture_lines, SOURCE.replace("picture_lines =", "other ="))
    assert refuses(log_picture.picture_lines, SOURCE.replace('"c",', '"c", "d",'))
    assert refuses(log_picture.picture_lines, SOURCE.replace("for (picture_lines)", "for (other)"))
    # The lines of server.zig.
    source = open(os.path.join(log_picture.ROOT, log_picture.SOURCE), encoding="utf-8").read()
    lines = log_picture.picture_lines(source)
    assert len(lines) == 5 and lines[0].startswith(b"17:04:05 \x1b[1;38;5;86mINFO\x1b[m"), lines


def test_scene():
    scene = log_picture.scene([b"a", b"\x1b[2mb\x1b[m"])
    assert '<div id="terminal-line-1" class="clip terminal-line" style="top: 0px" data-start="0.5" data-duration="8.5">a</div>' in scene
    assert ('<div id="terminal-line-2" class="clip terminal-line" style="top: 28px" data-start="1.3" data-duration="7.7">'
            '<span class="f">b</span></div>') in scene
    assert 'tl.set("#terminal-cursor", { y: 56 }, 1.3);' in scene
    assert log_picture.starts(5) == [0.5, 1.3, 2.1, 2.9, 3.7]
    # The last line comes, and the screen goes dark, inside the loop.
    assert log_picture.starts(5)[-1] < log_picture.FADE < log_picture.FADE + log_picture.FADE_LENGTH < log_picture.DURATION


def test_project():
    source = open(os.path.join(log_picture.ROOT, log_picture.SOURCE), encoding="utf-8").read()
    files = log_picture.project(source)
    assert sorted(files) == ["compositions/terminal.html", "index.html"], sorted(files)
    with tempfile.TemporaryDirectory() as folder:
        assert sorted(log_picture.differs(folder, files)) == sorted(files)
        log_picture.write(folder, files)
        assert log_picture.differs(folder, files) == []
        open(os.path.join(folder, "index.html"), "a").write(" ")
        assert log_picture.differs(folder, files) == ["index.html"]
    # The committed project is the one that the tool writes.
    assert log_picture.differs(log_picture.PROJECT, files) == []


def test_main():
    with tempfile.TemporaryDirectory() as folder:
        # A check names each file that differs, and writes nothing.
        try:
            log_picture.main(["--check"], folder)
            exited = ""
        except SystemExit as exit:
            exited = str(exit)
        assert "tools/log_picture/index.html: differs" in exited, exited
        assert "tools/log_picture/compositions/terminal.html: differs" in exited, exited
        assert os.listdir(folder) == []
        log_picture.main([], folder)
        log_picture.main(["--check"], folder)
        assert sorted(os.listdir(folder)) == ["compositions", "index.html"]


if __name__ == "__main__":
    tests = [value for name, value in sorted(globals().items()) if name.startswith("test_")]
    for test in tests:
        test()
    print(f"log_picture_test.py: {len(tests)} tests passed")
