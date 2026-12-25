//! The harness of stdx's session tests, which crypto_session_test.zig and
//! crypto_session_client_auth_test.zig share: a fixed random source, an identity, a pipe each way
//! and a TCP pair.
//!
//! The identity in testdata/ is a self-signed P-256 certificate for localhost, which a peer trusts
//! by the SHA-256 of its SubjectPublicKeyInfo alone, so no clock or anchor takes part. These
//! openssl 3 commands made it:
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
const testing = std.testing;

const leaf_pem = @embedFile("testdata/leaf.pem");
const key_pem = @embedFile("testdata/leaf.key.pem");
const pin_hex = @embedFile("testdata/leaf.spki.sha256");

/// The room of a TCP session's handshake buffer, the length chapulin's docs/zig.md gives.
pub const handshake_len = 20_480;
/// The room for the server_name the client sends, which the server's session copies.
pub const server_name_len_max = 255;
/// The room of a QUIC session's receive buffer.
pub const receive_len = 20_480;
pub const alpn = [_][]const u8{"h2"};
pub const server_name = "localhost";
/// The room for the leaf certificate's DER, which is under 1 KiB.
const der_len_max = 2048;
/// The room of each direction's pipe, which holds a whole flight.
const pipe_len = 32_768;
/// The rounds of a TCP handshake: the ClientHello, then the client's Finished.
const handshake_rounds_max = 4;
/// The byte the HelloRetryRequest cookie key repeats.
const cookie_byte = 0x5a;

/// A fixed source for the tests, which writes the bytes of a counter. It is no random source: a
/// program passes the operating system's entropy, as src/crypto/README.md shows.
pub const Counter = struct {
    count: u8 = 1,

    fn fill(pointer: *anyopaque, bytes: []u8) void {
        const counter: *Counter = @ptrCast(@alignCast(pointer));
        for (bytes) |*byte| {
            byte.* = counter.count;
            counter.count +%= 1;
        }
    }

    pub fn context(self: *Counter) crypto.Context {
        return crypto.init(platform.CpuFeatures.detect(), .{ .ptr = self, .fillFn = fill });
    }
};

/// The identity of testdata/, decoded into its own storage, and the pin of its key.
pub const Identity = struct {
    der: [der_len_max]u8 = undefined,
    slices: [1][]const u8 = undefined,
    chain: tls.Chain = .{},
    key: tls.EcdsaP256Key = .{},
    pins: [1]tls.SpkiPin = undefined,

    pub fn load(self: *Identity, context: crypto.Context) !void {
        self.chain = try tls.Chain.from_pem(leaf_pem, &self.der, &self.slices);
        try tls.init_from_pem(context, &self.key, key_pem, self.chain.leaf());
        _ = try std.fmt.hexToBytes(&self.pins[0], std.mem.trimEnd(u8, pin_hex, "\n"));
    }
};

/// Bytes one side wrote and the other has not yet taken.
pub const Pipe = struct {
    bytes: [pipe_len]u8 = undefined,
    start: usize = 0,
    end: usize = 0,

    pub fn pending(self: *Pipe) []u8 {
        return self.bytes[self.start..self.end];
    }

    pub fn free(self: *Pipe) []u8 {
        return self.bytes[self.end..];
    }

    pub fn push(self: *Pipe, n: usize) void {
        self.end += n;
    }

    pub fn pop(self: *Pipe, n: usize) void {
        self.start += n;
    }
};

pub const cookie_key = [_]u8{cookie_byte} ** tls.c.CH_SRV_COOKIE_KEY_LEN;

/// A TCP client and server, the handshake buffer each `init` takes, and a pipe each way. A
/// connected session answers at the address its `init` got alone, so a test makes one `Pair`
/// and passes its address.
pub const Pair = struct {
    server: tls.Server(.{ .client_auth = true }) = undefined,
    client: tls.Client(.{}) = undefined,
    server_handshake: [handshake_len]u8 = undefined,
    client_handshake: [handshake_len]u8 = undefined,
    sni_buf: [server_name_len_max]u8 = undefined,
    to_server: Pipe = .{},
    to_client: Pipe = .{},

    /// Starts both sessions on `identity` and runs the handshake until both are connected.
    pub fn connect(self: *Pair, context: crypto.Context, identity: *Identity) !void {
        const server_options: tls.ServerOptions = .{
            .ecdsa_p256 = .{ .chain = identity.chain.certs, .public_key = &identity.key.public_key, .private_key = &identity.key.private_key },
            .cookie_key = &cookie_key,
            .alpn = &alpn,
        };
        try server_options.check(context);
        const client_options: tls.ClientOptions = .{ .trust = .{ .pins = .{ .pins = &identity.pins, .server_name = server_name } }, .alpn = &alpn };
        try self.run(context, &server_options, &client_options);
    }

    /// Starts both sessions on the options and runs the handshake until both are connected.
    pub fn run(self: *Pair, context: crypto.Context, server_options: *const tls.ServerOptions, client_options: *const tls.ClientOptions) !void {
        try self.server.init(context, server_options, &self.sni_buf, &self.server_handshake);
        try self.client.init(context, client_options, &self.client_handshake);
        const presents = client_options.ecdsa_p256 != null;
        for (0..handshake_rounds_max) |_| {
            self.to_server.push(try self.client.record_out(self.to_server.free()));
            if (self.to_server.pending().len > 0) {
                const progress = try self.server.record_in(self.to_server.pending(), self.to_client.free());
                self.to_server.pop(progress.consumed);
                self.to_client.push(progress.written);
            }
            if (self.client.state() == .connected) break;
            if (self.to_client.pending().len > 0) try self.client_in(presents);
        }
        try testing.expectEqual(tls.State.connected, self.client.state());
        try testing.expectEqual(tls.State.connected, self.server.state());
    }

    /// The client reads the server's flight. A client that presents an identity reads through
    /// `record_in_flight`, whose output is the server's pipe: the records of its last flight go
    /// there, and the bytes of its next `record_out` after them.
    fn client_in(self: *Pair, presents: bool) !void {
        if (!presents) return self.to_client.pop(try self.client.record_in(self.to_client.pending()));
        const progress = try self.client.record_in_flight(self.to_client.pending(), self.to_server.free());
        self.to_client.pop(progress.consumed);
        self.to_server.push(progress.written);
    }
};
