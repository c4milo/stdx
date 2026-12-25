//! `stdx.crypto.dnssec`: the check of an RRSIG over a record set, and the digests of NSEC3 and DS
//! records (RFC 4034, RFC 5155), all chapulin's. The type is also the value's field `dnssec`, so a
//! program checks a signature with `crypto.dnssec.verify(...)`, and a hash starts with
//! `stdx.crypto.dnssec.Hash.init(crypto, ...)`. Each runs on the instructions the program's CPU
//! features hold. chapulin builds the calls for a host target alone, and on another each names that
//! in a compile error.
const chapulin = @import("chapulin");
const chapulin_dnssec = chapulin.tcp.dnssec;
const init_file = @import("crypto_init.zig");
const Context = init_file.Context;
const Dnssec = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program does not read it.
description: init_file.Description(chapulin.tcp),

/// The algorithm numbers of a DNSKEY, and the digest types of a DS record.
pub const Algorithm = chapulin_dnssec.Algorithm;
pub const DigestType = chapulin_dnssec.DigestType;

/// The longest digest, in bytes, which is the size of the buffer that `Hash.final` takes.
pub const digest_len_max = chapulin.tcp.c.CH_DNSSEC_DIGEST_MAX;

/// The hash of an RRSIG's signed data, or of a DS or an NSEC3 digest: an init, then `update`, then
/// `final`, whose digest `verify` takes.
pub const Hash = struct {
    inner: chapulin_dnssec.Hash,

    /// The hash of the data that `sig`, an RRSIG's signature, covers under `key`, the DNSKEY's key
    /// field. error.Invalid for ed25519 with a key that is not 32 bytes or a signature that is not 64.
    pub fn init(context: Context, algorithm: Algorithm, key: []const u8, sig: []const u8) error{Invalid}!Hash {
        return .{ .inner = try chapulin_dnssec.Hash.init(init_file.tcp_cpu(context), algorithm, key, sig) };
    }

    /// A plain hash, for a DS digest or an NSEC3 owner-name hash. error.Invalid for a description of
    /// the CPU that chapulin refuses, which `stdx.crypto.init` makes none of.
    pub fn init_digest(context: Context, digest_type: DigestType) error{Invalid}!Hash {
        return .{ .inner = try chapulin_dnssec.Hash.init_digest(init_file.tcp_cpu(context), digest_type) };
    }

    pub fn update(self: *Hash, bytes: []const u8) void {
        self.inner.update(bytes);
    }

    /// The digest of every byte added, in the first bytes of `out`. The state is wiped.
    pub fn final(self: *Hash, out: *[digest_len_max]u8) []const u8 {
        return self.inner.final(out);
    }
};

/// The signature `sig` over `digest` under `key`, the DNSKEY's key field as it arrived. error.Auth
/// for a signature the key does not verify, and error.Invalid for a digest of the wrong length or a
/// key chapulin refuses.
pub fn verify(self: *const Dnssec, algorithm: Algorithm, key: []const u8, digest: []const u8, sig: []const u8) error{ Auth, Invalid }!void {
    return chapulin_dnssec.verify(self.description.on_thread(), algorithm, key, digest, sig);
}

// Tests.

const std = @import("std");
const testing = std.testing;
const Counter = @import("crypto_session_test_support.zig").Counter;

/// An RRSIG's signed data stands here as any bytes: the calls hash what they get.
const signed_data = "the signed data of a record set";

test "a P-256 signature over a digest verifies, and a changed one does not" {
    var counter: Counter = .{};
    const context = counter.context();
    var key: chapulin.tcp.EcdsaP256Key = .{};
    defer key.wipe();
    try context.certificate_request.generate_key(&key);
    // An RRSIG of algorithm 13 holds r and s (RFC 6605 §4), and so does an ES256 signature.
    var signature: [64]u8 = undefined;
    _ = try context.jws.sign(&signature, .{ .es256 = &key.private_key }, signed_data);

    var hash = try Hash.init(context, .ecdsap256sha256, &key.public_key, &signature);
    hash.update(signed_data[0..5]);
    hash.update(signed_data[5..]);
    var digest_bytes: [digest_len_max]u8 = undefined;
    const digest = hash.final(&digest_bytes);
    try context.dnssec.verify(.ecdsap256sha256, &key.public_key, digest, &signature);
    signature[40] ^= 1;
    try testing.expectError(error.Auth, context.dnssec.verify(.ecdsap256sha256, &key.public_key, digest, &signature));
    try testing.expectError(error.Invalid, context.dnssec.verify(.ecdsap256sha256, &key.public_key, digest[0..31], &signature));
}

test "a DS digest is a plain hash" {
    var counter: Counter = .{};
    const context = counter.context();
    var hash = try Hash.init_digest(context, .sha256);
    hash.update(signed_data);
    var digest_bytes: [digest_len_max]u8 = undefined;
    var expected: [chapulin.tcp.hash.sha256_len]u8 = undefined;
    try context.hash.sha256(&expected, signed_data);
    try testing.expectEqualSlices(u8, &expected, hash.final(&digest_bytes));
}
