//! Pages of HTML from template files, compiled into the program (decision 102).
//!
//! `Page` reads the text of a page when the program compiles. `Page.write` is then the code that
//! someone would write by hand: a copy for each run of text, a branch for each section and a loop for
//! each list. It parses nothing, looks nothing up and allocates nothing.
//!
//! The syntax is a subset of Mustache:
//!
//! - `{{name}}` is a value. Its special characters become references, always. `{{a.b}}` is a field of
//!   a field.
//! - `{{#name}}...{{/name}}` is a part for each item of a list, or once for a value that is true or
//!   there, or for a text that is not empty.
//!   Inside it, a name is a field of the item first, and then of what surrounds it.
//! - `{{^name}}...{{/name}}` is the part for an empty list, or for a value that is missing or false.
//! - `{{.}}` is the item itself, `{{>name}}` is another file, and `{{! note }}` is a comment.
//!
//! A value that starts the address of a link is checked too: one such as `javascript:` writes
//! `about:invalid`.
//!
//! A mistake is a compile error: a name that the data does not have, a section with no end, or a
//! value where its references do not hold it, such as a script.
const std = @import("std");
const constants = @import("constants.zig");
const page_context = @import("page_context.zig");
const page_parser = @import("page_parser.zig");
const page_writer = @import("page_writer.zig");
const Writer = std.Io.Writer;

pub const File = page_parser.File;

/// Writes a text of the caller's as HTML text, for a type that writes its own HTML.
pub const write_text = @import("html_text.zig").write;

/// The page of `source`, which can hold each of `files`. A program gives both with `@embedFile`.
pub fn Page(comptime source: []const u8, comptime files: []const File) type {
    const parts = comptime parts_of(source, files);
    return struct {
        /// Writes the page with the fields of `data`, a pointer to a struct. The page goes to `writer`
        /// in order, so a buffer of any size will do, and one that holds the page is the fastest.
        ///
        /// A value is a text, an integer, an enum or an optional of one. A type with a method
        /// `write_html(*const T, *std.Io.Writer) std.Io.Writer.Error!void` writes itself, and nothing
        /// escapes what it writes.
        pub fn write(writer: *Writer, data: anytype) Writer.Error!void {
            try page_writer.write(writer, parts, data);
        }
    };
}

fn parts_of(comptime source: []const u8, comptime files: []const File) []const page_parser.Part {
    @setEvalBranchQuota(constants.compile_branches_max);
    var refusal: page_parser.Refusal = .{};
    const parts = page_parser.parse(source, files, &refusal) catch @compileError("decision 102: " ++ refusal.message);
    return page_context.check(parts, &refusal) catch @compileError("decision 102: " ++ refusal.message);
}

test {
    _ = @import("html_text.zig");
    _ = page_context;
    _ = page_parser;
    _ = @import("page_state.zig");
    _ = @import("url_text.zig");
    _ = page_writer;
    _ = @import("template_test.zig");
}
