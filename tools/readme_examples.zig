//! readme_examples: holds the READMEs' Zig code to the program `zig build readme-check` builds and
//! runs, `tools/consumer/`. Every ```zig block of README.md, and of the README in each module's
//! folder, must be an excerpt of one file of `tools/consumer/` (`build.zig`, `main.zig`,
//! `crypto.zig` or `std_log.zig`), or of a module's examples, as `src/log/examples/server.zig`.
//! Each of its lines, blank lines aside, is a line of that file, word for word and in the same
//! order.
//! Indentation is not compared, because a block can show two lines of a function without the
//! function around them. A block may leave lines out, and it may not add one. So a README can
//! shorten a program that works, and it cannot show code that no longer compiles or no longer does
//! what the program checks.
//!
//! Every ```text block, a record or other output that a README shows, must be whole lines of one
//! string of the same files: a literal, the literals that `++` joins, or a multiline literal, as
//! Zig decodes them. The block writes `ESC` for the byte 0x1B. So a README cannot show output that
//! no program requires (design §8 step 52).
//!
//! The README is an index (decision 88): it links the README of each module's folder, and each
//! module that the module `stdx` names has one. The tests below hold both.
//!
//! The build gives the test each file as an anonymous import, so a change to any of them runs the
//! test again. `build/readme.zig` names the same files.
const std = @import("std");

/// One file the test reads: its path in the tree, and its text.
const Document = struct { name: []const u8, text: [:0]const u8 };

const readme: Document = .{ .name = "README.md", .text = @embedFile("README.md") };

/// The README of each module's folder, by the path that the README links.
const module_readmes = [_]Document{
    embedded("src/encoding/base64/README.md"),
    embedded("src/encoding/toml/README.md"),
    embedded("src/encoding/xml/README.md"),
    embedded("src/compress/brotli/README.md"),
    embedded("src/hash/README.md"),
    embedded("src/codec/README.md"),
    embedded("src/compress/deflate/README.md"),
    embedded("src/compress/gzip/README.md"),
    embedded("src/encoding/json/README.md"),
    embedded("src/platform/README.md"),
    embedded("src/crypto/README.md"),
    embedded("src/regex/README.md"),
    embedded("src/log/README.md"),
    embedded("src/trace/README.md"),
    embedded("src/unicode/README.md"),
    embedded("src/unicode/utf8/README.md"),
    embedded("src/uuid/README.md"),
    embedded("src/template/README.md"),
    embedded("src/bytes/README.md"),
    embedded("src/rate_limit/README.md"),
    embedded("src/compress/zlib/README.md"),
    embedded("src/compress/zstd/README.md"),
    embedded("src/testing/fuzz_input/README.md"),
};

/// The root of the module `stdx`, which names each module that a program imports through it.
const stdx_root = @embedFile("src/stdx.zig");

fn embedded(comptime name: []const u8) Document {
    return .{ .name = name, .text = @embedFile(name) };
}

/// The files a block of the README may be an excerpt of.
const programs = [_]Document{
    .{ .name = "tools/consumer/build.zig", .text = @embedFile("tools/consumer/build.zig") },
    .{ .name = "tools/consumer/main.zig", .text = @embedFile("tools/consumer/main.zig") },
    .{ .name = "tools/consumer/crypto.zig", .text = @embedFile("tools/consumer/crypto.zig") },
    .{ .name = "tools/consumer/std_log.zig", .text = @embedFile("tools/consumer/std_log.zig") },
    .{ .name = "tools/consumer/trace.zig", .text = @embedFile("tools/consumer/trace.zig") },
    .{ .name = "tools/consumer/template.zig", .text = @embedFile("tools/consumer/template.zig") },
    .{ .name = "tools/consumer/toml.zig", .text = @embedFile("tools/consumer/toml.zig") },
    .{ .name = "tools/consumer/xml.zig", .text = @embedFile("tools/consumer/xml.zig") },
    .{ .name = "tools/consumer/regex.zig", .text = @embedFile("tools/consumer/regex.zig") },
    .{ .name = "src/log/examples/server.zig", .text = @embedFile("src/log/examples/server.zig") },
    .{ .name = "src/rate_limit/examples/server.zig", .text = @embedFile("src/rate_limit/examples/server.zig") },
    .{ .name = "src/encoding/json/examples/orders.zig", .text = @embedFile("src/encoding/json/examples/orders.zig") },
};

/// The Zig blocks the README holds at least: the lines of `build.zig` and one example. A README
/// that lost them, or a fence this test no longer finds, would check nothing and pass.
const readme_blocks_min = 2;

/// The Zig blocks the README of a module's folder holds at least: one example.
const module_blocks_min = 1;

/// The modules the module `stdx` names at least. A reader of its root that found no import would
/// check no module and pass.
const stdx_modules_min = 12;

/// The longest path of a README, and the longest link to one.
const path_len_max = 64;

const import_open = "@import(\"";
const comment_open = "//";
const zig_standard_library = "std";
/// The options module the build gives the root of `stdx`: whether it names `crypto`.
const root_options = "stdx_options";

const fence_open = "```zig\n";
const fence_close = "```";

/// The fence of a block of output: a record or other text that a program writes.
const text_fence_open = "```text\n";

/// A block of output writes these three characters in place of the byte ESC, 0x1B, which a page
/// does not show.
const escape_shown = "ESC";
const escape_byte = 0x1b;

/// The bytes of a decoded string of a program, and of a block of output, at most.
const text_len_max = 4096;

/// The blocks of output that the READMEs hold at least. A reader that found no fence would check
/// none and pass.
const outputs_min = 20;

/// The two bytes that start each line of a multiline string literal.
const multiline_open = "\\\\";

/// What a token does to the string that `Expressions.next` reads: a literal adds its bytes, `++`
/// joins the next literal, and another token ends the string. The last token ends the file.
const Step = enum { write, join, end_string, end_file };

fn step_of(tag: std.zig.Token.Tag) Step {
    return switch (tag) {
        .string_literal, .multiline_string_literal_line => .write,
        .plus_plus => .join,
        .eof => .end_file,
        else => .end_string,
    };
}

/// Writes the bytes of a literal token as Zig decodes them. A line of a multiline literal after
/// another gets a line feed before it.
fn write_literal(
    writer: *std.Io.Writer,
    tag: std.zig.Token.Tag,
    bytes: []const u8,
    after_line: bool,
) error{ ExpressionTooLong, InvalidLiteral }!void {
    if (tag == .string_literal) {
        const result = std.zig.string_literal.parseWrite(writer, bytes) catch return error.ExpressionTooLong;
        if (result == .failure) return error.InvalidLiteral;
        return;
    }
    if (after_line) writer.writeByte('\n') catch return error.ExpressionTooLong;
    writer.writeAll(bytes[multiline_open.len..]) catch return error.ExpressionTooLong;
}

/// The string expressions of a program's text, one after another: each run of string literals
/// that `++` joins, and each multiline literal, decoded as Zig decodes them.
const Expressions = struct {
    tokenizer: std.zig.Tokenizer,
    source: [:0]const u8,
    buffer: [text_len_max]u8 = undefined,

    fn init(source: [:0]const u8) Expressions {
        return .{ .tokenizer = .init(source), .source = source };
    }

    /// The next expression, or null after the last. The slice lives until the next call.
    fn next(self: *Expressions) error{ ExpressionTooLong, InvalidLiteral }!?[]const u8 {
        var writer: std.Io.Writer = .fixed(&self.buffer);
        var open = false;
        var last: std.zig.Token.Tag = .eof;
        // Each token but the last holds one byte at least, so the source bounds the tokens.
        for (0..self.source.len + 1) |_| {
            const token = self.tokenizer.next();
            switch (step_of(token.tag)) {
                .write => {
                    const after_line = last == .multiline_string_literal_line and token.tag == last;
                    try write_literal(&writer, token.tag, self.source[token.loc.start..token.loc.end], after_line);
                    open = true;
                },
                .join => {},
                .end_string => if (open) return writer.buffered(),
                .end_file => return if (open) writer.buffered() else null,
            }
            last = token.tag;
        }
        unreachable;
    }
};

/// True when `lines` is a run of whole lines of `text`: it starts where a line starts, and ends
/// where a line ends or `text` ends.
fn holds_lines(text: []const u8, lines: []const u8) bool {
    if (lines.len == 0) return false;
    var start: usize = 0;
    while (std.mem.indexOfPos(u8, text, start, lines)) |at| : (start = at + 1) {
        const end = at + lines.len;
        const line_start = at == 0 or text[at - 1] == '\n';
        const line_end = end == text.len or text[end] == '\n';
        if (line_start and line_end) return true;
    }
    return false;
}

/// The bytes of a block of output, with the byte ESC in place of each `ESC` of the README.
fn shown_bytes(block: []const u8, buffer: *[text_len_max]u8) error{BlockTooLong}![]const u8 {
    var writer: std.Io.Writer = .fixed(buffer);
    var rest = block;
    while (std.mem.indexOf(u8, rest, escape_shown)) |at| {
        writer.writeAll(rest[0..at]) catch return error.BlockTooLong;
        writer.writeByte(escape_byte) catch return error.BlockTooLong;
        rest = rest[at + escape_shown.len ..];
    }
    writer.writeAll(rest) catch return error.BlockTooLong;
    return writer.buffered();
}

/// The name of the program that requires `block` as output: a string of it holds the block's
/// lines whole. Null when no program does.
fn output_source_of(block: []const u8) !?[]const u8 {
    var buffer: [text_len_max]u8 = undefined;
    const shown = try shown_bytes(block, &buffer);
    for (programs) |program| {
        var expressions: Expressions = .init(program.text);
        while (try expressions.next()) |expression| {
            if (holds_lines(expression, shown)) return program.name;
        }
    }
    return null;
}

/// True when every line of `block` that is not blank is a line of `program`, in the same order,
/// once the spaces around each line are set aside.
fn is_excerpt(block: []const u8, program: []const u8) bool {
    var lines = std.mem.splitScalar(u8, program, '\n');
    var wanted = std.mem.splitScalar(u8, block, '\n');
    next_wanted: while (wanted.next()) |line| {
        const text = std.mem.trim(u8, line, " ");
        if (text.len == 0) continue;
        while (lines.next()) |candidate| {
            if (std.mem.eql(u8, std.mem.trim(u8, candidate, " "), text)) continue :next_wanted;
        }
        return false;
    }
    return true;
}

/// The name of the program `block` is an excerpt of, or null when it is an excerpt of none.
fn source_of(block: []const u8) ?[]const u8 {
    for (programs) |program| {
        if (is_excerpt(block, program.text)) return program.name;
    }
    return null;
}

/// The length of the block that starts at `text`: the offset of the line feed before its closing
/// fence, which is the first line that holds the fence alone, whatever its indentation.
fn block_len(text: []const u8) ?usize {
    var offset: usize = 0;
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| {
        if (std.mem.eql(u8, std.mem.trim(u8, line, " "), fence_close)) return offset -| 1;
        offset += line.len + 1;
    }
    return null;
}

/// What a document's blocks of one kind gave: how many it holds, and the first that matches no
/// program, if one does.
const Report = struct { checked: u32, foreign: ?[]const u8 };

/// The blocks that the check reads: Zig code, an excerpt of a program, and output, lines that a
/// program requires.
const Kind = enum { code, output };

/// Checks every block of `kind` of `document`, up to the first that matches no program.
fn check_document(document: Document, kind: Kind) !Report {
    const fence = switch (kind) {
        .code => fence_open,
        .output => text_fence_open,
    };
    var report: Report = .{ .checked = 0, .foreign = null };
    var rest: []const u8 = document.text;
    while (std.mem.indexOf(u8, rest, fence)) |open| {
        const start = open + fence.len;
        const len = block_len(rest[start..]) orelse return error.UnclosedBlock;
        const block = rest[start .. start + len];
        const source = switch (kind) {
            .code => source_of(block),
            .output => try output_source_of(block),
        };
        if (source == null) {
            report.foreign = block;
            return report;
        }
        report.checked += 1;
        rest = rest[start + len ..];
    }
    return report;
}

/// Requires every Zig block of `checked` to be an excerpt of a program, and `blocks_min` of them
/// at least. Returns how many it holds.
fn expect_excerpts(checked: Document, blocks_min: u32) !u32 {
    const report = try check_document(checked, .code);
    if (report.foreign) |block| {
        std.debug.print("{s}: this block is not an excerpt of tools/consumer/ or of a module's examples:\n{s}\n", .{ checked.name, block });
        return error.BlockMatchesNoProgram;
    }
    try std.testing.expect(report.checked >= blocks_min);
    return report.checked;
}

/// Requires every block of output of `checked` to be lines that a program requires. Returns how
/// many it holds.
fn expect_outputs(checked: Document) !u32 {
    const report = try check_document(checked, .output);
    if (report.foreign) |block| {
        std.debug.print("{s}: no string of tools/consumer/ or of a module's examples holds this output:\n{s}\n", .{ checked.name, block });
        return error.OutputMatchesNoProgram;
    }
    return report.checked;
}

/// The name of the module that the first `@import` of `text` names, and the text after it, or
/// null where `text` holds no import.
fn next_import(text: []const u8) ?struct { name: []const u8, rest: []const u8 } {
    const open = std.mem.indexOf(u8, text, import_open) orelse return null;
    const start = open + import_open.len;
    const len = std.mem.indexOfScalar(u8, text[start..], '"') orelse return null;
    return .{ .name = text[start .. start + len], .rest = text[start + len ..] };
}

/// True when `module_readmes` holds the README of the folder of `module`, which is `src/<module>`
/// or `src/<category>/<module>` (decision 6 as amended).
fn has_readme(module: []const u8) bool {
    var buffer: [path_len_max]u8 = undefined;
    const ending = std.fmt.bufPrint(&buffer, "/{s}/README.md", .{module}) catch return false;
    for (module_readmes) |module_readme| {
        if (std.mem.endsWith(u8, module_readme.name, ending)) return true;
    }
    return false;
}

test "every Zig block of each README is an excerpt of the program that builds and runs" {
    var blocks = try expect_excerpts(readme, readme_blocks_min);
    for (module_readmes) |module_readme| blocks += try expect_excerpts(module_readme, module_blocks_min);
    // A loop that read no module's README would pass each of them.
    try std.testing.expect(blocks >= readme_blocks_min + module_readmes.len * module_blocks_min);
}

test "each block of output of each README is lines that a program requires" {
    var outputs = try expect_outputs(readme);
    for (module_readmes) |module_readme| outputs += try expect_outputs(module_readme);
    try std.testing.expect(outputs >= outputs_min);
}

test "the README links the README of each module's folder" {
    for (module_readmes) |module_readme| {
        var buffer: [path_len_max]u8 = undefined;
        const link = try std.fmt.bufPrint(&buffer, "]({s})", .{module_readme.name});
        if (std.mem.indexOf(u8, readme.text, link) == null) {
            std.debug.print("{s} holds no link to {s}\n", .{ readme.name, module_readme.name });
            return error.ReadmeLinksNoModule;
        }
    }
}

test "each module that the module stdx names has a README in its folder" {
    var modules: u32 = 0;
    var lines = std.mem.splitScalar(u8, stdx_root, '\n');
    while (lines.next()) |line| {
        // A comment's example imports no module.
        if (std.mem.startsWith(u8, std.mem.trim(u8, line, " "), comment_open)) continue;
        const import = next_import(line) orelse continue;
        if (std.mem.eql(u8, import.name, zig_standard_library)) continue;
        // The build's options of the root, which hold no module of stdx (decision 87).
        if (std.mem.eql(u8, import.name, root_options)) continue;
        modules += 1;
        if (!has_readme(import.name)) {
            std.debug.print("the folder of {s} holds no README that this check reads\n", .{import.name});
            return error.ModuleHasNoReadme;
        }
    }
    try std.testing.expect(modules >= stdx_modules_min);
}

test "an import's name is read from between its quotes, one import after another" {
    const first = next_import("const a = @import(\"gzip\"); const b = @import(\"std\");").?;
    try std.testing.expectEqualStrings("gzip", first.name);
    try std.testing.expectEqualStrings("std", next_import(first.rest).?.name);
    try std.testing.expect(next_import(next_import(first.rest).?.rest) == null);
    try std.testing.expect(has_readme("gzip"));
    try std.testing.expect(!has_readme("gzi"));
    try std.testing.expect(!has_readme("no_such_module"));
}

test "an excerpt keeps the order of its lines and adds none" {
    const program = "a\nb\nc\nd\n";
    try std.testing.expect(is_excerpt("a\n\nc", program));
    try std.testing.expect(is_excerpt("b\nd", program));
    try std.testing.expect(!is_excerpt("c\na", program));
    try std.testing.expect(!is_excerpt("a\ne", program));
    // A line matches whole: the start of a line is not that line.
    try std.testing.expect(!is_excerpt("a\nx", "a\nxy\n"));
    // Indentation is set aside.
    try std.testing.expect(is_excerpt("  b\nc", "a\n    b\n c\n"));
}

test "a block that is no excerpt, or one with no closing fence, fails the document" {
    const added: Document = .{ .name = "added", .text = "text\n```zig\nconst added = 1;\n```\n" };
    try std.testing.expectEqualStrings("const added = 1;", (try check_document(added, .code)).foreign.?);
    const unclosed: Document = .{ .name = "unclosed", .text = "```zig\nconst std = @import(\"std\");\n" };
    try std.testing.expectError(error.UnclosedBlock, check_document(unclosed, .code));
    const shown: Document = .{ .name = "shown", .text = "```zig\nconst std = @import(\"std\");\n```\n" };
    const report = try check_document(shown, .code);
    try std.testing.expectEqual(@as(u32, 1), report.checked);
    try std.testing.expectEqual(@as(?[]const u8, null), report.foreign);
}

test "a string of a program joins its literals, and decodes Zig's escapes" {
    var expressions: Expressions = .init(
        \\const a = "x\n" ++ "y\x1b[m\u{2502}";
        \\f("b", 'c');
        \\const d =
        \\    \\first
        \\    \\second
        \\;
    );
    try std.testing.expectEqualStrings("x\ny\x1b[m\u{2502}", (try expressions.next()).?);
    try std.testing.expectEqualStrings("b", (try expressions.next()).?);
    try std.testing.expectEqualStrings("first\nsecond", (try expressions.next()).?);
    try std.testing.expectEqual(null, try expressions.next());
}

test "a block of output matches whole lines, with ESC for the byte 0x1B" {
    try std.testing.expect(holds_lines("a\nbc\nd", "bc"));
    try std.testing.expect(holds_lines("a\nbc\nd", "a\nbc"));
    try std.testing.expect(holds_lines("a\nbc\nd", "d"));
    try std.testing.expect(holds_lines("a\nbc\n", "bc"));
    // A part of a line is not that line.
    try std.testing.expect(!holds_lines("a\nbc\nd", "b"));
    try std.testing.expect(!holds_lines("a\nbc\nd", "c\nd"));
    try std.testing.expect(!holds_lines("abc", ""));
    var buffer: [text_len_max]u8 = undefined;
    try std.testing.expectEqualStrings("\x1b[1mx\x1b[m", try shown_bytes("ESC[1mxESC[m", &buffer));
}

test "a block of output that no program requires fails the document" {
    const stale: Document = .{ .name = "stale", .text = "```text\nlevel=info msg=no_such_record\n```\n" };
    try std.testing.expectEqualStrings("level=info msg=no_such_record", (try check_document(stale, .output)).foreign.?);
    const shown: Document = .{ .name = "shown", .text = "```text\nlevel=info prefix=app.http msg=\"listening on port 8080\"\n```\n" };
    const report = try check_document(shown, .output);
    try std.testing.expectEqual(@as(u32, 1), report.checked);
    try std.testing.expectEqual(@as(?[]const u8, null), report.foreign);
}
