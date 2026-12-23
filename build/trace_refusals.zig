//! `zig build trace-refusals-check`: the refusals of decision 100 at compile time. Each fixture in
//! `tools/fixtures/trace/` gives the `trace` module an attribute or a name that the decision refuses.
//! Its compile must fail with the error that names the refusal. A compile that succeeds, or that
//! fails with another error, fails the check. The control, `allowed.zig`, gives an attribute of each
//! type that the decision allows, and must compile.
const std = @import("std");

/// A fixture, and the text that its compile error must hold. Zig matches the end of an error's
/// line, so each message is the whole text after the error's location.
const Refusal = struct {
    fixture: []const u8,
    message: []const u8,
};

const refusals = [_]Refusal{
    .{ .fixture = "wide_integer.zig", .message = "error: decision 100: an attribute cannot be an integer of more than 64 bits: u65" },
    .{ .fixture = "wide_comptime_integer.zig", .message = "error: decision 100: an attribute cannot be an integer of more than 64 bits: limit" },
    .{ .fixture = "wide_float.zig", .message = "error: decision 100: an attribute cannot be a float of more than 64 bits: f128" },
    .{ .fixture = "pointer.zig", .message = "error: decision 100: an attribute cannot be a pointer that is not a string: *const u64" },
    .{ .fixture = "list.zig", .message = "error: decision 100: an attribute cannot be an array that is not a string: [2]u32" },
    .{ .fixture = "tuple.zig", .message = "error: decision 100: an attribute needs a name, which a tuple does not give" },
    .{ .fixture = "not_struct.zig", .message = "error: decision 100: attributes are a struct, not a u64" },
    .{ .fixture = "attribute_name_not_utf8.zig", .message = "error: decision 100: a name that is not UTF-8" },
    .{ .fixture = "value_not_utf8.zig", .message = "error: decision 100: a value that is not UTF-8: path" },
    .{ .fixture = "span_no_name.zig", .message = "error: decision 100: a span needs a name" },
    .{ .fixture = "scope_no_name.zig", .message = "error: decision 100: a scope needs a name" },
    .{ .fixture = "name_not_utf8.zig", .message = "error: decision 100: a name that is not UTF-8" },
};

const fixtures_directory = "tools/fixtures/trace/";

/// Adds the step, and returns it. `trace` is the module of the host's graph.
pub fn add(b: *std.Build, trace: *std.Build.Module) *std.Build.Step {
    const step = b.step("trace-refusals-check", "Require each attribute and name that decision 100 refuses to fail to compile");
    step.dependOn(&fixture_object(b, "allowed.zig", trace).step);
    for (refusals) |refusal| {
        const object = fixture_object(b, refusal.fixture, trace);
        object.expect_errors = .{ .contains = refusal.message };
        step.dependOn(&object.step);
    }
    return step;
}

fn fixture_object(b: *std.Build, fixture: []const u8, trace: *std.Build.Module) *std.Build.Step.Compile {
    return b.addObject(.{
        .name = std.fs.path.stem(fixture),
        .root_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("{s}{s}", .{ fixtures_directory, fixture })),
            .target = b.graph.host,
            .optimize = .Debug,
            .imports = &.{.{ .name = "trace", .module = trace }},
        }),
    });
}
