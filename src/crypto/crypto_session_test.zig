//! Handshakes through stdx's sessions, over TCP and under QUIC, which hold that each session's
//! `init` fills chapulin's options from the `Context` and that its calls reach chapulin's.
//!
//! The server's identity in testdata/ is a self-signed P-256 certificate for localhost, which the
//! client trusts by the SHA-256 of its SubjectPublicKeyInfo alone, so no clock or anchor takes
//! part. These openssl 3 commands made it:
//!
//!     openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes \
//!       -keyout leaf.key.pem -out leaf.pem -days 36500 -subj "/CN=localhost" \
//!       -addext "subjectAltName=DNS:localhost"
//!     openssl pkcs8 -topk8 -nocrypt -in leaf.key.pem -out leaf.key.pem
//!     openssl x509 -in leaf.pem -pubkey -noout | openssl pkey -pubin -outform DER \
//!       | openssl dgst -sha256 -hex | awk '{print $2}' > leaf.spki.sha256
const std = @import("std");
const platform = @import("platform");
const crypto = @import("crypto.zig");
const tls = crypto.tls;
const quic = crypto.quic;
const testing = std.testing;

const leaf_pem = @embedFile("testdata/leaf.pem");
const key_pem = @embedFile("testdata/leaf.key.pem");
const pin_hex = @embedFile("testdata/leaf.spki.sha256");

/// The room of a TCP session's handshake buffer, the length chapulin's docs/zig.md gives.
const handshake_len = 20_480;
/// The room for the server_name the client sends, which the server's session copies.
const server_name_len_max = 255;
/// The room of a QUIC session's receive buffer.
const receive_len = 20_480;
const alpn = [_][]const u8{"h2"};
const server_name = "localhost";
/// The room for the leaf certificate's DER, which is under 1 KiB.
const der_len_max = 2048;
/// The room of each direction's pipe, which holds a whole flight.
const pipe_len = 32_768;
/// The room for one record of a test's plaintext, with the record's header and tag.
const record_len_max = 256;
/// The rounds of a TCP handshake: the ClientHello, then the client's Finished.
const handshake_rounds_max = 4;
/// The room for one test packet, its header and its tag.
const packet_len_max = 64;
/// A 1-RTT packet's first byte with the fixed bit and a 2-byte packet number (RFC 9000 §17.3.1).
const short_header_byte = 0x41;
const packet_number_len = 2;
/// The length of the secret each side exports.
const secret_len = 32;
/// The byte the HelloRetryRequest cookie key repeats.
const cookie_byte = 0x5a;

/// A fixed source for the tests, which writes the bytes of a counter. It is no random source: a
/// program passes the operating system's entropy, as src/crypto/README.md shows.
const Counter = struct {
    count: u8 = 1,

    fn fill(pointer: *anyopaque, bytes: []u8) void {
        const counter: *Counter = @ptrCast(@alignCast(pointer));
        for (bytes) |*byte| {
            byte.* = counter.count;
            counter.count +%= 1;
        }
    }

    fn context(self: *Counter) crypto.Context {
        return crypto.init(platform.CpuFeatures.detect(), .{ .ptr = self, .fillFn = fill });
    }
};

/// The server's identity, decoded from testdata/ into its own storage.
const Identity = struct {
    der: [der_len_max]u8 = undefined,
    slices: [1][]const u8 = undefined,
    chain: tls.Chain = .{},
    key: tls.EcdsaP256Key = .{},
    pins: [1]tls.SpkiPin = undefined,

    fn load(self: *Identity, context: crypto.Context) !void {
        self.chain = try tls.Chain.from_pem(leaf_pem, &self.der, &self.slices);
        try tls.init_from_pem(context, &self.key, key_pem, self.chain.leaf());
        _ = try std.fmt.hexToBytes(&self.pins[0], std.mem.trimEnd(u8, pin_hex, "\n"));
    }
};

/// Bytes one side wrote and the other has not yet taken.
const Pipe = struct {
    bytes: [pipe_len]u8 = undefined,
    start: usize = 0,
    end: usize = 0,

    fn pending(self: *Pipe) []u8 {
        return self.bytes[self.start..self.end];
    }

    fn free(self: *Pipe) []u8 {
        return self.bytes[self.end..];
    }

    fn push(self: *Pipe, n: usize) void {
        self.end += n;
    }

    fn pop(self: *Pipe, n: usize) void {
        self.start += n;
    }
};

const cookie_key = [_]u8{cookie_byte} ** tls.c.CH_SRV_COOKIE_KEY_LEN;

/// A TCP client and server, the handshake buffer each `init` takes, and a pipe each way. A
/// connected session answers at the address its `init` got alone, so a test makes one `Pair`
/// and passes its address.
const Pair = struct {
    server: tls.Server(.{}) = undefined,
    client: tls.Client(.{}) = undefined,
    server_handshake: [handshake_len]u8 = undefined,
    client_handshake: [handshake_len]u8 = undefined,
    sni_buf: [server_name_len_max]u8 = undefined,
    to_server: Pipe = .{},
    to_client: Pipe = .{},

    /// Starts both sessions on `identity` and runs the handshake until both are connected.
    fn connect(self: *Pair, context: crypto.Context, identity: *Identity) !void {
        const server_options: tls.ServerOptions = .{
            .ecdsa_p256 = .{ .chain = identity.chain.certs, .public_key = &identity.key.public_key, .private_key = &identity.key.private_key },
            .cookie_key = &cookie_key,
            .alpn = &alpn,
        };
        try server_options.check(context);
        const client_options: tls.ClientOptions = .{ .trust = .{ .pins = .{ .pins = &identity.pins, .server_name = server_name } }, .alpn = &alpn };
        try self.server.init(context, &server_options, &self.sni_buf, &self.server_handshake);
        try self.client.init(context, &client_options, &self.client_handshake);
        for (0..handshake_rounds_max) |_| {
            self.to_server.push(try self.client.record_out(self.to_server.free()));
            if (self.to_server.pending().len > 0) {
                const progress = try self.server.record_in(self.to_server.pending(), self.to_client.free());
                self.to_server.pop(progress.consumed);
                self.to_client.push(progress.written);
            }
            if (self.client.state() == .connected) break;
            if (self.to_client.pending().len > 0) self.to_client.pop(try self.client.record_in(self.to_client.pending()));
        }
        try testing.expectEqual(tls.State.connected, self.client.state());
        try testing.expectEqual(tls.State.connected, self.server.state());
    }
};

test "a TCP client and server run a handshake through stdx's sessions and move data both ways" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var pair: Pair = .{};
    try pair.connect(context, &identity);
    try testing.expectEqualStrings("h2", pair.client.alpn_selected().?);
    try testing.expectEqualStrings(server_name, pair.server.sni().?);
    try testing.expect(pair.client.suite() != null and pair.client.group() != null and !pair.client.psk_selected());
    try expect_transfer(&pair.client, &pair.server, &pair.to_server, "a request");
    try expect_transfer(&pair.server, &pair.client, &pair.to_client, "a response");
    try expect_connected_calls(&pair);
    try expect_end(&pair);
}

/// The calls of two connected TCP sessions: a seal that does not fit, the limits, and an exported
/// secret.
fn expect_connected_calls(pair: *Pair) !void {
    const message = "one record";
    const records_len = try seal_into(&pair.client, &pair.to_server, message);
    try testing.expect(pair.client.writable_len(records_len) == message.len and pair.client.writable_len(records_len - 1) < message.len);
    // With no KeyUpdate due, the seal writes none, and seal_room answers what writable_len does.
    try testing.expect(pair.client.seal_room(records_len) == message.len and pair.client.seal_room(records_len - 1) < message.len);
    // A seal into one byte less than its records seals nothing and leaves the session connected.
    var buffer: [record_len_max]u8 = undefined;
    @memcpy(buffer[tls.plaintext_offset..][0..message.len], message);
    var side: [tls.key_update_record_len]u8 = undefined;
    try testing.expectError(error.Cap, pair.client.seal(buffer[0 .. records_len - 1], message.len, &side));
    try testing.expectEqual(tls.State.connected, pair.client.state());
    // The refused seal took no sequence number, so the server opens the record after it too.
    _ = try seal_into(&pair.client, &pair.to_server, message);
    try expect_read(&pair.server, &pair.to_server, message);
    try expect_read(&pair.server, &pair.to_server, message);
    try expect_drained(&pair.server, &pair.to_server);
    try testing.expect(pair.client.peer_limit() > 0);
    var client_secret: [secret_len]u8 = undefined;
    var server_secret: [secret_len]u8 = undefined;
    try pair.client.export_keying_material("EXPORTER-stdx", "", &client_secret);
    try pair.server.export_keying_material("EXPORTER-stdx", "", &server_secret);
    try testing.expectEqualSlices(u8, &client_secret, &server_secret);
    // Another label gives another secret, so the two ends agree on chapulin's secret, not on a
    // fixed value.
    try pair.client.export_keying_material("EXPORTER-stdx-other", "", &server_secret);
    try testing.expect(!std.mem.eql(u8, &client_secret, &server_secret));
    try testing.expect(pair.client.alert_sent() == null and pair.server.alert_received() == null);
}

/// The client's end, which the server reads as the peer's close. Then each transport ends, and
/// neither side fails: the server read the close_notify, and the client sent it.
fn expect_end(pair: *Pair) !void {
    const end_len = try pair.client.end(pair.to_server.free());
    try testing.expectEqual(tls.alert_record_len, end_len);
    pair.to_server.push(end_len);
    var reply: [tls.alert_record_len]u8 = undefined;
    const read = try pair.server.read(pair.to_server.pending(), &reply);
    try testing.expect(read.peer_closed and read.consumed == end_len and pair.server.read_closed());
    // close_notify is no fatal alert, which alert_received alone reports.
    try testing.expect(pair.server.alert_received() == null);
    try pair.server.input_end(&reply);
    try pair.client.input_end(&reply);
    try testing.expect(pair.server.reply_len() == 0 and pair.server.state() != .failed);
}

/// Seals `data` from `writer` into the free room of `wire`, where `seal` reads it at
/// `plaintext_offset`, and returns the length of the records. No KeyUpdate is owed in these
/// tests, so `seal` writes none into `side`.
fn seal_into(writer: anytype, wire: *Pipe, data: []const u8) !usize {
    const room = wire.free();
    @memcpy(room[tls.plaintext_offset..][0..data.len], data);
    var side: [tls.key_update_record_len]u8 = undefined;
    const sealed = try writer.seal(room, data.len, &side);
    try testing.expect(sealed.side.len == 0 and writer.side_len() == 0);
    try testing.expectEqual(@intFromPtr(room.ptr), @intFromPtr(sealed.records.ptr));
    wire.push(sealed.records.len);
    return sealed.records.len;
}

/// Opens the next record of `wire` through `reader`, which holds `data`, and drops the record.
fn expect_read(reader: anytype, wire: *Pipe, data: []const u8) !void {
    var reply: [tls.alert_record_len]u8 = undefined;
    const read = try reader.read(wire.pending(), &reply);
    try testing.expectEqualStrings(data, read.plaintext);
    // read opened the record where it lies in the pipe, past the record's header.
    try testing.expectEqual(@intFromPtr(wire.pending().ptr) + tls.plaintext_offset, @intFromPtr(read.plaintext.ptr));
    try testing.expectEqual(@as(usize, 0), reader.reply_len());
    wire.pop(read.consumed);
}

/// `wire` holds no more bytes, and a read of none opens nothing.
fn expect_drained(reader: anytype, wire: *Pipe) !void {
    try testing.expectEqual(@as(usize, 0), wire.pending().len);
    var reply: [tls.alert_record_len]u8 = undefined;
    const read = try reader.read(wire.pending(), &reply);
    try testing.expect(read.consumed == 0 and read.plaintext.len == 0);
}

/// `data` from `writer` to `reader` through `wire`, in one record, which `reader` opens in one
/// read.
fn expect_transfer(writer: anytype, reader: anytype, wire: *Pipe, data: []const u8) !void {
    _ = try seal_into(writer, wire, data);
    try expect_read(reader, wire, data);
    try expect_drained(reader, wire);
}

test "a TCP server whose input ends with no close_notify fails, and the client reads its alert" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var pair: Pair = .{};
    try pair.connect(context, &identity);
    // The stream may have been cut short, so the server fails with decode_error (RFC 9846 §6.1).
    var alert: [tls.alert_record_len]u8 = undefined;
    try testing.expectError(error.Io, pair.server.input_end(&alert));
    try testing.expectEqual(tls.alert_record_len, pair.server.reply_len());
    try testing.expectEqual(tls.State.failed, pair.server.state());
    try testing.expectEqual(tls.AlertDescription.decode_error, pair.server.alert_sent().?);
    // The client reads the peer's fatal alert, and answers none (RFC 9846 §6.2).
    var reply: [tls.alert_record_len]u8 = undefined;
    try testing.expectError(error.Proto, pair.client.read(&alert, &reply));
    try testing.expectEqual(tls.AlertDescription.decode_error, pair.client.alert_received().?);
    try testing.expectEqual(@as(usize, 0), pair.client.reply_len());
}

test "a TCP server that fails a connected session writes the alert the client reads" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var pair: Pair = .{};
    try pair.connect(context, &identity);
    const alert_len = try pair.server.fail(.internal_error, pair.to_client.free());
    try testing.expectEqual(tls.alert_record_len, alert_len);
    pair.to_client.push(alert_len);
    try testing.expectEqual(tls.State.failed, pair.server.state());
    var reply: [tls.alert_record_len]u8 = undefined;
    try testing.expectError(error.Proto, pair.client.read(pair.to_client.pending(), &reply));
    try testing.expectEqual(tls.AlertDescription.internal_error, pair.client.alert_received().?);
}

test "a copy of a connected TCP session refuses each call that seals, opens or ends" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var pair: Pair = .{};
    try pair.connect(context, &identity);
    // A copy holds the write key and its sequence number, so a seal from it would use a nonce
    // that the session uses too (chapulin's decision 251).
    var copy = pair.client;
    defer copy.close();
    var buffer: [record_len_max]u8 = @splat(0);
    var side: [tls.key_update_record_len]u8 = undefined;
    var reply: [tls.alert_record_len]u8 = undefined;
    try testing.expectError(error.Invalid, copy.seal(&buffer, 1, &side));
    try testing.expectError(error.Invalid, copy.read(&buffer, &reply));
    try testing.expectError(error.Invalid, copy.end(&reply));
    try testing.expectError(error.Invalid, copy.fail(.internal_error, &reply));
    try testing.expectError(error.Invalid, copy.input_end(&reply));
    // The session at its own address still seals, and the server opens what it sealed.
    try expect_transfer(&pair.client, &pair.server, &pair.to_server, "after the copy");
}

test "a TCP seal past the AES-GCM write key's last record writes the KeyUpdate into side_buf" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    var pair: Pair = .{};
    try pair.connect(context, &identity);
    if (pair.client.suite() == .chacha20_poly1305_sha256) return error.SkipZigTest;
    // An AES-GCM write key seals sequence numbers 0 to REC_AES_GCM_RECORDS_MAX - 1, and the last
    // goes to the KeyUpdate that seal writes into side_buf (public_sizes.h).
    var buffer: [record_len_max]u8 = @splat(0);
    var side: [tls.key_update_record_len]u8 = undefined;
    var record_len: usize = 0;
    for (0..tls.c.REC_AES_GCM_RECORDS_MAX - 1) |_| {
        const sealed = try pair.client.seal(&buffer, 1, &side);
        if (sealed.side.len != 0) return error.TestUnexpectedResult;
        record_len = sealed.records.len;
    }
    // The next seal writes the KeyUpdate too, so seal_room counts its record, and writable_len
    // counts the records alone (chapulin's decision 253).
    const room = record_len + tls.key_update_record_len;
    try testing.expectEqual(1, pair.client.seal_room(room));
    try testing.expectEqual(0, pair.client.seal_room(room - 1));
    try testing.expect(pair.client.writable_len(room - 1) > 0);
    const sealed = try pair.client.seal(&buffer, 1, &side);
    try testing.expectEqual(tls.key_update_record_len, sealed.side.len);
    try testing.expectEqual(tls.key_update_record_len, pair.client.side_len());
    try testing.expect(pair.client.state() == .connected and pair.client.alert_sent() == null);
}

test "a QUIC client and server run a handshake through stdx's sessions and seal a packet each way" {
    var counter: Counter = .{};
    const context = counter.context();
    var identity: Identity = .{};
    try identity.load(context);
    defer identity.key.wipe();
    const server_options: quic.ServerOptions = .{
        .ecdsa_p256 = .{ .chain = identity.chain.certs, .public_key = &identity.key.public_key, .private_key = &identity.key.private_key },
        .cookie_key = &cookie_key,
        .alpn = &alpn,
        .quic_version = .v1,
    };
    const client_options: quic.ClientOptions = .{ .trust = .{ .pins = .{ .pins = &identity.pins, .server_name = server_name } }, .alpn = &alpn, .quic_version = .v1 };

    var server: quic.Server(receive_len, .{}) = undefined;
    var client: quic.Client(receive_len, .{}) = undefined;
    var sni_buf: [server_name_len_max]u8 = undefined;
    var client_peer: [64]u8 = undefined;
    var server_peer: [64]u8 = undefined;
    const client_params = [_]u8{ 0x01, 0x02, 0x03 };
    const server_params = [_]u8{ 0x04, 0x05 };
    try server.init(context, &server_options, &server_params, &server_peer, &sni_buf);
    try client.init(context, &client_options, &client_params, &client_peer);
    const dcid = [_]u8{ 0x83, 0x94, 0xc8, 0xf0, 0x3e, 0x51, 0x57, 0x08 };
    try client.initial_keys(&dcid);
    try server.initial_keys(&dcid);

    var buffers: [quic.level_count][4096]u8 = undefined;
    var outgoing: quic.Outgoing = .{ .buffers = .{ &buffers[0], &buffers[1], &buffers[2] } };
    var message: [4096]u8 = undefined;
    var n = try client.crypto_out(.initial, &message);
    try server.crypto_in(.initial, message[0..n], &outgoing);
    try client.crypto_in(.initial, buffers[0][0..outgoing.written[0]]);
    try client.crypto_in(.handshake, buffers[1][0..outgoing.written[1]]);
    n = try client.crypto_out(.handshake, &message);
    try server.crypto_in(.handshake, message[0..n], &outgoing);
    try testing.expectEqual(quic.State.connected, client.state());
    try testing.expectEqual(quic.State.connected, server.state());
    try testing.expectEqualStrings("h2", client.alpn_selected().?);
    try testing.expectEqualSlices(u8, &server_params, (try client.peer_transport_params()).?);
    try testing.expectEqualSlices(u8, &client_params, (try server.peer_transport_params()).?);
    try expect_packet(&server, &client, 5);
    try expect_packet(&client, &server, 6);
    try testing.expect(client.alert() == null and client.error_code() == 0 and !client.psk_selected());
    try testing.expectEqual(@as(u1, 0), client.key_phase());
    try client.key_update();
    try testing.expectEqual(@as(u1, 1), client.key_phase());
    try client.discard(.initial);
    try testing.expect(!client.keys_ready(.initial, .write) and client.keys_ready(.application, .write));
}

/// One 1-RTT packet, numbered `pn`, from `sealer` to `opener`.
fn expect_packet(sealer: anytype, opener: anytype, pn: u8) !void {
    const pt = "one packet";
    const version = sealer.negotiated_version();
    var packet: [packet_len_max]u8 = undefined;
    const header = [_]u8{ short_header_byte, 0x00, pn };
    const n = try sealer.seal(.application, version, pn, packet_number_len, &header, pt, &packet);
    const opened = try opener.open(.application, version, packet[0..n], 1, 0, 0);
    try testing.expectEqual(@as(u64, pn), opened.pn);
    try testing.expectEqualStrings(pt, packet[header.len..][0..opened.pt_len]);
}
