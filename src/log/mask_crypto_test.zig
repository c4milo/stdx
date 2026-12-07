//! The tests of `.keyed_hash`, which a build with `crypto` runs (decision 92, **The checks**). Each
//! token must equal the first `keyed_hash_tag_len` bytes of `std.crypto`'s HMAC-SHA-256, an oracle
//! independent of chapulin, over the bytes that the test states.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const json = @import("json");
const crypto = @import("crypto");
const constants = @import("constants.zig");
const mask = @import("mask.zig");
const Logger = @import("logger.zig").Logger;
const Hex = @import("value.zig").Hex;

const Oracle = std.crypto.auth.hmac.sha2.HmacSha256;

/// The key of the tests: 32 bytes, each its own index.
const test_key: [constants.keyed_hash_key_len]u8 = blk: {
    var key: [constants.keyed_hash_key_len]u8 = undefined;
    for (&key, 0..) |*byte, index| byte.* = @intCast(index);
    break :blk key;
};

/// A fixed source for the context, which writes zeros. It is no random source, and HMAC draws
/// nothing from it.
fn zeros(_: *anyopaque, bytes: []u8) void {
    @memset(bytes, 0);
}

/// The key of the tests and the `hash` of a context over no CPU feature, chapulin's portable code.
fn test_keyed_hash(state: *u8) mask.KeyedHash {
    const context = crypto.init(.{}, .{ .ptr = state, .fillFn = zeros });
    return .{ .key = test_key, .hash = context.hash };
}

/// The token of `bytes` under `key`, by the oracle.
fn oracle_token(key: []const u8, bytes: []const u8) [constants.keyed_hash_tag_len * constants.hex_digits_per_byte]u8 {
    var tag: [Oracle.mac_length]u8 = undefined;
    Oracle.create(&tag, bytes, key);
    return std.fmt.bytesToHex(tag[0..constants.keyed_hash_tag_len].*, .lower);
}

/// The room of each value that a test writes.
const test_buffer_len = 64;

fn written(keyed_hash: *const mask.OptionalKeyedHash, field_value: anytype, value_len_max: u32, buffer: []u8) ![]const u8 {
    return written_as(.logfmt, keyed_hash, field_value, value_len_max, buffer);
}

fn written_as(comptime form: mask.Form, keyed_hash: *const mask.OptionalKeyedHash, field_value: anytype, value_len_max: u32, buffer: []u8) ![]const u8 {
    var writer: codec.Writer = .init(buffer);
    try mask.write(&writer, .keyed_hash, form, keyed_hash, field_value, value_len_max);
    return writer.written();
}

/// Requires the token of `field_value` to be the oracle's token of `bytes`, and its JSON value
/// to be the same token as a string.
fn expect_token(bytes: []const u8, field_value: anytype, value_len_max: u32) !void {
    var state: u8 = 0;
    const keyed_hash: mask.OptionalKeyedHash = test_keyed_hash(&state);
    var buffer: [test_buffer_len]u8 = undefined;
    const token = try written(&keyed_hash, field_value, value_len_max, &buffer);
    try testing.expectEqualStrings(&oracle_token(&test_key, bytes), token);
    var json_buffer: [test_buffer_len]u8 = undefined;
    const json_token = try written_as(.json, &keyed_hash, field_value, value_len_max, &json_buffer);
    try testing.expectEqualStrings("\"" ++ oracle_token(&test_key, bytes) ++ "\"", json_token);
}

const Plan = enum { free, pro };
const Code = enum(u8) { ok = 0, _ };

test "each token is the first 16 bytes of std.crypto's HMAC-SHA-256 of the value's bytes" {
    const default = constants.value_len_max_default;
    try expect_token("alice@example.com", "alice@example.com", default);
    try expect_token("", "", default);
    try expect_token("a b\n\x1b\xff", "a b\n\x1b\xff", default);
    try expect_token("\x00\xff", Hex{ .bytes = "\x00\xff" }, default);
    try expect_token("4111", @as(u64, 4111), default);
    try expect_token("-12", @as(i32, -12), default);
    try expect_token("200", 200, default);
    try expect_token("true", true, default);
    try expect_token("false", false, default);
    try expect_token("2.050", json.Decimal{ .integer = 2, .fraction = 50, .fraction_digits = 3 }, default);
    try expect_token("pro", Plan.pro, default);
    try expect_token("7", @as(Code, @enumFromInt(7)), default);
    try expect_token("Refused", error.Refused, default);
    const present: ?[]const u8 = "bob";
    try expect_token("bob", present, default);
}

test "a value longer than value_len_max hashes its bytes up to the cut, without the cut mark" {
    try expect_token("abcde", "abcdefgh", 5);
    // The cut backs up to the start of the character that the limit splits (RFC 3629 §3).
    try expect_token("ab", "ab€d", 3);
    try expect_token("\x00\xff", Hex{ .bytes = "\x00\xff\x10" }, 5);
    try expect_token("Refu", error.Refused, 4);
    try expect_token("pr", Plan.pro, 2);
}

test "RFC 4231 §4.6: the tag of test case 5, cut to 128 bits" {
    // RFC 2104 §2 pads a key with zeros to the hash's block, so the case's 20 bytes of 0x0c and
    // the same bytes with 12 zeros after them give one tag.
    var key: [constants.keyed_hash_key_len]u8 = @splat(0);
    @memset(key[0..20], 0x0c);
    var state: u8 = 0;
    const keyed_hash: mask.OptionalKeyedHash = .{ .key = key, .hash = crypto.init(.{}, .{ .ptr = &state, .fillFn = zeros }).hash };
    var buffer: [test_buffer_len]u8 = undefined;
    const token = try written(&keyed_hash, "Test With Truncation", constants.value_len_max_default, &buffer);
    try testing.expectEqualStrings("a3b6167473100ee06e0c796c2955552b", token);
}

test "no value writes null, and no key writes the mark of redact" {
    var state: u8 = 0;
    const keyed_hash: mask.OptionalKeyedHash = test_keyed_hash(&state);
    const absent: ?[]const u8 = null;
    var buffer: [test_buffer_len]u8 = undefined;
    try testing.expectEqualStrings("null", try written(&keyed_hash, absent, constants.value_len_max_default, &buffer));
    try testing.expectEqualStrings("null", try written(&keyed_hash, null, constants.value_len_max_default, &buffer));
    try testing.expectEqualStrings("[redacted]", try written(&mask.no_keyed_hash, "alice@example.com", constants.value_len_max_default, &buffer));
    try testing.expectEqualStrings("[redacted]", try written(&mask.no_keyed_hash, absent, constants.value_len_max_default, &buffer));
    // In JSON, no value is `null`, and the mark is a string.
    try testing.expectEqualStrings("null", try written_as(.json, &keyed_hash, absent, constants.value_len_max_default, &buffer));
    try testing.expectEqualStrings("\"[redacted]\"", try written_as(.json, &mask.no_keyed_hash, "alice@example.com", constants.value_len_max_default, &buffer));
}

test "a failed HMAC writes the mark, so a fault never sends a raw value" {
    var state: u8 = 0;
    var keyed_hash = test_keyed_hash(&state);
    // A description that no CPU gives, which chapulin refuses.
    keyed_hash.hash.description.stated_bits = std.math.maxInt(u32);
    keyed_hash.hash.description.unstated_bits = std.math.maxInt(u32);
    var tag: [crypto.hash.sha256_len]u8 = undefined;
    try testing.expectError(error.Invalid, keyed_hash.hash.hmac(&tag, &.{ .algorithm = .sha256, .key = &test_key, .message = "x" }));
    const optional: mask.OptionalKeyedHash = keyed_hash;
    var buffer: [test_buffer_len]u8 = undefined;
    try testing.expectEqualStrings("[redacted]", try written(&optional, "alice@example.com", constants.value_len_max_default, &buffer));
    try testing.expectEqualStrings("\"[redacted]\"", try written_as(.json, &optional, "alice@example.com", constants.value_len_max_default, &buffer));
}

test "a logger masks the fields of each call and of init_with, under the key of its options" {
    const Masked = Logger(.{ .level = .info, .masks = &.{
        .{ .name = "email", .mask = .keyed_hash },
        .{ .name = "card", .mask = .redact },
        .{ .name = "phone", .mask = .keyed_hash },
    } });
    var state: u8 = 0;
    var root: Masked = undefined;
    root.init(&.{ .keyed_hash = test_keyed_hash(&state) });
    var child: Masked = undefined;
    try child.init_with(&root, .{ .email = "alice@example.com" });
    var buffer: [constants.record_len_max]u8 = undefined;
    const record = try child.format(.info, &buffer, &.{}, "paid", .{ .card = "4111111111111111", .phone = "+1 555 0100", .e_mail = "x" });
    var expected: [constants.record_len_max]u8 = undefined;
    const expected_record = try std.fmt.bufPrint(&expected, "level=info msg=paid email={s} card=[redacted] phone={s} e_mail=x\n", .{
        &oracle_token(&test_key, "alice@example.com"),
        &oracle_token(&test_key, "+1 555 0100"),
    });
    try testing.expectEqualStrings(expected_record, record);
    var keyless: Masked = undefined;
    keyless.init(&.{});
    const keyless_record = try keyless.format(.info, &buffer, &.{}, "paid", .{ .email = "bob@example.com" });
    try testing.expectEqualStrings("level=info msg=paid email=[redacted]\n", keyless_record);
}

test "a JSON logger masks the same fields, each token a string" {
    const Masked = Logger(.{ .level = .info, .format = .json, .masks = &.{
        .{ .name = "email", .mask = .keyed_hash },
        .{ .name = "card", .mask = .redact },
        .{ .name = "phone", .mask = .keyed_hash },
    } });
    var state: u8 = 0;
    var root: Masked = undefined;
    root.init(&.{ .keyed_hash = test_keyed_hash(&state) });
    var child: Masked = undefined;
    try child.init_with(&root, .{ .email = "alice@example.com" });
    var buffer: [constants.record_len_max]u8 = undefined;
    const record = try child.format(.info, &buffer, &.{}, "paid", .{ .card = "4111111111111111", .phone = "+1 555 0100", .e_mail = "x" });
    var expected: [constants.record_len_max]u8 = undefined;
    const expected_record = try std.fmt.bufPrint(
        &expected,
        "{{\"level\":\"info\",\"msg\":\"paid\",\"email\":\"{s}\",\"card\":\"[redacted]\",\"phone\":\"{s}\",\"e_mail\":\"x\"}}\n",
        .{ &oracle_token(&test_key, "alice@example.com"), &oracle_token(&test_key, "+1 555 0100") },
    );
    try testing.expectEqualStrings(expected_record, record);
}

test "a text logger masks the same fields, each mask's text as logfmt writes it" {
    const Masked = Logger(.{ .level = .info, .format = .text, .masks = &.{
        .{ .name = "email", .mask = .keyed_hash },
        .{ .name = "card", .mask = .redact },
        .{ .name = "phone", .mask = .keyed_hash },
    } });
    var state: u8 = 0;
    var root: Masked = undefined;
    root.init(&.{ .keyed_hash = test_keyed_hash(&state) });
    var child: Masked = undefined;
    try child.init_with(&root, .{ .email = "alice@example.com" });
    var buffer: [constants.record_len_max]u8 = undefined;
    const absent: ?[]const u8 = null;
    const record = try child.format(.info, &buffer, &.{}, "paid", .{ .card = "4111111111111111", .phone = "+1 555 0100", .e_mail = "x y", .email = absent });
    var expected: [constants.record_len_max]u8 = undefined;
    const expected_record = try std.fmt.bufPrint(&expected, "INFO  paid email={s} card=[redacted] phone={s} e_mail=\"x y\" email=null\n", .{
        &oracle_token(&test_key, "alice@example.com"),
        &oracle_token(&test_key, "+1 555 0100"),
    });
    try testing.expectEqualStrings(expected_record, record);
    var keyless: Masked = undefined;
    keyless.init(&.{});
    try testing.expectEqualStrings("INFO  paid email=[redacted]\n", try keyless.format(.info, &buffer, &.{}, "paid", .{ .email = "bob@example.com" }));
}
