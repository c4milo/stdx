//! `stdx.crypto.aes256_gcm`: AES-256-GCM under a nonce of 32 bytes, for a file format that names it
//! (NIST SP 800-38D, chapulin's decision 371). A program that chooses its own format takes `cose` or
//! `xchacha20`, which run on every CPU. The type is also the value's field `aes256_gcm`, so a program
//! calls `crypto.aes256_gcm.seal(...)`. A seal draws its nonce from the value's random source, so no
//! program chooses one, and two that are equal are improbable. chapulin builds the calls for a host
//! target alone, and on another each names that in a compile error.
const chapulin = @import("chapulin");
const chapulin_aes256_gcm = chapulin.tcp.aes256_gcm;
const init_file = @import("crypto_init.zig");
const overlap = @import("crypto_overlap.zig");
const Aes256Gcm = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program reads neither field.
description: init_file.Description(chapulin.tcp),
/// The program's random source, which each nonce is drawn from.
random: chapulin.tcp.RandomSource,

/// The lengths of a key, a nonce and a tag, in bytes.
pub const key_len = chapulin_aes256_gcm.key_len;
pub const nonce_len = chapulin_aes256_gcm.nonce_len;
pub const tag_len = chapulin_aes256_gcm.tag_len;

/// What `seal` takes: the key, the bytes the tag covers and that stay in clear, and the message.
pub const SealOptions = struct {
    key: *const [key_len]u8,
    aad: []const u8 = "",
    plaintext: []const u8,
};

/// What `open` takes: the key and the `aad` that `seal` took, and the nonce, the ciphertext and the
/// tag that it gave.
pub const OpenOptions = chapulin_aes256_gcm.OpenOptions;

/// Whether `seal` and `open` run on the calling thread. They need AES and
/// carry-less multiply instructions whose time does not depend on their data. On arm64 that takes a
/// CPU with FEAT_DIT, and a thread that called `stdx.platform.set_data_independent_timing`.
pub fn supported(self: *const Aes256Gcm) bool {
    // AES in software can leak the key through the cache (RFC 8439 §1), so the instructions alone run.
    return self.description.on_thread().constant_time_aes;
}

/// The ciphertext of the message, in `ciphertext`, with the nonce that the call drew, in `nonce`, and
/// the tag, in `tag`. `ciphertext` is as long as the message, and may be the message itself. No output
/// may share another byte with an input or an output, which `seal` asserts. One key seals 2^32 messages
/// at most (NIST SP 800-38D section 8.3), which the program counts.
/// error.Unsupported where `supported` is false. error.Invalid for a `ciphertext` of another length or
/// a message longer than the cipher allows.
pub fn seal(self: *const Aes256Gcm, nonce: *[nonce_len]u8, ciphertext: []u8, tag: *[tag_len]u8, options: *const SealOptions) error{ Invalid, Unsupported }!void {
    std.debug.assert(overlap.is_in_place_or_apart(ciphertext, options.plaintext));
    overlap.assert_apart(&.{ nonce, ciphertext, tag }, &.{ options.key, options.aad });
    overlap.assert_apart(&.{ nonce, tag }, &.{options.plaintext});
    // RFC 8439 §1: see `supported`.
    if (!self.supported()) return error.Unsupported;
    self.random.bytes(nonce);
    return chapulin_aes256_gcm.seal(self.description.on_thread(), ciphertext, tag, &.{
        .key = options.key,
        .nonce = nonce,
        .aad = options.aad,
        .plaintext = options.plaintext,
    });
}

/// The message, in `plaintext`, which is as long as the ciphertext and may be the ciphertext itself.
/// It may share no other byte with an input, which `open` asserts.
/// error.Auth when a byte of any input is not the seal's, and then `plaintext` holds zeros.
/// error.Unsupported and error.Invalid as for `seal`.
pub fn open(self: *const Aes256Gcm, plaintext: []u8, options: *const OpenOptions) error{ Auth, Invalid, Unsupported }!void {
    std.debug.assert(overlap.is_in_place_or_apart(plaintext, options.ciphertext));
    overlap.assert_apart(&.{plaintext}, &.{ options.key, options.nonce, options.aad, options.tag });
    // RFC 8439 §1: see `supported`.
    if (!self.supported()) return error.Unsupported;
    return chapulin_aes256_gcm.open(self.description.on_thread(), plaintext, options);
}

// Tests.

const std = @import("std");
const testing = std.testing;
const platform = @import("platform");
const Counter = @import("crypto_session_test_support.zig").Counter;

test "a seal draws its nonce, and an open gives the message back or refuses" {
    var counter: Counter = .{};
    const context = counter.context();
    const features = context.features;
    const before = platform.data_independent_timing(features);
    _ = platform.set_data_independent_timing(features, true);
    defer _ = platform.set_data_independent_timing(features, before);
    if (!context.aes256_gcm.supported()) return error.SkipZigTest;

    const key = [_]u8{0x4b} ** key_len;
    const message = "a value of a file";
    var nonces: [2][nonce_len]u8 = undefined;
    var sealed: [message.len]u8 = undefined;
    var tag: [tag_len]u8 = undefined;
    for (&nonces) |*nonce| {
        try context.aes256_gcm.seal(nonce, &sealed, &tag, &.{ .key = &key, .aad = "its path", .plaintext = message });
    }
    try testing.expect(!std.mem.eql(u8, &nonces[0], &nonces[1]));

    var opened: [message.len]u8 = undefined;
    try context.aes256_gcm.open(&opened, &.{ .key = &key, .nonce = &nonces[1], .aad = "its path", .ciphertext = &sealed, .tag = &tag });
    try testing.expectEqualStrings(message, &opened);
    try testing.expectError(error.Auth, context.aes256_gcm.open(&opened, &.{ .key = &key, .nonce = &nonces[1], .aad = "another path", .ciphertext = &sealed, .tag = &tag }));
    try testing.expect(std.mem.allEqual(u8, &opened, 0));

    // The same buffer holds the message and then its ciphertext.
    var in_place = message.*;
    try context.aes256_gcm.seal(&nonces[0], &in_place, &tag, &.{ .key = &key, .plaintext = &in_place });
    try testing.expect(!std.mem.eql(u8, message, &in_place));
    try context.aes256_gcm.open(&in_place, &.{ .key = &key, .nonce = &nonces[0], .ciphertext = &in_place, .tag = &tag });
    try testing.expectEqualStrings(message, &in_place);
    try testing.expectError(error.Invalid, context.aes256_gcm.seal(&nonces[0], sealed[0..1], &tag, &.{ .key = &key, .plaintext = message }));
}

test "an open reads a published message, and refuses it with one bit changed" {
    var counter: Counter = .{};
    const context = counter.context();
    const before = platform.data_independent_timing(context.features);
    _ = platform.set_data_independent_timing(context.features, true);
    defer _ = platform.set_data_independent_timing(context.features, before);
    if (!context.aes256_gcm.supported()) return error.SkipZigTest;

    // Wycheproof's aes_gcm_test.json, tcId 273: its one case with a key and a nonce of 32 bytes.
    var key: [key_len]u8 = undefined;
    _ = try std.fmt.hexToBytes(&key, "ee4171917d2337496812a2784d6a71300e6b8c1ac3b1ef58cee77c229aeaf2c5");
    var nonce: [nonce_len]u8 = undefined;
    _ = try std.fmt.hexToBytes(&nonce, "e826a79361f9d582b64450e3edc82589487853d5b22feaa0c889875bd0d87cd4");
    var message: [12]u8 = undefined;
    _ = try std.fmt.hexToBytes(&message, "94d2f8697facaaa191ba617a");
    var ciphertext: [message.len]u8 = undefined;
    _ = try std.fmt.hexToBytes(&ciphertext, "a295c2cb27ce23d26874ade1");
    var tag: [tag_len]u8 = undefined;
    _ = try std.fmt.hexToBytes(&tag, "04650a78bbb61db337c9c32aa3e7b6fa");
    const options: OpenOptions = .{ .key = &key, .nonce = &nonce, .ciphertext = &ciphertext, .tag = &tag };
    var opened: [message.len]u8 = undefined;
    try context.aes256_gcm.open(&opened, &options);
    try testing.expectEqualSlices(u8, &message, &opened);
    for ([_]*u8{ &nonce[nonce_len - 1], &tag[0] }) |byte| {
        byte.* ^= 1;
        defer byte.* ^= 1;
        try testing.expectError(error.Auth, context.aes256_gcm.open(&opened, &options));
        try testing.expect(std.mem.allEqual(u8, &opened, 0));
    }
}

test "a CPU with no AES instructions is named in the error" {
    var counter: Counter = .{};
    var features = counter.context().features;
    features.aes = false;
    const context = init_file.init(features, counter.context().random);
    const key = [_]u8{0x4b} ** key_len;
    var nonce: [nonce_len]u8 = @splat(0);
    var tag: [tag_len]u8 = @splat(0);
    try testing.expect(!context.aes256_gcm.supported());
    try testing.expectError(error.Unsupported, context.aes256_gcm.seal(&nonce, "", &tag, &.{ .key = &key, .plaintext = "" }));
    try testing.expectError(error.Unsupported, context.aes256_gcm.open("", &.{ .key = &key, .nonce = &nonce, .ciphertext = "", .tag = &tag }));
}
