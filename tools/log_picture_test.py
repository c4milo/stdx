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


def demo():
    return open(os.path.join(log_picture.ROOT, log_picture.SOURCE), encoding="utf-8").read()


def std_log():
    return open(os.path.join(log_picture.ROOT, log_picture.STD_LOG_SOURCE), encoding="utf-8").read()


def test_zig_string():
    assert log_picture.zig_string(r"a\x1b[1mb\x1b[m") == b"a\x1b[1mb\x1b[m"
    assert log_picture.zig_string(r'\"/a b\" \\ \n\t\r\'') == b'"/a b" \\ \n\t\r\''
    assert log_picture.zig_string(r"\u{e9}é") == "éé".encode("utf-8")
    for literal in (r"\q", r"\x1", r"\xzz", r"\u{}", "\\"):
        assert refuses(log_picture.zig_string, literal), literal


def test_color():
    # The four colors of decision 94, the ends of the 16, of the cube and of the grays.
    got = [log_picture.color(number) for number in (63, 86, 192, 204, 0, 9, 15, 16, 231, 232, 255)]
    assert got == ["#5f5fff", "#5fffd7", "#d7ff87", "#ff5f87", "#2e3436", "#ef2929", "#eeeeec", "#000000",
                   "#ffffff", "#080808", "#eeeeee"], got
    for number in (-1, 256):
        assert refuses(log_picture.color, number), number


def test_line_html():
    line = b'1 \x1b[1;38;5;86mINFO\x1b[m \x1b[1;2mapi:\x1b[m \x1b[2m<a.zig:3>\x1b[m "x"'
    got = log_picture.line_html(line)
    assert got == ('1 <span class="b" style="color: #5fffd7">INFO</span> <span class="b f">api:</span> '
                   '<span class="f">&lt;a.zig:3&gt;</span> "x"', 25), got
    # A style lasts until its end, and a sequence adds to the style before it.
    got = log_picture.line_html(b"\x1b[2ma\x1b[38;5;63mb\x1b[mc")
    assert got == ('<span class="f">a</span><span class="f" style="color: #5f5fff">b</span>c', 3), got
    # The colors of `.ansi`, and the 8 of SGR 30 to 37.
    got = log_picture.line_html(b"\x1b[1;94mD\x1b[m\x1b[92mI\x1b[m\x1b[91mE\x1b[m\x1b[30mK\x1b[m\x1b[37mW\x1b[m")
    assert got == ('<span class="b" style="color: #729fcf">D</span><span style="color: #8ae234">I</span>'
                   '<span style="color: #ef2929">E</span><span style="color: #2e3436">K</span>'
                   '<span style="color: #d3d7cf">W</span>', 5), got
    # SGR 0, which the `logFn` of Zig writes, ends a style as SGR with no parameter does.
    got = log_picture.line_html(b"\x1b[35m\x1b[1mdebug\x1b[0m\x1b[2m\x1b[1m(db): \x1b[0mx")
    assert got == ('<span class="b" style="color: #75507b">debug</span><span class="b f">(db): </span>x', 12), got
    # RS shows as a box of two columns.
    assert log_picture.line_html(b"\x1e{}") == ('<span class="rs"><span>RS</span></span>{}', 4)
    refused = (
        b"\x1b[38;2;1;2;3mx\x1b[m",  # a color of 24 bits
        b"\x1b[0;1mx\x1b[m",  # an end with another parameter, which nothing writes
        b"\x1b[39mx\x1b[m",  # the default color, which no profile writes
        b"\x1b[29mx\x1b[m",
        b"\x1b[98mx\x1b[m",
        b"\x1b[38;5mx\x1b[m",  # a color with no number
        b"\x1b[1mx",  # a style that no sequence ends
        b"\x1bx",  # an ESC byte that starts no sequence
        b"a\tb",  # a control byte
        b"a\x7fb",
        b"a\x1fb",
    )
    for line in refused:
        assert refuses(log_picture.line_html, line), line


def test_caption_html():
    assert log_picture.caption_html(b"# .a <b>") == ("# .a &lt;b&gt;", 8)
    assert refuses(log_picture.caption_html, b"# a\x1b[1m")


SOURCE = '''const picture_a = [_]Line{
    .{ .caption = "# x" },
    .{ .record = "a \\x1b[1mb\\x1b[m" },
    .{ .record = "c" },
};

test "a" {
    try testing.expectEqualStrings(comptime records(&picture_a), sink.buffered());
}
'''


def test_picture_lines():
    assert log_picture.picture_lines(SOURCE, "picture_a") == [("caption", b"# x"), ("record", b"a \x1b[1mb\x1b[m"),
                                                              ("record", b"c")]
    # No list, a row that holds two lines or a bare literal, no test of the lines, and no record.
    assert refuses(log_picture.picture_lines, SOURCE, "picture_b")
    assert refuses(log_picture.picture_lines, SOURCE.replace('.{ .record = "c" },', '.{ .record = "c" }, .{ .record = "d" },'), "picture_a")
    assert refuses(log_picture.picture_lines, SOURCE.replace('.{ .record = "c" },', '"c",'), "picture_a")
    assert refuses(log_picture.picture_lines, SOURCE.replace("records(&picture_a)", "records(&other)"), "picture_a")
    no_record = SOURCE.replace('    .{ .record = "a \\x1b[1mb\\x1b[m" },\n    .{ .record = "c" },\n', "")
    assert no_record.startswith('const picture_a = [_]Line{\n    .{ .caption = "# x" },\n};\n'), no_record
    assert refuses(log_picture.picture_lines, no_record, "picture_a")
    # The lines of each picture, from its file.
    texts = log_picture.sources()
    assert sorted(texts) == sorted([log_picture.SOURCE, log_picture.STD_LOG_SOURCE]), texts
    for picture in log_picture.PICTURES:
        lines = log_picture.picture_lines(texts[picture.source], picture.lines, picture.source)
        assert any(kind == "record" for kind, _ in lines), picture
    # The picture of std.log: five records of the `logFn` of Zig, one with a forged line, then five
    # of the adapter. The file of its lines names each other picture of demo.zig as no constant.
    zig_lines = log_picture.picture_lines(std_log(), "picture_std_log", log_picture.STD_LOG_SOURCE)
    assert [kind for kind, _ in zig_lines] == ["caption"] + ["record"] * 5 + ["caption"] + ["record"] * 5, zig_lines
    assert zig_lines[4][1].endswith(b"bad agent x\ninfo: admin signed in"), zig_lines[4]
    assert zig_lines[10][1].endswith(b"\x1b[1;2mapp.http:\x1b[m bad agent x\\ninfo: admin signed in"), zig_lines[10]
    assert refuses(log_picture.picture_lines, std_log(), "picture_server", log_picture.STD_LOG_SOURCE)
    first = log_picture.picture_lines(demo(), "picture_server")
    assert len(first) == 5 and first[0][1].startswith(b"17:04:05 \x1b[1;38;5;86mINFO\x1b[m"), first
    # Each record of the picture of lists holds a block.
    lists = log_picture.picture_lines(demo(), "picture_lists")
    assert len(lists) == 3 and all(b"\n  \x1b[2m\xe2\x94\x82\x1b[m " in text for _, text in lists), lists


def test_scene():
    scene = log_picture.scene("picture_a", [("caption", b"# x"), ("record", b"\x1b[2mb\x1b[m")])
    assert ('<div id="terminal-line-1" class="clip terminal-line terminal-caption" style="top: 0px" data-start="0.5"'
            ' data-duration="6.1"># x</div>') in scene, scene
    assert ('<div id="terminal-line-2" class="clip terminal-line" style="top: 28px" data-start="1.3"'
            ' data-duration="5.3"><span class="f">b</span></div>') in scene, scene
    assert 'tl.set("#terminal-cursor", { y: 56 }, 1.3);' in scene
    assert "{ opacity: 0, duration: 0.5, ease: \"power1.in\" }, 5.9);" in scene
    assert 'data-height="166"' in scene
    assert "from `picture_a` of src/log/examples/demo.zig:" in scene, scene
    other = log_picture.scene("picture_a", [("record", b"b")], log_picture.STD_LOG_SOURCE)
    assert "from `picture_a` of tools/consumer/std_log_picture.zig:" in other, other
    assert log_picture.starts(5) == [0.5, 1.3, 2.1, 2.9, 3.7]
    # The picture of a server keeps the canvas and the loop that it had alone.
    assert log_picture.timing(5) == (8.3, 9.0) and log_picture.height(5) == 250
    # A line over the columns of the canvas does not fit.
    assert refuses(log_picture.scene, "picture_a", [("record", b"x" * (log_picture.COLUMNS + 1))])
    assert refuses(log_picture.scene, "picture_a", [("caption", b"x" * (log_picture.COLUMNS + 1))])
    log_picture.scene("picture_a", [("record", b"\x1b[1mx\x1b[m" * log_picture.COLUMNS)])


def test_scene_of_blocks():
    # A record of two lines takes two lines of the screen, which come at the start of the record.
    scene = log_picture.scene("picture_a", [("record", b"a\n  \x1b[2mb\x1b[m"), ("record", b"c")])
    assert ('<div id="terminal-line-1" class="clip terminal-line" style="top: 0px" data-start="0.5"'
            ' data-duration="6.1">a</div>') in scene, scene
    assert ('<div id="terminal-line-2" class="clip terminal-line" style="top: 28px" data-start="0.5"'
            ' data-duration="6.1">  <span class="f">b</span></div>') in scene, scene
    assert ('<div id="terminal-line-3" class="clip terminal-line" style="top: 56px" data-start="1.3"'
            ' data-duration="5.3">c</div>') in scene, scene
    assert 'tl.set("#terminal-cursor", { y: 56 }, 0.5);' in scene
    assert 'tl.set("#terminal-cursor", { y: 84 }, 1.3);' in scene
    assert 'data-height="194"' in scene
    assert log_picture.screen_count([("caption", b"# a\nb"), ("record", b"a\nb\nc")]) == 4
    # An empty line, and a style that a line feed cuts.
    for text in (b"a\n", b"a\n\nb", b"\na", b"\x1b[1ma\nb\x1b[m"):
        assert refuses(log_picture.scene, "picture_a", [("record", text)]), text
    # Each line of a record must fit the columns of the canvas.
    assert refuses(log_picture.scene, "picture_a", [("record", b"a\n" + b"x" * (log_picture.COLUMNS + 1))])


def test_project():
    files = log_picture.project(log_picture.sources())
    names = [picture.name for picture in log_picture.PICTURES]
    assert sorted(files) == sorted(f"{name}/{file}" for name in names for file in ("index.html", "compositions/terminal.html"))
    with tempfile.TemporaryDirectory() as folder:
        assert sorted(log_picture.differs(folder, files)) == sorted(files)
        log_picture.write(folder, files)
        assert log_picture.differs(folder, files) == []
        open(os.path.join(folder, "log", "index.html"), "a").write(" ")
        assert log_picture.differs(folder, files) == ["log/index.html"]
        # A folder or a file that holds no picture, but the folders of HyperFrames.
        os.makedirs(os.path.join(folder, "old"))
        os.makedirs(os.path.join(folder, ".hyperframes"))
        open(os.path.join(folder, "index.html"), "w").write("")
        assert log_picture.differs(folder, files) == ["log/index.html", "index.html", "old"]
    # The committed projects are those that the tool writes.
    assert log_picture.differs(log_picture.PROJECT, files) == []


def test_readme_problems():
    first, levels = log_picture.PICTURES[:2]
    others = "".join(f"{picture.section}\n\n{log_picture.image(picture)}\n" for picture in log_picture.PICTURES[2:])
    page = f"# log\n\n{log_picture.image(first)}\n\n## Levels\n\n{log_picture.image(levels)}\n\n{others}"
    assert log_picture.readme_problems(page) == []
    # A picture in another section, or in no section, and a picture that no entry draws.
    moved = page.replace(f"{log_picture.image(first)}\n", "").replace("## Levels\n", f"## Levels\n{log_picture.image(first)}\n")
    assert log_picture.readme_problems(moved) == [f"{log_picture.README}: shows no {log_picture.image(first)} in its first lines"]
    swapped = page.replace("## Levels\n", "## Levels!\n")
    assert log_picture.readme_problems(swapped) == [f"{log_picture.README}: shows no {log_picture.image(levels)} in ## Levels"]
    extra = page + f"![x]({log_picture.MEDIA}log-old.gif)\n"
    assert log_picture.readme_problems(extra) == [f"{log_picture.README}: shows log-old.gif, which neither log_picture.py nor log_race.py draws"]
    # The README shows each picture in its section.
    readme = open(os.path.join(log_picture.ROOT, log_picture.README), encoding="utf-8").read()
    assert log_picture.readme_problems(readme) == []


def test_main():
    with tempfile.TemporaryDirectory() as folder:
        # A check names each file that differs, and writes nothing.
        try:
            log_picture.main(["--check"], folder)
            exited = ""
        except SystemExit as exit:
            exited = str(exit)
        assert "tools/log_picture/log/index.html: differs" in exited, exited
        assert "tools/log_picture/log-masks/compositions/terminal.html: differs" in exited, exited
        assert os.listdir(folder) == []
        log_picture.main([], folder)
        log_picture.main(["--check"], folder)
        assert sorted(os.listdir(folder)) == sorted(picture.name for picture in log_picture.PICTURES)


if __name__ == "__main__":
    tests = [value for name, value in sorted(globals().items()) if name.startswith("test_")]
    for test in tests:
        test()
    print(f"log_picture_test.py: {len(tests)} tests passed")
