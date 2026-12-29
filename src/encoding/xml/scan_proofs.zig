//! Proofs of the scans and of the conversion of UTF-16, with sapo under CBMC (decision 109). Only
//! `zig build verify` compiles this file.
//!
//! Each proof of a run takes a text of up to two blocks and a part of a third. The other proofs take shorter
//! texts. The bytes past a text's end are not part of its memory, so a read there fails a proof too.
const sapo = @import("sapo");
const xml = @import("xml");

const scan = struct {
    const Run = sapo.private(xml, "scan.Run");
    const run_end = sapo.private(xml, "scan.run_end");
    const load = sapo.private(xml, "scan.load");
    const name_part = sapo.private(xml, "scan.name_part");
    const line_feeds = sapo.private(xml, "scan.line_feeds");
    const eql = sapo.private(xml, "scan.eql");
    const copy = sapo.private(xml, "scan.copy");
};
const pending = struct {
    const declaration_end = sapo.private(xml, "pending.declaration_end");
};
const utf16 = struct {
    const convert = sapo.private(xml, "utf16.convert");
};

const block_len = 16;
const tail_len = 4;
const text_len_max = block_len + block_len + tail_len;
/// The passes that a loop takes past its bytes: the one that ends it, and one more.
const unwind_margin = 2;
const block_options: sapo.Options = .{ .unwind = block_len + unwind_margin };

/// Whether `byte` ends a run (XML §2.3 to §2.7, §3.3.3).
fn ends(comptime run: scan.Run, byte: u8) bool {
    return switch (run) {
        .text => byte == '<' or byte == '&' or byte == ']' or byte == '\r',
        .cdata => byte == ']' or byte == '\r',
        .double_quoted => byte == '"' or byte == '<' or byte == '&' or byte < ' ',
        .single_quoted => byte == '\'' or byte == '<' or byte == '&' or byte < ' ',
        .replacement => byte == '<' or byte == '&' or byte < ' ',
        .comment => byte == '-' or byte == '\r',
        .instruction => byte == '?' or byte == '\r',
    };
}

/// A run ends at the first byte that its rule names, or with the text.
fn check_run(comptime run: scan.Run) void {
    var storage: [text_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const start = sapo.any(usize);
    sapo.assume(start <= text.len);
    const end = scan.run_end(run, text, start);
    sapo.assert(end >= start and end <= text.len, "the run lies in the text");
    const place = sapo.any(usize);
    if (place >= start and place < end) sapo.assert(!ends(run, text[place]), "no byte of the run ends it");
    if (end < text.len) sapo.assert(ends(run, text[end]), "the byte after the run ends it");
    sapo.cover(start == 1 and end == text_len_max - 1 and text.len == text_len_max, "a run ends in the last bytes");
}

pub fn proof_xml_run_text() void {
    check_run(.text);
}
pub const proof_xml_run_text_options = block_options;

pub fn proof_xml_run_cdata() void {
    check_run(.cdata);
}
pub const proof_xml_run_cdata_options = block_options;

pub fn proof_xml_run_double_quoted() void {
    check_run(.double_quoted);
}
pub const proof_xml_run_double_quoted_options = block_options;

pub fn proof_xml_run_single_quoted() void {
    check_run(.single_quoted);
}
pub const proof_xml_run_single_quoted_options = block_options;

pub fn proof_xml_run_replacement() void {
    check_run(.replacement);
}
pub const proof_xml_run_replacement_options = block_options;

pub fn proof_xml_run_comment() void {
    check_run(.comment);
}
pub const proof_xml_run_comment_options = block_options;

pub fn proof_xml_run_instruction() void {
    check_run(.instruction);
}
pub const proof_xml_run_instruction_options = block_options;

/// Whether a name may hold an ASCII byte (XML §2.3, production 4a).
fn is_name_byte(byte: u8) bool {
    return switch (byte) {
        'a'...'z', 'A'...'Z', '0'...'9', '-', '.', '_', ':' => true,
        else => false,
    };
}

pub fn proof_xml_name_part() void {
    var storage: [block_len + tail_len]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const at = sapo.any(usize);
    sapo.assume(at <= text.len);
    const part = scan.name_part(scan.load(text, at));
    const place = sapo.any(usize);
    sapo.assume(place < block_len);
    const byte = if (place < text.len - at) text[at + place] else 0;
    if (place < part.len) sapo.assert(is_name_byte(byte), "the part holds bytes of a name alone");
    if (place == part.len) sapo.assert(!is_name_byte(byte), "the byte after the part is of no name");
    if (place < part.len and byte == ':') {
        sapo.assert(part.colon() <= place, "the first colon stands at this one or before it");
        if (part.colon() < place) sapo.assert(part.has_two_colons(), "a second colon counts");
    }
    if (part.colons != 0) sapo.assert(part.colon() < part.len, "a colon stands in the part");
}
pub const proof_xml_name_part_options = block_options;

pub fn proof_xml_line_feeds() void {
    var storage: [block_len + tail_len]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    var count: usize = 0;
    var last_end: usize = 0;
    for (text, 1..) |byte, end| {
        if (byte != '\n') continue;
        count += 1;
        last_end = end;
    }
    const found = scan.line_feeds(text);
    sapo.assert(found.count == count, "each line feed counts once");
    sapo.assert(found.last_end == last_end, "the last line feed is the last");
}
pub const proof_xml_line_feeds_options: sapo.Options = .{ .unwind = block_len + tail_len + unwind_margin };

/// The longest names that `proof_xml_eql` compares. They reach each comparison of `eql` except its call of
/// `std.mem.eql`. A test of scan.zig covers no bytes and two lengths.
const eql_len_max = block_len;
/// The branches that the compiler takes for them.
const eql_branches = 100_000;

pub fn proof_xml_eql() void {
    @setEvalBranchQuota(eql_branches);
    inline for (1..eql_len_max + 1) |len| {
        const left = sapo.any([len]u8);
        const right = sapo.any([len]u8);
        const place = sapo.any(usize);
        sapo.assume(place < len);
        if (scan.eql(&left, &right)) {
            sapo.assert(left[place] == right[place], "names that eql calls the same have the same bytes");
        }
        sapo.assert(scan.eql(&left, &left), "a name is the same as itself");
    }
}
pub const proof_xml_eql_options = block_options;

/// The longest name that `copy` writes without a call.
const word_text_len = block_len;

pub fn proof_xml_copy() void {
    var source_storage: [word_text_len]u8 = undefined;
    var target_storage: [word_text_len]u8 = undefined;
    const source = sapo.any_slice(u8, &source_storage);
    const place = sapo.any(usize);
    sapo.assume(place < source.len);
    scan.copy(target_storage[0..source.len], source);
    sapo.assert(target_storage[place] == source[place], "copy writes each byte");
}
pub const proof_xml_copy_options = block_options;

const declaration_len = 8;

/// The end of a declaration is the first `>` outside a literal.
pub fn proof_xml_declaration_end() void {
    var storage: [declaration_len]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    sapo.assume(text.len > 0 and text[0] == '<');
    var quote: u8 = 0;
    var expected: ?usize = null;
    for (text, 1..) |byte, end| {
        if (quote != 0) {
            if (byte == quote) quote = 0;
        } else if (byte == '>') {
            expected = end;
            break;
        } else if (byte == '"' or byte == '\'') quote = byte;
    }
    const found = pending.declaration_end(text, 0);
    sapo.assert((found == null) == (expected == null), "an end is found when there is one");
    if (expected) |end| sapo.assert(found.? == end, "the end is the first one");
}
pub const proof_xml_declaration_end_options: sapo.Options = .{ .unwind = declaration_len + unwind_margin };

/// Three units of UTF-16, and a byte of a fourth.
const utf16_len_max = 7;
const converted_len_max = 9;
const unit_len = @sizeOf(u16);
const pair_len = unit_len + unit_len;
/// The most bytes that one unit becomes.
const unit_converted_len_max = 3;

/// A conversion reads and writes inside its slices, and the length that it writes fits the units that it read.
pub fn proof_xml_utf16() void {
    var source_storage: [utf16_len_max]u8 = undefined;
    var out_storage: [converted_len_max]u8 = undefined;
    const source = sapo.any_slice(u8, &source_storage);
    const out = sapo.any_slice(u8, &out_storage);
    const converted = utf16.convert(source, if (sapo.any(bool)) .little else .big, out);
    sapo.assert(converted.read <= source.len and converted.read % unit_len == 0, "it reads whole units");
    sapo.assert(converted.written <= out.len, "it writes inside its slice");
    // Each unit takes one to three bytes, and a pair of units takes four.
    sapo.assert(converted.written >= converted.read / unit_len and converted.written <= converted.read / unit_len * unit_converted_len_max, "each character has its length");
    if (!converted.has_unpaired_surrogate and out.len == converted_len_max) {
        sapo.assert(source.len - converted.read < pair_len, "only a part of a character is left");
    }
}
pub const proof_xml_utf16_options: sapo.Options = .{ .unwind = utf16_len_max + unwind_margin };
