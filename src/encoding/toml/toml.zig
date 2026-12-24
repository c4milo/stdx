//! toml: TOML 1.1.0 documents, as a tree of values, with no heap and no I/O (decision 105).
//!
//! - `Parser` reads a whole document into memory that the caller owns, and `Storage` is that memory
//!   for documents of up to a length.
//! - `Document` is the result: its `root` table, whose `get` finds a member by its key.
//! - `Parser.failure` gives the line and the column of a refusal, and `explain` its words.

pub const constants = @import("constants.zig");

const node = @import("node.zig");
pub const Kind = node.Kind;
pub const Memory = node.Memory;
pub const Node = node.Node;
pub const Slot = node.Slot;
pub const Storage = node.Storage;
pub const node_count_max = node.node_count_max;
pub const slot_count_max = node.slot_count_max;

const refusal = @import("refusal.zig");
pub const Error = refusal.Error;
pub const Position = refusal.Position;
pub const explain = refusal.explain;

pub const Parser = @import("parser.zig").Parser;

const document = @import("document.zig");
pub const Document = document.Document;
pub const Value = document.Value;
pub const Table = document.Table;
pub const Member = document.Member;
pub const Members = document.Members;
pub const Array = document.Array;
pub const Elements = document.Elements;

const date_time = @import("date_time.zig");
pub const Date = date_time.Date;
pub const Time = date_time.Time;
pub const DateTime = date_time.DateTime;
pub const OffsetDateTime = date_time.OffsetDateTime;

test {
    _ = constants;
    _ = @import("scan.zig");
    _ = @import("key_index.zig");
    _ = @import("number.zig");
    _ = date_time;
    _ = @import("fast_scalar.zig");
    _ = refusal;
    _ = @import("parser_test.zig");
    _ = @import("parser_refusal_test.zig");
    _ = @import("toml_properties_test.zig");
}
