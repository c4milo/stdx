//! `zig build log-refusals-check`: the refusals of decisions 91, 92 and 94 at compile time. Each
//! fixture in `tools/fixtures/log/` passes the `log` module a field name, a field value, a message,
//! a mask or a style that a decision refuses. Its compile must fail with the error that names the refusal.
//! A compile that succeeds, or that fails with another error, fails the check.
//!
//! The fixtures compile against the host's graph, which has no `crypto`. So `.keyed_hash` is one of
//! the refusals there, as it is for a dependent that does not pass `.crypto = true`. The refusals
//! of `crypto_refusals` compile against the build's graph with `crypto`, when the build has it.
//!
//! The control, `allowed.zig`, passes a field of each type that the decision allows, and must
//! compile. Without it, a fixture that failed for another cause, such as a wrong import, could
//! read as a refusal: the expected text keeps that from a refusal, and the control keeps it from
//! the fixtures' shape.
const std = @import("std");

/// A fixture, and the text that its compile error must hold.
const Refusal = struct {
    fixture: []const u8,
    message: []const u8,
};

/// Each refusal of decision 91, **Field values** and **The formats**, with the names that decision
/// 94 reserves, each refusal of decision 92, **Which fields**, and each refusal of decision 94's
/// styles. Zig matches the end of an error's line, so each message is the whole text after the
/// error's location.
pub const refusals = [_]Refusal{
    .{ .fixture = "float.zig", .message = "error: decision 91: a float, which needs an algorithm no RFC gives: f64" },
    .{ .fixture = "float_level_off.zig", .message = "error: decision 91: a float, which needs an algorithm no RFC gives: f64" },
    .{ .fixture = "pointer.zig", .message = "error: decision 91: a pointer, whose value would reach the record: *const u32" },
    .{ .fixture = "struct_value.zig", .message = "error: decision 91: a field value of this type: struct_value.Point" },
    .{ .fixture = "union_value.zig", .message = "error: decision 91: a field value of this type: union_value.Either" },
    .{ .fixture = "wide_integer.zig", .message = "error: decision 91: an integer of more than 64 bits: u65" },
    .{ .fixture = "wide_comptime_integer.zig", .message = "error: decision 91: an integer of more than 64 bits: 18446744073709551616" },
    .{ .fixture = "name_outside_grammar.zig", .message = "error: decision 91: a field name outside the grammar: \"a b\"" },
    .{ .fixture = "reserved_name.zig", .message = "error: decision 91: a field name that a record writes itself: msg" },
    .{ .fixture = "reserved_caller.zig", .message = "error: decision 91: a field name that a record writes itself: caller" },
    .{ .fixture = "tuple.zig", .message = "error: decision 91: a field needs a name, which a tuple does not give" },
    .{ .fixture = "fields_not_struct.zig", .message = "error: decision 91: fields are a struct, not a u8" },
    .{ .fixture = "message_control.zig", .message = "error: decision 91: a message holds a control character" },
    .{ .fixture = "message_not_utf8.zig", .message = "error: decision 91: a message must be UTF-8" },
    .{ .fixture = "mask_outside_grammar.zig", .message = "error: decision 92: a masked name outside the grammar: \"e mail\"" },
    .{ .fixture = "mask_reserved_name.zig", .message = "error: decision 92: a masked name that a record writes itself: msg" },
    .{ .fixture = "mask_twice.zig", .message = "error: decision 92: a name that the masks hold twice: email" },
    .{ .fixture = "keyed_hash_without_crypto.zig", .message = "error: decision 92: .keyed_hash needs stdx.crypto: pass .crypto = true to stdx's dependency" },
    .{ .fixture = "style/style_color.zig", .message = "error: decision 94: a color outside 63, 86, 192 and 204: 100" },
    .{ .fixture = "style/style_name_color.zig", .message = "error: decision 94: a color outside 63, 86, 192 and 204: 1" },
    .{ .fixture = "style/style_outside_grammar.zig", .message = "error: decision 94: a styled name outside the grammar: \"a b\"" },
    .{ .fixture = "style/style_reserved_name.zig", .message = "error: decision 94: a styled name that a record writes itself: level" },
    .{ .fixture = "style/style_twice.zig", .message = "error: decision 94: a name that the styles hold twice: status" },
    .{ .fixture = "list_items.zig", .message = "error: decision 91: an array whose items are not strings: [2]u32" },
};

/// Each refusal that needs a graph with `crypto`, whose `.keyed_hash` compiles.
pub const crypto_refusals = [_]Refusal{
    .{ .fixture = "keyed_hash_list.zig", .message = "error: decision 92: a .keyed_hash mask on a list: []const []const u8" },
};

const fixtures_directory = "tools/fixtures/log/";

/// Adds the step, and returns it. `log` and `json` are the modules of the host's graph, and
/// `crypto_log` is `log` of the build's graph with `crypto`, or null for a build without it.
pub fn add(b: *std.Build, log: *std.Build.Module, json: *std.Build.Module, crypto_log: ?*std.Build.Module) *std.Build.Step {
    const step = b.step("log-refusals-check", "Require each field, message, mask and style that decisions 91, 92 and 94 refuse to fail to compile");
    const control = fixture_object(b, "allowed.zig", log, json);
    step.dependOn(&control.step);
    for (refusals) |refusal| {
        const object = fixture_object(b, refusal.fixture, log, json);
        object.expect_errors = .{ .contains = refusal.message };
        step.dependOn(&object.step);
    }
    const with_crypto = crypto_log orelse return step;
    for (crypto_refusals) |refusal| {
        const object = fixture_object(b, refusal.fixture, with_crypto, json);
        object.expect_errors = .{ .contains = refusal.message };
        step.dependOn(&object.step);
    }
    return step;
}

/// The object of `fixture`, for the target of `log`.
fn fixture_object(b: *std.Build, fixture: []const u8, log: *std.Build.Module, json: *std.Build.Module) *std.Build.Step.Compile {
    return b.addObject(.{
        .name = std.fs.path.stem(fixture),
        .root_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("{s}{s}", .{ fixtures_directory, fixture })),
            .target = log.resolved_target orelse b.graph.host,
            .optimize = .Debug,
            .imports = &.{
                .{ .name = "log", .module = log },
                .{ .name = "json", .module = json },
            },
        }),
    });
}
