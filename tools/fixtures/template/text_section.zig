//! Check fixture for build/template_refusals.zig: a section over a number. The compile MUST fail (decision 102).
const std = @import("std");
const template = @import("template");

const Page = template.Page("{{#name}}<p></p>{{/name}}", &.{});

export fn fixture(writer: *std.Io.Writer, name: u32) void {
    Page.write(writer, &.{ .name = name }) catch {};
}
