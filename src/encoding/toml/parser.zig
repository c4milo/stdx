//! The parser: one pass over a whole document, which writes a node for each value (decision 105).
//!
//! This file holds the parser's state, the lines of a document, and the rules of which key may add
//! what to which table. parser_value.zig reads values, and parser_string.zig strings and keys.

const std = @import("std");
const assert = std.debug.assert;
const platform = @import("platform");
const utf8 = @import("utf8");
const constants = @import("constants.zig");
const document_file = @import("document.zig");
const key_index = @import("key_index.zig");
const node_file = @import("node.zig");
const parser_string = @import("parser_string.zig");
const parser_value = @import("parser_value.zig");
const refusal = @import("refusal.zig");
const scan = @import("scan.zig");
const KeyIndex = key_index.KeyIndex;
const Node = node_file.Node;
const Sources = key_index.Sources;
const Key = parser_string.Key;
const narrow = node_file.narrow;

pub const Error = refusal.Error;
pub const Position = refusal.Position;

/// The table that the last header opened, whose keys most lines add to.
const Open = struct {
    table: u32 = 0,
    /// The hashes of its members, while it has at most `constants.listed_max`, so one comparison
    /// tells whether a key may be there already. The rest are zeros.
    tags: Tags = @splat(0),
};

const Tags = @Vector(constants.listed_max, u32);
const lane_numbers = std.simd.iota(u32, constants.listed_max);

pub const Parser = struct {
    memory: node_file.Memory,
    features: platform.CpuFeatures,
    seed: u64,
    source: []const u8 = "",
    node_count: u32 = 0,
    text_len: u32 = 0,
    index: KeyIndex = undefined,
    open: Open = undefined,
    failed_at: usize = 0,

    pub const Options = struct {
        /// What the CPU offers, from `platform.CpuFeatures.detect`, which a program calls once.
        features: platform.CpuFeatures,
        /// A number that the author of a document can't know, such as one that the program drew when
        /// it started. It keeps an author from choosing keys that make the parser slow. A program
        /// that reads only its own files may pass any number. It never changes the result.
        seed: u64,
    };

    /// A parser that works in `memory`, which holds the document that `parse` returns.
    pub fn init(memory: node_file.Memory, options: Options) Parser {
        assert(memory.nodes.len > 0);
        assert(memory.slots.len >= constants.slot_count_min);
        return .{ .memory = memory, .features = options.features, .seed = options.seed };
    }

    /// Reads a whole document. The result points into `source` and into the parser's memory, so both
    /// must outlive it, and the next `parse` ends it.
    pub fn parse(self: *Parser, source: []const u8) Error!document_file.Document {
        self.source = source;
        self.node_count = 1;
        self.text_len = 0;
        self.failed_at = 0;
        if (source.len > constants.document_len_max) return error.NoSpaceLeft;
        // TOML §Preliminaries: a document is UTF-8.
        if (!utf8.is_valid(source, self.features)) return self.refuse_utf8();
        self.index = .{ .seed = self.seed };
        self.memory.nodes[0] = .{
            .payload = .{ .children = .{ .first = 0, .last = 0 } },
            .key = .{ .start = 0, .len = 0 },
            .parent = 0,
            .next = 0,
            .at = 0,
            .kind = .table,
            .marks = .{ .origin = .header },
        };
        try self.lines();
        return .{
            .sources = self.sources(),
            .nodes = self.memory.nodes[0..self.node_count],
            .index = self.index,
        };
    }

    /// Where the last `parse` refused its document.
    pub fn failure(self: *const Parser) Position {
        return .of(self.source, self.failed_at);
    }

    pub inline fn sources(self: *const Parser) Sources {
        return .{ .document = self.source, .text = self.memory.text[0..self.text_len] };
    }

    /// Remembers where the document breaks a rule, and returns the rule's error.
    pub noinline fn refuse(self: *Parser, at: usize, reason: Error) Error {
        @branchHint(.cold);
        self.failed_at = at;
        return reason;
    }

    noinline fn refuse_node(self: *Parser, at: usize) Error {
        @branchHint(.cold);
        if (self.memory.nodes.len < node_file.node_count_max(self.source.len)) return self.refuse(at, error.NoSpaceLeft);
        // Only an array with no closing bracket takes a node for one byte. The rest of the document is
        // too short to close them all (TOML §Array).
        return self.refuse(self.source.len, error.UnterminatedArray);
    }

    fn refuse_utf8(self: *Parser) Error {
        var at: usize = 0;
        while (at < self.source.len) at += utf8.character_len(self.source[at..]) orelse break;
        return self.refuse(at, error.InvalidUtf8);
    }

    /// The expressions of a document, one for each line (TOML §Preliminaries).
    fn lines(self: *Parser) Error!void {
        const source = self.source;
        self.open = .{};
        // A byte order mark may start the document (TOML §Preliminaries).
        var at: usize = if (std.mem.startsWith(u8, source, constants.byte_order_mark)) constants.byte_order_mark.len else 0;
        while (at < source.len) {
            switch (source[at]) {
                '\n' => at += 1,
                ' ', '\t' => at = scan.space_end(source, at),
                '\r', '#' => at = try self.line_end(at),
                '[' => {
                    const header = try self.read_header(at);
                    self.open_table(header.table);
                    at = try self.line_end(header.end);
                },
                else => at = try self.line_end(try self.key_value(at)),
            }
        }
        assert(at == source.len);
    }

    /// Passes the end of a line: spaces, a comment and a newline.
    pub inline fn line_end(self: *Parser, at: usize) Error!usize {
        const source = self.source;
        const byte = scan.byte_at(source, at);
        if (byte == '\n') return at + 1;
        // A comment most often stands one space after a value, or starts its line.
        const comment = at + @intFromBool(byte == ' ');
        if (scan.byte_at(source, comment) != '#') return self.line_end_rest(at);
        const end = scan.comment_end(source, comment + 1);
        if (scan.byte_at(source, end) == '\n') return end + 1;
        return self.comment_line_end(comment);
    }

    fn line_end_rest(self: *Parser, start: usize) Error!usize {
        const at = scan.space_end(self.source, start);
        if (at == self.source.len) return at;
        switch (self.source[at]) {
            '\n' => return at + 1,
            '\r' => return self.carriage_return_end(at),
            '#' => return self.comment_line_end(at),
            else => {},
        }
        // TOML §Key/Value Pair, §Table: a newline must follow a value and a header.
        return self.refuse(at, error.TextAfterValue);
    }

    /// Passes a carriage return, which stands only before a line feed (TOML §Preliminaries).
    pub fn carriage_return_end(self: *Parser, at: usize) Error!usize {
        assert(self.source[at] == '\r');
        if (scan.byte_at(self.source, at + 1) != '\n') return self.refuse(at, error.InvalidControlCharacter);
        return at + "\r\n".len;
    }

    /// Passes a comment and its newline (TOML §Comment).
    pub fn comment_line_end(self: *Parser, start: usize) Error!usize {
        assert(self.source[start] == '#');
        const at = scan.comment_end(self.source, start + 1);
        if (at == self.source.len) return at;
        if (self.source[at] == '\n') return at + 1;
        if (self.source[at] == '\r') return self.carriage_return_end(at);
        return self.refuse(at, error.InvalidControlCharacter);
    }

    inline fn key_value(self: *Parser, start: usize) Error!usize {
        const member = try self.add_member_at(self.open.table, start);
        return parser_value.read(self, member.node, member.value_at);
    }

    /// A member of a table that has no value yet, and where its value starts.
    pub const Member = struct { node: u32, value_at: usize };

    /// Reads a key and its equals sign, and adds the member that they name.
    pub inline fn add_member_at(self: *Parser, holder: u32, start: usize) Error!Member {
        const source = self.source;
        const reach = constants.block_len + word_len;
        // Most members of most documents: a short bare key, with one space on each side of the equals
        // sign. One check of the length covers each read, and no read waits for the one before it.
        if (source.len >= reach and start <= source.len - reach) {
            const block = scan.load(source, start);
            const len = scan.bare_len(block);
            if (len == constants.block_len or block[0] == '"') return self.add_part_member_at(holder, start, len);
            const word = std.mem.readInt(u32, source[start + len ..][0..word_len], .little);
            const is_usual = word & equals_mask == equals_word and word >> @ctz(~equals_mask) > ' ';
            if (is_usual and len != 0) {
                const node = try self.add_new_member(holder, .of_block(self.seed, block, start, len));
                return .{ .node = node, .value_at = start + len + equals.len };
            }
        }
        return self.add_any_member_at(holder, start);
    }

    /// Reads a bare key of a block or more, or a short one between quotes, and its equals sign with one
    /// space on each side. `bare_len` is what `scan.bare_len` gives for its first block.
    noinline fn add_part_member_at(self: *Parser, holder: u32, start: usize, bare_len: usize) Error!Member {
        const source = self.source;
        const part = if (bare_len > 0)
            parser_string.read_long_key(self.seed, source, start)
        else
            parser_string.short_string_key(self, start) orelse return self.add_any_member_at(holder, start);
        const end = part.end;
        const reach = equals.len + 1;
        const is_usual = source.len - end >= reach and std.mem.eql(u8, source[end..][0..equals.len], equals) and source[end + equals.len] > ' ';
        if (!is_usual) return self.add_any_member_at(holder, start);
        const node = try self.add_new_member(holder, part.key);
        return .{ .node = node, .value_at = end + equals.len };
    }

    const word_len = @sizeOf(u32);
    const equals = " = ";
    const equals_word = std.mem.readInt(u32, equals ++ "\x00", .little);
    const equals_mask: u32 = std.math.maxInt(u24);

    /// Reads a key of any form, and makes the tables that a dotted key names (TOML §Keys).
    noinline fn add_any_member_at(self: *Parser, holder: u32, start: usize) Error!Member {
        var table = holder;
        var part = try parser_string.read_key(self, start);
        while (part.end < self.source.len) {
            const at = scan.space_end(self.source, part.end);
            const byte = scan.byte_at(self.source, at);
            if (byte == '=') {
                const node = try self.add_new_member(table, part.key);
                return .{ .node = node, .value_at = scan.space_end(self.source, at + 1) };
            }
            if (byte != '.') return self.refuse(at, error.MissingEquals); // TOML §Key/Value Pair
            table = try self.dotted_table(table, part.key);
            part = try parser_string.read_key(self, scan.space_end(self.source, at + 1));
        }
        return self.refuse(part.end, error.MissingEquals); // TOML §Key/Value Pair
    }

    /// The table that a part of a dotted key names, but its last. Only dotted keys may add to it
    /// (TOML §Table: "Dotted keys create and define a table for each key part before the last one").
    noinline fn dotted_table(self: *Parser, table: u32, key: Key) Error!u32 {
        const found = self.find(table, key);
        if (found.node == 0) return self.add_table(table, key, found, .dotted);
        const node = &self.memory.nodes[found.node];
        if (node.kind != .table) return self.refuse(key.at, error.NotATable);
        if (node.marks.origin != .dotted) return self.refuse(key.at, error.TableClosed);
        return found.node;
    }

    const Header = struct { table: u32, end: usize };

    /// Reads `[key]` or `[[key]]`, and returns the table that it opens (TOML §Table, §Array of Tables).
    fn read_header(self: *Parser, start: usize) Error!Header {
        assert(self.source[start] == '[');
        const is_array = scan.byte_at(self.source, start + 1) == '[';
        const open = start + 1 + @intFromBool(is_array);
        var table: u32 = 0;
        var part = try parser_string.read_key(self, scan.space_end(self.source, open));
        while (part.end < self.source.len) {
            const at = scan.space_end(self.source, part.end);
            if (scan.byte_at(self.source, at) != '.') {
                const end = try self.header_end(at, is_array);
                table = if (is_array) try self.append_table(table, part.key) else try self.define_table(table, part.key);
                return .{ .table = table, .end = end };
            }
            table = try self.header_table(table, part.key);
            part = try parser_string.read_key(self, scan.space_end(self.source, at + 1));
        }
        return self.refuse(part.end, error.InvalidHeader); // TOML §Table
    }

    fn header_end(self: *Parser, at: usize, is_array: bool) Error!usize {
        const closes = scan.byte_at(self.source, at) == ']' and
            (!is_array or scan.byte_at(self.source, at + 1) == ']');
        if (!closes) return self.refuse(at, error.InvalidHeader); // TOML §Table, §Array of Tables
        return at + 1 + @intFromBool(is_array);
    }

    /// The table that a part of a header names, but its last. A header may name tables that no line
    /// defined yet, and the last table of an array of tables (TOML §Table, §Array of Tables).
    fn header_table(self: *Parser, table: u32, key: Key) Error!u32 {
        const found = self.find(table, key);
        if (found.node == 0) return self.add_table(table, key, found, .implicit);
        const node = &self.memory.nodes[found.node];
        switch (node.kind) {
            .table => if (node.marks.origin != .value) return found.node,
            .array => if (node.marks.origin == .tables) return node.payload.children.last,
            else => return self.refuse(key.at, error.NotATable),
        }
        // TOML §Inline Table, §Array: neither may grow after its closing bracket.
        return self.refuse(key.at, error.TableClosed);
    }

    /// The table that `[key]` defines, which nothing may have defined before (TOML §Table).
    fn define_table(self: *Parser, table: u32, key: Key) Error!u32 {
        const found = self.find(table, key);
        if (found.node == 0) return self.add_table(table, key, found, .header);
        const node = &self.memory.nodes[found.node];
        if (node.kind != .table) return self.refuse(key.at, error.DuplicateKey);
        if (node.marks.origin != .implicit) return self.refuse(key.at, error.TableRedefined);
        node.marks.origin = .header;
        node.at = key.at;
        return found.node;
    }

    /// The table that `[[key]]` adds to an array of tables, which it makes the first time
    /// (TOML §Array of Tables).
    fn append_table(self: *Parser, table: u32, key: Key) Error!u32 {
        const found = self.find(table, key);
        var array = found.node;
        if (array == 0) {
            array = try self.add_member(table, key, found);
            self.set(array, .empty(.array, .tables, key.at));
        } else if (self.memory.nodes[array].marks.origin != .tables) {
            const is_table = self.memory.nodes[array].kind == .table;
            return self.refuse(key.at, if (is_table) error.TableRedefined else error.DuplicateKey);
        }
        const element = try self.add_element(array, key.at);
        self.set(element, .empty(.table, .header, key.at));
        return element;
    }

    /// Makes `table` the one that the next lines add to.
    fn open_table(self: *Parser, table: u32) void {
        self.open = .{ .table = table };
        const node = &self.memory.nodes[table];
        if (node.member_count == 0 or node.is_indexed()) return;
        // Headers of its own tables came before the table's header.
        const known = self.sources();
        var tags: [constants.listed_max]u32 = @splat(0);
        var member = node.payload.children.first;
        for (tags[0..node.member_count]) |*tag| {
            tag.* = key_index.tag_of(key_index.hash(self.seed, known.key_of(&self.memory.nodes[member])));
            member = self.memory.nodes[member].next;
        }
        self.open.tags = tags;
    }

    inline fn key_bytes(self: *const Parser, key: Key) []const u8 {
        const known = self.sources();
        return (if (key.unescaped) known.text else known.document)[key.span.start..][0..key.span.len];
    }

    /// Looks for a member of a table.
    inline fn find(self: *Parser, table: u32, key: Key) KeyIndex.Found {
        const nodes = self.memory.nodes[0..self.node_count];
        if (nodes[table].is_indexed()) return self.index.find(nodes, self.sources(), table, self.key_bytes(key), key.hash);
        return .{ .node = key_index.find_listed(nodes, self.sources(), table, self.key_bytes(key)), .slot = 0, .tag = 0 };
    }

    /// What a value adds to its node.
    pub const Value = struct {
        payload: node_file.Payload,
        /// Where the value starts.
        at: usize,
        kind: node_file.Kind,
        origin: node_file.Origin = .value,
        unescaped: bool = false,

        /// A table or an array that holds nothing yet.
        pub inline fn empty(kind: node_file.Kind, origin: node_file.Origin, at: usize) Value {
            return .{ .payload = .{ .children = .{ .first = 0, .last = 0 } }, .at = at, .kind = kind, .origin = origin };
        }
    };

    /// Gives a node its value.
    pub inline fn set(self: *Parser, node: u32, value: Value) void {
        const place = &self.memory.nodes[node];
        place.payload = value.payload;
        place.at = narrow(value.at);
        place.kind = value.kind;
        if (value.origin != .value) place.marks.origin = value.origin;
        if (value.unescaped) place.marks.string_unescaped = true;
    }

    inline fn add_table(self: *Parser, table: u32, key: Key, found: KeyIndex.Found, origin: node_file.Origin) Error!u32 {
        const node = try self.add_member(table, key, found);
        self.set(node, .empty(.table, origin, key.at));
        return node;
    }

    /// Adds a member with no value yet to a table, which must not have its key.
    pub inline fn add_new_member(self: *Parser, table: u32, key: Key) Error!u32 {
        const count = self.memory.nodes[table].member_count;
        const is_open = table == self.open.table;
        const tag = key_index.tag_of(key.hash);
        const is_absent = count == 0 or (is_open and !@reduce(.Or, self.open.tags == @as(Tags, @splat(tag))));
        if (!is_absent or count >= constants.listed_max) return self.add_found_member(table, key);
        const node = try self.add(table, key.span, .{ .has_key = true, .key_unescaped = key.unescaped }, key.at);
        self.memory.nodes[table].member_count = count + 1;
        if (is_open) self.set_tag(count, tag);
        return node;
    }

    noinline fn add_found_member(self: *Parser, table: u32, key: Key) Error!u32 {
        const found = self.find(table, key);
        // TOML §Key/Value Pair: "Defining a key multiple times is invalid."
        if (found.node != 0) return self.refuse(key.at, error.DuplicateKey);
        return self.add_member(table, key, found);
    }

    inline fn set_tag(self: *Parser, member: usize, tag: u32) void {
        const lanes = @as(Tags, lane_numbers) == @as(Tags, @splat(@as(u32, @truncate(member))));
        self.open.tags = @select(u32, lanes, @as(Tags, @splat(tag)), self.open.tags);
    }

    inline fn add_member(self: *Parser, table: u32, key: Key, found: KeyIndex.Found) Error!u32 {
        const node = try self.add(table, key.span, .{ .has_key = true, .key_unescaped = key.unescaped }, key.at);
        const holder = &self.memory.nodes[table];
        const count = holder.member_count;
        if (count >= constants.listed_max) {
            try self.add_indexed(table, found, node);
            return node;
        }
        holder.member_count = count + 1;
        if (table == self.open.table) self.set_tag(count, key_index.tag_of(key.hash));
        return node;
    }

    /// Puts the newest member of a table into the index, after the others when it is the first that
    /// the index must hold.
    fn add_indexed(self: *Parser, table: u32, found: KeyIndex.Found, node: u32) Error!void {
        const nodes = self.memory.nodes[0..self.node_count];
        if (nodes[table].is_indexed()) {
            // The table has the member already, so a larger index takes it with the others.
            if (self.index.has_space(1)) self.index.put(found, node) else try self.grow_index(nodes[node].at);
            return;
        }
        // The members enter together.
        const entering = constants.listed_max + 1;
        if (!self.index.has_space(entering)) try self.grow_index(nodes[node].at);
        self.index.add_members(nodes, self.sources(), table);
        nodes[table].member_count += 1;
        assert(nodes[table].is_indexed());
    }

    noinline fn grow_index(self: *Parser, at: usize) Error!void {
        const nodes = self.memory.nodes[0..self.node_count];
        const first_count = self.source.len / constants.source_len_per_slot;
        if (!self.index.grow(self.memory.slots, first_count, nodes, self.sources())) return self.refuse(at, error.NoSpaceLeft);
    }

    /// Adds an element with no value yet to an array.
    pub inline fn add_element(self: *Parser, array: u32, at: usize) Error!u32 {
        return self.add(array, .{ .start = 0, .len = 0 }, .{}, at);
    }

    /// Takes the next node, and puts it last in its table or its array.
    inline fn add(self: *Parser, holder: u32, key: node_file.Span, marks: node_file.Marks, at: usize) Error!u32 {
        const nodes = self.memory.nodes;
        const index = self.node_count;
        if (index >= nodes.len) return self.refuse_node(at);
        nodes[index] = .{
            .payload = .{ .integer = 0 },
            .key = key,
            .parent = holder,
            .next = 0,
            .at = narrow(at),
            .kind = .integer,
            .marks = marks,
        };
        const children = &nodes[holder].payload.children;
        if (children.last == 0) children.first = index else nodes[children.last].next = index;
        children.last = index;
        self.node_count = index + 1;
        return index;
    }
};
