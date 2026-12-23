//! Check fixture for build/template_refusals.zig: a value in a script. The compile MUST fail (decision 102).
const std = @import("std");
const template = @import("template");

const Page = template.Page("<script>{{name}}</script>", &.{});

export fn fixture(writer: *std.Io.Writer, name: u32) void {
    Page.write(writer, &.{ .name = name }) catch {};
}
