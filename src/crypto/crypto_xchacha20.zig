//! `stdx.crypto.xchacha20`: XChaCha20-Poly1305 for data a program stores (chapulin's decision 362).
//! The type is also the value's field `xchacha20`, so a program calls
//! `crypto.xchacha20.seal(...)`. A seal draws its nonce of 24 bytes from the value's random source,
//! so a program cannot use one twice, and stores it beside the ciphertext and the tag. chapulin
//! builds the calls for a host target alone, and on another each names that in a compile error.
const chapulin = @import("chapulin");
const chapulin_xchacha20 = chapulin.tcp.xchacha20;
const init_file = @import("crypto_init.zig");
const Xchacha20 = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program reads neither field.
description: init_file.Description(chapulin.tcp),
/// The program's random source, which each nonce is drawn from.
random: chapulin.tcp.RandomSource,

/// The lengths of a key, a nonce and a tag, in bytes.
pub const key_len = chapulin_xchacha20.key_len;
pub const nonce_len = chapulin_xchacha20.nonce_len;
pub const tag_len = chapulin_xchacha20.tag_len;

/// What `seal` takes: the key, the bytes the tag covers and that stay in clear, and the message.
pub const SealOptions = struct {
    key: *const [key_len]u8,
    aad: []const u8 = "",
    plaintext: []const u8,
};

/// What `open` takes: the key and the `aad` that `seal` took, and the nonce, the ciphertext and the
/// tag that it gave.
pub const OpenOptions = chapulin_xchacha20.OpenOptions;

/// The ciphertext of the message, in `ciphertext`, with the nonce that the call drew, in `nonce`, and
/// the tag, in `tag`. `ciphertext` is as long as the message, and may be the message itself.
/// error.Invalid for a `ciphertext` of another length or a message longer than the cipher allows.
pub fn seal(self: *const Xchacha20, nonce: *[nonce_len]u8, ciphertext: []u8, tag: *[tag_len]u8, options: *const SealOptions) error{Invalid}!void {
    self.random.bytes(nonce);
    return chapulin_xchacha20.seal(self.description.on_thread(), ciphertext, tag, &.{
        .key = options.key,
        .nonce = nonce,
        .aad = options.aad,
        .plaintext = options.plaintext,
    });
}

/// The message, in `plaintext`, which is as long as the ciphertext and may be the ciphertext itself.
/// error.Auth when a byte of any input is not the seal's, and then `plaintext` holds zeros.
/// error.Invalid for what `seal` refuses.
pub fn open(self: *const Xchacha20, plaintext: []u8, options: *const OpenOptions) error{ Auth, Invalid }!void {
    return chapulin_xchacha20.open(self.description.on_thread(), plaintext, options);
}

// Tests.

const std = @import("std");
const testing = std.testing;
const Counter = @import("crypto_session_test_support.zig").Counter;

test "a seal draws its nonce, and an open gives the message back or refuses" {
    var counter: Counter = .{};
    const context = counter.context();
    const key = [_]u8{0x4b} ** key_len;
    const message = "a private key's file";
    var nonces: [2][nonce_len]u8 = undefined;
    var sealed: [message.len]u8 = undefined;
    var tag: [tag_len]u8 = undefined;
    for (&nonces) |*nonce| {
        try context.xchacha20.seal(nonce, &sealed, &tag, &.{ .key = &key, .aad = "its name", .plaintext = message });
    }
    try testing.expectEqual(@as(u8, 1 + 2 * nonce_len), counter.count);
    try testing.expect(!std.mem.eql(u8, &nonces[0], &nonces[1]));

    // std's own cipher gives the same bytes under the nonce the call wrote.
    const Reference = std.crypto.aead.chacha_poly.XChaCha20Poly1305;
    var expected: [message.len]u8 = undefined;
    var expected_tag: [tag_len]u8 = undefined;
    Reference.encrypt(&expected, &expected_tag, message, "its name", nonces[1], key);
    try testing.expectEqualSlices(u8, &expected, &sealed);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var opened: [message.len]u8 = undefined;
    try context.xchacha20.open(&opened, &.{ .key = &key, .nonce = &nonces[1], .aad = "its name", .ciphertext = &sealed, .tag = &tag });
    try testing.expectEqualStrings(message, &opened);
    try testing.expectError(error.Auth, context.xchacha20.open(&opened, &.{ .key = &key, .nonce = &nonces[1], .aad = "another name", .ciphertext = &sealed, .tag = &tag }));
    try testing.expect(std.mem.allEqual(u8, &opened, 0));
    try testing.expectError(error.Invalid, context.xchacha20.seal(&nonces[0], sealed[0..1], &tag, &.{ .key = &key, .plaintext = message }));
}
