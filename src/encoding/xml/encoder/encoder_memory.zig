//! The memory that an encoder works in. The caller owns it.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const event = @import("../event.zig");
const memory_module = @import("../memory.zig");

const Element = memory_module.Element;
const Namespace = memory_module.Namespace;

/// How large the elements of a document may be. A token that passes a limit gives the error that names it.
pub const EncoderLimits = struct {
    /// The elements that may be open at once.
    depth: usize = constants.depth_default,
    /// The attributes of one tag, with its namespace declarations.
    attributes: usize = constants.attributes_default,
    /// The namespace declarations that may be in scope at once.
    namespaces: usize = constants.namespaces_default,
    /// The bytes of the names of the open elements, and of the prefixes and the namespaces that they declare. The names of
    /// the attributes of one tag count too.
    names_len: usize = constants.names_len_default,
};

/// The parts of an `EncoderStorage`, as slices. They must not move while the encoder is in use.
pub const EncoderMemory = struct {
    elements: []Element,
    /// The names of the attributes of the open tag.
    attributes: []event.Name,
    namespaces: []Namespace,
    names: []u8,
};

/// Memory for the limits `limits`.
pub fn EncoderStorage(comptime limits: EncoderLimits) type {
    comptime assert(limits.depth > 0);
    return struct {
        elements: [limits.depth]Element,
        attributes: [limits.attributes]event.Name,
        namespaces: [limits.namespaces]Namespace,
        names: [limits.names_len]u8,

        /// The memory as slices. The storage must not move while an encoder uses it.
        pub fn memory(self: *@This()) EncoderMemory {
            return .{ .elements = &self.elements, .attributes = &self.attributes, .namespaces = &self.namespaces, .names = &self.names };
        }
    };
}
