//! The tests of crypto_cose.zig: the bytes of RFC 9052 and RFC 9053, a message of another library, each
//! changed byte, each length where the form changes, and a change of keys.
const std = @import("std");
const cose = @import("crypto_cose.zig");
const Counter = @import("crypto_session_test_support.zig").Counter;
const testing = std.testing;
const Aead = std.crypto.aead.chacha_poly.ChaCha20Poly1305;
const Hkdf = std.crypto.kdf.hkdf.HkdfSha256;

const test_program_key = [_]u8{'K'} ** cose.program_key_len;
const test_secret = "a private key";
const test_sealed_len = cose.sealed_len(test_secret.len);
/// Where each part of the message of `test_secret` is, whose length has 2 bytes.
const test_length_start = 23;
const test_ciphertext_start = 25;
const test_recipient_start = test_ciphertext_start + test_secret.len + Aead.tag_length;

test "a sealed secret has the bytes of RFC 9052, which std's own cipher and HKDF read" {
    var counter: Counter = .{};
    const context = counter.context();
    const key = context.cose.key_from(&test_program_key);
    var out: [test_sealed_len + 3]u8 = undefined;
    const sealed = try context.cose.seal(&out, &.{ .key = &key, .aad = "its name", .secret = test_secret });
    try testing.expectEqual(90 + test_secret.len, sealed.len);

    var id: [4]u8 = undefined;
    Hkdf.expand(&id, "stdx COSE direct+HKDF-SHA-256 ChaCha20/Poly1305 key ID", test_program_key);
    // The counter's bytes: `init` takes the first one, then the IV has 12 and the salt 32.
    const recipient = sealed[test_recipient_start..];
    try testing.expectEqualSlices(u8, "\xD8\x60\x84\x44\xA1\x01\x18\x18\xA1\x05\x4C", sealed[0..11]);
    try testing.expectEqualSlices(u8, &.{ 0x58, test_secret.len + 16 }, sealed[test_length_start..test_ciphertext_start]);
    try testing.expectEqualSlices(u8, "\x81\x83\x43\xA1\x01\x29\xA2\x04\x44" ++ id ++ "\x33\x58\x20", recipient[0..16]);
    try testing.expectEqualSlices(u8, "\x40", recipient[48..]);
    // The IV and the salt are drawn one after the other, and share no byte.
    try testing.expectEqual(sealed[11] + 12, recipient[16]);
    try testing.expectEqual(@as(u8, 1 + 12 + 32), counter.count);

    var cipher_key: [32]u8 = undefined;
    const kdf_context = "\x84\x18\x18\x83\xF6\xF6\xF6\x83\xF6\xF6\xF6\x82\x19\x01\x00\x43\xA1\x01\x29";
    Hkdf.expand(&cipher_key, kdf_context, Hkdf.extract(recipient[16..48], &test_program_key));
    var secret: [test_secret.len]u8 = undefined;
    const tag = sealed[test_recipient_start - 16 ..][0..16].*;
    const aad = "\x83\x67Encrypt\x44\xA1\x01\x18\x18\x48its name";
    try Aead.decrypt(&secret, sealed[test_ciphertext_start..][0..test_secret.len], tag, aad, sealed[11..23].*, cipher_key);
    try testing.expectEqualStrings(test_secret, &secret);
}

test "a message that another COSE library sealed opens" {
    // python-cwt 4.0.0 made these bytes under `test_program_key`, with the ID that `key_from` gives. If this
    // test fails, programs cannot open what they stored.
    const stored = "d8608444a1011818a1054c35b1fcb0ff60144bb101087a581d71da5005ce3806" ++
        "6d3b4b73e680a406d24c088eac5e326f2642d02336f7818343a10129a2044465" ++
        "43766b335820afff5978825f5d125f65ab0dad6419c502fa7ee3db6d9cf9bb3c" ++
        "29c1361c02d740";
    var sealed: [test_sealed_len]u8 = undefined;
    _ = try std.fmt.hexToBytes(&sealed, stored);
    var counter: Counter = .{};
    const context = counter.context();
    const key = context.cose.key_from(&test_program_key);
    var out: [test_secret.len]u8 = undefined;
    try testing.expectEqualStrings(test_secret, try context.cose.open(&out, &.{ .keys = &.{&key}, .aad = "its name", .sealed = &sealed }));
}

/// The parts of the message of `test_secret` in their order: how many bytes each has, and the refusal when
/// one of them changes.
const test_parts = [_]struct { len: usize, refusal: cose.OpenError }{
    .{ .len = "\xD8\x60\x84\x44\xA1\x01\x18\x18\xA1\x05\x4C".len, .refusal = error.UnknownFormat },
    .{ .len = Aead.nonce_length, .refusal = error.Auth },
    .{ .len = "\x58\x1D".len, .refusal = error.UnknownFormat },
    .{ .len = test_secret.len + Aead.tag_length, .refusal = error.Auth },
    .{ .len = "\x81\x83\x43\xA1\x01\x29\xA2\x04\x44".len, .refusal = error.UnknownFormat },
    .{ .len = cose.key_id_len, .refusal = error.UnknownKey },
    .{ .len = "\x33\x58\x20".len, .refusal = error.UnknownFormat },
    .{ .len = Hkdf.prk_length, .refusal = error.Auth },
    .{ .len = "\x40".len, .refusal = error.UnknownFormat },
};

test "no changed byte opens, and each part has its own refusal" {
    var counter: Counter = .{};
    const context = counter.context();
    const key = context.cose.key_from(&test_program_key);
    var sealed: [test_sealed_len + 1]u8 = undefined;
    const message = try context.cose.seal(&sealed, &.{ .key = &key, .aad = "its name", .secret = test_secret });
    var out: [test_secret.len + 1]u8 = undefined;
    var start: usize = 0;
    for (test_parts) |part| {
        for (message[start..][0..part.len]) |*byte| {
            byte.* ^= 1;
            try testing.expectEqual(part.refusal == error.Auth, key.is_named_by(message));
            try testing.expectError(part.refusal, context.cose.open(&out, &.{ .keys = &.{&key}, .aad = "its name", .sealed = message }));
            byte.* ^= 1;
        }
        start += part.len;
    }
    try testing.expectEqual(message.len, start);
    out = @splat(1);
    try testing.expectError(error.Auth, context.cose.open(&out, &.{ .keys = &.{&key}, .aad = "another name", .sealed = message }));
    try testing.expect(std.mem.allEqual(u8, out[0..test_secret.len], 0));
    // One byte more or fewer is another form, at each length.
    for (0..sealed.len + 1) |len| {
        if (len == message.len) continue;
        try testing.expectError(error.UnknownFormat, context.cose.open(&out, &.{ .keys = &.{&key}, .aad = "its name", .sealed = sealed[0..len] }));
        try testing.expect(!key.is_named_by(sealed[0..len]));
    }
}

test "a program changes its key: both keys open, and the ID tells what to seal again" {
    var counter: Counter = .{};
    const context = counter.context();
    const old = context.cose.key_from(&test_program_key);
    const new = context.cose.key_from(&@as([cose.program_key_len]u8, @splat(7)));
    var sealed: [test_sealed_len]u8 = undefined;
    _ = try context.cose.seal(&sealed, &.{ .key = &old, .aad = "", .secret = test_secret });
    try testing.expect(old.is_named_by(&sealed) and !new.is_named_by(&sealed));
    var out: [test_secret.len]u8 = undefined;
    try testing.expectError(error.UnknownKey, context.cose.open(&out, &.{ .keys = &.{&new}, .aad = "", .sealed = &sealed }));
    // A key that shares the ID by chance does not hide the right one.
    var twin = new;
    twin.id = old.id;
    try testing.expectEqualStrings(test_secret, try context.cose.open(&out, &.{ .keys = &.{ &new, &twin, &old }, .aad = "", .sealed = &sealed }));
    try testing.expectError(error.Auth, context.cose.open(&out, &.{ .keys = &.{&twin}, .aad = "", .sealed = &sealed }));
}

test "each length where the form changes opens, and one byte less of out does not" {
    const State = struct {
        threadlocal var secret: [cose.secret_len_max + 1]u8 = undefined;
        threadlocal var sealed: [cose.sealed_len(cose.secret_len_max) + 1]u8 = undefined;
        threadlocal var opened: [cose.secret_len_max]u8 = undefined;
    };
    for (&State.secret, 0..) |*byte, index| byte.* = @truncate(index);
    var counter: Counter = .{};
    const context = counter.context();
    const key = context.cose.key_from(&test_program_key);
    // The ciphertext and its tag take 23 and 24 bytes, then 255 and 256, then the most.
    const overheads = [_][2]usize{ .{ 0, 89 }, .{ 7, 89 }, .{ 8, 90 }, .{ 239, 90 }, .{ 240, 91 }, .{ cose.secret_len_max, 91 } };
    for (overheads) |row| {
        const secret = State.secret[0..row[0]];
        const len = row[0] + row[1];
        try testing.expectEqual(len, cose.sealed_len(row[0]));
        try testing.expectError(error.NoSpaceLeft, context.cose.seal(State.sealed[0 .. len - 1], &.{ .key = &key, .aad = "", .secret = secret }));
        const sealed = try context.cose.seal(State.sealed[0..len], &.{ .key = &key, .aad = "", .secret = secret });
        try testing.expectEqualSlices(u8, secret, try context.cose.open(&State.opened, &.{ .keys = &.{&key}, .aad = "", .sealed = sealed }));
        if (secret.len == 0) continue;
        try testing.expectError(error.NoSpaceLeft, context.cose.open(State.opened[0 .. secret.len - 1], &.{ .keys = &.{&key}, .aad = "", .sealed = sealed }));
    }
    try testing.expectError(error.Invalid, context.cose.seal(&State.sealed, &.{ .key = &key, .aad = "", .secret = &State.secret }));
    // The storage can hold more bytes than `seal` ever writes.
    try testing.expectError(error.UnknownFormat, context.cose.open(&State.opened, &.{ .keys = &.{&key}, .aad = "", .sealed = &State.sealed }));
    try testing.expect(!key.is_named_by(&State.sealed));
}

test "an aad of each length opens up to the limit, and a longer one is refused" {
    var counter: Counter = .{};
    const context = counter.context();
    const key = context.cose.key_from(&test_program_key);
    const aad: [cose.aad_len_max + 1]u8 = @splat('a');
    var sealed: [test_sealed_len]u8 = undefined;
    var out: [test_secret.len]u8 = undefined;
    for ([_]usize{ 23, 24, 255, 256, cose.aad_len_max }) |len| {
        _ = try context.cose.seal(&sealed, &.{ .key = &key, .aad = aad[0..len], .secret = test_secret });
        _ = try context.cose.open(&out, &.{ .keys = &.{&key}, .aad = aad[0..len], .sealed = &sealed });
        try testing.expectError(error.Auth, context.cose.open(&out, &.{ .keys = &.{&key}, .aad = aad[1..len], .sealed = &sealed }));
    }
    try testing.expectError(error.Invalid, context.cose.seal(&sealed, &.{ .key = &key, .aad = &aad, .secret = test_secret }));
    try testing.expectError(error.Invalid, context.cose.open(&out, &.{ .keys = &.{&key}, .aad = &aad, .sealed = &sealed }));
}

test "wipe leaves no byte of the key" {
    var counter: Counter = .{};
    var key = counter.context().cose.key_from(&test_program_key);
    key.wipe();
    try testing.expect(std.mem.allEqual(u8, std.mem.asBytes(&key), 0));
}
