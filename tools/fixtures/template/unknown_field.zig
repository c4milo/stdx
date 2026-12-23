//! Check fixture for build/template_refusals.zig: a field that a field does not have. The compile MUST fail (decision 102).
const std = @import("std");
const template = @import("template");

const Page = template.Page("<p>{{name.city}}</p>", &.{});

export fn fixture(writer: *std.Io.Writer, name: u32) void {
    Page.write(writer, &.{ .name = .{ .street = name } }) catch {};
}
