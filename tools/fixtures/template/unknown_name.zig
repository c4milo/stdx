//! Check fixture for build/template_refusals.zig: a name that the data does not have. The compile MUST fail (decision 102).
const std = @import("std");
const template = @import("template");

const Page = template.Page("<p>{{nmae}}</p>", &.{});

export fn fixture(writer: *std.Io.Writer, name: u32) void {
    Page.write(writer, &.{ .name = name }) catch {};
}
