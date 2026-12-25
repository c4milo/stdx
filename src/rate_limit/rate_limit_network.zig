//! The network that an address belongs to, as one number.
const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");

/// The network of a client: a whole IPv4 address, or the first 64 bits of an IPv6 one. One computer
/// has all the addresses of its IPv6 network, so a limit for each of them would be none.
pub const Network = enum(u64) {
    /// The computer that the program runs on. A program that puts a proxy on the same computer sees
    /// each client as this network. The number starts as a multicast address does, and no packet
    /// comes from one (RFC 4291 §2.7).
    loopback = std.math.maxInt(u64),
    /// An IPv4 address has zeros in the first half of its number. So has the prefix `::/32` of
    /// IPv6, which no client on the internet has: `::/8` is reserved (RFC 4291 §4).
    _,

    const site_mark: u64 = constants.site_first << @bitSizeOf(u64) - @bitSizeOf(u16);
    const first_byte_shift = @bitSizeOf(u64) - @bitSizeOf(u8);

    /// `address` has the 4 bytes of an IPv4 address or the 16 of an IPv6 one, first byte first. A
    /// client whose address nobody knows has no network, so the caller looks at that first.
    pub fn of(address: []const u8) Network {
        if (address.len == constants.ipv4_len) return of_ipv4(address[0..constants.ipv4_len]);
        assert(address.len == constants.ipv6_len);
        // An IPv4 client of a socket that serves both (RFC 4291 §2.5.5.2).
        const mapped = constants.mapped_prefix;
        if (std.mem.startsWith(u8, address, mapped)) return of_ipv4(address[mapped.len..][0..constants.ipv4_len]);
        // `::1` (RFC 4291 §2.5.3).
        if (std.mem.eql(u8, address, constants.ipv6_loopback)) return .loopback;
        const network: Network = @enumFromInt(std.mem.readInt(u64, address[0..constants.ipv6_network_len], .big));
        return if (network.is_multicast()) multicast else network;
    }

    fn of_ipv4(address: *const [constants.ipv4_len]u8) Network {
        // 127.0.0.0/8 (RFC 1122 §3.2.1.3).
        if (address[0] == constants.ipv4_loopback_first) return .loopback;
        return @enumFromInt(std.mem.readInt(u32, address, .big));
    }

    /// Whether the number is that of a multicast address, which the marks above use too.
    fn is_multicast(network: Network) bool {
        return @intFromEnum(network) >> first_byte_shift == constants.multicast_first;
    }

    /// The one network of all multicast addresses, `ff00::/8`. A host drops a packet from one (RFC
    /// 4291 §2.7), so a client that has it is a mistake of the caller, and gets a limit all the
    /// same.
    const multicast: Network = @enumFromInt(constants.multicast_first << first_byte_shift);

    /// The first 48 bits of an IPv6 network, which one customer can have whole (RFC 6177 §2). Any
    /// other network is its own site.
    pub fn site(network: Network) Network {
        const number = @intFromEnum(network);
        if (number >> @bitSizeOf(u32) == 0 or network.is_multicast()) return network;
        return @enumFromInt(site_mark | number >> constants.subnet_bits);
    }
};

const testing = std.testing;

fn ipv6(comptime groups: [constants.ipv6_len / @sizeOf(u16)]u16) [constants.ipv6_len]u8 {
    var big_endian = groups;
    for (&big_endian) |*group| group.* = std.mem.nativeToBig(u16, group.*);
    return @bitCast(big_endian);
}

test "an IPv4 address is a network, and its own site" {
    const network: Network = .of(&.{ 192, 0, 2, 7 });
    try testing.expectEqual(0xc000_0207, @intFromEnum(network));
    try testing.expectEqual(network, network.site());
    try testing.expect(network != Network.of(&.{ 192, 0, 2, 8 }));
    try testing.expectEqual(network, Network.of(&ipv6(.{ 0, 0, 0, 0, 0, 0xffff, 0xc000, 0x0207 })));
}

test "the first half of an IPv6 address is a network, and its first 48 bits a site" {
    const network: Network = .of(&ipv6(.{ 0x2001, 0xdb8, 7, 1, 1, 2, 3, 4 }));
    try testing.expectEqual(network, Network.of(&ipv6(.{ 0x2001, 0xdb8, 7, 1, 5, 6, 7, 8 })));
    // The first bit of the fourth group is no part of the site.
    const neighbor: Network = .of(&ipv6(.{ 0x2001, 0xdb8, 7, 0x8001, 1, 2, 3, 4 }));
    try testing.expect(network != neighbor);
    try testing.expect(network != network.site());
    try testing.expectEqual(network.site(), neighbor.site());
    try testing.expect(network.site() != Network.of(&ipv6(.{ 0x2001, 0xdb8, 8, 1, 1, 2, 3, 4 })).site());
    try testing.expectEqual(network.site(), network.site().site());
    // The first and the last bit of the third group belong to the site.
    inline for ([_]u16{ 0x8007, 6 }) |group| {
        try testing.expect(network.site() != Network.of(&ipv6(.{ 0x2001, 0xdb8, group, 1, 1, 2, 3, 4 })).site());
    }
}

test "each address of the computer itself is the loopback network" {
    for ([_][]const u8{ &.{ 127, 0, 0, 1 }, &.{ 127, 9, 8, 7 }, &ipv6(.{ 0, 0, 0, 0, 0, 0, 0, 1 }), &ipv6(.{ 0, 0, 0, 0, 0, 0xffff, 0x7f00, 1 }) }) |address| {
        try testing.expectEqual(.loopback, Network.of(address));
    }
    try testing.expectEqual(.loopback, Network.loopback.site());
    // Its neighbors are networks as any other.
    for ([_][]const u8{ &.{ 126, 0, 0, 1 }, &.{ 128, 0, 0, 1 }, &ipv6(@splat(0)), &ipv6(.{ 0, 0, 0, 0, 0, 0, 0, 2 }) }) |address| {
        try testing.expect(Network.of(address) != .loopback);
    }
}

test "no address has the number of a mark" {
    for ([_]u16{ 0xff00, 0xff02, 0xfffe, 0xffff }) |first| {
        var address: [constants.ipv6_len]u8 = @splat(0xff);
        std.mem.writeInt(u16, address[0..2], first, .big);
        for ([_]u8{ 0xff, 0xfe, 0 }) |last| {
            address[7] = last;
            try testing.expectEqual(Network.multicast, Network.of(&address));
        }
    }
    try testing.expectEqual(Network.multicast, Network.multicast.site());
}
