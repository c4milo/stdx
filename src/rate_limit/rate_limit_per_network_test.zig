//! The tests of the limiter.
const std = @import("std");
const constants = @import("constants.zig");
const rate_limit_per_network = @import("rate_limit_per_network.zig");
const Network = @import("rate_limit_network.zig").Network;

const testing = std.testing;
const second = 1_000_000_000;

const permit_ns: u64 = 500_000_000;
const permits_max = 60;
const networks_max = 1024;
const options: rate_limit_per_network.Options = .{ .networks_max = networks_max, .permits_max = permits_max, .permit_ns = permit_ns };
const Limiter = rate_limit_per_network.PerNetwork(options);
/// It has two sets, so many networks share one with their site.
const SmallLimiter = rate_limit_per_network.PerNetwork(.{ .networks_max = networks_small, .permits_max = permits_max, .permit_ns = permit_ns });
const networks_small = 16;
const seed = 0x9e37_79b9_7f4a_7c15;

fn ipv4(number: u32) Network {
    return @enumFromInt(number);
}

fn ipv6(site: u16, subnet: u16) Network {
    // The prefix of the addresses for examples (RFC 3849 §2).
    const documentation: u64 = 0x2001_0db8;
    const groups = @as(u32, site) << @bitSizeOf(u16) | subnet;
    return @enumFromInt(documentation << @bitSizeOf(u32) | groups);
}

/// How many times in a row `network` may take `permits`.
fn count_of(limiter: *Limiter, network: Network, permits: u32, now_ns: u64) usize {
    for (0..permits_max + 1) |count| if (!limiter.take(network, permits, now_ns)) return count;
    unreachable;
}

test "a network has a stock, which fills up again and never gets larger" {
    var limiter: Limiter = undefined;
    limiter.init(seed);
    const network = ipv4(1);
    const start = 5 * second;
    try testing.expectEqual(60, count_of(&limiter, network, 1, start));
    // Another network has its own.
    try testing.expectEqual(6, count_of(&limiter, ipv4(2), 10, start));
    try testing.expectEqual(0, count_of(&limiter, network, 1, start + second / 2 - 1));
    try testing.expectEqual(1, count_of(&limiter, network, 1, start + second / 2));
    try testing.expectEqual(5, count_of(&limiter, network, 1, start + 3 * second));
    try testing.expectEqual(60, count_of(&limiter, network, 1, start + 1_000_000 * second));
}

test "a refusal takes nothing" {
    var limiter: Limiter = undefined;
    limiter.init(seed);
    try testing.expect(limiter.take(ipv4(1), 55, second));
    for (0..100) |_| try testing.expect(!limiter.take(ipv4(1), 6, second));
    try testing.expect(limiter.take(ipv4(1), 5, second));
    // The site refuses this one, and its own stock stays whole.
    for (1..9) |subnet| try testing.expect(limiter.take(ipv6(7, @intCast(subnet)), 60, second));
    try testing.expect(!limiter.take(ipv6(7, 9), 60, second));
    try testing.expect(limiter.take(ipv6(7, 9), 60, 31 * second));
}

test "the networks of one IPv6 site share a larger stock" {
    var limiter: Limiter = undefined;
    limiter.init(seed);
    var count: usize = 0;
    for (0..40) |subnet| count += count_of(&limiter, ipv6(7, @intCast(subnet)), 1, second);
    try testing.expectEqual(constants.site_share * permits_max, count);
    // A neighbor of the site has a stock of its own.
    try testing.expectEqual(60, count_of(&limiter, ipv6(8, 0), 1, second));
}

test "a full table refuses no new network, and forgets the ones that asked least" {
    var limiter: Limiter = undefined;
    limiter.init(seed);
    const greediest = ipv4(0xcb00_7109);
    _ = count_of(&limiter, greediest, 1, second);
    for (0..4 * networks_max) |index| try testing.expect(limiter.take(ipv4(@intCast(0x0a00_0000 + index)), 1, second));
    try testing.expect(!limiter.take(greediest, 1, second));
    // Each new one has a full stock, also where the slot that it gets had none left.
    for (0..2 * networks_max) |index| {
        try testing.expect(limiter.take(ipv4(@intCast(0x0b00_0000 + index)), permits_max, second));
    }
}

test "a full table keeps the stocks of a network and of its site, also when they share a set" {
    var limiter: SmallLimiter = undefined;
    for (0..100) |subnet| {
        limiter.init(seed);
        for (0..64) |index| _ = limiter.take(ipv4(@intCast(index)), permits_max, second);
        var count: usize = 0;
        for (0..2 * permits_max) |_| count += @intFromBool(limiter.take(ipv6(7, @intCast(subnet)), 1, second));
        try testing.expectEqual(permits_max, count);
    }
}

test "the networks of one site do not take the place of the site" {
    for (0..100) |round| {
        var limiter: SmallLimiter = undefined;
        limiter.init(std.hash.int(@as(u64, round)));
        var count: usize = 0;
        for (0..1000) |subnet| count += @intFromBool(limiter.take(ipv6(7, @intCast(subnet)), permits_max, second));
        try testing.expectEqual(constants.site_share, count);
    }
}

test "the slowest and the fastest limits stay within 64 bits" {
    var slow: rate_limit_per_network.PerNetwork(.{ .networks_max = 16, .permits_max = 2, .permit_ns = constants.fill_ns_max / 2 - constants.site_share }) = undefined;
    slow.init(seed);
    const last = constants.fill_ns_max;
    try testing.expect(slow.take(ipv4(1), 2, last));
    try testing.expect(!slow.take(ipv4(1), 1, last));
    var fast: rate_limit_per_network.PerNetwork(.{ .networks_max = 16, .permits_max = 1, .permit_ns = 1 }) = undefined;
    fast.init(seed);
    // A permit takes 8 ns at least, so that a site can give an eighth of it.
    try testing.expect(fast.take(ipv6(7, 1), 1, 100));
    try testing.expect(!fast.take(ipv6(7, 1), 1, 107));
    try testing.expect(fast.take(ipv6(7, 1), 1, 108));
}

/// A stock as a person would count it: permits that come back one after another, each a whole
/// `permit_ns` later.
const Model = struct {
    /// What is left, in nanoseconds of the time that fills it.
    left_ns: u64,
    at_ns: u64 = 0,
    size_ns: u64,

    fn init(shares: u64) Model {
        const size_ns = shares * permits_max * permit_ns;
        return .{ .left_ns = size_ns, .size_ns = size_ns };
    }

    fn fill(model: *Model, now_ns: u64, shares: u64) void {
        model.left_ns = @min(model.size_ns, model.left_ns + shares * (now_ns - model.at_ns));
        model.at_ns = now_ns;
    }
};

/// Numbers that look random, and are the same in each run.
const Drawn = struct {
    count: u64 = 0,

    fn below(drawn: *Drawn, bound: u64) u64 {
        drawn.count += 1;
        return std.hash.int(drawn.count) % bound;
    }
};

test "drawn requests get what a stock that counts permits gives" {
    var drawn: Drawn = .{};
    for (0..200) |_| {
        var limiter: Limiter = undefined;
        limiter.init(drawn.below(std.math.maxInt(u64)));
        var own: [12]Model = @splat(.init(1));
        var site: Model = .init(constants.site_share);
        var now_ns: u64 = drawn.below(1 << 40);
        for (0..500) |_| {
            now_ns += drawn.below(2) * drawn.below(2 * second);
            const subnet = drawn.below(own.len);
            const permits: u32 = @intCast(drawn.below(21));
            own[subnet].fill(now_ns, 1);
            site.fill(now_ns, constants.site_share);
            const cost_ns = permits * permit_ns;
            const expected = own[subnet].left_ns >= cost_ns and site.left_ns >= cost_ns;
            if (expected) {
                own[subnet].left_ns -= cost_ns;
                site.left_ns -= cost_ns;
            }
            try testing.expectEqual(expected, limiter.take(ipv6(7, @intCast(subnet)), permits, now_ns));
        }
    }
}
