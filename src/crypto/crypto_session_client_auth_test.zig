//! Handshakes through stdx's sessions in which the server asks for the client's certificate, over
//! TCP and under QUIC. They hold that the calls of a client that presents one, and of the server
//! that reads it, reach chapulin's. The client presents the identity that the server presents,
//! and each side trusts it by its pin. The harness is crypto_session_test_support.zig's.
const std = @import("std");
const crypto = @import("crypto.zig");
const support = @import("crypto_session_test_support.zig");
const tls = crypto.tls;
const quic = crypto.quic;
const testing = std.testing;
const Counter = support.Counter;
const Identity = support.Identity;
const Pair = support.Pair;
const alpn = support.alpn;
const server_name = support.server_name;
const cookie_key = support.cookie_key;

/// The buffer where a TCP session copies the certificates of its peer's path. chapulin requires at
/// least the length of the session's handshake buffer (chapulin's webpki_cfg.h).
const tcp_peer_chain_len = support.handshake_len;
/// The same buffer for a QUIC session, at least the length of its receive buffer.
const quic_peer_chain_len = support.receive_len;
/// The buffer of each QUIC level's CRYPTO bytes, which holds a whole flight.
const crypto_len = 4096;

test "a TCP server that asks for a certificate reads the client's through stdx's sessions" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var server_buffer: [tcp_peer_chain_len]u8 = undefined;
    var client_buffer: [tcp_peer_chain_len]u8 = undefined;
    const server_options: tls.ServerOptions = .{
        .ecdsa_p256 = .{ .chain = identity.chain.certs, .public_key = &identity.key.public_key, .private_key = &identity.key.private_key },
        .cookie_key = &cookie_key,
        .alpn = &alpn,
        .client_auth = .required,
        .client_pins = &identity.pins,
        .peer_chain = &server_buffer,
    };
    try server_options.check(context);
    const client_options: tls.ClientOptions = .{
        .trust = .{ .pins = .{ .pins = &identity.pins, .server_name = server_name } },
        .alpn = &alpn,
        .ecdsa_p256 = .{ .chain = identity.chain.certs, .public_key = &identity.key.public_key, .private_key = &identity.key.private_key },
        .peer_chain = &client_buffer,
    };
    // The pair's client reads the server's flight through record_in_flight, since it presents.
    var pair: Pair = .{};
    try pair.run(context, &server_options, &client_options);
    const client = pair.server.client_auth() orelse return error.TestUnexpectedResult;
    try testing.expect(client.matched == .pin and client.pin_index == 0 and client.anchor_index == 0);
    try testing.expectEqualSlices(u8, &identity.pins[0], &client.spki_sha256);
    // A pin vouches for the client's leaf alone, which the server copied.
    try testing.expectEqualSlices(u8, identity.chain.leaf(), pair.server.peer_certificate(0).?);
    try testing.expect(pair.server.peer_certificate(1) == null);
    try testing.expectEqual(tls.Scheme.ecdsa_secp256r1_sha256, pair.server.peer_scheme().?);
    try testing.expectEqual(tls.Scheme.ecdsa_secp256r1_sha256, pair.client.peer_scheme().?);
}

test "a TCP server that asks for no certificate reports no client" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var pair: Pair = .{};
    try pair.connect(context, &identity);
    try testing.expect(pair.server.client_auth() == null);
    // With no peer_chain the server copied no certificate, and the client presented none.
    try testing.expect(pair.server.peer_certificate(0) == null and pair.server.peer_scheme() == null);
}

/// The CRYPTO bytes that `outgoing` holds at `level`.
fn sent(buffers: *[quic.level_count][crypto_len]u8, outgoing: *const quic.Outgoing, level: quic.Level) []const u8 {
    const index = @intFromEnum(level);
    return buffers[index][0..outgoing.written[index]];
}

test "a QUIC server that asks for a certificate reads the client's through stdx's sessions" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var server_buffer: [quic_peer_chain_len]u8 = undefined;
    const server_options: quic.ServerOptions = .{
        .ecdsa_p256 = .{ .chain = identity.chain.certs, .public_key = &identity.key.public_key, .private_key = &identity.key.private_key },
        .cookie_key = &cookie_key,
        .alpn = &alpn,
        .quic_version = .v1,
        .client_auth = .required,
        .client_pins = &identity.pins,
        .peer_chain = &server_buffer,
    };
    const client_options: quic.ClientOptions = .{
        .trust = .{ .pins = .{ .pins = &identity.pins, .server_name = server_name } },
        .alpn = &alpn,
        .quic_version = .v1,
        .ecdsa_p256 = .{ .chain = identity.chain.certs, .public_key = &identity.key.public_key, .private_key = &identity.key.private_key },
    };
    var server: quic.Server(support.receive_len, .{ .client_auth = true }) = undefined;
    var client: quic.Client(support.receive_len, .{}) = undefined;
    var sni_buf: [support.server_name_len_max]u8 = undefined;
    var client_peer: [64]u8 = undefined;
    var server_peer: [64]u8 = undefined;
    const params = [_]u8{ 0x01, 0x02 };
    try server.init(context, &server_options, &params, &server_peer, &sni_buf);
    try client.init(context, &client_options, &params, &client_peer);
    const dcid = [_]u8{ 0x83, 0x94, 0xc8, 0xf0, 0x3e, 0x51, 0x57, 0x08 };
    try client.initial_keys(&dcid);
    try server.initial_keys(&dcid);

    var server_buffers: [quic.level_count][crypto_len]u8 = undefined;
    var server_out: quic.Outgoing = .{ .buffers = .{ &server_buffers[0], &server_buffers[1], &server_buffers[2] } };
    var client_buffers: [quic.level_count][crypto_len]u8 = undefined;
    var client_out: quic.Outgoing = .{ .buffers = .{ &client_buffers[0], &client_buffers[1], &client_buffers[2] } };
    var hello: [crypto_len]u8 = undefined;
    const hello_len = try client.crypto_out(.initial, &hello);
    try server.crypto_in(.initial, hello[0..hello_len], &server_out);
    // The client's flight goes into client_out at the Handshake level, and its Finished, which
    // crypto_out returns, goes after it.
    try client.crypto_in_flight(.initial, sent(&server_buffers, &server_out, .initial), &client_out);
    try client.crypto_in_flight(.handshake, sent(&server_buffers, &server_out, .handshake), &client_out);
    const level = @intFromEnum(quic.Level.handshake);
    try testing.expect(client_out.written[level] > 0);
    client_out.written[level] += try client.crypto_out(.handshake, client_buffers[level][client_out.written[level]..]);
    try server.crypto_in(.handshake, sent(&client_buffers, &client_out, .handshake), &server_out);
    try testing.expect(client.state() == .connected and server.state() == .connected);
    const authenticated = server.client_auth() orelse return error.TestUnexpectedResult;
    try testing.expect(authenticated.matched == .pin and authenticated.pin_index == 0);
    try testing.expectEqualSlices(u8, &identity.pins[0], &authenticated.spki_sha256);
    try testing.expectEqualSlices(u8, identity.chain.leaf(), server.peer_certificate(0).?);
    try testing.expectEqual(quic.Scheme.ecdsa_secp256r1_sha256, server.peer_scheme().?);
    try testing.expectEqual(quic.Scheme.ecdsa_secp256r1_sha256, client.peer_scheme().?);
}
