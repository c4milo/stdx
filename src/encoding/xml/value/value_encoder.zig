//! Writes a Zig value as a document (decision 111).
//!
//! `Encoder` walks the value with the tables of value_type.zig. It keeps an `OpenElement` for each struct and each list
//! that it is inside, so it does not recurse, and can stop after each byte.

const std = @import("std");
const assert = std.debug.assert;
const characters = @import("../characters.zig");
const constants = @import("../constants.zig");
const namespace_rules = @import("../namespace.zig");
const platform = @import("platform");
const refusal = @import("../refusal.zig");
const token_check = @import("../encoder/token_check.zig");
const token_output = @import("../encoder/token_output.zig");
const value_text = @import("value_text.zig");
const value_type = @import("value_type.zig");

const CheckedToken = token_output.CheckedToken;
const Progress = token_output.Progress;
/// Why an encoder refuses a value.
pub const Error = refusal.ValueEncodeError;

pub const ValueEncoderOptions = struct {
    /// The program's one `platform.CpuFeatures.detect()`.
    features: platform.CpuFeatures,
    /// The namespace of the root element, or no bytes for none. An element whose field names no namespace has that of its
    /// parent.
    namespace: []const u8 = "",
    /// A document of XML 1.1 can also hold the control characters that XML 1.0 refuses, except U+0000 (XML 1.1 §2.2). Few
    /// programs read such a document.
    version: characters.Version = .@"1.0",
    /// Whether the document starts with an XML declaration. XML 1.1 requires one (XML 1.1 §2.8).
    xml_declaration: bool = true,
};

/// Writes a `T`: a struct, a string, a boolean, an integer or an enum. `ValueDecoder` reads the document back.
pub fn ValueEncoder(comptime T: type) type {
    if (@typeInfo(T) == .optional) @compileError("decision 111: the root cannot be an optional: " ++ @typeName(T));
    return struct {
        const Self = @This();

        encoder: Encoder,

        /// An encoder of one document, whose root element has the local name `root_name`. The name and the namespace of
        /// `options` must stay until the document is written. Do not move the encoder after this call.
        pub fn init(self: *Self, root_name: []const u8, options: ValueEncoderOptions) void {
            self.encoder.init(root_name, options);
        }

        /// Writes as much of the document as `output` holds. After `needs_space`, call it again with the same value and more
        /// space, until `done`. The value must not move or change before that. After an error the document is of no use,
        /// and each later call gives the same error.
        pub fn encode(self: *Self, value: *const T, output: []u8) Error!Progress {
            if (self.encoder.refused) |reason| return reason;
            return self.encoder.run(value_type.shape_of(T), @ptrCast(value), output) catch |reason| {
                self.encoder.refused = reason;
                return reason;
            };
        }

        /// The name in Zig of the field that the error of `encode` is about. It is null for an error of the root element.
        pub fn failed_field(self: *const Self) ?[]const u8 {
            return self.encoder.failed_field;
        }
    };
}

/// Writes the document of `value` into `output`, and gives it. `ValueEncoder` says what the arguments mean.
pub fn encode_value(comptime T: type, root_name: []const u8, value: *const T, output: []u8, options: ValueEncoderOptions) (Error || error{NoSpaceLeft})![]const u8 {
    var encoder: ValueEncoder(T) = undefined;
    encoder.init(root_name, options);
    const progress = try encoder.encode(value, output);
    return if (progress.status == .done) output[0..progress.written] else error.NoSpaceLeft;
}

/// A struct or a list that the encoder is inside.
const OpenElement = struct {
    /// The name of its element, or null for a list whose items are in the element of the struct.
    name: ?[]const u8,
    /// The default namespace inside the element.
    namespace: []const u8,
    content: union(enum) {
        structure: OpenStruct,
        list: OpenList,
    },
};

const OpenStruct = struct {
    structure: *const value_type.Structure,
    value: [*]const u8,
    /// The next member.
    index: usize = 0,
    /// A bit for each `value_type.Prefix.index` that the tag has declared.
    declared: std.StaticBitSet(constants.value_fields_max) = .initEmpty(),

    /// The declaration of the attribute's prefix, or null when it needs none or the tag has it already.
    inline fn declare(self: *OpenStruct, attribute: *const value_type.Member) ?token_output.Declaration {
        const prefix = attribute.prefix orelse return null;
        if (self.declared.isSet(prefix.index)) return null;
        self.declared.set(prefix.index);
        return prefix.declaration;
    }

    fn source(self: *const OpenStruct, member: *const value_type.Member) *const anyopaque {
        return @ptrCast(self.value + member.offset);
    }
};

const OpenList = struct {
    member: *const value_type.Member,
    next: [*]const u8,
    left: usize,
};

/// `ValueEncoder` for every type.
const Encoder = struct {
    output: token_output.TokenOutput,
    options: ValueEncoderOptions,
    /// Null after the root element started.
    root_name: ?[]const u8,
    open: [constants.value_depth_max]OpenElement,
    open_count: usize,
    integer: value_text.IntegerBuffer,
    failed_field: ?[]const u8,
    refused: ?Error,

    fn init(self: *Encoder, root_name: []const u8, options: ValueEncoderOptions) void {
        assert(options.xml_declaration or options.version == .@"1.0");
        self.output = .init(options.version, options.xml_declaration);
        self.options = options;
        self.root_name = root_name;
        self.open_count = 0;
        self.failed_field = null;
        self.refused = null;
    }

    fn run(self: *Encoder, shape: value_type.Shape, value: *const anyopaque, output: []u8) Error!Progress {
        @setEvalBranchQuota(token_output.write_branch_quota);
        var written: usize = 0;
        if (self.output.is_pending()) {
            const progress = self.output.write_pending(output);
            written = progress.written;
            if (progress.status == .needs_space) return progress;
        }
        if (self.root_name) |name| {
            const token = try self.start_root(name, shape, value);
            const progress = self.output.write(token, output);
            written = progress.written;
            if (progress.status == .needs_space) return progress;
        }
        while (self.open_count > 0) {
            const token = try self.next() orelse continue;
            const progress = self.output.write(token, output[written..]);
            written += progress.written;
            if (progress.status == .needs_space) return .{ .written = written, .status = .needs_space };
        }
        return .{ .written = written, .status = .done };
    }

    fn start_root(self: *Encoder, name: []const u8, shape: value_type.Shape, value: *const anyopaque) Error!CheckedToken {
        self.root_name = null;
        // XML Names §4: the encoder gives the root element no prefix.
        if ((try token_check.qualified_name(name, true)).local_start > 0) return error.InvalidQualifiedName;
        const namespace = self.options.namespace;
        try self.check_text(namespace);
        // XML Names §3: neither reserved namespace can be the default one.
        if (try namespace_rules.check_declaration("", namespace, self.options.version)) unreachable;
        return (try self.start_value(shape, value, name, namespace, "")).?;
    }

    /// The next token of the innermost struct or list, or null when a member has none.
    inline fn next(self: *Encoder) Error!?CheckedToken {
        const open = &self.open[self.open_count - 1];
        return switch (open.content) {
            .structure => |*structure| self.next_member(open, structure),
            .list => |*list| self.next_item(open, list),
        };
    }

    inline fn next_member(self: *Encoder, open: *const OpenElement, structure: *OpenStruct) Error!?CheckedToken {
        const members = structure.structure.members;
        if (structure.index == members.len) return self.end(open);
        const member = &members[structure.index];
        structure.index += 1;
        const source = structure.source(member);
        self.failed_field = member.field_name;
        if (member.kind != .element) return self.start_text(structure, member, source);
        const namespace = member.namespace orelse open.namespace;
        if (member.list) |*list| return self.start_list(open, member, list.find(source), namespace);
        return self.start_value(member.shape, source, member.name, namespace, open.namespace);
    }

    /// An attribute, or the text of the struct's own element. Null when the document leaves it out.
    inline fn start_text(self: *Encoder, structure: *OpenStruct, member: *const value_type.Member, source: *const anyopaque) Error!?CheckedToken {
        const text = try self.load_text(member.shape, source) orelse return null;
        if (member.kind == .attribute) return .{ .attribute = .{ .name = member.attribute_name, .value = text, .declaration = structure.declare(member) } };
        return if (text.len > 0) .{ .text = text } else null;
    }

    /// Opens a list, and gives the start of the element around its items when it has one.
    fn start_list(self: *Encoder, parent: *const OpenElement, member: *const value_type.Member, items: value_type.List.Items, namespace: []const u8) Error!?CheckedToken {
        const list: OpenList = .{ .member = member, .next = items.first, .left = items.count };
        if (member.list.?.item_name == null) {
            try self.push(.{ .name = null, .namespace = parent.namespace, .content = .{ .list = list } });
            return null;
        }
        try self.push(.{ .name = member.name, .namespace = namespace, .content = .{ .list = list } });
        return start_tag(member.name, namespace, parent.namespace);
    }

    inline fn next_item(self: *Encoder, open: *const OpenElement, list: *OpenList) Error!?CheckedToken {
        if (list.left == 0) return self.end(open);
        const member = list.member;
        const source: *const anyopaque = @ptrCast(list.next);
        list.next += member.list.?.item_size;
        list.left -= 1;
        self.failed_field = member.field_name;
        return self.start_value(member.shape, source, member.list.?.item_name orelse member.name, member.namespace orelse open.namespace, open.namespace);
    }

    /// The start of an element that holds a value, or the whole element when the value is a text. Null for an optional
    /// with no value.
    inline fn start_value(self: *Encoder, shape: value_type.Shape, source: *const anyopaque, name: []const u8, namespace: []const u8, parent_namespace: []const u8) Error!?CheckedToken {
        switch (shape) {
            .string, .scalar => {
                const text = try self.load_text(shape, source) orelse return null;
                return .{ .text_element = .{ .name = name, .default_namespace = changed_namespace(namespace, parent_namespace), .text = text } };
            },
            .structure => |structure| {
                const value = structure.find(source) orelse return null;
                try self.push(.{ .name = name, .namespace = namespace, .content = .{ .structure = .{ .structure = structure.members(), .value = value } } });
                return start_tag(name, namespace, parent_namespace);
            },
        }
    }

    /// The text of a string, a boolean, an integer or an enum, or null for an optional with none.
    inline fn load_text(self: *Encoder, shape: value_type.Shape, source: *const anyopaque) Error!?[]const u8 {
        switch (shape) {
            .string => |access| {
                const text = try access.load(source, &self.integer) orelse return null;
                try self.check_text(text);
                return text;
            },
            .scalar => |access| return access.load(source, &self.integer),
            .structure => unreachable,
        }
    }

    inline fn check_text(self: *const Encoder, text: []const u8) Error!void {
        return token_check.text(text, self.options.version, self.options.features);
    }

    inline fn push(self: *Encoder, open: OpenElement) Error!void {
        if (self.open_count == self.open.len) return error.TooDeep;
        self.open[self.open_count] = open;
        self.open_count += 1;
    }

    inline fn end(self: *Encoder, open: *const OpenElement) ?CheckedToken {
        self.open_count -= 1;
        return .{ .end_element = open.name orelse return null };
    }
};

inline fn start_tag(name: []const u8, namespace: []const u8, parent_namespace: []const u8) CheckedToken {
    return .{ .start_element = .{ .name = name, .default_namespace = changed_namespace(namespace, parent_namespace) } };
}

/// The namespace that a tag must declare as the default one, or null when its parent has the same.
inline fn changed_namespace(namespace: []const u8, parent_namespace: []const u8) ?[]const u8 {
    return if (std.mem.eql(u8, namespace, parent_namespace)) null else namespace;
}
