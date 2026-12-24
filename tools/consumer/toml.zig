//! The example of src/encoding/toml/README.md: a program that reads its settings from a TOML file.
//! `zig build readme-check` runs it.

const std = @import("std");
const stdx = @import("stdx");

const toml = stdx.encoding.toml;

const text =
    \\# Where the server listens.
    \\[listen]
    \\host = "127.0.0.1"
    \\port = 8443
    \\
    \\[[user]]
    \\name = "ana"
    \\
    \\[[user]]
    \\name = "luis"
    \\
;

/// The largest file that the program reads.
const file_len_max = 64 * 1024;

/// The memory of the parser and of the document: about 25 bytes for each byte of `file_len_max`.
var storage: toml.Storage(file_len_max) = undefined;

const Settings = struct { host: []const u8, port: u16 };

fn read_settings(parser: *toml.Parser, source: []const u8) !Settings {
    const document = parser.parse(source) catch |reason| {
        const place = parser.failure();
        std.debug.print("line {d}, column {d}: {s}\n", .{ place.line, place.column, toml.explain(reason) });
        return reason;
    };
    const listen = document.root().get("listen") orelse return error.MissingListen;
    const table = switch (listen.value()) {
        .table => |table| table,
        else => return error.ListenIsNoTable,
    };
    const host = table.get("host") orelse return error.MissingHost;
    const port = table.get("port") orelse return error.MissingPort;
    if (host.value() != .string or port.value() != .integer) return error.WrongType;
    return .{
        .host = host.value().string,
        .port = std.math.cast(u16, port.value().integer) orelse return error.PortOutOfRange,
    };
}

/// Counts the tables of an array of tables that have a name.
fn count_users(document: *const toml.Document) usize {
    const users = document.root().get("user") orelse return 0;
    var count: usize = 0;
    var elements = users.value().array.elements();
    while (elements.next()) |user| {
        if (user.table.get("name") != null) count += 1;
    }
    return count;
}

pub fn main() !void {
    var parser: toml.Parser = .init(storage.memory(), .{
        .features = stdx.platform.CpuFeatures.detect(),
        .seed = 0,
    });
    const settings = try read_settings(&parser, text);
    if (!std.mem.eql(u8, settings.host, "127.0.0.1") or settings.port != 8443) return error.SettingsDiffer;
    const document = try parser.parse(text);
    if (count_users(&document) != 2) return error.UsersDiffer;
    if (parser.parse("port = 80 80")) |_| return error.TookTwoValues else |reason| {
        const place = parser.failure();
        if (reason != error.TextAfterValue or place.line != 1 or place.column != 11) return error.PlaceDiffers;
    }
}
