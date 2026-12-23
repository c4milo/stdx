//! Check fixture for build/template_refusals.zig: a value of a type with no text. The compile MUST fail (decision 102).
const std = @import("std");
const template = @import("template");

const Page = template.Page("<p>{{name}}</p>", &.{});

export fn fixture(writer: *std.Io.Writer, name: f32) void {
    Page.write(writer, &.{ .name = name }) catch {};
}
