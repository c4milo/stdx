//! The brotli fast path's straight-line command (decision 16): a command's phases in one call, its
//! values in locals, where the chain of phases in decoder_fast.zig would go back through its
//! dispatch between them. It takes an insert-and-copy symbol whose block is not spent, its extra
//! bits, its literals when one run of their block takes them all, and a distance that names a
//! back-reference within the call's output, of a copy of one chunk at most, or a dictionary word
//! (RFC 7932 §8, §9.3, §10). `straight_from` goes on with a command an earlier chain left at its
//! extra bits, its literals or its distance.
//!
//! Anything else it leaves where the chain goes on: a block switch before its symbol, its literals
//! or its distance, a copy from the window or of more than a chunk. It leaves the state as the
//! phases would have at that point, and returns the phase's link, or `stop` before a refusal, with
//! the bits of the step the checked path takes again unused.

const std = @import("std");
const builtin = @import("builtin");
const assert = std.debug.assert;
const constants = @import("../../constants.zig");
const context = @import("../../context.zig");
const Claims = @import("../../claims.zig").Claims;
const state_module = @import("../decoder_state.zig");
const commands = @import("../decoder_commands.zig");
const copies = @import("decoder_fast_copy.zig");
const literal_runs = @import("decoder_fast_literals.zig");
const words = @import("decoder_fast_word.zig");
const fast = @import("decoder_fast.zig");
const State = state_module.State;
const Loop = fast.Loop;
const Link = fast.Link;
const Phase = state_module.Phase;

/// The most bits a distance takes: its code and its extra bits.
const distance_bits_max = constants.code_len_max + constants.distance_extra_bits_max;

/// The straight-line command from `phase`, the phase the loop stands at: its symbol, or where an
/// earlier chain left it, its extra bits, its literals or its distance. For a phase the chain
/// takes, its link. The caller has checked the margins and refilled the buffer. The phase moves in
/// `phase`, a local of the loop, and reaches the state where the loop returns.
pub inline fn straight_from(comptime claims: Claims, comptime space: fast.Space, loop: *Loop, literal_tables: *fast.LiteralTables, state: *State, phase: *Phase) Link {
    @setRuntimeSafety(!claims.unchecked_loop);
    return switch (phase.*) {
        .command => straight_command(claims, space, loop, literal_tables, state, phase),
        .command_extra => straight_extra_bits(claims, space, loop, literal_tables, state, phase, commands.command_code_of(state.command.insert_code, state.command.copy_code)),
        .literal => straight_literals(claims, space, loop, literal_tables, state, phase),
        .distance => straight_distance(claims, space, loop, state, phase),
        else => fast.link_of(phase.*),
    };
}

/// A command whose insert-and-copy symbol's block is not spent, from its symbol on. The caller has
/// checked the margins and refilled the buffer.
pub inline fn straight_command(comptime claims: Claims, comptime space: fast.Space, loop: *Loop, literal_tables: *fast.LiteralTables, state: *State, phase: *Phase) Link {
    @setRuntimeSafety(!claims.unchecked_loop);
    const blocks = commands.blocks_of(state, .insert_copy);
    if (commands.needs_switch(state, .insert_copy)) return .command;
    const symbol = commands.insert_copy_symbol(loop.decode(!claims.unchecked_loop, &state.insert_copy_codes[blocks.type_current]));
    commands.take_element(blocks);
    const code = commands.command_codes[symbol];
    state.command.insert_code = code.insert_code;
    state.command.copy_code = code.copy_code;
    state.command.last_distance = symbol < constants.insert_copy_last_distance_symbols;
    if (code.extra_bits > loop.count) {
        phase.* = .command_extra;
        return .go_on;
    }
    return straight_extra_bits(claims, space, loop, literal_tables, state, phase, code);
}

/// The command's extra bits (RFC 7932 §5), which the buffer holds, then its literals or its
/// distance.
inline fn straight_extra_bits(comptime claims: Claims, comptime space: fast.Space, loop: *Loop, literal_tables: *fast.LiteralTables, state: *State, phase: *Phase, code: commands.CommandCode) Link {
    @setRuntimeSafety(!claims.unchecked_loop);
    const extra = fast.low_bits(loop.buffer, code.extra_bits);
    const insert_len = code.insert_base + @as(u32, @intCast(fast.low_bits(extra, code.insert_extra_bits)));
    // RFC 7932 §9.3: literals that would exceed MLEN; the checked path refuses them.
    if (insert_len > state.meta_block_left) {
        phase.* = .command_extra;
        return .stop;
    }
    loop.take(!claims.unchecked_loop, code.extra_bits);
    state.command.insert_left = insert_len;
    state.command.copy_len = code.copy_base + @as(u32, @intCast(extra >> code.insert_extra_bits));
    if (insert_len > 0) {
        phase.* = .literal;
        // The extra bits can leave the buffer short of a literal's code with the input's margin gone
        // behind them, and a run starts only with one or the other (`literals`): the checked path
        // takes the literals.
        if (loop.count < constants.code_len_max and !loop.has_input_margin(!claims.unchecked_loop)) return .stop;
        return straight_literals(claims, space, loop, literal_tables, state, phase);
    }
    // A command starts only while the meta-block has octets left, so no literal ends it here.
    assert(state.meta_block_left > 0);
    phase.* = .distance;
    return straight_distance(claims, space, loop, state, phase);
}

/// The command's literals when one run of the current block takes them all, then its distance and
/// copy as for a command of no literals; otherwise the link of the phase the literals stop at.
inline fn straight_literals(comptime claims: Claims, comptime space: fast.Space, loop: *Loop, literal_tables: *fast.LiteralTables, state: *State, phase: *Phase) Link {
    @setRuntimeSafety(!claims.unchecked_loop);
    if (commands.needs_switch(state, .literal)) return .literal;
    if (space == .each_write and loop.space(!claims.unchecked_loop) == 0) return .stop;
    literal_runs.literals(claims, space, loop, literal_tables, state, phase);
    if (phase.* != .distance) return .go_on;
    const link = fast.to_distance(claims, space, loop);
    if (link != .distance) return link;
    return straight_distance(claims, space, loop, state, phase);
}

/// The command's distance, and its copy when both are the common case; otherwise the link of the
/// phase the command stands at.
inline fn straight_distance(comptime claims: Claims, comptime space: fast.Space, loop: *Loop, state: *State, phase: *Phase) Link {
    @setRuntimeSafety(!claims.unchecked_loop);
    if (loop.count < distance_bits_max) {
        if (!loop.has_input_margin(!claims.unchecked_loop)) return .go_on;
        fast.refill(claims, loop);
    }
    const found = distance_of(claims, loop, state) orelse return .distance;
    const reach: u32 = @intCast(@min(state.window_distance_max, state_module.produced(state)));
    // RFC 7932 §4: a distance past the octets the reference can reach names a dictionary word.
    if (found.value > reach) return straight_word(claims, space, loop, state, phase, found, found.value - reach - 1);
    // A copy from the window or of more than a chunk, which the copy phase takes.
    if (found.value > loop.written or state.command.copy_len > constants.chunk_len_max) return .distance;
    // RFC 7932 §9.3: a copy length that would exceed MLEN; the checked path refuses it.
    if (state.command.copy_len > state.meta_block_left) return .stop;
    // Decision 32: below the margin, the space the copy's chunks store into; with less, the copy
    // phase takes the copy.
    if (space == .each_write and loop.space(!claims.unchecked_loop) < copies.stored_len_max(claims.chunk_copies, state.command.copy_len)) return .distance;
    // A distance code takes its element of the block even when it takes no bits.
    if (!state.command.last_distance) {
        loop.take(!claims.unchecked_loop, found.bit_count);
        if (builtin.is_test) loop.decoded += 1;
        commands.take_element(commands.blocks_of(state, .distance));
    }
    // RFC 7932 §4: the distance code 0 and the last distance a symbol below 128 reuses do not push
    // their distance to the ring of last distances.
    if (found.push) {
        std.mem.copyBackwards(u32, state.last_distances[1..], state.last_distances[0 .. state.last_distances.len - 1]);
        state.last_distances[0] = found.value;
    }
    const len = state.command.copy_len;
    copies.within(claims.chunk_copies, !claims.unchecked_loop, loop.output, loop.written, found.value, len);
    loop.wrote(!claims.unchecked_loop, len);
    fast.produce(!claims.unchecked_loop, state, len);
    phase.* = commands.after_copy(state);
    return .go_on;
}

/// The dictionary word `word_id` names (RFC 7932 §8), transformed straight into the output, which
/// ends the command; `stop` for a word the space lacks or a reference the checked path refuses.
inline fn straight_word(comptime claims: Claims, comptime space: fast.Space, loop: *Loop, state: *State, phase: *Phase, found: Found, word_id: u32) Link {
    @setRuntimeSafety(!claims.unchecked_loop);
    const len = words.word_straight(claims, space, loop, state, word_id) orelse return .stop;
    // A distance code takes its element of the block; the last distance a symbol below 128 reuses
    // takes no bits and no element (RFC 7932 §5).
    if (!state.command.last_distance) {
        loop.take(!claims.unchecked_loop, found.bit_count);
        if (builtin.is_test) loop.decoded += 1;
        commands.take_element(commands.blocks_of(state, .distance));
    }
    loop.wrote(!claims.unchecked_loop, len);
    fast.produce(!claims.unchecked_loop, state, len);
    phase.* = commands.after_copy(state);
    return .go_on;
}

/// A distance, the bits its code and extra bits take, and whether it goes into the ring.
const Found = struct { value: u32, bit_count: u32, push: bool };

/// The command's distance from the buffer, its bits not yet taken (RFC 7932 §4): the last distance
/// for a symbol below 128, or a distance code of the tree its block type and copy length pick.
/// Null for a distance whose block is spent, or which resolves to zero or less, both of which the
/// distance phase takes.
inline fn distance_of(comptime claims: Claims, loop: *const Loop, state: *State) ?Found {
    @setRuntimeSafety(!claims.unchecked_loop);
    // RFC 7932 §5: symbols below 128 reuse the last distance, and no distance code follows.
    if (state.command.last_distance) return .{ .value = state.last_distances[0], .bit_count = 0, .push = false };
    const blocks = commands.blocks_of(state, .distance);
    if (commands.needs_switch(state, .distance)) return null;
    const id = context.distance_id(state.command.copy_len);
    const tree = state.distance_context_map[@as(usize, blocks.type_current) * constants.distance_contexts_count + id];
    const symbol = state.distance_codes[tree].decode_whole(!claims.unchecked_loop, loop.buffer);
    const code: u32 = commands.distance_code(symbol.value);
    const extra_bits = commands.distance_extra_bits(state, code);
    const extra: u32 = @intCast(fast.low_bits(loop.buffer >> @intCast(symbol.len), extra_bits));
    const value = commands.distance_of(state, code, extra) catch return null;
    return .{ .value = value, .bit_count = symbol.len + extra_bits, .push = code != 0 };
}
