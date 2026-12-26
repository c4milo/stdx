//! The example of `src/crypto/README.md`, as a program that depends on stdx with `.crypto = true`:
//! build.zig beside it holds the line. `zig build readme-check` builds and runs it with the
//! consumer's other program, and requires each Zig block of that README to be an excerpt of this
//! file or of build.zig. It exits 0 when the digest is RFC 6234's.
const std = @import("std");
const stdx = @import("stdx");

/// The SHA-256 of "abc", RFC 6234 §8.5's first test.
const abc_digest = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";

/// A random source over the operating system's entropy. Each draw calls `io.randomSecure`, which
/// is thread-safe, keeps no state that a fork copies, and has no weaker fallback. A draw that fails
/// halts the program, so no session runs on bytes the system did not give.
const SecureRandom = struct {
    io: std.Io,

    fn fill(pointer: *anyopaque, bytes: []u8) void {
        const self: *SecureRandom = @ptrCast(@alignCast(pointer));
        self.io.randomSecure(bytes) catch |err| std.debug.panic("no entropy: {t}", .{err});
    }

    fn random(self: *SecureRandom) std.Random {
        return .{ .ptr = self, .fillFn = fill };
    }
};

pub fn main(init: std.process.Init) !void {
    // The random source of every session and signature: the operating system's entropy.
    var secure: SecureRandom = .{ .io = init.io };
    // The CPU features the program detects once, for its codecs and for stdx.crypto alike.
    const features = stdx.platform.CpuFeatures.detect();
    // PSTATE.DIT on this thread, where the core has FEAT_DIT. Elsewhere the call changes nothing.
    _ = stdx.platform.set_data_independent_timing(features, true);
    const crypto = stdx.crypto.init(features, secure.random());

    var digest: [stdx.crypto.hash.sha256_len]u8 = undefined;
    try crypto.hash.sha256(&digest, "abc");
    const hex = std.fmt.bytesToHex(digest, .lower);
    if (!std.mem.eql(u8, &hex, abc_digest)) return error.WrongDigest;

    try ask_for_certificate(crypto);
}

/// Makes a key, writes the request for its certificate, and keeps the key's file encrypted.
fn ask_for_certificate(crypto: stdx.crypto.Context) !void {
    const certificate_request = stdx.crypto.certificate_request;
    const cose = stdx.crypto.cose;
    var program_key: [cose.program_key_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &program_key);
    crypto.random.bytes(&program_key);

    // A new P-256 key, and the request that an authority takes, in DER.
    var key: certificate_request.Key = .{};
    defer key.wipe();
    try crypto.certificate_request.generate_key(&key);
    const names = [_][]const u8{ "example.com", "*.example.com" };
    var der: [certificate_request.request_len_max(24, 2)]u8 = undefined;
    const request = try crypto.certificate_request.write(&der, &.{ .private_key = &key.private_key, .names = &names });

    // The key that seals, from 32 random bytes that the program keeps away from what it stores.
    var storage_key = crypto.cose.key_from(&program_key);
    defer storage_key.wipe();
    // The key's PEM file, encrypted. The program stores `sealed` as it is.
    var file: [certificate_request.key_pem_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &file);
    try crypto.certificate_request.key_to_pem(&key.private_key, &file);
    var buffer: [cose.sealed_len(file.len)]u8 = undefined;
    const sealed = try crypto.cose.seal(&buffer, &.{ .key = &storage_key, .aad = "example.com", .secret = &file });
    // The same file, back in clear. An error when any byte of `sealed` changed.
    _ = try crypto.cose.open(&file, &.{ .keys = &.{&storage_key}, .aad = "example.com", .sealed = sealed });

    if (request.len == 0 or !std.mem.startsWith(u8, &file, "-----BEGIN PRIVATE KEY-----")) return error.WrongRequest;
}
