//! The limits and tables RFC 8878 and RFC 9659 fix for Zstandard.
const std = @import("std");
const assert = std.debug.assert;

/// The Window_Size every decoder of the `zstd` content coding must support, and the most an
/// encoder of it may require (RFC 9659 §3). The RFC writes "8 MB". Decision 12 reads it as 2^23
/// octets for a decoder, which covers both readings of "MB", 10^6 octets and 2^20.
pub const http_window_len: u64 = 8 * 1024 * 1024;

/// The most octets one block holds, compressed or decompressed: Block_Maximum_Size is the smaller
/// of Window_Size and 128 KB (RFC 8878 §3.1.1.2.4).
pub const block_len_max: usize = 128 * 1024;

/// A Zstandard frame's Magic_Number, and the first and last of a skippable frame's, each read
/// least significant octet first (RFC 8878 §3.1.1, §3.1.2).
pub const frame_magic: u32 = 0xFD2FB528;
pub const skippable_magic_first: u32 = 0x184D2A50;
pub const skippable_magic_last: u32 = 0x184D2A5F;

/// The bits of a skippable frame's Magic_Number that vary, all in its first octet (RFC 8878
/// §3.1.2).
pub const skippable_magic_variable_mask: u8 = 0x0F;

comptime {
    assert(skippable_magic_last - skippable_magic_first == skippable_magic_variable_mask);
}

/// The octets of a Magic_Number, and of a skippable frame's Frame_Size (RFC 8878 §3.1.2).
pub const magic_len = 4;
pub const skippable_size_len = 4;

/// The longest Frame_Header: its descriptor, Window_Descriptor, a 4-octet Dictionary_ID and an
/// 8-octet Frame_Content_Size (RFC 8878 §3.1.1.1).
pub const frame_header_len_max = 14;

/// Frame_Header_Descriptor's fields (RFC 8878 §3.1.1.1.1, Table 3).
pub const descriptor_content_size_shift = 6;
pub const descriptor_single_segment: u8 = 0x20;
pub const descriptor_reserved: u8 = 0x08;
pub const descriptor_checksum: u8 = 0x04;
pub const descriptor_dictionary_mask: u8 = 0x03;

/// FCS_Field_Size for each Frame_Content_Size_Flag, the flag 0 taking 1 octet only with
/// Single_Segment_Flag (RFC 8878 §3.1.1.1.1.1, Table 4).
pub const content_size_field_lens = [_]u8{ 0, 2, 4, 8 };

/// What a 2-octet Frame_Content_Size adds to the value it holds (RFC 8878 §3.1.1.1.4).
pub const content_size_two_octet_offset = 256;
pub const content_size_offset_field_len = 2;

/// What the decoder holds besides its window: a gathered block and its literals, each
/// Block_Maximum_Size, and 32 KiB for its Huffman and FSE tables (decision 12).
pub const decoder_state_extra_len = 2 * block_len_max + 32 * 1024;

/// A decoding call's steps: a few per octet it reads or writes, as a step reads or writes an octet
/// or moves to the next part, plus a few to end a frame.
pub const decoder_steps_per_octet = 4;
pub const decoder_steps_floor = 16;

/// The passes one call of a block's execution takes at most: each copies an octet or decodes a
/// sequence, and a block holds at most Block_Maximum_Size of each.
pub const block_execute_passes_max = 2 * block_len_max + 2;

/// DID_Field_Size for each Dictionary_ID_Flag (RFC 8878 §3.1.1.1.1.6, Table 5).
pub const dictionary_id_field_lens = [_]u8{ 0, 1, 2, 4 };

/// Window_Descriptor: Exponent in its top 5 bits and Mantissa in its low 3, with windowLog =
/// 10 + Exponent and windowAdd = (windowBase / 8) * Mantissa (RFC 8878 §3.1.1.1.2).
pub const window_exponent_shift = 3;
pub const window_mantissa_mask: u8 = 0x07;
pub const window_log_min = 10;
pub const window_mantissa_shift = 3;

/// The octets of a Block_Header, and its fields, least significant octet first (RFC 8878
/// §3.1.1.2, Table 9).
pub const block_header_len = 3;
pub const block_last_mask: u32 = 0x1;
pub const block_type_shift = 1;
pub const block_type_mask: u32 = 0x3;
pub const block_size_shift = 3;

/// The octets of a Content_Checksum (RFC 8878 §3.1.1).
pub const checksum_len = 4;

/// The longest Huffman code (RFC 8878 §4.2.1), and so the widest Huffman decoding table.
pub const huffman_bits_max = 11;

/// The literal values a Huffman tree covers, 0 to 255 (RFC 8878 §4.2.1.2).
pub const literal_symbols = 256;

/// A Huffman_Tree_Description's header byte: below this, the weights are FSE-compressed in that
/// many octets; from it, Number_of_Symbols = headerByte - 127 weights follow, two to an octet
/// (RFC 8878 §4.2.1.1).
pub const huffman_direct_header_min = 128;
pub const huffman_direct_symbols_offset = 127;

/// The largest accuracy log of the FSE table that compresses Huffman weights (RFC 8878 §4.2.1.2).
pub const huffman_weights_accuracy_log_max = 6;

/// The largest Weight, as a Huffman code is at most `huffman_bits_max` bits long
/// (RFC 8878 §4.2.1).
pub const huffman_weight_max = huffman_bits_max;

/// An FSE table description's Accuracy_Log is its first 4 bits plus this (RFC 8878 §4.1.1).
pub const accuracy_log_field_bits = 4;
pub const accuracy_log_offset = 5;

/// The fewest symbols of nonzero probability an FSE distribution holds (RFC 8878 §4.1.1).
pub const fse_symbols_present_min = 2;

/// The step of RFC 8878 §4.1.1's spread: (tableSize >> 1) + (tableSize >> 3) + 3.
pub const fse_spread_half_shift = 1;
pub const fse_spread_eighth_shift = 3;
pub const fse_spread_add = 3;

/// The shift of an FSE encoder's bit count: a symbol's `bits_delta` holds its larger count above
/// this shift, so a state added to it carries the count in the bits above. A state lies below
/// 2^(accuracy_log_max + 1), and so below 2^`fse_count_shift`.
pub const fse_count_shift = 16;
/// The count a symbol of no probability gives, above any Accuracy_Log, so a step on it fails its
/// assertion.
pub const fse_count_absent = 31;

comptime {
    assert(accuracy_log_max + 1 <= fse_count_shift);
    assert(fse_count_absent > accuracy_log_max);
}

/// An FSE description's zero-probability repeat flag: 2 bits, a 3 saying another flag follows
/// (RFC 8878 §4.1.1).
pub const fse_repeat_flag_bits = 2;
pub const fse_repeat_flag_more = 3;

/// A directly written Huffman weight: 4 bits, two to an octet, the first in the top half
/// (RFC 8878 §4.2.1.1).
pub const huffman_weight_bits = 4;
pub const huffman_weights_per_octet = 2;
pub const huffman_weight_mask: u8 = 0xf;

/// The largest accuracy log of each sequence table (RFC 8878 §3.1.1.3.2.1), and the widest FSE
/// table any of them builds.
pub const literals_length_accuracy_log_max = 9;
pub const match_length_accuracy_log_max = 9;
pub const offset_accuracy_log_max = 8;
pub const accuracy_log_max = 9;

/// The symbols of each sequence code: literals length codes 0 to 35, match length codes 0 to 52
/// (RFC 8878 §3.1.1.3.2.1.1).
pub const literals_length_symbols = 36;
pub const match_length_symbols = 53;

/// The largest offset code the decoder takes: 31, as the reference decoder supports and RFC 8878
/// §3.1.1.3.2.1.1 allows a decoder to limit N. Past the window, an offset is refused anyway.
pub const offset_code_max = 31;
pub const offset_symbols = offset_code_max + 1;

/// The Literals_Section_Header's fields (RFC 8878 §3.1.1.3.1.1).
pub const literals_type_mask: u8 = 0x3;
pub const literals_size_format_shift = 2;
pub const literals_size_format_mask: u8 = 0x3;

/// The widths of a Huffman-coded literals section's Regenerated_Size and Compressed_Size, and the
/// streams it holds, by Size_Format (RFC 8878 §3.1.1.3.1.1).
pub const literals_compressed_size_bits = [_]u5{ 10, 10, 14, 18 };
pub const literals_compressed_streams = [_]u8{ 1, literal_streams, literal_streams, literal_streams };

/// The two sizes a Huffman-coded literals section's header holds: Regenerated_Size and
/// Compressed_Size (RFC 8878 §3.1.1.3.1.1).
pub const literals_compressed_sizes = 2;

/// The octets of a Jump_Table, and the fewest a 4-stream literals section's Compressed_Size may
/// hold: its jump table, or Stream4_Size underflows (RFC 8878 §3.1.1.3.1.6, erratum 7297).
pub const jump_table_len = 6;
pub const four_streams_len_min = jump_table_len;

/// The literal streams of a 4-stream Huffman-coded literals section (RFC 8878 §3.1.1.3.1.6).
pub const literal_streams = 4;

/// Number_of_Sequences: one octet below 128, two below 255, three from 255 with 0x7F00 added
/// (RFC 8878 §3.1.1.3.2.1).
pub const sequences_one_octet_max = 127;
pub const sequences_two_octet_max = 254;
pub const sequences_long_offset = 0x7F00;
pub const sequences_two_octet_base = 128;

/// Symbol_Compression_Modes: each mode's shift, the mask of a mode, and the reserved low bits
/// (RFC 8878 §3.1.1.3.2.1, Table 14).
pub const literals_length_mode_shift = 6;
pub const offset_mode_shift = 4;
pub const match_length_mode_shift = 2;
pub const mode_mask: u8 = 0x3;
pub const modes_reserved_mask: u8 = 0x3;

/// The starting Repeated_Offsets (RFC 8878 §3.1.1.5).
pub const repeated_offsets_initial = [3]u32{ 1, 4, 8 };

/// Offset_Values 1 to 3 name a Repeated_Offset; above 3, the offset is Offset_Value - 3 (RFC 8878
/// §3.1.1.4).
pub const repeat_offset_values = 3;
/// The offset codes whose Offset_Value names a Repeated_Offset: code 0 gives 1, and code 1 gives 2
/// or 3 (RFC 8878 §3.1.1.3.2.1.1).
pub const offset_repeat_codes = 2;

/// Each literals length code's Baseline and Number_of_Bits (RFC 8878 §3.1.1.3.2.1.1, Table 16).
pub const literals_length_baselines = [literals_length_symbols]u32{
    0,    1,     2,     3,     4,  5,  6,  7,  8,  9,  10,  11,  12,  13,   14,   15,
    16,   18,    20,    22,    24, 28, 32, 40, 48, 64, 128, 256, 512, 1024, 2048, 4096,
    8192, 16384, 32768, 65536,
};
pub const literals_length_extra_bits = [literals_length_symbols]u5{
    0,  0,  0,  0,  0, 0, 0, 0, 0, 0, 0, 0, 0, 0,  0,  0,
    1,  1,  1,  1,  2, 2, 3, 3, 4, 6, 7, 8, 9, 10, 11, 12,
    13, 14, 15, 16,
};

/// Each match length code's Baseline and Number_of_Bits (RFC 8878 §3.1.1.3.2.1.1, Table 17).
pub const match_length_baselines = [match_length_symbols]u32{
    3,    4,    5,     6,     7,     8,  9,  10, 11, 12, 13, 14,  15,  16,  17,   18,
    19,   20,   21,    22,    23,    24, 25, 26, 27, 28, 29, 30,  31,  32,  33,   34,
    35,   37,   39,    41,    43,    47, 51, 59, 67, 83, 99, 131, 259, 515, 1027, 2051,
    4099, 8195, 16387, 32771, 65539,
};
pub const match_length_extra_bits = [match_length_symbols]u5{
    0,  0,  0,  0,  0,  0, 0, 0, 0, 0, 0, 0, 0, 0, 0,  0,
    0,  0,  0,  0,  0,  0, 0, 0, 0, 0, 0, 0, 0, 0, 0,  0,
    1,  1,  1,  1,  2,  2, 3, 3, 4, 4, 5, 7, 8, 9, 10, 11,
    12, 13, 14, 15, 16,
};

/// The default distributions of the three sequence codes and their accuracy logs; -1 is a "less
/// than 1" probability (RFC 8878 §3.1.1.3.2.2).
pub const literals_length_default_accuracy_log = 6;
pub const literals_length_default = [literals_length_symbols]i16{
    4,  3,  2,  2,  2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1,
    2,  2,  2,  2,  2, 2, 2, 2, 2, 3, 2, 1, 1, 1, 1, 1,
    -1, -1, -1, -1,
};
pub const match_length_default_accuracy_log = 6;
pub const match_length_default = [match_length_symbols]i16{
    1,  4,  3,  2,  2,  2, 2, 2, 2, 1, 1, 1, 1, 1, 1,  1,
    1,  1,  1,  1,  1,  1, 1, 1, 1, 1, 1, 1, 1, 1, 1,  1,
    1,  1,  1,  1,  1,  1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1,
    -1, -1, -1, -1, -1,
};
pub const offset_default_accuracy_log = 5;
pub const offset_default = [29]i16{
    1, 1, 1, 1, 1, 1, 2, 2, 2,  1,  1,  1,  1,  1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1,
};

/// Decision 16's fast paths. A copy moves `copy_chunk_len` octets at a time, and one iteration
/// writes at most `chunk_len_max` octets of a literal run or a match, and the overrun of its last
/// chunk past them.
pub const copy_chunk_len = 16;
/// A copy whose distance is under `copy_chunk_len` moves this many octets at a time, when the
/// distance allows it.
pub const copy_word_len = 8;
pub const chunk_len_max = 256;
pub const output_slack = chunk_len_max + copy_chunk_len;

/// A fast read of a backward stream loads the 8 octets that end at its position's octet, so it
/// needs that many before the position: at least 57 bits, the most one read takes.
pub const fast_read_position_min = 57;

/// The sequence loop's assembly takes a block's offsets through selects rather than branches when
/// at least this many of every 2^offset_accuracy_log_max cells of the block's offset table name a
/// Repeated_Offset. Below it nearly every offset is new, and a branch on that predicts well.
pub const offset_selects_cells_min = 20;

/// The most literals one load of the literal fast path decodes: a load holds 57 bits, as many codes
/// of a table of short codes as that, and the loop's unrolled body grows with each.
pub const literals_per_load_max = 8;

/// A literals section builds its tree's pairs of literals (claim Z2) when it holds this many
/// literals per cell of the tree's table: the build writes each cell once, and a literal a pair
/// takes saves part of a lookup.
pub const pairs_literals_per_cell = 4;

/// A table's share of lookups that find two literals is counted in 2^16ths, and a section builds
/// pairs only when that share is at least `pair_share_min`: where fewer lookups find two, a pair's
/// wider step costs more than it takes.
pub const pair_share_bits = 16;
pub const pair_share_min = 1 << (pair_share_bits - 1);

/// The literal loops in assembly load a pass's next word before its last code: the 8 octets that end
/// at the one holding the bit below the highest position that code may leave, at most 7 bits above
/// the first they hold. The word then holds this many bits less the code's length below the
/// position the code leaves, and the load stays inside the stream from a position this many bits
/// in.
pub const pipelined_load_bits = 58;

/// The Huffman weights one load of the tree's fast read decodes: 8 state updates of at most
/// `huffman_weights_accuracy_log_max` bits each, fewer than a load's 57.
pub const weights_per_load = 8;

/// Invariant 17's count for one table: the cells its build fills, and the symbols its description
/// decodes.
pub fn table_work_max(accuracy_log: u5, symbols: usize) usize {
    return (@as(usize, 1) << accuracy_log) + symbols;
}

/// The count of every table one compressed block can build: a Huffman tree and the FSE table of its
/// weights, and the three sequence tables.
pub const block_table_work_max = table_work_max(huffman_bits_max, literal_symbols) +
    table_work_max(huffman_weights_accuracy_log_max, huffman_weight_max + 1) +
    table_work_max(literals_length_accuracy_log_max, literals_length_symbols) +
    table_work_max(offset_accuracy_log_max, offset_symbols) +
    table_work_max(match_length_accuracy_log_max, match_length_symbols);

/// The fewest octets a compressed block takes: its Block_Header, a literals section header of one
/// octet, and Number_of_Sequences.
pub const compressed_block_len_min = block_header_len + 2;

/// Invariant 17's bound per octet consumed: a block's tables over its fewest octets. It covers a
/// literal per bit of a Huffman-coded stream too, as no code is shorter than a bit.
pub const work_per_octet_max = std.math.divCeil(usize, block_table_work_max, compressed_block_len_min) catch unreachable;

/// Invariant 17's bound per octet written: a sequence writes its match, at least 3 octets.
pub const work_per_written_max = 1;

/// Invariant 17's bound per call, beyond the bounds per octet: the call that completes a block's
/// octets builds its tables and decodes its literals, at most Block_Maximum_Size of them, and a call
/// can decode one sequence it has no space to write.
pub const work_per_call_max = block_table_work_max + block_len_max + 1;

// The encoder's limits (design §8 step 13).

/// An FSE table takes about 2^(log2(counts) - this) points: enough to price each symbol near its
/// share, and few enough that its description stays short.
pub const fse_counts_log_drop = 2;

/// Costs are counted in 1/256ths of a bit, so a symbol's share of a table prices to that grain.
pub const cost_fraction = 256;

/// The most weights a direct Huffman description holds: its header byte of 255 less 127 (RFC 8878
/// §4.2.1.1).
pub const huffman_direct_symbols_max = 128;

/// The Huffman codes one store of the bit writer takes: five of at most 11 bits fit the 57 bits
/// above the 7 a store may leave.
pub const huffman_codes_per_store = 5;

/// The output space, in octets, for which the sequences bitstream writes one sequence through two
/// stores of the bit writer (decision 14, E5): 8 octets each. The first store moves the output at
/// most 7 octets, so the second still has its 8. After the first, at most 7 bits stay; the three
/// state updates and the Literals_Length extra bits add at most 8 + 9 + 9 + 16. After the second,
/// the Match_Length and offset extra bits add at most 16 + 31. Both stay within the 64-bit buffer.
pub const sequence_stored_space_min = 2 * 8;

/// The most sequences a block holds: each takes a match of at least 3 octets of the block's
/// Block_Maximum_Size (RFC 8878 §3.1.1.2.4, §3.1.1.3.2.1.1).
pub const block_sequences_max = block_len_max / 3 + 1;

/// The most octets an FSE table description takes: Accuracy_Log's 4 bits, then 53 probabilities of
/// at most 10 bits and their repeat flags (RFC 8878 §4.1.1).
pub const fse_description_len_max = 128;

/// Lengths from these on take the code of their highest bit plus an offset, as Tables 16 and 17
/// give them; the codes of the lengths below come from a table (RFC 8878 §3.1.1.3.2.1.1). A match
/// length counts from its first baseline, 3.
pub const literals_length_log_code_min = 64;
pub const literals_length_log_code_offset = 19;
pub const match_length_log_code_min = 128;
pub const match_length_log_code_offset = 36;

/// The first octet of a three-octet Number_of_Sequences (RFC 8878 §3.1.1.3.2.1).
pub const sequences_three_octet_mark = 255;

/// Fewer literals than this go out raw: a tree description costs more than they could save.
pub const literals_compressed_len_min = 64;

/// This many literals or more take four Huffman-coded streams, which a decoder reads in parallel;
/// fewer take one (RFC 8878 §3.1.1.3.1.6).
pub const literals_four_streams_len_min = 256;

/// The octets a tree description takes, as a guess before it is written: a code whose streams
/// save less than this over the raw literals is not tried.
pub const literals_description_len_guess = 16;

/// A raw or RLE section's Regenerated_Size: up to 31 in the header's first octet, from bit 3; up
/// to 4095 and 1048575 in two and three octets, from bit 4, with Size_Format 01 and 11 (RFC 8878
/// §3.1.1.3.1.1).
pub const literals_size_one_octet_max = 31;
pub const literals_size_two_octet_max = 4095;
pub const literals_size_one_octet_shift = 3;
pub const literals_size_shift = 4;
pub const literals_size_format_two = 1;
pub const literals_size_format_three = 3;

/// The octets a match finder's hash reads at a position: a position searches only with this many
/// ahead in its block.
pub const match_read_len = 8;

/// The octets the long table of level 3 hashes.
pub const long_hash_len = 8;

/// The odd multiplier of the tables' hash: the top bits of a word times it name a slot.
pub const match_hash_multiplier: u64 = 0x9E3779B185EBCA87;

/// A search that finds nothing steps 1 + (literals since the last match >> this): through octets
/// that do not repeat, the steps grow, so a block of them costs little.
pub const match_skip_log = 6;

/// After a match, the tables record its position plus `match_insert_skip`, then every
/// `match_insert_step`th position, then the one `match_insert_tail` before its end.
pub const match_insert_skip = 2;
pub const match_insert_step = 8;
pub const match_insert_tail = 2;

/// A level's window and tables: the log2 of its window and of its two tables' entries, 0 for a
/// level with no long table.
pub const EncoderLevel = struct { number: u4, window_log: u5, short_hash_log: u5, long_hash_log: u5 };

/// Each level's window and tables (decision 12): level 1 hashes 5 octets into 2^16 entries over
/// a window of 2^19 octets; level 3 adds a table of 2^17 entries of 8 octets, over 2^21.
pub const encoder_levels = [_]EncoderLevel{
    .{ .number = 1, .window_log = 19, .short_hash_log = 16, .long_hash_log = 0 },
    .{ .number = 3, .window_log = 21, .short_hash_log = 16, .long_hash_log = 17 },
};
pub const short_hash_len = 5;

/// The windows a caller may choose: at least a block, as Block_Maximum_Size is the smaller of 128
/// KiB and Window_Size (RFC 8878 §3.1.1.2.4); at most 2^22, below the 8,000,000 octets the encoder
/// keeps every HTTP frame under (decision 12).
pub const encoder_window_log_min = 17;
pub const encoder_window_log_max = 22;

/// A call's rounds: two per block of its input, a block and its drain, and beyond them the drain,
/// the block a flush or a finish ends, and the drain after it.
pub const encoder_rounds_per_block = 2;
pub const encoder_rounds_extra = 4;

/// Frame_Content_Size_Flag for a 4-octet Frame_Content_Size (RFC 8878 §3.1.1.1.1.1, Table 4).
pub const content_size_flag_four = 2;

/// The octets of a Huffman-coded section's header for each Size_Format: 3, 3, 4 and 5 (RFC 8878
/// §3.1.1.3.1.1).
pub const literals_compressed_header_lens = [_]u8{ 3, 3, 4, 5 };

/// A raw or RLE section's header in two or three octets (RFC 8878 §3.1.1.3.1.1).
pub const literals_raw_header_two = 2;
pub const literals_raw_header_three = 3;

/// The literal counts one step of a sum over the alphabet adds: two 128-bit vectors of u32 on
/// aarch64, one of 256 bits with AVX2. The alphabet holds a whole number of steps.
pub const literal_sum_lanes = 8;

/// The tables a block's literal counts go into, the octets of each 8-octet read taking them in
/// turn, so that a run of one literal does not wait on the count it last stored.
pub const literal_count_tables = 4;

/// The table entries one step of a slide moves: two 128-bit vectors of u32 on aarch64, one of
/// 256 bits with AVX2. Every table holds a power of two of entries, at least this many.
pub const slide_lanes = 8;

/// The branches comptime may take to build the encoder's default tables and code tables.
pub const default_encode_table_eval_quota = 200_000;

/// The branches comptime may take to build the table of log2 costs.
pub const cost_table_eval_quota = 20_000;

comptime {
    assert(std.math.isPowerOfTwo(http_window_len));
    assert(match_length_baselines[0] >= 3 * work_per_written_max);
    assert(work_per_octet_max >= @bitSizeOf(u8));
    // A fast copy writes whole chunks, so no iteration writes past `chunk_len_max`.
    assert(chunk_len_max % copy_chunk_len == 0);
    assert(weights_per_load * huffman_weights_accuracy_log_max <= fast_read_position_min);
    assert(block_len_max <= http_window_len);
    assert(literals_length_baselines[literals_length_symbols - 1] + (1 << literals_length_extra_bits[literals_length_symbols - 1]) - 1 == 131071);
    assert(match_length_baselines[match_length_symbols - 1] + (1 << match_length_extra_bits[match_length_symbols - 1]) - 1 == 131074);
    assert(literals_length_accuracy_log_max <= accuracy_log_max and offset_accuracy_log_max <= accuracy_log_max);
    assert(7 + offset_accuracy_log_max + match_length_accuracy_log_max + literals_length_accuracy_log_max + @as(u32, std.mem.max(u5, &literals_length_extra_bits)) <= 64);
    assert(7 + @as(u32, std.mem.max(u5, &match_length_extra_bits)) + offset_code_max <= 64);
    assert(literal_symbols % literal_sum_lanes == 0);
    assert(block_len_max * huffman_bits_max <= std.math.maxInt(u32));
    assert((1 << offset_repeat_codes) - 1 == repeat_offset_values);
    assert(offset_selects_cells_min < 1 << offset_accuracy_log_max);
    for ([_][]const i16{ &literals_length_default, &match_length_default, &offset_default }, [_]u5{ literals_length_default_accuracy_log, match_length_default_accuracy_log, offset_default_accuracy_log }) |distribution, log| {
        var total: u32 = 0;
        for (distribution) |probability| total += if (probability < 0) 1 else @intCast(probability);
        assert(total == 1 << log);
    }
}
