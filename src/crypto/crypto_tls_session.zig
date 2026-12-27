//! stdx's TLS sessions over TCP, `tls.Client` and `tls.Server` (decision 87 as amended on
//! 2026-11-26 and 2026-11-29). Each holds chapulin's session. Its `init` takes the program's
//! `Context`, stdx's options and the handshake buffer, and fills chapulin's `cpu` and `random` from
//! the context, so a program starts a session on no other path. Every other call forwards to
//! chapulin's, as chapulin's docs/zig.md describes it under `tcp.tcp`.
//!
//! A session holds no receive buffer and no send callback. `read` opens each record where it lies
//! in the caller's input, and `seal` seals the plaintext the caller wrote at `plaintext_offset` of
//! its buffer (chapulin's decisions 247 and 248). A connected session refuses every call at an
//! address other than the one its `init` got (chapulin's decision 251). So each call here passes
//! the address of the field `session`, and no call copies a session or returns one by value. A
//! program does not move a session after `init`.
const chapulin = @import("chapulin");
const tcp = chapulin.tcp;
const session_module = tcp.tcp;
const init_file = @import("crypto_init.zig");
const options_file = @import("crypto_options.zig");
const Context = init_file.Context;

/// A client's options: chapulin's, less the two fields `init` fills.
pub const ClientOptions = options_file.ClientOptions(tcp);
/// A server's options: chapulin's, less the two fields `init` fills.
pub const ServerOptions = options_file.ServerOptions(tcp);

/// A client whose lists hold what `limits` allows. Its `init` takes the handshake buffer.
pub fn Client(comptime limits: tcp.Limits) type {
    return Session(.client, limits);
}

/// A server with the same storage, less the ticket slot.
pub fn Server(comptime limits: tcp.Limits) type {
    return Session(.server, limits);
}

const Side = enum { client, server };

fn Session(comptime side: Side, comptime limits: tcp.Limits) type {
    const Inner = if (side == .client) session_module.Client(limits) else session_module.Server(limits);
    return struct {
        const Self = @This();

        /// chapulin's session. A program calls this type's calls, and never the field's.
        session: Inner,

        /// Client: `init(context, &options, handshake_buf)`. Server: `init(context, &options,
        /// sni_buf, handshake_buf)`, where `sni_buf` receives the server_name the client sends.
        /// The handshake alone uses `handshake_buf`. The session wipes it and gives it back when
        /// `state()` is `.connected`, `.failed` or `.closed`.
        pub const init = if (side == .client) init_client else init_server;
        /// Client: `record_in(input)`. Server: `record_in(input, output)`, which writes the
        /// server's flight into `output`.
        pub const record_in = if (side == .client) record_in_client else record_in_server;
        /// Client alone: `record_in_flight(input, output)`, for a client whose options carry an
        /// identity. The session writes the records of its last flight into `output`.
        pub const record_in_flight = if (side == .client) record_in_flight_client else Inner.record_in_flight;
        /// Server alone: the client that a connected server session authenticated with a
        /// certificate, or null.
        pub const client_auth = if (side == .server) client_auth_server else Inner.client_auth;
        /// chapulin has no call that starts a KeyUpdate over TCP, and names that in a compile error.
        pub const key_update = Inner.key_update;

        fn init_client(self: *Self, context: Context, options: *const ClientOptions, handshake_buf: []u8) session_module.InitError!void {
            const values = options_file.chapulin_of(tcp, tcp.ClientOptions, options, context);
            return self.session.init(&values, handshake_buf);
        }

        fn init_server(self: *Self, context: Context, options: *const ServerOptions, sni_buf: []u8, handshake_buf: []u8) session_module.InitError!void {
            const values = options_file.chapulin_of(tcp, tcp.ServerOptions, options, context);
            return self.session.init(&values, sni_buf, handshake_buf);
        }

        fn record_in_client(self: *Self, input: []u8) session_module.RecordInError!usize {
            return self.session.record_in(input);
        }

        fn record_in_server(self: *Self, input: []u8, output: []u8) session_module.ServerRecordInError!session_module.Progress {
            return self.session.record_in(input, output);
        }

        fn record_in_flight_client(self: *Self, input: []u8, output: []u8) session_module.RecordInFlightError!session_module.Progress {
            return self.session.record_in_flight(input, output);
        }

        fn client_auth_server(self: *const Self) ?tcp.ClientAuthInfo {
            return self.session.client_auth();
        }

        pub fn record_out(self: *Self, output: []u8) session_module.RecordOutError!usize {
            return self.session.record_out(output);
        }

        pub fn output_len(self: *const Self) usize {
            return self.session.output_len();
        }

        pub fn take_ticket(self: *Self) ?tcp.Ticket {
            return self.session.take_ticket();
        }

        pub fn sni(self: *const Self) ?[]const u8 {
            return self.session.sni();
        }

        pub fn export_keying_material(self: *const Self, label: [:0]const u8, context: []const u8, out: []u8) session_module.ExportError!void {
            return self.session.export_keying_material(label, context, out);
        }

        pub fn alpn_selected(self: *const Self) ?[]const u8 {
            return self.session.alpn_selected();
        }

        pub fn suite(self: *const Self) ?tcp.Suite {
            return self.session.suite();
        }

        pub fn server_cert_type(self: *const Self) tcp.CertType {
            return self.session.server_cert_type();
        }

        pub fn peer_scheme(self: *const Self) ?tcp.Scheme {
            return self.session.peer_scheme();
        }

        /// The certificate at `index` of the path the session verified, the peer's leaf at index
        /// 0, from the options' `peer_chain`, or null.
        pub fn peer_certificate(self: *const Self, index: usize) ?[]const u8 {
            return self.session.peer_certificate(index);
        }

        pub fn state(self: *const Self) tcp.State {
            return self.session.state();
        }

        pub fn alert_sent(self: *const Self) ?tcp.AlertDescription {
            return self.session.alert_sent();
        }

        pub fn alert_received(self: *const Self) ?tcp.AlertDescription {
            return self.session.alert_received();
        }

        /// Opens the next record of `input` where it lies, and returns its plaintext as a slice
        /// of `input`. The caller drops the `consumed` bytes, one record, and calls again until
        /// `consumed` is 0. `reply` takes the alert of a read that fails.
        pub fn read(self: *Self, input: []u8, reply: []u8) session_module.ReadError!session_module.Read {
            return self.session.read(input, reply);
        }

        /// Seals the `pt_len` bytes of plaintext that the caller wrote at
        /// `buf[plaintext_offset..]`, and returns the records as a slice at the front of `buf`.
        /// `side_buf` takes a KeyUpdate record, which the caller sends before the records.
        pub fn seal(self: *Self, buf: []u8, pt_len: usize, side_buf: []u8) session_module.SealError!session_module.Sealed {
            return self.session.seal(buf, pt_len, side_buf);
        }

        pub fn writable_len(self: *const Self, cap: usize) usize {
            return self.session.writable_len(cap);
        }

        /// The most plaintext one `seal` seals when its records and the KeyUpdate record it
        /// writes into `side_buf` take at most `cap` bytes together. A caller asks after its reads
        /// and right before the seal (chapulin's decision 253).
        pub fn seal_len_max(self: *const Self, cap: usize) usize {
            return self.session.seal_len_max(cap);
        }

        pub fn side_len(self: *const Self) usize {
            return self.session.side_len();
        }

        pub fn end(self: *Self, output: []u8) session_module.EndError!usize {
            return self.session.end(output);
        }

        pub fn fail(self: *Self, description: tcp.AlertDescription, output: []u8) session_module.FailError!usize {
            return self.session.fail(description, output);
        }

        /// The caller's transport ended. With no close_notify from the peer first, the session
        /// fails and `reply` holds its alert, which `reply_len()` counts (RFC 9846 §6.1).
        pub fn input_end(self: *Self, reply: []u8) session_module.InputEndError!void {
            return self.session.input_end(reply);
        }

        pub fn close(self: *Self) void {
            self.session.close();
        }

        pub fn group(self: *const Self) ?tcp.Group {
            return self.session.group();
        }

        pub fn psk_selected(self: *const Self) bool {
            return self.session.psk_selected();
        }

        pub fn peer_limit(self: *const Self) u16 {
            return self.session.peer_limit();
        }

        pub fn read_closed(self: *const Self) bool {
            return self.session.read_closed();
        }

        pub fn reply_len(self: *const Self) usize {
            return self.session.reply_len();
        }
    };
}
