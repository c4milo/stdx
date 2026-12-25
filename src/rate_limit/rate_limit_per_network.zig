//! A limit of how often each network may ask, in a table of a fixed size.
//!
//! A network has a stock of permits that fills up at an even rate. The table keeps one number for
//! it: the time when the stock is full again. The "generic cell rate algorithm" of ATM Forum TM 4.0
//! §4.4.2 is the same idea. So no work happens between two requests, and a network whose stock is
//! full needs no place.
const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const Network = @import("rate_limit_network.zig").Network;

pub const Options = struct {
    /// The networks that the table remembers: a power of two, and 16 or more. An IPv6 site takes one
    /// more place beside its networks.
    networks_max: usize = 8192,
    /// The permits of a full stock: what a network may take at once.
    permits_max: u32,
    /// The time in which a stock gets one permit back. For 2 permits a second it is
    /// `std.time.ns_per_s / 2`. The limiter rounds it up to a multiple of 8 ns.
    permit_ns: u64,
};

const Slot = struct {
    network: Network,
    /// When the stock of `network` is full again. After that time, the slot is free.
    full_at_ns: u64,
};

/// A limiter for one thread. It takes 16 bytes for each network, and no call allocates or waits.
pub fn PerNetwork(comptime options: Options) type {
    comptime {
        assert(std.math.isPowerOfTwo(options.networks_max) and options.networks_max > constants.ways);
        assert(options.permits_max > 0 and options.permit_ns > 0);
        assert(options.permit_ns <= constants.fill_ns_max / options.permits_max - constants.site_share);
    }
    const sets = options.networks_max / constants.ways;
    // The first bits of a product depend on all the bits of a network.
    const set_shift = @clz(@as(u64, sets - 1));
    // A site gives an eighth of each permit, so the time of a permit is a multiple of that share.
    const permit_ns = std.mem.alignForward(u64, options.permit_ns, constants.site_share);

    return struct {
        const Self = @This();
        const stock_ns = options.permits_max * permit_ns;

        slots: [sets][constants.ways]Slot align(constants.cache_line_len),
        /// Odd, so each network keeps a number of its own.
        factor: u64,

        /// `seed` is 8 random bytes that nobody else knows. Without them, a stranger could pick
        /// networks that share one set, and fill it.
        pub fn init(limiter: *Self, seed: u64) void {
            for (&limiter.slots) |*set| set.* = @splat(.{ .network = .loopback, .full_at_ns = 0 });
            limiter.factor = seed | 1;
        }

        /// Takes `permits` from the stock of `network`, or gives false and takes nothing when it
        /// has fewer. The stock of its IPv6 site must have them too, and is `site_share` times as
        /// large.
        ///
        /// `now_ns` is the time of a clock that never goes back, and 2^62 at most, which the time since
        /// 1970 reaches in 2116. `permits` is `permits_max` at most. A caller that computes it from what
        /// a client sent must bound it first.
        pub fn take(limiter: *Self, network: Network, permits: u32, now_ns: u64) bool {
            assert(permits <= options.permits_max);
            assert(now_ns <= constants.fill_ns_max);
            const cost_ns = permits * permit_ns;
            const site = network.site();
            const own_slot = find(limiter.set_of(network), network, site);
            const own_before = own_slot.*;
            const own_full_at_ns = full_after(own_slot, network, cost_ns, stock_ns, now_ns) orelse return false;
            own_slot.* = .{ .network = network, .full_at_ns = own_full_at_ns };
            if (site == network) return true;
            const site_slot = find(limiter.set_of(site), site, network);
            const site_full_at_ns = full_after(site_slot, site, cost_ns / constants.site_share, stock_ns, now_ns) orelse {
                own_slot.* = own_before;
                return false;
            };
            site_slot.* = .{ .network = site, .full_at_ns = site_full_at_ns };
            return true;
        }

        fn set_of(limiter: *Self, network: Network) *[constants.ways]Slot {
            return &limiter.slots[@intCast(@intFromEnum(network) *% limiter.factor >> set_shift)];
        }
    };
}

/// The slot of `network` in its set, or the one that it can have: that of the network with the
/// fullest stock. So a full table forgets the network that asked least, and it never refuses one
/// because it is full.
///
/// It never gives the slot of `kept`. A network and its site can share a set. If each could take the
/// slot of the other, both would start again with a full stock at each request.
fn find(set: *[constants.ways]Slot, network: Network, kept: Network) *Slot {
    var fullest = if (set[0].network == kept) &set[1] else &set[0];
    for (set) |*slot| {
        if (slot.network == network) return slot;
        if (slot.network != kept and slot.full_at_ns < fullest.full_at_ns) fullest = slot;
    }
    return fullest;
}

/// When a stock of `stock_ns` is full again after it gave `cost_ns`, or null when it has less than
/// that.
fn full_after(slot: *const Slot, network: Network, cost_ns: u64, stock_ns: u64, now_ns: u64) ?u64 {
    const full_at_ns = if (slot.network == network) @max(slot.full_at_ns, now_ns) else now_ns;
    const later_ns = full_at_ns + cost_ns;
    return if (later_ns - now_ns > stock_ns) null else later_ns;
}

test {
    _ = @import("rate_limit_per_network_test.zig");
}
