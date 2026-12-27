//! The certificates that `certificate_request.sign_certificate` writes, as a server and a client use
//! them: from a key and a request to a TLS connection whose two sides trust the authority alone.
//!
//! The authority in testdata/ is a self-signed P-256 certificate. These openssl 3 commands made it:
//!
//!     openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes \
//!       -keyout authority.key.pem -out authority.pem -days 36500 -subj "/CN=Test authority" \
//!       -addext keyUsage=critical,keyCertSign
//!     openssl pkcs8 -topk8 -nocrypt -in authority.key.pem -out authority.key.pem
const std = @import("std");
const crypto = @import("crypto.zig");
const support = @import("crypto_session_test_support.zig");
const tls = crypto.tls;
const certificate_request = crypto.certificate_request;
const testing = std.testing;

const authority_pem = @embedFile("testdata/authority.pem");
const authority_key_pem = @embedFile("testdata/authority.key.pem");
const name = "db.example.com";
/// The buffer of the authority's DER, and of the anchor read from it.
const authority_der_len = 1024;
/// 2027-01-15 08:00:00 UTC, in the life of the authority, and the certificate's life around it.
const now = 1_800_000_000;
const hour = 3600;
/// The bytes in one line of 64 characters (RFC 7468 §2).
const line_der_len = 48;

/// A new key and its certificate, with the authority that signed it. `connect_both` uses the key for both
/// sides.
const Signed = struct {
    context: crypto.Context,
    authority_der: [authority_der_len]u8 = undefined,
    authority_slices: [1][]const u8 = undefined,
    authority: []const u8 = &.{},
    authority_key: certificate_request.Key = .{},
    key: certificate_request.Key = .{},
    request_buffer: [certificate_request.request_len_max(name.len, 1)]u8 = undefined,
    request: []const u8 = &.{},
    der: [certificate_request.certificate_len_max(authority_der_len, name.len)]u8 = undefined,
    certificate: []const u8 = &.{},

    fn init(self: *Signed, counter: *support.Counter) !void {
        self.* = .{ .context = counter.context() };
        const chain = try tls.Chain.from_pem(authority_pem, &self.authority_der, &self.authority_slices);
        self.authority = chain.leaf();
        try tls.init_from_pem(self.context, &self.authority_key, authority_key_pem, self.authority);
        try self.context.certificate_request.generate_key(&self.key);
        self.request = try self.context.certificate_request.write(&self.request_buffer, &.{
            .private_key = &self.key.private_key,
            .names = &.{name},
        });
        const options = self.sign_options();
        self.certificate = try self.context.certificate_request.sign_certificate(&self.der, &options);
    }

    fn sign_options(self: *const Signed) certificate_request.SignCertificateOptions {
        return .{
            .request = self.request,
            .authority = self.authority,
            .authority_private_key = &self.authority_key.private_key,
            .name = name,
            .not_before = now - hour,
            .not_after = now + hour,
        };
    }

    fn wipe(self: *Signed) void {
        self.authority_key.wipe();
        self.key.wipe();
    }

    /// A handshake in which the server presents a certificate of purpose `server` and the client one of
    /// purpose `client_purpose`, and each side trusts the authority alone.
    fn connect_both(self: *Signed, client_purpose: certificate_request.Purpose) !void {
        var options = self.sign_options();
        options.purpose = client_purpose;
        var client_der: [self.der.len]u8 = undefined;
        const client_certificate = try self.context.certificate_request.sign_certificate(&client_der, &options);
        var anchor_der: [authority_der_len]u8 = undefined;
        var anchor_buffer: [1]tls.Anchors.Entry = undefined;
        const anchors = try tls.Anchors.from_pem(authority_pem, &anchor_der, &anchor_buffer);
        var time: u64 = now;
        const clock: tls.Clock = .{ .now_seconds = read_clock, .clock_io = &time };
        const server_options: tls.ServerOptions = .{
            .ecdsa_p256 = self.identity(&.{self.certificate}),
            .cookie_key = &support.cookie_key,
            .alpn = &support.alpn,
            .clock = clock,
            .client_auth = .required,
            .client_anchors = &anchors,
        };
        try server_options.check(self.context);
        const client_options: tls.ClientOptions = .{
            .trust = .{ .web_pki = .{ .anchors = &anchors, .server_name = name, .clock = clock } },
            .alpn = &support.alpn,
            .ecdsa_p256 = self.identity(&.{client_certificate}),
        };
        var pair: support.Pair = .{};
        try pair.run(self.context, &server_options, &client_options);
        const client = pair.server.client_auth() orelse return error.TestUnexpectedResult;
        try testing.expectEqual(.anchor, client.matched);
    }

    fn identity(self: *const Signed, chain: []const []const u8) tls.EcdsaP256Identity {
        return .{ .chain = chain, .public_key = &self.key.public_key, .private_key = &self.key.private_key };
    }

    /// A handshake of a server that presents the certificate, read back from its PEM file, with a
    /// client that trusts the authority and wants `server_name` at the time `clock_time`.
    fn connect(self: *Signed, server_name: []const u8, clock_time: u64) !void {
        var pem: [certificate_request.certificate_pem_len(self.der.len)]u8 = undefined;
        const file = try certificate_request.certificate_to_pem(&pem, self.certificate);
        var der: [self.der.len]u8 = undefined;
        var slices: [1][]const u8 = undefined;
        const chain = try tls.Chain.from_pem(file, &der, &slices);
        const server_options: tls.ServerOptions = .{
            .ecdsa_p256 = self.identity(chain.certs),
            .cookie_key = &support.cookie_key,
            .alpn = &support.alpn,
        };
        try server_options.check(self.context);
        var anchor_der: [authority_der_len]u8 = undefined;
        var anchor_buffer: [1]tls.Anchors.Entry = undefined;
        const anchors = try tls.Anchors.from_pem(authority_pem, &anchor_der, &anchor_buffer);
        var time = clock_time;
        const client_options: tls.ClientOptions = .{
            .trust = .{ .web_pki = .{
                .anchors = &anchors,
                .server_name = server_name,
                .clock = .{ .now_seconds = read_clock, .clock_io = &time },
            } },
            .alpn = &support.alpn,
        };
        var pair: support.Pair = .{};
        try pair.run(self.context, &server_options, &client_options);
    }
};

fn read_clock(clock_io: ?*anyopaque) callconv(.c) u64 {
    const time: *const u64 = @ptrCast(@alignCast(clock_io));
    return time.*;
}

test "a client that trusts the authority alone connects to a server with a signed certificate" {
    var counter: support.Counter = .{};
    var signed: Signed = undefined;
    try signed.init(&counter);
    defer signed.wipe();
    try signed.connect(name, now);

    // The client refuses the same certificate for another name, before its first second and after its last.
    try testing.expectError(error.Auth, signed.connect("other.example.com", now));
    try testing.expectError(error.Auth, signed.connect(name, now - hour - 1));
    try testing.expectError(error.Auth, signed.connect(name, now + hour + 1));
}

test "a server that trusts the authority takes a client's certificate, and refuses a server's from a client" {
    var counter: support.Counter = .{};
    var signed: Signed = undefined;
    try signed.init(&counter);
    defer signed.wipe();
    try signed.connect_both(.client);
    try testing.expectError(error.Proto, signed.connect_both(.server));
    // The client refuses a server that presents a client's certificate.
    var options = signed.sign_options();
    options.purpose = .client;
    signed.certificate = try signed.context.certificate_request.sign_certificate(&signed.der, &options);
    try testing.expectError(error.Proto, signed.connect(name, now));
}

test "a signed certificate holds the drawn serial number, and its channel binding is its SHA-256" {
    var counter: support.Counter = .{};
    var signed: Signed = undefined;
    try signed.init(&counter);
    defer signed.wipe();
    const first = try tls.x509.Fields.read(signed.certificate);
    var again: [signed.der.len]u8 = undefined;
    const options = signed.sign_options();
    // Each call draws the serial number's 16 bytes, and the 32 of the signature's noise.
    counter.count = 100;
    const second = try tls.x509.Fields.read(try signed.context.certificate_request.sign_certificate(&again, &options));
    try testing.expectEqual(@as(u8, 100 + 16 + 32), counter.count);
    try testing.expect(!std.mem.eql(u8, first.serial, second.serial));
    // The serial number is the first 16 bytes, whose first two bits are 01 as they must be.
    for (second.serial, 100..) |byte, drawn| try testing.expectEqual(drawn, byte);

    // RFC 5929 §4.1: the hash of the certificate's signature, ecdsa-with-SHA256.
    var binding_buffer: [crypto.scram.tls_server_end_point_len_max]u8 = undefined;
    const binding = try signed.context.scram.tls_server_end_point(&binding_buffer, signed.certificate);
    var digest: [crypto.hash.sha256_len]u8 = undefined;
    try signed.context.hash.sha256(&digest, signed.certificate);
    try testing.expectEqualSlices(u8, &digest, binding);
}

test "sign_certificate refuses a changed request, another authority's key, a bad name and a short buffer" {
    var counter: support.Counter = .{};
    var signed: Signed = undefined;
    try signed.init(&counter);
    defer signed.wipe();
    const sign = &signed.context.certificate_request;
    var der: [signed.der.len]u8 = undefined;

    var changed = signed.request_buffer;
    changed[signed.request.len - 1] ^= 1;
    var options = signed.sign_options();
    options.request = changed[0..signed.request.len];
    try testing.expectError(error.Invalid, sign.sign_certificate(&der, &options));

    options = signed.sign_options();
    options.authority_private_key = &signed.key.private_key;
    try testing.expectError(error.Invalid, sign.sign_certificate(&der, &options));

    options = signed.sign_options();
    options.name = "192.0.2.1";
    try testing.expectError(error.Invalid, sign.sign_certificate(&der, &options));

    options = signed.sign_options();
    std.mem.swap(u64, &options.not_before, &options.not_after);
    try testing.expectError(error.Invalid, sign.sign_certificate(&der, &options));

    options = signed.sign_options();
    try testing.expectError(error.Cap, sign.sign_certificate(der[0..100], &options));
}

test "certificate_to_pem writes the lines that openssl writes, at each length around a line's" {
    var der: [authority_der_len]u8 = undefined;
    var slices: [1][]const u8 = undefined;
    const authority = (try tls.Chain.from_pem(authority_pem, &der, &slices)).leaf();
    var file: [certificate_request.certificate_pem_len(authority_der_len)]u8 = undefined;
    try testing.expectEqualStrings(authority_pem, try certificate_request.certificate_to_pem(&file, authority));

    for ([_]usize{ 0, 1, 47, 48, 49, 96, 97 }) |len| {
        const wanted = certificate_request.certificate_pem_len(len);
        try testing.expectError(error.Cap, certificate_request.certificate_to_pem(file[0 .. wanted - 1], authority[0..len]));
        const text = try certificate_request.certificate_to_pem(file[0..wanted], authority[0..len]);
        try testing.expectEqual(wanted, text.len);
        try expect_decodes(authority[0..len], text);
    }
}

/// Holds the lines of `text` between its first and its last to the bytes of `der`.
fn expect_decodes(der: []const u8, text: []const u8) !void {
    var lines = std.mem.splitScalar(u8, text, '\n');
    try testing.expectEqualStrings("-----BEGIN CERTIFICATE-----", lines.first());
    var parts = std.mem.window(u8, der, line_der_len, line_der_len);
    for (0..der.len / line_der_len + 1) |_| {
        const part = parts.next() orelse break;
        if (part.len == 0) break;
        var bytes: [line_der_len]u8 = undefined;
        try testing.expectEqualSlices(u8, part, try crypto.scram.base64_decode(&bytes, lines.next().?));
    }
    try testing.expectEqualStrings("-----END CERTIFICATE-----", lines.next().?);
    try testing.expectEqualStrings("", lines.rest());
}
