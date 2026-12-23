//! Check fixture for build/template_refusals.zig: data that is not a pointer to a struct. The compile MUST fail (decision 102).
const std = @import("std");
const template = @import("template");

const Page = template.Page("<p>{{name}}</p>", &.{});

export fn fixture(writer: *std.Io.Writer, name: u32) void {
    Page.write(writer, name) catch {};
}
