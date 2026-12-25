//! Proofs of `rate_limit` with sapo under CBMC (decision 97 as amended): each holds for every address,
//! every time, every cost and every table that a limiter can hold. Only `zig build verify` compiles
//! this file. The limiter here has two sets, which is the smallest table.
const std = @import("std");
const sapo = @import("sapo");
const constants = @import("constants.zig");
const rate_limit = @import("rate_limit.zig");
const Network = rate_limit.Network;

const permits_max = 600;
const permit_ns = 500_000_000;
const stock_ns = permits_max * permit_ns;
const networks_max = 16;
const Limiter = rate_limit.PerNetwork(.{ .networks_max = networks_max, .permits_max = permits_max, .permit_ns = permit_ns });

/// The last time that a caller may pass: 146 years.
const last_ns = constants.fill_ns_max;

/// The passes past the slots of the table: the test that ends the loop, and one to spare.
const unwind_margin = 2;

/// Each search may give any slot of its set, so the formula of a table takes 1.8 GiB.
const table_memory_mib = 3072;

const table_loops: sapo.Options = .{
    .unwind = networks_max + unwind_margin,
    .solver = .cadical,
    .memory_mib = table_memory_mib,
};

const Ipv4 = [constants.ipv4_len]u8;
const Ipv6 = [constants.ipv6_len]u8;

fn slot_of(limiter: *Limiter, index: usize) *@TypeOf(limiter.slots[0][0]) {
    const ways = limiter.slots[0].len;
    return &limiter.slots[index / ways][index % ways];
}

/// A table with any networks, whose stocks are no emptier than empty at `now_ns`. The factor picks the
/// set of a network, and with 1 the first bit of its number does. Each set is still one of any slots.
fn fill(limiter: *Limiter, now_ns: u64) void {
    limiter.factor = 1;
    for (0..networks_max) |index| {
        const full_at_ns = sapo.any(u64);
        sapo.assume(full_at_ns <= now_ns + stock_ns);
        slot_of(limiter, index).* = .{ .network = @enumFromInt(sapo.any(u64)), .full_at_ns = full_at_ns };
    }
}

/// After each call, at each place, the stock is no emptier than empty. A refusal changes no slot.
pub fn proof_take() void {
    const now_ns = sapo.any(u64);
    sapo.assume(now_ns <= last_ns);
    var limiter: Limiter = undefined;
    fill(&limiter, now_ns);
    const index = sapo.any(usize);
    sapo.assume(index < networks_max);
    const before = slot_of(&limiter, index).*;
    const network: Network = .of(&sapo.any(Ipv6));
    const permits = sapo.any(u32);
    sapo.assume(permits <= permits_max);
    const is_taken = limiter.take(network, permits, now_ns);
    const after = slot_of(&limiter, index).*;
    sapo.assert(after.full_at_ns <= now_ns + stock_ns, "no stock is emptier than empty");
    if (is_taken) return;
    sapo.assert(after.network == before.network and after.full_at_ns == before.full_at_ns, "a refusal changes no slot");
}

pub const proof_take_options = table_loops;

/// A request that gets its permits is in the table, as a cost of its network and as one of its site. So
/// neither takes the place of the other.
pub fn proof_take_is_kept() void {
    const now_ns = sapo.any(u64);
    sapo.assume(now_ns <= last_ns);
    var limiter: Limiter = undefined;
    fill(&limiter, now_ns);
    const network: Network = .of(&sapo.any(Ipv6));
    const permits = sapo.any(u32);
    sapo.assume(permits <= permits_max);
    if (!limiter.take(network, permits, now_ns)) return;
    const cost_ns = permits * @as(u64, permit_ns);
    sapo.assert(is_kept(&limiter, network, now_ns + cost_ns), "the table holds the cost of the network");
    const site = network.site();
    const share_ns = if (site == network) cost_ns else cost_ns / constants.site_share;
    sapo.assert(is_kept(&limiter, site, now_ns + share_ns), "the table holds the cost of the site");
}

pub const proof_take_is_kept_options = table_loops;

/// Whether a slot of `network` is full again at `full_at_ns` or later.
fn is_kept(limiter: *Limiter, network: Network, full_at_ns: u64) bool {
    for (0..networks_max) |index| {
        const slot = slot_of(limiter, index);
        if (slot.network == network and slot.full_at_ns >= full_at_ns) return true;
    }
    return false;
}

/// A network that the table does not hold gets a full stock, whatever the others asked.
pub fn proof_new_network() void {
    const now_ns = sapo.any(u64);
    sapo.assume(now_ns <= last_ns);
    var limiter: Limiter = undefined;
    fill(&limiter, now_ns);
    const network: Network = .of(&sapo.any(Ipv6));
    for (0..networks_max) |index| {
        const held = slot_of(&limiter, index).network;
        sapo.assume(held != network and held != network.site());
    }
    sapo.assert(limiter.take(network, permits_max, now_ns), "a full table refuses no new network");
}

pub const proof_new_network_options = table_loops;

/// A site is its own site, and the loopback network holds the addresses of
/// RFC 1122 §3.2.1.3 and RFC 4291 §2.5.3 alone.
pub fn proof_network_of_ipv6() void {
    const address = sapo.any(Ipv6);
    const network: Network = .of(&address);
    sapo.assert(network.site().site() == network.site(), "a site is its own site");
    const is_loopback = std.mem.eql(u8, &address, constants.ipv6_loopback) or
        std.mem.startsWith(u8, &address, constants.mapped_prefix ++ .{constants.ipv4_loopback_first});
    sapo.assert((network == .loopback) == is_loopback, "the loopback network holds its addresses alone");
}

/// An IPv4 address has the network of the IPv6 address that holds it (RFC 4291 §2.5.5.2), and two
/// addresses have two networks, but for those of the computer itself.
pub fn proof_network_of_ipv4() void {
    const address = sapo.any(Ipv4);
    const network: Network = .of(&address);
    sapo.assert(network == Network.of(constants.mapped_prefix ++ address), "the mapped address has the same network");
    const other = sapo.any(Ipv4);
    if (network != Network.of(&other)) return;
    sapo.assert(network == .loopback or std.mem.eql(u8, &address, &other), "an address is a network");
}
