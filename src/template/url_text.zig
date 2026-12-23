//! Writes a value that can start an address, such as the whole of `href="{{link}}"`. A browser runs
//! what follows `javascript:` as a script, so an address with a scheme that is not in `schemes` goes
//! out as `about:invalid`.
const std = @import("std");
const html_text = @import("html_text.zig");
const Writer = std.Io.Writer;

/// The schemes that open a page, a mail or a call, and that run no script of the address.
const schemes = [_][]const u8{ "https", "http", "mailto", "tel" };

/// An address that a browser opens nothing for (RFC 6694 §2).
const refused = "about:invalid";

/// Writes `text` as HTML text where it is an address that is safe to open, and else `refused`.
pub fn write(writer: *Writer, text: []const u8) Writer.Error!void {
    try html_text.write(writer, if (is_safe(text)) text else refused);
}

/// Whether `text` has a scheme of `schemes`, or none. A `:` after one of `/?#` ends no scheme (RFC
/// 3986 §4.2). A browser drops spaces and controls around a scheme and inside it, and no scheme here
/// has one, so such a text is refused.
fn is_safe(text: []const u8) bool {
    for (text, 0..) |byte, index| {
        switch (byte) {
            '/', '?', '#' => return true,
            ':' => return is_known(text[0..index]),
            else => {},
        }
    }
    return true;
}

fn is_known(scheme: []const u8) bool {
    for (schemes) |known| {
        if (std.ascii.eqlIgnoreCase(scheme, known)) return true;
    }
    return false;
}

const testing = std.testing;

const test_output_len = 64;

fn expect_url(expected: []const u8, text: []const u8) !void {
    var output: [test_output_len]u8 = undefined;
    var writer: Writer = .fixed(&output);
    try write(&writer, text);
    try testing.expectEqualStrings(expected, writer.buffered());
}

test "an address with a scheme that opens a page, or with none, goes out as it is" {
    for ([_][]const u8{ "", "a", "/a:b", "?a:b", "#a:b", "//a.example/b", "https://a.example/", "HTTP://a", "mailto:a@b.example", "tel:+1" }) |text| try expect_url(text, text);
    try expect_url("/a?b=&quot;&amp;c", "/a?b=\"&c");
}

test "an address that can run a script goes out as about:invalid" {
    for ([_][]const u8{ "javascript:alert(1)", "JavaScript:a", " javascript:a", "java\nscript:a", "\x01javascript:a", "vbscript:a", "data:text/html,a", ":a", "https :a" }) |text| try expect_url("about:invalid", text);
}
