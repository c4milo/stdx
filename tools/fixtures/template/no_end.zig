//! Check fixture for build/template_refusals.zig: a section with no end. The compile MUST fail (decision 102).
const std = @import("std");
const template = @import("template");

const Page = template.Page("{{#name}}<p></p>", &.{});

export fn fixture(writer: *std.Io.Writer, name: bool) void {
    Page.write(writer, &.{ .name = name }) catch {};
}
