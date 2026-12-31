//! `stdx.crypto.chacha20_poly1305`: ChaCha20-Poly1305 (RFC 8439) under a nonce that the caller gives,
//! for a format that states how to make each nonce, as HPKE does (RFC 9180 section 5.2). A nonce used
//! twice under one key gives away both messages, and lets another person forge a third. So a program
//! that chooses its own format takes `cose` or `xchacha20`, which draw what must be new. The type is
//! also the value's field `chacha20_poly1305`. chapulin builds the calls for a host target alone, and
//! on another each names that in a compile error.
const chapulin = @import("chapulin");
const chapulin_chacha20_poly1305 = chapulin.tcp.chacha20_poly1305;
const init_file = @import("crypto_init.zig");
const overlap = @import("crypto_overlap.zig");
const Chacha20Poly1305 = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program does not read the field.
description: init_file.Description(chapulin.tcp),

/// The lengths of a key, a nonce and a tag, in bytes.
pub const key_len = chapulin_chacha20_poly1305.key_len;
pub const nonce_len = chapulin_chacha20_poly1305.nonce_len;
pub const tag_len = chapulin_chacha20_poly1305.tag_len;

/// What `seal` takes: the key, a nonce that no other message under this key takes, the bytes the tag
/// covers and that stay in clear, and the message.
pub const SealOptions = chapulin_chacha20_poly1305.SealOptions;
/// What `open` takes: what `seal` took, with the ciphertext and the tag that it gave.
pub const OpenOptions = chapulin_chacha20_poly1305.OpenOptions;

/// The ciphertext of the message, in `ciphertext`, and its tag, in `tag`. `ciphertext` is as long as the
/// message, and may be the message itself. No output may share another byte with an input or an output,
/// which `seal` asserts. error.Invalid for a `ciphertext` of another length or a message longer than the
/// cipher allows.
pub fn seal(self: *const Chacha20Poly1305, ciphertext: []u8, tag: *[tag_len]u8, options: *const SealOptions) error{Invalid}!void {
    std.debug.assert(overlap.is_in_place_or_apart(ciphertext, options.plaintext));
    overlap.assert_apart(&.{ ciphertext, tag }, &.{ options.key, options.nonce, options.aad });
    overlap.assert_apart(&.{tag}, &.{options.plaintext});
    return chapulin_chacha20_poly1305.seal(self.description.on_thread(), ciphertext, tag, options);
}

/// The message, in `plaintext`, which is as long as the ciphertext and may be the ciphertext itself.
/// It may share no other byte with an input, which `open` asserts.
/// error.Auth when a byte of any input is not the seal's, and then `plaintext` holds zeros.
/// error.Invalid for what `seal` refuses.
pub fn open(self: *const Chacha20Poly1305, plaintext: []u8, options: *const OpenOptions) error{ Auth, Invalid }!void {
    std.debug.assert(overlap.is_in_place_or_apart(plaintext, options.ciphertext));
    overlap.assert_apart(&.{plaintext}, &.{ options.key, options.nonce, options.aad, options.tag });
    return chapulin_chacha20_poly1305.open(self.description.on_thread(), plaintext, options);
}

// Tests.

const std = @import("std");
const testing = std.testing;
const Counter = @import("crypto_session_test_support.zig").Counter;

test "a seal gives std's bytes, and an open gives the message back or refuses" {
    var counter: Counter = .{};
    const context = counter.context();
    const key = [_]u8{0x4b} ** key_len;
    const nonce = [_]u8{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 };
    const message = "a file key";
    var sealed: [message.len]u8 = undefined;
    var tag: [tag_len]u8 = undefined;
    try context.chacha20_poly1305.seal(&sealed, &tag, &.{ .key = &key, .nonce = &nonce, .aad = "header", .plaintext = message });
    var expected: [message.len]u8 = undefined;
    var expected_tag: [tag_len]u8 = undefined;
    std.crypto.aead.chacha_poly.ChaCha20Poly1305.encrypt(&expected, &expected_tag, message, "header", nonce, key);
    try testing.expectEqualSlices(u8, &expected, &sealed);
    try testing.expectEqualSlices(u8, &expected_tag, &tag);

    var opened: [message.len]u8 = undefined;
    try context.chacha20_poly1305.open(&opened, &.{ .key = &key, .nonce = &nonce, .aad = "header", .ciphertext = &sealed, .tag = &tag });
    try testing.expectEqualStrings(message, &opened);
    tag[0] ^= 1;
    try testing.expectError(error.Auth, context.chacha20_poly1305.open(&opened, &.{ .key = &key, .nonce = &nonce, .aad = "header", .ciphertext = &sealed, .tag = &tag }));
    try testing.expect(std.mem.allEqual(u8, &opened, 0));

    try testing.expectError(error.Invalid, context.chacha20_poly1305.seal(sealed[0..1], &tag, &.{ .key = &key, .nonce = &nonce, .plaintext = message }));
    try testing.expectError(error.Invalid, context.chacha20_poly1305.open(opened[0..1], &.{ .key = &key, .nonce = &nonce, .ciphertext = &sealed, .tag = &tag }));

    // The same buffer holds the message and then its ciphertext.
    var in_place = message.*;
    try context.chacha20_poly1305.seal(&in_place, &tag, &.{ .key = &key, .nonce = &nonce, .aad = "header", .plaintext = &in_place });
    try testing.expectEqualSlices(u8, &expected, &in_place);
    try context.chacha20_poly1305.open(&in_place, &.{ .key = &key, .nonce = &nonce, .aad = "header", .ciphertext = &in_place, .tag = &tag });
    try testing.expectEqualStrings(message, &in_place);
}
