//! `stdx.crypto.certificate_request`: what a program needs to ask an authority for a P-256
//! certificate, as an ACME client does (RFC 8555 §7.4): a new key pair, the PEM file of its private
//! key, and a PKCS #10 request (RFC 2986), all chapulin's (its decision 363). A program that is an
//! authority itself writes its own certificates with `sign_root` and `sign_intermediate` (chapulin's
//! decision 369), and answers a request with `sign_certificate` (chapulin's decision 364). The type is
//! also the value's field `certificate_request`, so a program calls
//! `crypto.certificate_request.write(...)`. Each call draws what it needs from the value's random
//! source, and wipes what is secret. chapulin builds the calls for a host target alone, and on another each names
//! that in a compile error.
const std = @import("std");
const chapulin = @import("chapulin");
const chapulin_request = chapulin.tcp.certificate_request;
const chapulin_base64 = chapulin.tcp.scram;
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
pub const request_len_max = chapulin_request.request_len_max;
/// The longest certificate of an authority that `sign_certificate` takes, in bytes of DER.
pub const authority_len_max = chapulin_request.authority_len_max;
/// The bytes that hold any certificate for a name of `name_len` bytes, under an authority whose own
/// certificate is `authority_len` bytes of DER.
pub const certificate_len_max = chapulin_request.certificate_len_max;
/// What a certificate authenticates (RFC 5280 §4.2.1.12): a TLS server, or a TLS client that presents
/// it to a server.
pub const Purpose = chapulin_request.Purpose;

/// The longest name of an authority that `sign_root` and `sign_intermediate` take, in bytes.
pub const authority_name_len_max = chapulin_request.ca_name_len_max;
/// The bytes that hold any root's certificate.
pub const root_len_max = chapulin_request.ca_certificate_len_max(0);
/// The bytes that hold any intermediate's certificate, under a root whose own certificate is
/// `root_len` bytes of DER.
pub const intermediate_len_max = chapulin_request.ca_certificate_len_max;

/// What `write` takes: the private key, and the names, as "example.com" or "*.example.com".
pub const WriteOptions = struct {
    private_key: *const [private_key_len]u8,
    names: []const []const u8,
};

/// What `sign_certificate` takes. Every byte is public but the authority's private key.
pub const SignCertificateOptions = struct {
    /// The DER of the request, whose public key the certificate is for.
    request: []const u8,
    /// The DER of the authority's own certificate, and the private key of that certificate.
    authority: []const u8,
    authority_private_key: *const [private_key_len]u8,
    /// The one name of the certificate, as "example.com" or "*.example.com". The program chooses it:
    /// the call ignores the names that the request asks for.
    name: []const u8,
    /// The first and the last second at which the certificate is valid, in seconds since 1970.
    not_before: u64,
    not_after: u64,
    /// What the certificate authenticates. A server with `client_anchors` refuses a client that presents
    /// a server's certificate, and a client with `web_pki` refuses a server that presents a client's. A
    /// program that is both needs two certificates.
    purpose: Purpose = .server,
};

/// What `sign_root` takes. Every byte is public but the private key.
pub const SignRootOptions = struct {
    /// The key that the root certifies, and that signs the certificate.
    private_key: *const [private_key_len]u8,
    /// The authority's name, the commonName of its certificate, in printable ASCII.
    name: []const u8,
    /// The first and the last second at which the certificate is valid, in seconds since 1970.
    not_before: u64,
    not_after: u64,
};

/// What `sign_intermediate` takes. Every byte is public but the root's private key.
pub const SignIntermediateOptions = struct {
    /// The DER of the request, whose public key the certificate is for.
    request: []const u8,
    /// The DER of the root's certificate, and the private key of that certificate.
    root: []const u8,
    root_private_key: *const [private_key_len]u8,
    /// The intermediate's name, in printable ASCII. It is not the root's name. The call ignores the
    /// names that the request asks for.
    name: []const u8,
    /// The first and the last second at which the certificate is valid, in seconds since 1970.
    not_before: u64,
    not_after: u64,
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

/// The DER of a certificate for one name and the key of a request, signed by the authority: the
/// start of `der`, which `certificate_len_max` gives a length for and which overlaps no input. The call
/// draws the serial number. It checks that whoever wrote the request holds its private key, and not
/// that they may have the name, which the program decides. error.Cap for a `der` that is too short.
/// error.Invalid for:
/// - a request with a wrong signature or a key that is not P-256;
/// - an authority's certificate that this module's README does not admit, and a private key that is not
///   its own;
/// - a name that `write` refuses;
/// - a `not_before` that is not before `not_after`, and a `not_after` past the authority's last second or
///   past the year 9999;
/// - a random source that writes zeros.
/// The call reads no clock, so it does not refuse an authority whose life ended or did not start.
pub fn sign_certificate(self: *const CertificateRequest, der: []u8, options: *const SignCertificateOptions) error{ Cap, Invalid }![]const u8 {
    var serial: [chapulin_request.serial_len]u8 = undefined;
    self.random.bytes(&serial);
    var noise: [chapulin_request.noise_len]u8 = undefined;
    self.random.bytes(&noise);
    defer std.crypto.secureZero(u8, &noise);
    return chapulin_request.sign_certificate(self.description.on_thread(), der, &.{
        .request = options.request,
        .authority = options.authority,
        .authority_private_key = options.authority_private_key,
        .noise = &noise,
        .serial = &serial,
        .name = options.name,
        .not_before = options.not_before,
        .not_after = options.not_after,
        .purpose = options.purpose,
    });
}

/// The DER of a root's certificate, which its own key signs: the start of `der`, which `root_len_max`
/// gives a length for and which overlaps no input. A peer that trusts it takes each certificate that
/// the key signs, and each one that an intermediate directly below it signs. The call draws the serial
/// number. error.Cap for a `der` that is too short. error.Invalid for:
/// - a private key out of range;
/// - a name that is empty, is longer than `authority_name_len_max` or is not printable ASCII;
/// - a `not_before` that is not before `not_after`, and a `not_after` past the year 9999;
/// - a random source that writes zeros.
pub fn sign_root(self: *const CertificateRequest, der: []u8, options: *const SignRootOptions) error{ Cap, Invalid }![]const u8 {
    return self.sign_authority(der, options, null);
}

/// The DER of an intermediate's certificate, which a root signs: the start of `der`, which
/// `intermediate_len_max` gives a length for and which overlaps no input. The intermediate's key can
/// sign for servers and clients with `sign_certificate`, and makes no other authority. Each of those
/// presents its own certificate and then the intermediate's, to a peer that trusts the root. The call
/// draws the serial number. The program decides which requester becomes an authority. error.Cap for a `der`
/// that is too short. error.Invalid for:
/// - a request or a root that `sign_certificate` refuses, for a server or for a client;
/// - a `root_private_key` that is not the key of the root's certificate;
/// - a root whose pathLenConstraint is 0, as an intermediate's is;
/// - a request for the root's own key;
/// - a name that `sign_root` refuses, and the root's own name;
/// - a `not_before` that is not before `not_after`, and a `not_after` past the root's last second;
/// - a random source that writes zeros.
/// The call reads no clock, so it does not refuse a root whose validity period ended or has not
/// started. stdx writes no revocation list, so whoever holds a leaked intermediate key can sign with it
/// until the certificate's `not_after`.
pub fn sign_intermediate(self: *const CertificateRequest, der: []u8, options: *const SignIntermediateOptions) error{ Cap, Invalid }![]const u8 {
    return self.sign_authority(der, &.{
        .private_key = options.root_private_key,
        .name = options.name,
        .not_before = options.not_before,
        .not_after = options.not_after,
    }, .{ .request = options.request, .root = options.root });
}

/// What an intermediate's certificate takes from others: its request and its root's certificate.
const Issued = struct { request: []const u8, root: []const u8 };

/// Signs an intermediate's certificate from `issued`, or a root's when it is null. The private key of
/// `options` signs either one.
fn sign_authority(self: *const CertificateRequest, der: []u8, options: *const SignRootOptions, issued: ?Issued) error{ Cap, Invalid }![]const u8 {
    var serial: [chapulin_request.serial_len]u8 = undefined;
    self.random.bytes(&serial);
    var noise: [chapulin_request.noise_len]u8 = undefined;
    self.random.bytes(&noise);
    defer std.crypto.secureZero(u8, &noise);
    return chapulin_request.sign_ca_certificate(self.description.on_thread(), der, &.{
        .request = if (issued) |parts| parts.request else null,
        .authority = if (issued) |parts| parts.root else null,
        .authority_private_key = options.private_key,
        .noise = &noise,
        .serial = &serial,
        .common_name = options.name,
        .not_before = options.not_before,
        .not_after = options.not_after,
    });
}

const pem_begin = "-----BEGIN CERTIFICATE-----\n";
const pem_end = "-----END CERTIFICATE-----\n";
/// The bytes of DER in one line of a PEM file, which RFC 7468 §2 writes as 64 characters.
const pem_line_der_len = 48;

/// The length of the PEM file of a certificate of `der_len` bytes.
pub fn certificate_pem_len(der_len: usize) usize {
    const lines = std.math.divCeil(usize, der_len, pem_line_der_len) catch unreachable;
    return pem_begin.len + chapulin_base64.base64_len(der_len) + lines + pem_end.len;
}

/// The PEM file of a certificate (RFC 7468 §5), which most servers read: the start of `pem`, which
/// `certificate_pem_len` gives the length of and which overlaps no byte of `der`. The call copies `der` and checks none of it. error.Cap for a
/// `pem` that is too short, and then nothing is written.
pub fn certificate_to_pem(pem: []u8, der: []const u8) error{Cap}![]const u8 {
    // RFC 7468 §2: each line but the last has 64 characters, so the length is known before the text.
    if (pem.len < certificate_pem_len(der.len)) return error.Cap;
    var file: std.ArrayList(u8) = .initBuffer(pem);
    file.appendSliceAssumeCapacity(pem_begin);
    var lines = std.mem.window(u8, der, pem_line_der_len, pem_line_der_len);
    while (lines.next()) |line| {
        if (line.len == 0) break;
        const text = try chapulin_base64.base64_encode(file.unusedCapacitySlice(), line);
        file.items.len += text.len;
        file.appendAssumeCapacity('\n');
    }
    file.appendSliceAssumeCapacity(pem_end);
    std.debug.assert(file.items.len == certificate_pem_len(der.len));
    return file.items;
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
