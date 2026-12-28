//! The certificates that `certificate_request.sign_root` and `sign_intermediate` write, as an authority
//! uses them: a root, an intermediate below it, and a TLS connection whose two sides present a
//! certificate that the intermediate signed and trust the root alone.
const std = @import("std");
const crypto = @import("crypto.zig");
const support = @import("crypto_session_test_support.zig");
const tls = crypto.tls;
const certificate_request = crypto.certificate_request;
const testing = std.testing;

const name = "db.example.com";
const root_name = "Example root";
/// The longest DER of a root's certificate.
const root_der_len = certificate_request.root_len_max;
const intermediate_der_len = certificate_request.intermediate_len_max(root_der_len);
/// 2027-01-15 08:00:00 UTC, and the certificates' lives around it.
const now = 1_800_000_000;
const hour = 3600;
/// The root is valid this long before and after `now`, and an intermediate half as long.
const root_margin = 7200;
/// The certificates that each side presents: its own and the intermediate's.
const chain_len_max = 2;
/// The keys that ask for a certificate: the intermediate's, and the one of the server and the client.
const request_count = 2;
/// The sides of a connection.
const side_count = 2;

/// A root, an intermediate below it and a key with a request, which stands for a server and a client.
const Authority = struct {
    context: crypto.Context,
    root_key: certificate_request.Key = .{},
    intermediate_key: certificate_request.Key = .{},
    key: certificate_request.Key = .{},
    root_buffer: [root_der_len]u8 = undefined,
    root: []const u8 = &.{},
    request_buffer: [request_count][certificate_request.request_len_max(name.len, 1)]u8 = undefined,
    intermediate_request: []const u8 = &.{},
    request: []const u8 = &.{},
    intermediate_buffer: [intermediate_der_len]u8 = undefined,
    intermediate: []const u8 = &.{},

    fn init(self: *Authority, counter: *support.Counter) !void {
        self.* = .{ .context = counter.context() };
        const calls = &self.context.certificate_request;
        for ([_]*certificate_request.Key{ &self.root_key, &self.intermediate_key, &self.key }) |key| {
            try calls.generate_key(key);
            // A key takes 128 bytes, so the counter would give the first and the third the same ones.
            counter.count +%= 1;
        }
        self.root = try calls.sign_root(&self.root_buffer, &self.root_options());
        self.intermediate_request = try calls.write(&self.request_buffer[0], &.{
            .private_key = &self.intermediate_key.private_key,
            .names = &.{name},
        });
        self.request = try calls.write(&self.request_buffer[1], &.{
            .private_key = &self.key.private_key,
            .names = &.{name},
        });
        self.intermediate = try calls.sign_intermediate(&self.intermediate_buffer, &self.intermediate_options());
    }

    fn root_options(self: *const Authority) certificate_request.SignRootOptions {
        return .{
            .private_key = &self.root_key.private_key,
            .name = root_name,
            .not_before = now - root_margin,
            .not_after = now + root_margin,
        };
    }

    fn intermediate_options(self: *const Authority) certificate_request.SignIntermediateOptions {
        return .{
            .request = self.intermediate_request,
            .root = self.root,
            .root_private_key = &self.root_key.private_key,
            .name = "Example intermediate",
            .not_before = now - hour,
            .not_after = now + hour,
        };
    }

    fn wipe(self: *Authority) void {
        self.root_key.wipe();
        self.intermediate_key.wipe();
        self.key.wipe();
    }

    /// A handshake at `clock_time` in which each side presents a certificate that the intermediate
    /// signed, with the intermediate's behind it when `whole`, and trusts the root's PEM file alone.
    fn connect(self: *Authority, clock_time: u64, whole: bool) !void {
        var buffers: [side_count][certificate_request.certificate_len_max(intermediate_der_len, name.len)]u8 = undefined;
        const server_chain = [_][]const u8{ try self.sign(&buffers[0], .server), self.intermediate };
        const client_chain = [_][]const u8{ try self.sign(&buffers[1], .client), self.intermediate };
        const chain_len: usize = if (whole) chain_len_max else 1;

        var file: [certificate_request.certificate_pem_len(root_der_len)]u8 = undefined;
        const root_pem = try certificate_request.certificate_to_pem(&file, self.root);
        var anchor_der: [root_der_len]u8 = undefined;
        var anchor_buffer: [1]tls.Anchors.Entry = undefined;
        const anchors = try tls.Anchors.from_pem(root_pem, &anchor_der, &anchor_buffer);
        var time = clock_time;
        const clock: tls.Clock = .{ .now_seconds = read_clock, .clock_io = &time };
        const server_options: tls.ServerOptions = .{
            .ecdsa_p256 = self.identity(server_chain[0..chain_len]),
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
            .ecdsa_p256 = self.identity(client_chain[0..chain_len]),
        };
        var pair: support.Pair = .{};
        try pair.run(self.context, &server_options, &client_options);
        const client = pair.server.client_auth() orelse return error.TestUnexpectedResult;
        try testing.expectEqual(.anchor, client.matched);
    }

    /// A certificate of the intermediate that is valid as long as the intermediate.
    fn sign(self: *const Authority, der: []u8, purpose: certificate_request.Purpose) ![]const u8 {
        return self.context.certificate_request.sign_certificate(der, &.{
            .request = self.request,
            .authority = self.intermediate,
            .authority_private_key = &self.intermediate_key.private_key,
            .name = name,
            .not_before = now - hour,
            .not_after = now + hour,
            .purpose = purpose,
        });
    }

    fn identity(self: *const Authority, chain: []const []const u8) tls.EcdsaP256Identity {
        return .{ .chain = chain, .public_key = &self.key.public_key, .private_key = &self.key.private_key };
    }
};

fn read_clock(clock_io: ?*anyopaque) callconv(.c) u64 {
    const time: *const u64 = @ptrCast(@alignCast(clock_io));
    return time.*;
}

test "two sides with certificates of an intermediate connect when each trusts the root alone" {
    var counter: support.Counter = .{};
    var authority: Authority = undefined;
    try authority.init(&counter);
    defer authority.wipe();
    try authority.connect(now, true);
    // Without the intermediate's certificate the client finds no path to the root.
    try testing.expectError(error.Auth, authority.connect(now, false));
    try testing.expectError(error.Auth, authority.connect(now + hour + 1, true));
}

test "a root and an intermediate hold their names, times and drawn serial numbers" {
    var counter: support.Counter = .{};
    var authority: Authority = undefined;
    try authority.init(&counter);
    defer authority.wipe();
    const calls = &authority.context.certificate_request;
    // Each call draws the serial number's 16 bytes, and the 32 of the signature's noise.
    counter.count = 100;
    var der: [intermediate_der_len]u8 = undefined;
    const root = try calls.sign_root(&der, &authority.root_options());
    try testing.expectEqual(@as(u8, 100 + 16 + 32), counter.count);
    const root_fields = try tls.x509.Fields.read(root);
    for (root_fields.serial, 100..) |byte, drawn| try testing.expectEqual(drawn, byte);
    try testing.expectEqualSlices(u8, root_fields.subject, root_fields.issuer);
    try testing.expect(std.mem.endsWith(u8, root_fields.subject, root_name));

    const fields = try tls.x509.Fields.read(authority.intermediate);
    try testing.expectEqualSlices(u8, root_fields.subject, fields.issuer);
    try testing.expect(std.mem.endsWith(u8, fields.subject, authority.intermediate_options().name));
    try testing.expect(std.mem.endsWith(u8, fields.public_key_info, &authority.intermediate_key.public_key));
    // UTCTime, one hour before and after 2027-01-15 08:00:00.
    try testing.expect(std.mem.endsWith(u8, fields.not_before, "270115070000Z"));
    try testing.expect(std.mem.endsWith(u8, fields.not_after, "270115090000Z"));
}

test "sign_root refuses a bad name, times in the wrong order and a short buffer" {
    var counter: support.Counter = .{};
    var authority: Authority = undefined;
    try authority.init(&counter);
    defer authority.wipe();
    const calls = &authority.context.certificate_request;
    var der: [root_der_len]u8 = undefined;
    const longest = [_]u8{'a'} ** certificate_request.authority_name_len_max;
    var options = authority.root_options();
    options.name = &longest;
    _ = try calls.sign_root(&der, &options);
    for ([_][]const u8{ "", &longest ++ "a", "Ra\u{ed}z" }) |bad| {
        options.name = bad;
        try testing.expectError(error.Invalid, calls.sign_root(&der, &options));
    }
    options = authority.root_options();
    std.mem.swap(u64, &options.not_before, &options.not_after);
    try testing.expectError(error.Invalid, calls.sign_root(&der, &options));
    try testing.expectError(error.Cap, calls.sign_root(der[0..100], &authority.root_options()));
}

test "sign_intermediate refuses an intermediate as its root, the root's name, a later end and another key" {
    var counter: support.Counter = .{};
    var authority: Authority = undefined;
    try authority.init(&counter);
    defer authority.wipe();
    const calls = &authority.context.certificate_request;
    var der: [intermediate_der_len]u8 = undefined;

    var options = authority.intermediate_options();
    options.request = authority.request;
    options.root = authority.intermediate;
    options.root_private_key = &authority.intermediate_key.private_key;
    options.name = "Example second intermediate";
    try testing.expectError(error.Invalid, calls.sign_intermediate(&der, &options));

    options = authority.intermediate_options();
    options.name = root_name;
    try testing.expectError(error.Invalid, calls.sign_intermediate(&der, &options));

    options = authority.intermediate_options();
    options.not_after = now + root_margin;
    _ = try calls.sign_intermediate(&der, &options);
    options.not_after += 1;
    try testing.expectError(error.Invalid, calls.sign_intermediate(&der, &options));

    options = authority.intermediate_options();
    options.root_private_key = &authority.key.private_key;
    try testing.expectError(error.Invalid, calls.sign_intermediate(&der, &options));

    options = authority.intermediate_options();
    var root_request: [certificate_request.request_len_max(name.len, 1)]u8 = undefined;
    options.request = try calls.write(&root_request, &.{
        .private_key = &authority.root_key.private_key,
        .names = &.{name},
    });
    try testing.expectError(error.Invalid, calls.sign_intermediate(&der, &options));

    options = authority.intermediate_options();
    try testing.expectError(error.Cap, calls.sign_intermediate(der[0..100], &options));
}
