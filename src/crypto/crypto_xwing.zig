//! `stdx.crypto.xwing`: X-Wing, a key encapsulation mechanism made to resist a quantum computer
//! (draft-connolly-cfrg-xwing-kem-10, chapulin's decision 370). It combines ML-KEM-768 and X25519, and
//! HPKE names it MLKEM768-X25519. The type is also the value's field `xwing`, so a program calls
//! `crypto.xwing.encapsulate(...)`. Each key and each shared secret comes from the value's random
//! source. No two arguments of a call may share a byte, which each call asserts. chapulin builds the
//! calls for a host target alone, and on another each names that in a compile error.
const chapulin = @import("chapulin");
const chapulin_xwing = chapulin.tcp.xwing;
const init_file = @import("crypto_init.zig");
const overlap = @import("crypto_overlap.zig");
const Xwing = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program reads neither field.
description: init_file.Description(chapulin.tcp),
/// The program's random source, which each key and each shared secret is drawn from.
random: chapulin.tcp.RandomSource,

/// The lengths of the two keys, of a ciphertext and of a shared secret, in bytes.
pub const decapsulation_key_len = chapulin_xwing.decapsulation_key_len;
pub const encapsulation_key_len = chapulin_xwing.encapsulation_key_len;
pub const ciphertext_len = chapulin_xwing.ciphertext_len;
pub const shared_secret_len = chapulin_xwing.shared_secret_len;

/// A new key pair. The decapsulation key is secret, and the program wipes it. The encapsulation key is
/// public.
pub fn generate_key(self: *const Xwing, decapsulation_key: *[decapsulation_key_len]u8, public: *[encapsulation_key_len]u8) void {
    overlap.assert_apart(&.{ decapsulation_key, public }, &.{});
    self.random.bytes(decapsulation_key);
    self.encapsulation_key(public, decapsulation_key);
}

/// The public key of a decapsulation key that the program kept.
pub fn encapsulation_key(self: *const Xwing, public: *[encapsulation_key_len]u8, decapsulation_key: *const [decapsulation_key_len]u8) void {
    overlap.assert_apart(&.{public}, &.{decapsulation_key});
    // chapulin refuses a description of the CPU alone, and `init` makes none that it refuses.
    chapulin_xwing.encapsulation_key(self.description.on_thread(), public, decapsulation_key) catch unreachable;
}

/// A new shared secret, and the ciphertext that gives it to the holder of the decapsulation key.
/// error.Invalid for a key that no key pair has, and then both outputs hold zeros.
pub fn encapsulate(self: *const Xwing, ciphertext: *[ciphertext_len]u8, shared_secret: *[shared_secret_len]u8, public: *const [encapsulation_key_len]u8) error{Invalid}!void {
    overlap.assert_apart(&.{ ciphertext, shared_secret }, &.{public});
    var random: [chapulin_xwing.random_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &random);
    self.random.bytes(&random);
    return chapulin_xwing.encapsulate(self.description.on_thread(), ciphertext, shared_secret, public, &random);
}

/// The shared secret of a ciphertext. A ciphertext for another key gives another secret and no error, so
/// the cipher that takes the secret refuses the message. error.Invalid for a ciphertext that no
/// encapsulation makes, and then `shared_secret` holds zeros.
pub fn decapsulate(self: *const Xwing, shared_secret: *[shared_secret_len]u8, ciphertext: *const [ciphertext_len]u8, decapsulation_key: *const [decapsulation_key_len]u8) error{Invalid}!void {
    overlap.assert_apart(&.{shared_secret}, &.{ ciphertext, decapsulation_key });
    return chapulin_xwing.decapsulate(self.description.on_thread(), shared_secret, ciphertext, decapsulation_key);
}

const std = @import("std");

// Tests.

const testing = std.testing;
const Counter = @import("crypto_session_test_support.zig").Counter;

test "a shared secret reaches the holder of the key, and no other" {
    var counter: Counter = .{};
    const context = counter.context();
    var keys: [2][decapsulation_key_len]u8 = undefined;
    var publics: [2][encapsulation_key_len]u8 = undefined;
    for (&keys, &publics) |*key, *public| context.xwing.generate_key(key, public);
    try testing.expect(!std.mem.eql(u8, &keys[0], &keys[1]));
    // std's own mechanism gives the same public key from the same bytes.
    const Reference = std.crypto.kem.hybrid.MlKem768X25519;
    const reference = try Reference.KeyPair.generateDeterministic(keys[0]);
    try testing.expectEqualSlices(u8, &reference.public_key.toBytes(), &publics[0]);

    var ciphertexts: [2][ciphertext_len]u8 = undefined;
    var secrets: [2][shared_secret_len]u8 = undefined;
    for (&ciphertexts, &secrets) |*ciphertext, *secret| try context.xwing.encapsulate(ciphertext, secret, &publics[0]);
    try testing.expect(!std.mem.eql(u8, &secrets[0], &secrets[1]));

    var opened: [shared_secret_len]u8 = undefined;
    try context.xwing.decapsulate(&opened, &ciphertexts[1], &keys[0]);
    try testing.expectEqualSlices(u8, &secrets[1], &opened);
    try testing.expectEqualSlices(u8, &secrets[1], &(try reference.secret_key.decaps(&ciphertexts[1])));
    try context.xwing.decapsulate(&opened, &ciphertexts[1], &keys[1]);
    try testing.expect(!std.mem.eql(u8, &secrets[1], &opened));
}

test "a key and a ciphertext whose X25519 part is zero are refused" {
    var counter: Counter = .{};
    const context = counter.context();
    var key: [decapsulation_key_len]u8 = undefined;
    var public: [encapsulation_key_len]u8 = undefined;
    context.xwing.generate_key(&key, &public);
    var ciphertext: [ciphertext_len]u8 = undefined;
    var secret: [shared_secret_len]u8 = undefined;
    try context.xwing.encapsulate(&ciphertext, &secret, &public);
    @memset(ciphertext[ciphertext_len - 32 ..], 0);
    try testing.expectError(error.Invalid, context.xwing.decapsulate(&secret, &ciphertext, &key));
    try testing.expect(std.mem.allEqual(u8, &secret, 0));
    @memset(public[encapsulation_key_len - 32 ..], 0);
    @memset(&secret, 1);
    try testing.expectError(error.Invalid, context.xwing.encapsulate(&ciphertext, &secret, &public));
    try testing.expect(std.mem.allEqual(u8, &ciphertext, 0));
    try testing.expect(std.mem.allEqual(u8, &secret, 0));
}
