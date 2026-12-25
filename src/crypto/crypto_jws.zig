//! `stdx.crypto.jws`: JSON Web Signatures, RS256, ES256 and EdDSA checks and signatures, and
//! base64url (RFC 7515, RFC 7518 §3.1, RFC 8037 §3.1). The type is also the value's field `jws`,
//! so a program checks a signature with `crypto.jws.verify(...)`, and signs with
//! `crypto.jws.sign(&out, key, input)`, which draws chapulin's 32 bytes of noise from the value's
//! random source (decision 87 as amended on 2026-11-25, 2026-11-26 and 2026-12-25).
//! chapulin builds the signature for a host object with a server role, and on another target it
//! names that in a compile error.
const std = @import("std");
const chapulin = @import("chapulin");
const init_file = @import("crypto_init.zig");
const Jws = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program reads neither field.
description: init_file.Description(chapulin.tcp),
/// The program's random source, which each signature's noise is drawn from.
random: chapulin.tcp.RandomSource,

/// chapulin's names, which take no CPU value and no random source.
pub const Algorithm = chapulin.tcp.jws.Algorithm;
pub const PrivateKey = chapulin.tcp.jws.PrivateKey;
pub const base64url_len = chapulin.tcp.jws.base64url_len;
pub const base64url_decoded_len_max = chapulin.tcp.jws.base64url_decoded_len_max;
pub const base64url_encode = chapulin.tcp.jws.base64url_encode;
pub const base64url_decode = chapulin.tcp.jws.base64url_decode;

/// What `verify` takes. A caller names each field, so no two slices change places.
pub const VerifyOptions = struct {
    /// The algorithm of the key's own configuration, never the token header's word alone.
    algorithm: Algorithm,
    /// The public key in the algorithm's form: RFC 3110's form for rs256, X then Y for es256, and
    /// the 32-byte key for eddsa.
    key: []const u8,
    /// The JWS Signing Input: the token's first two parts and the '.' between them (RFC 7515 §5.2).
    input: []const u8,
    /// The signature, after `base64url_decode`.
    signature: []const u8,
};

/// The signature over the input under the key. error.Auth for a signature that the key does not
/// verify, one of the wrong length among them, and error.Invalid for a key chapulin refuses.
pub fn verify(self: *const Jws, options: *const VerifyOptions) error{ Auth, Invalid }!void {
    return chapulin.tcp.jws.verify(&.{
        .cpu = self.description.on_thread(),
        .algorithm = options.algorithm,
        .key = options.key,
        .input = options.input,
        .signature = options.signature,
    });
}

/// The noise each signature draws, in bytes: chapulin's `CH_JWS_NOISE_LEN`.
const noise_len = chapulin.tcp.c.CH_JWS_NOISE_LEN;

/// The signature of `input`, the JWS Signing Input, under `key`, in the first bytes of `out`.
/// error.Cap when `out` is shorter than the signature, and error.Invalid for a key chapulin
/// refuses. The noise is wiped before the call returns.
pub fn sign(self: *const Jws, out: []u8, key: PrivateKey, input: []const u8) error{ Cap, Invalid }![]u8 {
    var noise: [noise_len]u8 = undefined;
    self.random.bytes(&noise);
    defer std.crypto.secureZero(u8, &noise);
    return chapulin.tcp.jws.sign(out, &.{ .cpu = self.description.on_thread(), .key = key, .noise = &noise, .input = input });
}

// Tests.

const testing = std.testing;
const Counter = @import("crypto_session_test_support.zig").Counter;

test "a signature draws its noise from the context's random source" {
    var counter: Counter = .{};
    const context = counter.context();
    // A P-256 scalar of 1, which every key check takes.
    var scalar = [_]u8{0} ** 32;
    scalar[31] = 1;
    var signature: [64]u8 = undefined;
    const written = try context.jws.sign(&signature, .{ .es256 = &scalar }, "e30.e30");
    try testing.expectEqual(@as(usize, 64), written.len);
    try testing.expectEqual(@as(u8, 1 + noise_len), counter.count);
    try testing.expectError(error.Cap, context.jws.sign(signature[0..8], .{ .es256 = &scalar }, "e30.e30"));
}

test "a signature verifies under its key alone" {
    var counter: Counter = .{};
    const context = counter.context();
    var key: chapulin.tcp.EcdsaP256Key = .{};
    defer key.wipe();
    try context.certificate_request.generate_key(&key);
    var signature: [64]u8 = undefined;
    _ = try context.jws.sign(&signature, .{ .es256 = &key.private_key }, "e30.e30");
    try context.jws.verify(&.{ .algorithm = .es256, .key = &key.public_key, .input = "e30.e30", .signature = &signature });
    try testing.expectError(error.Auth, context.jws.verify(&.{ .algorithm = .es256, .key = &key.public_key, .input = "e30.e31", .signature = &signature }));
    try testing.expectError(error.Invalid, context.jws.verify(&.{ .algorithm = .es256, .key = key.public_key[0..63], .input = "e30.e30", .signature = &signature }));
}
