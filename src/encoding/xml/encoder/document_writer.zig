//! Writes a document into one buffer, one call for each token (decision 111).

const std = @import("std");
const assert = std.debug.assert;
const encoder_module = @import("encoder.zig");
const event = @import("../event.zig");
const EncoderMemory = @import("encoder_memory.zig").EncoderMemory;

const Encoder = encoder_module.Encoder;
const Token = encoder_module.Token;

/// An `Encoder` with the buffer of the whole document. After an error the document is of no use.
pub const DocumentWriter = struct {
    pub const Error = encoder_module.Error || error{
        /// The document is longer than the buffer.
        NoSpaceLeft,
    };

    encoder: Encoder,
    output: []u8,
    len: usize = 0,

    /// `Encoder.init` says what `memory` and `options` are.
    pub fn init(output: []u8, memory: EncoderMemory, options: encoder_module.EncoderOptions) DocumentWriter {
        return .{ .encoder = .init(memory, options), .output = output };
    }

    pub inline fn write(self: *DocumentWriter, token: Token) Error!void {
        const progress = try self.encoder.encode(token, self.output[self.len..]);
        self.len += progress.written;
        if (progress.status == .needs_space) return error.NoSpaceLeft;
    }

    pub fn doctype(self: *DocumentWriter, name: []const u8, external_id: event.ExternalId) Error!void {
        return self.write(.{ .doctype = .{ .name = name, .external_id = external_id } });
    }

    /// Starts an element. Its attributes follow, and then its content.
    pub fn start_element(self: *DocumentWriter, name: []const u8) Error!void {
        return self.write(.{ .start_element = name });
    }

    /// Adds an attribute, or a namespace declaration, to the element that has just started.
    pub fn attribute(self: *DocumentWriter, name: []const u8, value: []const u8) Error!void {
        return self.write(.{ .attribute = .{ .name = name, .value = value } });
    }

    pub fn text(self: *DocumentWriter, bytes: []const u8) Error!void {
        return self.write(.{ .text = bytes });
    }

    /// Ends the innermost element that is open.
    pub fn end_element(self: *DocumentWriter) Error!void {
        return self.write(.end_element);
    }

    /// An element that holds a text alone.
    pub fn text_element(self: *DocumentWriter, name: []const u8, bytes: []const u8) Error!void {
        try self.start_element(name);
        try self.text(bytes);
        try self.end_element();
    }

    pub fn comment(self: *DocumentWriter, bytes: []const u8) Error!void {
        return self.write(.{ .comment = bytes });
    }

    pub fn processing_instruction(self: *DocumentWriter, target: []const u8, data: []const u8) Error!void {
        return self.write(.{ .processing_instruction = .{ .target = target, .data = data } });
    }

    /// The document. It halts the program when the root element has not ended, or when a call gave an error.
    pub fn written(self: *const DocumentWriter) []const u8 {
        assert(self.encoder.is_done());
        return self.output[0..self.len];
    }
};
