//! `zig build xml-refusals-check`: the refusals of decisions 110 and 111 at compile time. Each fixture in
//! `tools/fixtures/xml/` asks the `xml` module to read or to write a value of a type that a decision refuses.
//! Its compile must fail with the error that names the refusal. A compile that succeeds, or that
//! fails with another error, fails the check. The control, `allowed.zig`, asks for a type with a
//! field of each kind that the decisions allow, and must compile.
const std = @import("std");

/// A fixture, and the text that its compile error must hold. Zig matches the end of an error's
/// line, so each message is the whole text after the error's location.
const Refusal = struct {
    fixture: []const u8,
    message: []const u8,
};

const refusals = [_]Refusal{
    .{ .fixture = "float.zig", .message = "error: decision 110: a value cannot be of the type f32: float.Value.ratio" },
    .{ .fixture = "optional_list.zig", .message = "error: decision 110: a value cannot be of the type ?[]const []const u8: optional_list.Value.names" },
    .{ .fixture = "mutable_list.zig", .message = "error: decision 110: a list must be a []const T, not a []u32: mutable_list.Value.counts" },
    .{ .fixture = "list_of_optionals.zig", .message = "error: decision 110: a list cannot hold optionals: list_of_optionals.Value.counts" },
    .{ .fixture = "tuple.zig", .message = "error: decision 110: a value cannot be a tuple: struct { u8, u8 }" },
    .{ .fixture = "comptime_field.zig", .message = "error: decision 110: a struct cannot have a comptime field: comptime_field.Value.count" },
    .{ .fixture = "items_of_no_list.zig", .message = "error: decision 110: `item_name` is only for a list: items_of_no_list.Value.count" },
    .{ .fixture = "attribute_list.zig", .message = "error: decision 110: an attribute or a text cannot be a list or a struct: attribute_list.Value.ids" },
    .{ .fixture = "text_name.zig", .message = "error: decision 110: a text cannot have a name or a namespace: text_name.Value.note" },
    .{ .fixture = "two_texts.zig", .message = "error: decision 110: a struct cannot have two fields for its text: two_texts.Value" },
    .{ .fixture = "text_and_element.zig", .message = "error: decision 110: a struct with a text cannot have a child element: text_and_element.Value.count" },
    .{ .fixture = "same_name.zig", .message = "error: decision 110: two fields cannot have the same name in one namespace: same_name.Value.second" },
    .{ .fixture = "same_name_other_namespace.zig", .message = "error: decision 110: two fields cannot have the same name in one namespace: same_name_other_namespace.Value.second" },
    .{ .fixture = "small_alignment.zig", .message = "error: decision 110: a field cannot have a smaller alignment than its type: small_alignment.Value.size" },
    .{ .fixture = "packed_struct.zig", .message = "error: decision 110: a value cannot be a packed struct: packed_struct.Value" },
    .{ .fixture = "too_many_fields.zig", .message = "error: decision 110: a struct cannot have more than 128 fields: too_many_fields.Value" },
    .{ .fixture = "wide_integer.zig", .message = "error: decision 111: an integer cannot have more than 128 bits: wide_integer.Value.count" },
    .{ .fixture = "invalid_name.zig", .message = "error: decision 111: `a:count` is not a valid local name: invalid_name.Value.count" },
    .{ .fixture = "invalid_item_name.zig", .message = "error: decision 111: `1st` is not a valid local name: invalid_item_name.Value.counts" },
    .{ .fixture = "reserved_namespace.zig", .message = "error: decision 111: the namespace is reserved: reserved_namespace.Value.count" },
    .{ .fixture = "invalid_character.zig", .message = "error: decision 111: a namespace or the name of an enum's tag has a character that XML 1.0 does not allow: invalid_character.Value.size" },
    .{ .fixture = "space_in_tag.zig", .message = "error: decision 111: the name of an enum's tag has white space at an end, which the decoder ignores: space_in_tag.Value.size" },
    .{ .fixture = "namespace_attribute.zig", .message = "error: decision 111: the attribute `xmlns` declares a namespace, which is an option of the encoder: namespace_attribute.Value.xmlns" },
    .{ .fixture = "optional_root.zig", .message = "error: decision 111: the root cannot be an optional: ?u32" },
};

const fixtures_directory = "tools/fixtures/xml/";

/// Adds the step, and returns it. `xml` is the module of the host's graph.
pub fn add(b: *std.Build, xml: *std.Build.Module) *std.Build.Step {
    const step = b.step("xml-refusals-check", "Require each type that decisions 110 and 111 refuse to fail to compile");
    step.dependOn(&fixture_object(b, "allowed.zig", xml).step);
    for (refusals) |refusal| {
        const object = fixture_object(b, refusal.fixture, xml);
        object.expect_errors = .{ .contains = refusal.message };
        step.dependOn(&object.step);
    }
    return step;
}

fn fixture_object(b: *std.Build, fixture: []const u8, xml: *std.Build.Module) *std.Build.Step.Compile {
    return b.addObject(.{
        .name = std.fs.path.stem(fixture),
        .root_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("{s}{s}", .{ fixtures_directory, fixture })),
            .target = b.graph.host,
            .optimize = .Debug,
            .imports = &.{.{ .name = "xml", .module = xml }},
        }),
    });
}
