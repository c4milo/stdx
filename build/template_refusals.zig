//! `zig build template-refusals-check`: the refusals of decision 102 that need the caller's data. Each
//! fixture in `tools/fixtures/template/` gives a page of the `template` module data that the decision
//! refuses. Its compile must fail with the error that names the refusal. The control, `allowed.zig`,
//! must compile. The unit tests of `page_parser.zig` and `page_context.zig` hold the other messages,
//! and `script_value.zig` shows that such a message becomes a compile error.
const std = @import("std");

/// A fixture, and the text that its compile error must hold. Zig matches the end of an error's
/// line, so each message is the whole text after the error's location.
const Refusal = struct {
    fixture: []const u8,
    message: []const u8,
};

const refusals = [_]Refusal{
    .{ .fixture = "unknown_name.zig", .message = "error: decision 102: the page names a value that its data does not have: nmae" },
    .{ .fixture = "unknown_field.zig", .message = "error: decision 102: the page names a value that its data does not have: city" },
    .{ .fixture = "float_value.zig", .message = "error: decision 102: a value needs a text, an integer, an enum or a type with `write_html`: name is a f32" },
    .{ .fixture = "text_section.zig", .message = "error: decision 102: a section needs a bool, an optional, a text or a list: name is a u32" },
    .{ .fixture = "data_not_pointer.zig", .message = "error: decision 102: the data of a page is a pointer to a struct, not a u32" },
    .{ .fixture = "no_end.zig", .message = "error: decision 102: the section name has no {{/name}}" },
    .{ .fixture = "script_value.zig", .message = "error: decision 102: the value name is inside the element script" },
};

const fixtures_directory = "tools/fixtures/template/";

/// Adds the step, and returns it. `template` is the module of the host's graph.
pub fn add(b: *std.Build, template: *std.Build.Module) *std.Build.Step {
    const step = b.step("template-refusals-check", "Require each page and its data that decision 102 refuses to fail to compile");
    step.dependOn(&fixture_object(b, "allowed.zig", template).step);
    for (refusals) |refusal| {
        const object = fixture_object(b, refusal.fixture, template);
        object.expect_errors = .{ .contains = refusal.message };
        step.dependOn(&object.step);
    }
    return step;
}

fn fixture_object(b: *std.Build, fixture: []const u8, template: *std.Build.Module) *std.Build.Step.Compile {
    return b.addObject(.{
        .name = std.fs.path.stem(fixture),
        .root_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("{s}{s}", .{ fixtures_directory, fixture })),
            .target = b.graph.host,
            .optimize = .Debug,
            .imports = &.{.{ .name = "template", .module = template }},
        }),
    });
}
