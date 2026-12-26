//! The examples of `src/rate_limit/README.md`: a small server that limits what strangers ask for.
//! Each `test` plays the clients of one example. `zig build readme-check` builds this file over the
//! module `stdx`, as a dependent's program builds, and runs its tests. No module imports it. Each Zig
//! block of the README is an excerpt of this file (`tools/readme_examples.zig`, decision 88 as
//! amended).
const std = @import("std");
const stdx = @import("stdx");
const testing = std.testing;

/// A network may start this many sign-ins at once.
const sign_ins_max: u32 = 600;
/// Then it may start one more in each half second.
const sign_in_ns: u64 = 500_000_000;
const SignInLimit = stdx.rate_limit.PerNetwork(.{ .permits_max = sign_ins_max, .permit_ns = sign_in_ns });

/// Whether the client at `address` may start a sign-in. `address` has 4 bytes for IPv4, or 16 for IPv6.
fn may_sign_in(limiter: *SignInLimit, address: []const u8, now_ns: u64) bool {
    const network: stdx.rate_limit.Network = .of(address);
    return network == .loopback or limiter.take(network, 1, now_ns);
}

/// What a request takes from the stock of its network.
const Cost = enum(u32) {
    /// It opens the page of a sign-in.
    sign_in = 1,
    /// It tries a code of 6 digits. A person types it once or twice, and a program tries them all.
    code_guess = 10,
};

/// Whether the client may ask for something with this cost. A sign-in and a guess share one stock.
fn may_ask(limiter: *SignInLimit, network: stdx.rate_limit.Network, cost: Cost, now_ns: u64) bool {
    return limiter.take(network, @intFromEnum(cost), now_ns);
}

/// The answers of the server, with their numbers in HTTP.
const Status = enum(u16) { ok = 200, too_many_requests = 429 };

/// The state of one thread of the server. No other thread reads it, so it needs no lock.
const Loop = struct {
    sign_ins: SignInLimit,
    refused_count: u64,

    /// `seed` is 8 bytes from the system's random source. Each loop gets others.
    fn init(loop: *Loop, seed: u64) void {
        loop.sign_ins.init(seed);
        loop.refused_count = 0;
    }

    /// Answers a request for the page of a sign-in. It asks the limiter before it does any work.
    fn answer(loop: *Loop, address: []const u8, now_ns: u64) Status {
        if (!may_sign_in(&loop.sign_ins, address, now_ns)) {
            // For the log. It counts, and names no address, since that tells where a person is.
            loop.refused_count += 1;
            return .too_many_requests;
        }
        return .ok;
    }
};

/// The network to count for a client that came through a proxy of yours. `connection` is the address of
/// the connection. `forwarded` is the client's address, as the proxy wrote it. Only a proxy that you
/// run may name it: a stranger who may write it has a new network for each request.
fn network_behind_proxy(connection: []const u8, forwarded: []const u8, proxy: []const u8) stdx.rate_limit.Network {
    return .of(if (std.mem.eql(u8, connection, proxy)) forwarded else connection);
}

/// Addresses of the networks that documents use (RFC 5737 §3).
const client = "\xc0\x00\x02\x01";
const other_client = "\xc0\x00\x02\x02";

test "a network gets its stock at once, and then a permit each half second" {
    var limiter: SignInLimit = undefined;
    limiter.init(1);
    const start_ns = 100 * sign_in_ns;
    for (0..sign_ins_max) |_| try testing.expect(may_sign_in(&limiter, client, start_ns));
    try testing.expect(!may_sign_in(&limiter, client, start_ns));
    try testing.expect(may_sign_in(&limiter, other_client, start_ns));
    try testing.expect(may_sign_in(&limiter, client, start_ns + sign_in_ns));
    try testing.expect(!may_sign_in(&limiter, client, start_ns + sign_in_ns));
    // The computer itself has no limit, because `may_sign_in` does not ask for it.
    for (0..sign_ins_max + 1) |_| try testing.expect(may_sign_in(&limiter, &.{ 127, 0, 0, 1 }, start_ns));
}

test "a limiter takes the memory that the README states" {
    // 8 bytes beside the table, in whole cache lines of 64 bytes.
    try testing.expectEqual(128 * 1024 + 64, @sizeOf(SignInLimit));
}

test "a guess at a code takes as much as 10 sign-ins" {
    var limiter: SignInLimit = undefined;
    limiter.init(1);
    const network: stdx.rate_limit.Network = .of(client);
    for (0..59) |_| try testing.expect(may_ask(&limiter, network, .code_guess, 0));
    for (0..10) |_| try testing.expect(may_ask(&limiter, network, .sign_in, 0));
    try testing.expect(!may_ask(&limiter, network, .code_guess, 0));
}

test "each loop has a stock for a network, and counts what it refused" {
    var loops: [2]Loop = undefined;
    for (&loops, 1..) |*loop, seed| loop.init(seed);
    for (0..sign_ins_max) |_| try testing.expectEqual(.ok, loops[0].answer(client, 0));
    for (0..3) |_| try testing.expectEqual(.too_many_requests, loops[0].answer(client, 0));
    try testing.expectEqual(3, loops[0].refused_count);
    try testing.expectEqual(.ok, loops[1].answer(client, 0));
    try testing.expectEqual(0, loops[1].refused_count);
}

test "only the proxy names the address of a client" {
    const proxy = [_]u8{ 198, 51, 100, 7 };
    const expected: stdx.rate_limit.Network = .of(client);
    try testing.expectEqual(expected, network_behind_proxy(&proxy, client, &proxy));
    try testing.expectEqual(expected, network_behind_proxy(client, other_client, &proxy));
}
