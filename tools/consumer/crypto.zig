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
    try share_secret(crypto);
}

/// Gives a secret to the holder of a post-quantum key.
fn share_secret(crypto: stdx.crypto.Context) !void {
    const xwing = stdx.crypto.xwing;
    // The reader keeps `reader_key`, and gives `reader_public` to whoever writes the file.
    var reader_key: [xwing.decapsulation_key_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &reader_key);
    var reader_public: [xwing.encapsulation_key_len]u8 = undefined;
    crypto.xwing.generate_key(&reader_key, &reader_public);

    // The writer makes a shared secret, and stores the ciphertext that gives it to the reader.
    var ciphertext: [xwing.ciphertext_len]u8 = undefined;
    var shared_secret: [xwing.shared_secret_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &shared_secret);
    try crypto.xwing.encapsulate(&ciphertext, &shared_secret, &reader_public);

    // The reader gets the same secret from the ciphertext.
    var opened_secret: [xwing.shared_secret_len]u8 = undefined;
    defer std.crypto.secureZero(u8, &opened_secret);
    try crypto.xwing.decapsulate(&opened_secret, &ciphertext, &reader_key);
    if (!std.mem.eql(u8, &shared_secret, &opened_secret)) return error.WrongSecret;
}

/// Makes a key, writes the request for its certificate, keeps the key's file encrypted, and signs the
/// certificate that answers the request.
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
    try sign_certificate(crypto, request);
    try make_authority(crypto, request);
}

/// Makes a root, and an intermediate that answers a request.
fn make_authority(crypto: stdx.crypto.Context, intermediate_request: []const u8) !void {
    const certificate_request = stdx.crypto.certificate_request;
    // 2027-01-15.
    const now = 1_800_000_000;

    // The root, valid for one year. Its certificate is what each client trusts.
    var root_key: certificate_request.Key = .{};
    defer root_key.wipe();
    try crypto.certificate_request.generate_key(&root_key);
    var root_der: [certificate_request.root_len_max]u8 = undefined;
    const root = try crypto.certificate_request.sign_root(&root_der, &.{
        .private_key = &root_key.private_key,
        .name = "Example root",
        .not_before = now,
        .not_after = now + 365 * 24 * 60 * 60,
    });
    // The intermediate, valid for 30 days. `intermediate_request` is the request of the server that
    // holds its key.
    var intermediate_der: [certificate_request.intermediate_len_max(root_der.len)]u8 = undefined;
    const intermediate = try crypto.certificate_request.sign_intermediate(&intermediate_der, &.{
        .request = intermediate_request,
        .root = root,
        .root_private_key = &root_key.private_key,
        .name = "Example intermediate",
        .not_before = now,
        .not_after = now + 30 * 24 * 60 * 60,
    });

    const root_fields = try stdx.crypto.tls.x509.Fields.read(root);
    const fields = try stdx.crypto.tls.x509.Fields.read(intermediate);
    if (!std.mem.eql(u8, fields.issuer, root_fields.subject)) return error.WrongIssuer;
}

/// An authority's certificate in DER, and its private key.
const Authority = struct {
    certificate: []const u8,
    private_key: *const [stdx.crypto.certificate_request.private_key_len]u8,
};

/// Signs, as a private authority, the certificate that answers a request.
fn sign_certificate(crypto: stdx.crypto.Context, request: []const u8) !void {
    const certificate_request = stdx.crypto.certificate_request;
    const tls = stdx.crypto.tls;
    var authority_der: [certificate_request.authority_len_max]u8 = undefined;
    var authority_slices: [1][]const u8 = undefined;
    const chain = try tls.Chain.from_pem(@embedFile("authority.pem"), &authority_der, &authority_slices);
    var authority_key: certificate_request.Key = .{};
    defer authority_key.wipe();
    try tls.init_from_pem(crypto, &authority_key, @embedFile("authority.key.pem"), chain.leaf());
    const authority: Authority = .{ .certificate = chain.leaf(), .private_key = &authority_key.private_key };

    // 2027-01-15, in the life of the authority's certificate.
    const now = 1_800_000_000;

    // The program decides that the requester may have this name: the request proves only that the
    // requester holds the key. The certificate is valid for one day.
    const name = "db.example.com";
    var certificate_der: [certificate_request.certificate_len_max(certificate_request.authority_len_max, name.len)]u8 = undefined;
    const certificate = try crypto.certificate_request.sign_certificate(&certificate_der, &.{
        .request = request,
        .authority = authority.certificate,
        .authority_private_key = authority.private_key,
        .name = name,
        .not_before = now,
        .not_after = now + 24 * 60 * 60,
    });
    // The certificate's PEM file, which most servers read.
    var certificate_file: [certificate_request.certificate_pem_len(certificate_der.len)]u8 = undefined;
    const certificate_pem = try certificate_request.certificate_to_pem(&certificate_file, certificate);

    if (!std.mem.startsWith(u8, certificate_pem, "-----BEGIN CERTIFICATE-----")) return error.WrongCertificate;
}
