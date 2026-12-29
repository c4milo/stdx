//! Writes a document from its tokens (decision 111).
//!
//! `Encoder` checks each token before it writes a byte of it, and token_output.zig writes it. The checks of a tag that need
//! all of its attributes come with the token after them.

const std = @import("std");
const assert = std.debug.assert;
const characters = @import("../characters.zig");
const encoder_memory = @import("encoder_memory.zig");
const event = @import("../event.zig");
const namespace_rules = @import("../namespace.zig");
const platform = @import("platform");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const token_check = @import("token_check.zig");
const token_output = @import("token_output.zig");

const CheckedToken = token_output.CheckedToken;
const EncoderMemory = encoder_memory.EncoderMemory;
const TokenOutput = token_output.TokenOutput;
pub const Error = refusal.EncodeError;
pub const Progress = token_output.Progress;

/// A part of a document.
pub const Token = union(enum) {
    /// The document type declaration, before the root element. It has no declarations inside it.
    doctype: event.Doctype,
    /// The start of an element, with its qualified name. Its attributes follow.
    start_element: []const u8,
    /// An attribute of the element that has just started. A namespace declaration is an attribute too.
    attribute: struct {
        /// The qualified name.
        name: []const u8,
        value: []const u8,
    },
    /// Some text of the innermost element that is open. A text can come in several tokens, each of whole characters.
    text: []const u8,
    /// The end of the innermost element that is open.
    end_element,
    comment: []const u8,
    processing_instruction: event.ProcessingInstruction,
};

pub const EncoderOptions = struct {
    /// The program's one `platform.CpuFeatures.detect()`.
    features: platform.CpuFeatures,
    /// A document of XML 1.1 can also hold the control characters that XML 1.0 refuses, except U+0000 (XML 1.1 §2.2). Few
    /// programs read such a document.
    version: characters.Version = .@"1.0",
    /// Whether the document starts with an XML declaration. XML 1.1 requires one (XML 1.1 §2.8).
    xml_declaration: bool = true,
    /// Whether the encoder applies the rules of namespaces: each prefix has a declaration, and a name has one colon at
    /// most (XML Names).
    namespaces: bool = true,
};

pub const Encoder = struct {
    memory: EncoderMemory,
    options: EncoderOptions,
    output: TokenOutput,
    stage: Stage = .prolog,
    element_count: usize = 0,
    namespace_count: usize = 0,
    /// The bytes in use at the start of `memory.names`: what stays as long as its element is open.
    names_len: usize = 0,
    /// The attributes of the open tag.
    tag: Tag = .{},
    refused: ?Error = null,

    const Stage = enum { prolog, after_doctype, root, after_root };

    const Tag = struct {
        attribute_count: usize = 0,
        /// The bytes in use at the end of `memory.names`: the names of the attributes, which the next tag writes over.
        names_len: usize = 0,
        /// One bit for each value of `namespace_rules.name_hash_bit`.
        seen_names: u64 = 0,
        has_prefix: bool = false,
    };

    /// An encoder of one document. `memory` must stay, and no other encoder may use it at the same time.
    pub fn init(memory: EncoderMemory, options: EncoderOptions) Encoder {
        assert(options.xml_declaration or options.version == .@"1.0");
        return .{ .memory = memory, .options = options, .output = .init(options.version, options.xml_declaration) };
    }

    /// Writes as much of `token` as `output` holds. After `needs_space`, call it again with the same token, whose bytes
    /// must not change, until `done`. The prefixes of a tag are checked at the token after the tag, since a declaration
    /// can follow the name that uses it. After an error the document is of no use, and each later call gives the same
    /// error. A token in a place where XML allows none is an error of the program, and halts it. An example is a text
    /// outside the root element.
    pub inline fn encode(self: *Encoder, token: Token, output: []u8) Error!Progress {
        if (self.output.is_pending()) return self.output.write_pending(output);
        if (self.refused) |reason| return reason;
        return switch (token) {
            inline else => |part, kind| self.start(kind, part, output),
        };
    }

    /// Checks a token, and writes its start. Each kind has a function of its own, which holds no code of another kind.
    fn start(self: *Encoder, comptime kind: std.meta.Tag(Token), part: @FieldType(Token, @tagName(kind)), output: []u8) Error!Progress {
        @setEvalBranchQuota(token_output.write_branch_quota);
        const checked = self.check(@unionInit(Token, @tagName(kind), part)) catch |reason| {
            self.refused = reason;
            return reason;
        } orelse return .{ .written = 0, .status = .done };
        return self.output.write(checked, output);
    }

    /// Whether the document is whole: its root element has ended, and each byte is written.
    pub fn is_done(self: *const Encoder) bool {
        return self.stage == .after_root and !self.output.is_pending() and self.refused == null;
    }

    /// Null for a text with no bytes, which changes nothing: an element with no other text stays `<a/>`, and another
    /// attribute can follow.
    inline fn check(self: *Encoder, token: Token) Error!?CheckedToken {
        if (token == .text and token.text.len == 0) {
            assert(self.stage == .root);
            return null;
        }
        if (token != .attribute and self.output.is_tag_open and self.tag.has_prefix) try self.resolve_prefixes();
        const features = self.options.features;
        const version = self.options.version;
        switch (token) {
            .attribute => |attribute| return try self.check_attribute(attribute.name, attribute.value),
            .start_element => |name| return try self.start_element(name),
            .text => |text| {
                assert(self.stage == .root);
                try token_check.text(text, version, features);
                return .{ .text = text };
            },
            .end_element => return .{ .end_element = self.end_element() },
            .comment => |text| {
                try token_check.comment(text, version, features);
                return .{ .comment = text };
            },
            .processing_instruction => |instruction| {
                try token_check.instruction(instruction, self.options.namespaces, version, features);
                return .{ .processing_instruction = instruction };
            },
            .doctype => |doctype| {
                assert(self.stage == .prolog);
                try token_check.doctype(doctype, self.options.namespaces, version, features);
                self.stage = .after_doctype;
                return .{ .doctype = doctype };
            },
        }
    }

    inline fn start_element(self: *Encoder, qualified: []const u8) Error!CheckedToken {
        // A document has one root element.
        assert(self.stage != .after_root);
        self.stage = .root;
        const name = try token_check.qualified_name(qualified, self.options.namespaces);
        // XML Names §3: no element has the prefix `xmlns`.
        if (name.local_start > 0 and std.mem.eql(u8, name.prefix(), namespace_rules.xmlns)) return error.InvalidNamespace;
        if (self.element_count == self.memory.elements.len) return error.TooDeep;
        self.tag = .{ .has_prefix = name.local_start > 0 };
        const element = &self.memory.elements[self.element_count];
        element.namespace_count = self.namespace_count;
        element.names_len = self.names_len;
        element.name = .{ .qualified = try self.keep(qualified), .local_start = name.local_start };
        self.element_count += 1;
        return .{ .start_element = .{ .name = element.name.qualified } };
    }

    /// Ends the innermost element, and gives its name. The name stays until the next token.
    inline fn end_element(self: *Encoder) []const u8 {
        assert(self.element_count > 0);
        self.element_count -= 1;
        const element = &self.memory.elements[self.element_count];
        self.names_len = element.names_len;
        self.namespace_count = element.namespace_count;
        if (self.element_count == 0) self.stage = .after_root;
        return element.name.qualified;
    }

    inline fn check_attribute(self: *Encoder, qualified: []const u8, value: []const u8) Error!CheckedToken {
        // An attribute follows its element's start or another attribute.
        assert(self.output.is_tag_open);
        const name = try token_check.qualified_name(qualified, self.options.namespaces);
        try token_check.text(value, self.options.version, self.options.features);
        const attributes = self.memory.attributes;
        const bit = namespace_rules.name_hash_bit(qualified);
        if (self.tag.seen_names & bit != 0) {
            for (attributes[0..self.tag.attribute_count]) |other| {
                // XML §3.1, Unique Att Spec.
                if (scan.eql(other.qualified, qualified)) return error.DuplicateAttribute;
            }
        }
        if (self.tag.attribute_count == attributes.len) return error.TooManyAttributes;
        const kept: event.Name = .{ .qualified = try self.keep_in_tag(qualified), .local_start = name.local_start };
        attributes[self.tag.attribute_count] = kept;
        self.tag.attribute_count += 1;
        self.tag.seen_names |= bit;
        if (self.options.namespaces) {
            if (namespace_rules.is_declaration(kept)) try self.declare(kept, value) else if (kept.local_start > 0) self.tag.has_prefix = true;
        }
        return .{ .attribute = .{ .name = qualified, .value = value } };
    }

    fn declare(self: *Encoder, name: event.Name, namespace: []const u8) Error!void {
        const prefix = if (name.local_start > 0) name.local() else "";
        if (try namespace_rules.check_declaration(prefix, namespace, self.options.version)) return;
        if (self.namespace_count == self.memory.namespaces.len) return error.TooManyNamespaces;
        self.memory.namespaces[self.namespace_count] = .{ .prefix = try self.keep(prefix), .name = try self.keep(namespace) };
        self.namespace_count += 1;
    }

    /// Checks the prefixes of the open tag, whose declarations can stand after them.
    fn resolve_prefixes(self: *Encoder) Error!void {
        const scope = self.memory.namespaces[0..self.namespace_count];
        const element = &self.memory.elements[self.element_count - 1].name;
        // XML Names §5, Prefix Declared.
        if (element.local_start > 0 and namespace_rules.find(scope, element.prefix()) == null) return error.UndeclaredPrefix;
        const attributes = self.memory.attributes[0..self.tag.attribute_count];
        var seen_names: u64 = 0;
        for (attributes, 0..) |*attribute, index| {
            if (attribute.local_start == 0 or namespace_rules.is_declaration(attribute.*)) continue;
            // XML Names §5, Prefix Declared.
            attribute.namespace = namespace_rules.find(scope, attribute.prefix()) orelse return error.UndeclaredPrefix;
            const bit = namespace_rules.name_hash_bit(attribute.local());
            defer seen_names |= bit;
            if (seen_names & bit == 0) continue;
            for (attributes[0..index]) |other| {
                // XML Names §6.3, Attributes Unique.
                if (other.namespace.len > 0 and other.is(attribute.namespace, attribute.local())) return error.DuplicateAttribute;
            }
        }
    }

    /// Copies `bytes` to where they stay as long as the element is open.
    inline fn keep(self: *Encoder, bytes: []const u8) Error![]const u8 {
        const free = self.free_names();
        if (free.len < bytes.len) return error.NamesTooLong;
        scan.copy(free[0..bytes.len], bytes);
        self.names_len += bytes.len;
        return free[0..bytes.len];
    }

    /// Copies `bytes` to where they stay until the next tag.
    inline fn keep_in_tag(self: *Encoder, bytes: []const u8) Error![]const u8 {
        const free = self.free_names();
        if (free.len < bytes.len) return error.NamesTooLong;
        const kept = free[free.len - bytes.len ..];
        scan.copy(kept, bytes);
        self.tag.names_len += bytes.len;
        return kept;
    }

    inline fn free_names(self: *Encoder) []u8 {
        return self.memory.names[self.names_len .. self.memory.names.len - self.tag.names_len];
    }
};
