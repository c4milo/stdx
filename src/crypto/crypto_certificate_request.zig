//! `stdx.crypto.certificate_request`: what a program needs to ask an authority for a P-256
//! certificate, as an ACME client does (RFC 8555 §7.4): a new key pair, the PEM file of its private
//! key, and a PKCS #10 request (RFC 2986), all chapulin's (its decision 363). The type is also the
//! value's field `certificate_request`, so a program calls
//! `crypto.certificate_request.write(...)`. Each call draws what it needs from the value's random
//! source, and wipes it. chapulin builds the calls for a host target alone, and on another each names
//! that in a compile error.
const std = @import("std");
const chapulin = @import("chapulin");
const chapulin_request = chapulin.tcp.certificate_request;
const init_file = @import("crypto_init.zig");
const CertificateRequest = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program reads neither field.
description: init_file.Description(chapulin.tcp),
/// The program's random source, which each key and each signature's noise is drawn from.
random: chapulin.tcp.RandomSource,

/// The key pair, which `stdx.crypto.tls` names too: a server's identity holds one.
pub const Key = chapulin.tcp.EcdsaP256Key;
/// The length of a private key, a P-256 scalar, in bytes.
pub const private_key_len = @typeInfo(@FieldType(Key, "private_key")).array.len;
/// The length of a private key's PEM file, in bytes.
pub const key_pem_len = chapulin_request.key_pem_len;
/// The most names of one request, and the longest name, in bytes.
pub const names_max = chapulin_request.names_max;
pub const name_len_max = chapulin_request.name_len_max;
/// The bytes that hold any request of `names_count` names that are `names_len` bytes together.
pub const request_len_max = chapulin_request.room;

/// What `write` takes: the private key, and the names, as "example.com" or "*.example.com".
pub const WriteOptions = struct {
    private_key: *const [private_key_len]u8,
    names: []const []const u8,
};

/// A new key pair, in `key`. error.Invalid when the random source gives bytes that hold no key, as
/// one that writes zeros does, and `key` then holds zeros.
pub fn generate_key(self: *const CertificateRequest, key: *Key) error{Invalid}!void {
    var random: [chapulin_request.key_random_len]u8 = undefined;
    self.random.bytes(&random);
    defer std.crypto.secureZero(u8, &random);
    return chapulin_request.generate_key(self.description.on_thread(), &random, key);
}

/// The PEM file of `private_key`, in `pem`, which is as secret as the key and overlaps no byte of it.
/// error.Invalid for a key out of range, and `pem` then holds zeros.
pub fn key_to_pem(self: *const CertificateRequest, private_key: *const [private_key_len]u8, pem: *[key_pem_len]u8) error{Invalid}!void {
    return chapulin_request.key_to_pem(self.description.on_thread(), private_key, pem);
}

/// The key pair of a PEM file, in `key`, for a key that has no certificate yet. `tls.init_from_pem`
/// reads one that has, and checks it against the certificate.
pub fn key_from_pem(self: *const CertificateRequest, key: *Key, pem: []const u8) error{Invalid}!void {
    return key.init_from_pem(self.description.on_thread(), pem, null);
}

/// The DER of a request for a certificate of the key and the names, signed with the key: the start of
/// `der`, which `request_len_max` gives a length for and which overlaps no input. error.Cap for a `der` that is
/// too short. error.Invalid for a key out of range, no name, more than `names_max`, or a name that is
/// not a host name of two labels or more, or a wildcard of one.
pub fn write(self: *const CertificateRequest, der: []u8, options: *const WriteOptions) error{ Cap, Invalid }![]const u8 {
    var noise: [chapulin_request.noise_len]u8 = undefined;
    self.random.bytes(&noise);
    defer std.crypto.secureZero(u8, &noise);
    return chapulin_request.write(self.description.on_thread(), der, &.{
        .private_key = options.private_key,
        .noise = &noise,
        .names = options.names,
    });
}

// Tests.

const testing = std.testing;
const Counter = @import("crypto_session_test_support.zig").Counter;

test "a new key goes to its file and back, and signs a request" {
    var counter: Counter = .{};
    const context = counter.context();
    var key: Key = .{};
    defer key.wipe();
    try context.certificate_request.generate_key(&key);
    try testing.expectEqual(@as(u8, 1 + chapulin_request.key_random_len), counter.count);

    var pem: [key_pem_len]u8 = undefined;
    try context.certificate_request.key_to_pem(&key.private_key, &pem);
    try testing.expectStringStartsWith(&pem, "-----BEGIN PRIVATE KEY-----\n");
    var read: Key = .{};
    defer read.wipe();
    try context.certificate_request.key_from_pem(&read, &pem);
    try testing.expectEqualSlices(u8, &key.private_key, &read.private_key);
    try testing.expectEqualSlices(u8, &key.public_key, &read.public_key);

    const names = [_][]const u8{ "example.com", "*.example.com" };
    var der: [request_len_max(24, 2)]u8 = undefined;
    counter.count = 1;
    const request = try context.certificate_request.write(&der, &.{ .private_key = &key.private_key, .names = &names });
    try testing.expectEqual(@as(u8, 1 + chapulin_request.noise_len), counter.count);
    // The request holds the public key and each name, and its outer SEQUENCE is all of it.
    try testing.expectEqualSlices(u8, &.{ 0x30, 0x81, @intCast(request.len - 3) }, request[0..3]);
    try testing.expect(std.mem.indexOf(u8, request, &key.public_key) != null);
    for (names) |name| try testing.expect(std.mem.indexOf(u8, request, name) != null);

    try testing.expectError(error.Cap, context.certificate_request.write(der[0..100], &.{ .private_key = &key.private_key, .names = &names }));
    try testing.expectError(error.Invalid, context.certificate_request.write(&der, &.{ .private_key = &key.private_key, .names = &.{"192.0.2.1"} }));
}
