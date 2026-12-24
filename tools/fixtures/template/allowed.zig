//! The control of `zig build template-refusals-check`: each fixture is this page with one mistake.
//! The compile must succeed, or the refusals that fail prove nothing.
const std = @import("std");
const template = @import("template");

const Page = template.Page("<p>{{name}}</p>", &.{});

export fn fixture(writer: *std.Io.Writer, name: u32) void {
    Page.write(writer, &.{ .name = name }) catch {};
}
