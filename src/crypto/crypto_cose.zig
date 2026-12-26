//! `stdx.crypto.cose`: each secret that a program stores, encrypted in COSE (RFC 9052), the IETF's format
//! for encrypted data. A program keeps a secret with it, such as a private key, in a database or in a
//! file. The message is a `COSE_Encrypt` with one recipient, so each implementation of COSE that has the
//! two algorithms opens it (decision 87 as amended an eighteenth time). The type is also the value's
//! field `cose`.
//!
//! - The secret: ChaCha20/Poly1305, COSE's algorithm 24 (RFC 9053 §4.3).
//! - Its key: direct+HKDF-SHA-256, COSE's algorithm -10 (RFC 9053 §6.1.2). Each `seal` draws a salt of 32
//!   bytes and derives a new key from it and the program's key. So no key seals two secrets.
//!
//! COSE is written in CBOR (RFC 8949). `seal` writes each message in one order and in CBOR's shortest
//! form, so all but the secret and its length has a fixed size:
//!
//! | Part | Bytes | What it is |
//! | --- | --- | --- |
//! | `message_start` | 11 | The type of the message and the algorithm |
//! | IV | 12 | Drawn for each seal |
//! | Length | 1 to 3 | Of the next part |
//! | Ciphertext and tag | the secret's and 16 | The tag also covers the `aad` |
//! | `recipient_start` | 9 | The algorithm that derives the key |
//! | Key ID | 4 | Which program key |
//! | `salt_start` | 3 | |
//! | Salt | 32 | Drawn for each seal |
//! | `message_end` | 1 | |
//!
//! `open` reads that form alone, and refuses the same message with its parts in another order. So no
//! reader of CBOR runs on what the storage holds.
const std = @import("std");
const chapulin = @import("chapulin");
const chacha20_poly1305 = chapulin.tcp.chacha20_poly1305;
const hash_file = @import("crypto_hash.zig");
const init_file = @import("crypto_init.zig");
const Cose = @This();

/// chapulin's descriptions of the CPU for the TCP object's calls, which `init` made. stdx's own: a
/// program reads neither field.
description: init_file.Description(chapulin.tcp),
/// The program's random source, which each IV and each salt is drawn from.
random: chapulin.tcp.RandomSource,

/// The length of the key that a program keeps, in bytes.
pub const program_key_len = hash_file.sha256_len;
pub const key_id_len = 4;
/// The longest secret. Its ciphertext and tag then take the most that a length of 2 bytes counts.
pub const secret_len_max = std.math.maxInt(u16) - tag_len;
/// The longest `aad`. chapulin takes COSE's `Enc_structure` in one piece, so `seal` and `open` copy it.
pub const aad_len_max = 1024;

const tag_len = chacha20_poly1305.tag_len;
const iv_len = chacha20_poly1305.nonce_len;
/// RFC 9053 §6.1.2 suggests a random salt as long as the hash.
const salt_len = hash_file.sha256_len;
const cipher_key_len = chacha20_poly1305.key_len;

/// `{1: 24}` as a byte string: the protected header of the message (RFC 9052 §3.1, RFC 9053 §4.3).
const message_protected = "\x44\xA1\x01\x18\x18";
/// `{1: -10}` as a byte string: the protected header of the recipient (RFC 9053 §6.1.2).
const recipient_protected = "\x43\xA1\x01\x29";
/// Tag 96 and an array of 4 (RFC 9052 §2 and §5.1), then `{5: IV}` as far as the IV (§3.1).
const message_start = "\xD8\x60\x84" ++ message_protected ++ "\xA1\x05\x4C";
/// One recipient, an array of 3, then `{4: key ID, -20: salt}` as far as the key ID (RFC 9053 §5.1).
const recipient_start = "\x81\x83" ++ recipient_protected ++ "\xA2\x04\x44";
const salt_start = "\x33\x58\x20";
/// The recipient's ciphertext, which RFC 9052 §8.5.1 requires to be empty.
const message_end = "\x40";

/// The bytes before the ciphertext's length, and the bytes after its tag. Each field is an array of bytes,
/// so neither has padding.
const Head = extern struct {
    start: [message_start.len]u8 = message_start.*,
    iv: [iv_len]u8,
};
const Recipient = extern struct {
    start: [recipient_start.len]u8 = recipient_start.*,
    key_id: [key_id_len]u8,
    salt_start: [salt_start.len]u8 = salt_start.*,
    salt: [salt_len]u8,
    end: [message_end.len]u8 = message_end.*,
};
const head_len = @sizeOf(Head);
const recipient_len = @sizeOf(Recipient);

/// COSE_KDF_Context (RFC 9053 §5.2): the algorithm, two parties with no name, the 256 bits of the key,
/// and the recipient's protected header.
const kdf_context = "\x84\x18\x18" ++ "\x83\xF6\xF6\xF6" ++ "\x83\xF6\xF6\xF6" ++ "\x82\x19\x01\x00" ++ recipient_protected;
/// Enc_structure (RFC 9052 §5.3) as far as the `aad`.
const enc_structure_start = "\x83\x67Encrypt" ++ message_protected;
const EncStructure = [enc_structure_start.len + length_len_max + aad_len_max]u8;

/// What HKDF-Expand binds the key ID to. It names the algorithms, so one key under two gets two IDs.
const key_id_info = "stdx COSE direct+HKDF-SHA-256 ChaCha20/Poly1305 key ID";

/// How many bytes `seal` writes for a secret of `secret_len` bytes, which is `secret_len_max` or less.
pub fn sealed_len(secret_len: usize) usize {
    std.debug.assert(secret_len <= secret_len_max);
    const ciphertext_len = secret_len + tag_len;
    return head_len + length_len(ciphertext_len) + ciphertext_len + recipient_len;
}

/// A key that seals and opens. `key_from` alone makes one, and a program reads no field but `id`: a
/// later algorithm adds fields.
pub const Key = struct {
    program_key: [program_key_len]u8,
    id: [key_id_len]u8,

    /// Whether `sealed` has the form that `seal` writes, and the ID of this key. A program that changes its
    /// key seals again each secret for which this is false. It proves nothing about the other bytes:
    /// `open` does. A new key whose `id` equals the old one's cannot be told from it here, which happens by
    /// chance once in 2^32 pairs. The program then draws another key.
    pub fn is_named_by(self: *const Key, sealed: []const u8) bool {
        const parts = Parts.read(sealed) orelse return false;
        return self.has_id(&parts);
    }

    fn has_id(self: *const Key, parts: *const Parts) bool {
        return std.mem.eql(u8, &parts.recipient.key_id, &self.id);
    }

    /// Makes the key zeros. No `seal` and no `open` takes it after that.
    pub fn wipe(self: *Key) void {
        std.crypto.secureZero(u8, std.mem.asBytes(self));
    }

    /// Whether the key holds more than zeros, which anybody can seal with.
    fn is_set(self: *const Key) bool {
        return !std.crypto.timing_safe.eql([program_key_len]u8, self.program_key, @splat(0));
    }
};

pub const SealOptions = struct {
    key: *const Key,
    /// What the secret belongs to, such as its name or its path: COSE's `external_aad`. No two places have
    /// the same `aad`: a separator goes between the parts of a name. `open` needs the
    /// same bytes, so a secret that somebody moves to another place does not open. It is not stored. An
    /// older sealed secret of the same place still opens there.
    aad: []const u8,
    secret: []const u8,
};

pub const OpenOptions = struct {
    /// Each key that can have sealed the secret: the current one, and the one before it while a program
    /// changes its key. Pointers, so that no copy of a key stays behind after `wipe`.
    keys: []const *const Key,
    aad: []const u8,
    sealed: []const u8,
};

/// Somebody who can write to the storage can cause UnknownFormat, UnknownKey and Auth. So a program treats
/// none of them as proof that nobody changed the bytes.
pub const OpenError = error{
    /// `sealed` is not a message in the form that `seal` writes. Bytes may be missing.
    UnknownFormat,
    /// `sealed` has the ID of none of the keys.
    UnknownKey,
    /// No key with that ID opens it: the `aad` or a byte of `sealed` is not what `seal` had.
    Auth,
    /// `out` is shorter than the secret.
    NoSpaceLeft,
    /// The `aad` is longer than `aad_len_max`.
    Invalid,
};

/// `program_key` with its ID. The key holds random bytes and no password. A program gives it no other use.
/// A key of zeros halts the program, because a program that never read its key would seal with it.
pub fn key_from(self: *const Cose, program_key: *const [program_key_len]u8) Key {
    var key: Key = .{ .program_key = program_key.*, .id = undefined };
    defer std.crypto.secureZero(u8, &key.program_key);
    std.debug.assert(key.is_set());
    // Both lengths are fixed and legal, and `init` made the description of the CPU.
    self.hash().hkdf_expand(&key.id, &.{ .algorithm = .sha256, .prk = program_key, .info = key_id_info }) catch unreachable;
    return key;
}

/// The secret in its stored form, at the start of `out`, which must not overlap the secret or the `aad`.
/// error.NoSpaceLeft when `out` is shorter than `sealed_len` gives, and error.Invalid when the secret is
/// longer than `secret_len_max` or the `aad` longer than `aad_len_max`.
pub fn seal(self: *const Cose, out: []u8, options: *const SealOptions) error{ NoSpaceLeft, Invalid }![]u8 {
    std.debug.assert(options.key.is_set());
    std.debug.assert(!overlaps(out, options.secret) and !overlaps(out, options.aad));
    // RFC 8949 §3 gives a length of 2 bytes, and RFC 9052 §5.3 puts the `aad` in one structure.
    if (options.secret.len > secret_len_max or options.aad.len > aad_len_max) return error.Invalid;
    const len = sealed_len(options.secret.len);
    if (out.len < len) return error.NoSpaceLeft;
    const sealed = out[0..len];
    var head: Head = .{ .iv = undefined };
    self.random.bytes(&head.iv);
    var recipient: Recipient = .{ .key_id = options.key.id, .salt = undefined };
    self.random.bytes(&recipient.salt);
    sealed[0..head_len].* = std.mem.toBytes(head);
    const ciphertext_start = head_len + write_length(sealed[head_len..], options.secret.len + tag_len);
    sealed[len - recipient_len ..][0..recipient_len].* = std.mem.toBytes(recipient);

    var cipher_key: [cipher_key_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &cipher_key);
    self.derive(&cipher_key, options.key, &recipient.salt);
    var structure: EncStructure = undefined;
    const ciphertext = sealed[ciphertext_start..][0..options.secret.len];
    try chacha20_poly1305.seal(self.description.on_thread(), ciphertext, sealed[ciphertext_start + ciphertext.len ..][0..tag_len], &.{
        .key = &cipher_key,
        .nonce = &head.iv,
        .aad = write_enc_structure(&structure, options.aad),
        .plaintext = options.secret,
    });
    std.debug.assert(options.key.is_named_by(sealed));
    return sealed;
}

/// The secret, at the start of `out`, which must not overlap `sealed` or the `aad`. After error.Auth, the
/// bytes of `out` that the secret would take are zeros.
pub fn open(self: *const Cose, out: []u8, options: *const OpenOptions) OpenError![]u8 {
    std.debug.assert(!overlaps(out, options.sealed) and !overlaps(out, options.aad));
    // RFC 9052 §5.3 puts the `aad` in one structure, which `seal` copied too.
    if (options.aad.len > aad_len_max) return error.Invalid;
    // RFC 9052 §5.1 states the parts of the message.
    const parts = Parts.read(options.sealed) orelse return error.UnknownFormat;
    if (out.len < parts.ciphertext.len) return error.NoSpaceLeft;
    const secret = out[0..parts.ciphertext.len];
    var structure: EncStructure = undefined;
    const aad = write_enc_structure(&structure, options.aad);
    var result: OpenError = error.UnknownKey;
    // Two keys share an ID by chance once in 2^32 pairs, so each key with the ID gets its try.
    for (options.keys) |key| {
        std.debug.assert(key.is_set());
        if (!key.has_id(&parts)) continue;
        var cipher_key: [cipher_key_len]u8 = undefined;
        defer std.crypto.secureZero(u8, &cipher_key);
        self.derive(&cipher_key, key, &parts.recipient.salt);
        if (chacha20_poly1305.open(self.description.on_thread(), secret, &.{
            .key = &cipher_key,
            .nonce = &parts.head.iv,
            .aad = aad,
            .ciphertext = parts.ciphertext,
            .tag = parts.tag,
        })) |_| return secret else |err| result = err;
    }
    return result;
}

/// The key of one message, in `out`, which the caller wipes (RFC 9053 §5.1 and §6.1.2).
fn derive(self: *const Cose, out: *[cipher_key_len]u8, key: *const Key, salt: *const [salt_len]u8) void {
    var prk: [hash_file.sha256_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &prk);
    // Each length is fixed and legal, and `init` made the description of the CPU.
    self.hash().hkdf_extract(&prk, &.{ .algorithm = .sha256, .salt = salt, .ikm = &key.program_key }) catch unreachable;
    self.hash().hkdf_expand(out, &.{ .algorithm = .sha256, .prk = &prk, .info = kdf_context }) catch unreachable;
}

fn hash(self: *const Cose) hash_file {
    return .{ .description = self.description };
}

/// A sealed secret in its parts.
const Parts = struct {
    head: *const Head,
    ciphertext: []const u8,
    tag: *const [tag_len]u8,
    recipient: *const Recipient,

    /// null when `sealed` has another form. The length of `sealed` alone fixes where each part is, so no
    /// length that the storage gives is an index.
    fn read(sealed: []const u8) ?Parts {
        const secret_len = secret_len_of(sealed.len) orelse return null;
        var expected_length: [length_len_max]u8 = undefined;
        const length = expected_length[0..write_length(&expected_length, secret_len + tag_len)];
        const ciphertext_start = head_len + length.len;
        const head = std.mem.bytesAsValue(Head, sealed[0..head_len]);
        const recipient = std.mem.bytesAsValue(Recipient, sealed[sealed.len - recipient_len ..][0..recipient_len]);
        // The two protected headers in these bytes name the algorithms (RFC 9052 §3.1).
        if (!std.mem.eql(u8, &head.start, message_start)) return null;
        if (!std.mem.eql(u8, sealed[head_len..ciphertext_start], length)) return null;
        if (!std.mem.eql(u8, &recipient.start, recipient_start)) return null;
        if (!std.mem.eql(u8, &recipient.salt_start, salt_start)) return null;
        if (!std.mem.eql(u8, &recipient.end, message_end)) return null;
        return .{
            .head = head,
            .ciphertext = sealed[ciphertext_start..][0..secret_len],
            .tag = sealed[ciphertext_start + secret_len ..][0..tag_len],
            .recipient = recipient,
        };
    }
};

/// The length of the secret in a message of `len` bytes, and null when `seal` writes no message so long.
fn secret_len_of(len: usize) ?usize {
    for (1..length_len_max + 1) |length_bytes| {
        const others = head_len + length_bytes + tag_len + recipient_len;
        if (len < others or len - others > secret_len_max) continue;
        if (sealed_len(len - others) == len) return len - others;
    }
    return null;
}

/// The first byte of a CBOR byte string shorter than 24 bytes, less its length (RFC 8949 §3.1).
const byte_string = 0x40;
/// The length is in the next byte, or in the next two, most significant first (RFC 8949 §3).
const length_in_one = 0x58;
const length_in_two = 0x59;
const direct_length_max = 23;
/// How many bytes the first byte and the length after it take.
const length_len_one = 2;
const length_len_max = 3;

/// How many bytes the shortest length of a byte string takes (RFC 8949 §4.2.1).
fn length_len(len: usize) usize {
    if (len <= direct_length_max) return 1;
    return if (len <= std.math.maxInt(u8)) length_len_one else length_len_max;
}

fn write_length(out: []u8, len: usize) usize {
    std.debug.assert(len <= std.math.maxInt(u16));
    const count = length_len(len);
    switch (count) {
        1 => out[0] = byte_string + @as(u8, @intCast(len)),
        length_len_one => out[0..length_len_one].* = .{ length_in_one, @intCast(len) },
        else => {
            out[0] = length_in_two;
            std.mem.writeInt(u16, out[1..length_len_max], @intCast(len), .big);
        },
    }
    return count;
}

/// What the tag covers beside the ciphertext: Enc_structure (RFC 9052 §5.3).
fn write_enc_structure(out: *EncStructure, aad: []const u8) []const u8 {
    std.debug.assert(aad.len <= aad_len_max);
    out[0..enc_structure_start.len].* = enc_structure_start.*;
    const aad_start = enc_structure_start.len + write_length(out[enc_structure_start.len..], aad.len);
    @memcpy(out[aad_start..][0..aad.len], aad);
    return out[0 .. aad_start + aad.len];
}

/// What `codec`'s `status.overlap` says, which this module does not import (decision 87).
fn overlaps(one: []const u8, other: []const u8) bool {
    if (one.len == 0 or other.len == 0) return false;
    const one_start = @intFromPtr(one.ptr);
    const other_start = @intFromPtr(other.ptr);
    return one_start < other_start + other.len and other_start < one_start + one.len;
}

test {
    _ = @import("crypto_cose_test.zig");
}

test "two slices overlap when they share a byte, and not when they touch" {
    const bytes: [6]u8 = @splat(0);
    try std.testing.expect(overlaps(bytes[0..4], bytes[3..6]) and overlaps(bytes[3..6], bytes[0..4]));
    try std.testing.expect(overlaps(&bytes, bytes[2..3]) and overlaps(bytes[2..3], &bytes));
    try std.testing.expect(!overlaps(bytes[0..3], bytes[3..6]) and !overlaps(bytes[3..6], bytes[0..3]));
    try std.testing.expect(!overlaps(bytes[2..2], &bytes));
}
