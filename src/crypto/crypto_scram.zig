//! `stdx.crypto.scram`: the parts of SCRAM-SHA-256 (RFC 5802, RFC 7677) that `stdx.crypto.hash` does
//! not hold: PBKDF2, a compare in constant time, base 64, and RFC 5929's tls-server-end-point.
//! SCRAM's H() and HMAC() are `crypto.hash.sha256` and `crypto.hash.hmac`. The type is also the
//! value's field `scram`, so a program calls `crypto.scram.pbkdf2_hmac_sha256(...)`, and each call that
//! hashes runs on the instructions the program's CPU features hold. chapulin builds the calls for a
//! host target alone, and on another each names that in a compile error.
const chapulin = @import("chapulin");
const chapulin_scram = chapulin.tcp.scram;
const init_file = @import("crypto_init.zig");
const Scram = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program does not read it.
description: init_file.Description(chapulin.tcp),

/// chapulin's names, which take no CPU value.
pub const sha256_len = chapulin_scram.sha256_len;
pub const tls_server_end_point_len_max = chapulin_scram.tls_server_end_point_len_max;
pub const pbkdf2_out_len_max = chapulin_scram.pbkdf2_out_len_max;
pub const Pbkdf2Options = chapulin_scram.Pbkdf2Options;
pub const timing_safe_eql = chapulin_scram.timing_safe_eql;
pub const base64_len = chapulin_scram.base64_len;
pub const base64_decoded_len_max = chapulin_scram.base64_decoded_len_max;
pub const base64_encode = chapulin_scram.base64_encode;
pub const base64_decode = chapulin_scram.base64_decode;

/// PBKDF2 with HMAC-SHA-256 (RFC 8018 §5.2), which SCRAM calls Hi(): it fills `out`. error.Invalid
/// for an iteration count of 0, an empty `out`, or one longer than `pbkdf2_out_len_max`.
pub fn pbkdf2_hmac_sha256(self: *const Scram, out: []u8, options: *const Pbkdf2Options) error{Invalid}!void {
    return chapulin_scram.pbkdf2_hmac_sha256(self.description.on_thread(), out, options);
}

/// The channel binding of a server's certificate in DER (RFC 5929 §4.1), in the first 32, 48 or 64
/// bytes of `out`. error.Invalid for bytes that are not one certificate, or for one whose signature
/// algorithm names no hash that RFC 5929 takes.
pub fn tls_server_end_point(self: *const Scram, out: *[tls_server_end_point_len_max]u8, certificate: []const u8) error{Invalid}![]u8 {
    return chapulin_scram.tls_server_end_point(self.description.on_thread(), out, certificate);
}

// Tests.

const std = @import("std");
const testing = std.testing;
const support = @import("crypto_session_test_support.zig");

test "PBKDF2 gives RFC 7914 §11's bytes" {
    var counter: support.Counter = .{};
    const context = counter.context();
    var expected: [64]u8 = undefined;
    _ = try std.fmt.hexToBytes(&expected, "55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc" ++
        "49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783");
    var key: [64]u8 = undefined;
    try context.scram.pbkdf2_hmac_sha256(&key, &.{ .password = "passwd", .salt = "salt", .iteration_count = 1 });
    try testing.expectEqualSlices(u8, &expected, &key);
    try testing.expectError(error.Invalid, context.scram.pbkdf2_hmac_sha256(&key, &.{ .password = "passwd", .salt = "salt", .iteration_count = 0 }));
}

test "the channel binding of a certificate signed with SHA-256 is its SHA-256" {
    var counter: support.Counter = .{};
    const context = counter.context();
    var identity: support.Identity = .{};
    try identity.load(context);
    var out: [tls_server_end_point_len_max]u8 = undefined;
    const binding = try context.scram.tls_server_end_point(&out, identity.chain.leaf());
    var digest: [sha256_len]u8 = undefined;
    try context.hash.sha256(&digest, identity.chain.leaf());
    try testing.expectEqualSlices(u8, &digest, binding);
    try testing.expectError(error.Invalid, context.scram.tls_server_end_point(&out, "no certificate"));
}
