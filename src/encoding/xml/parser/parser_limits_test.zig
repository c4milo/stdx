//! What a hostile document can ask of a parser. None of these limits is a rule of XML.

const std = @import("std");
const testing = std.testing;
const constants = @import("../constants.zig");
const log = @import("../event_log_test.zig");
const xml = @import("../xml.zig");

const token_len = 64;
const depth = 3;
/// The attributes, the namespaces and the declarations that fit.
const count_max = 2;
const names_len = 16;
const text_len = 8;
const declarations_len = 24;
const small: xml.Limits = .{
    .token_len = token_len,
    .depth = depth,
    .attributes = count_max,
    .namespaces = count_max,
    .names_len = names_len,
    .decoded_text_len = text_len,
    .declarations = count_max,
    .declarations_len = declarations_len,
};

fn refused(document: []const u8, expected: xml.Error, offset: usize) !void {
    var storage: xml.Storage(small) = undefined;
    try log.expect_refusal(storage.memory(), log.options, .{}, document, expected, offset);
    try log.expect_refusal(storage.memory(), log.options, .{ .pieces = .{ .each = 1 } }, document, expected, offset);
}

test "a document that passes a limit gives the error of that limit" {
    try refused("<a><b><c><d/></c></b></a>", error.TooDeep, 9);
    try refused("<a b='1' c='2' d='3'/>", error.TooManyAttributes, 15);
    try refused("<a xmlns='1' xmlns:p='2'><b xmlns:q='3'/></a>", error.TooManyNamespaces, 25);
    try refused("<a xmlns='0123456789abcdefg'/>", error.NamesTooLong, 0);
    try refused("<a b='&amp;12345678'/>", error.DecodedTextTooLong, 6);
    try refused("<!DOCTYPE a [<!ENTITY b '1'><!ENTITY c '2'><!ENTITY d '3'>]><a/>", error.TooManyDeclarations, 43);
    try refused("<!DOCTYPE a [<!ENTITY b '0123456789abcdef0123456789'>]><a/>", error.TooManyDeclarations, 13);
}

test "a token that comes in pieces fits in the memory for it, and text does not have to" {
    var storage: xml.Storage(small) = undefined;
    const fits = "<a b='" ++ "x" ** (64 - 9) ++ "'/>";
    var parser: xml.Parser = .init(storage.memory(), log.options);
    try testing.expectEqual(fits.len, parser.feed(fits));
    try testing.expectEqual(64 - 9, (try parser.next()).?.start_element.attributes[0].value.len);
    const long = "<a b='" ++ "x" ** (64 - 8) ++ "'/>";
    try log.expect_refusal(storage.memory(), log.options, .{ .pieces = .{ .each = 1 } }, long, error.TokenTooLong, 0);
    try log.expect_refusal(storage.memory(), log.options, .{ .pieces = .{ .each = 7 } }, long, error.TokenTooLong, 0);
    try log.expect_refusal(storage.memory(), log.options, .{ .pieces = .{ .each = 7 } }, "<a>" ++ "x" ** 500, error.Truncated, 503);
}

test "a document that the parser must copy needs memory for it" {
    var storage: xml.Storage(.{ .token_len = 0 }) = undefined;
    try log.expect_refusal(storage.memory(), log.options, .{}, "<?xml version='1.1'?><a/>", error.TokenTooLong, 21);
    try log.expect_refusal(storage.memory(), log.options, .{ .encoding = .utf16_little }, "<a/>", error.TokenTooLong, 0);
}

test "the bytes of an entity count once, wherever a piece ends" {
    const strict: xml.Options = .{ .features = log.options.features, .entity_bytes_max = 5 };
    const head = "<!DOCTYPE a [<!ENTITY e '12345'>]>";
    try log.expect_with(strict, head ++ "<a b='&e;' ccccccccc='1'/>", "doctype=a (a b=\"12345\" ccccccccc=\"1\" a)");
    // The parser first sees `constants.checked_len` bytes of a whole document, which end inside the tag.
    const spaces = " " ** (constants.checked_len - head.len - "<a b='&e;' ".len);
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), strict);
    parser.set_input(head ++ spaces ++ "<a b='&e;' ccccccccc='1'/>");
    while (try parser.next()) |_| {}
}

/// Ten entities, each of which names the one before ten times.
const laugh_growth = 10;
const laughs = blk: {
    var text: []const u8 = "<!DOCTYPE a [<!ENTITY l0 'ha'>";
    for (1..laugh_growth) |index| {
        const reference = std.fmt.comptimePrint("&l{d};", .{index - 1});
        text = text ++ std.fmt.comptimePrint("<!ENTITY l{d} '", .{index}) ++ reference ** laugh_growth ++ "'>";
    }
    break :blk text ++ "]>";
};

test "entities that expand to a billion bytes stop at the program's limit" {
    const document = laughs ++ "<a>&l9;</a>";
    var storage: xml.Storage(.{}) = undefined;
    try log.expect_refusal(storage.memory(), log.options, .{}, document, error.EntityLimitExceeded, laughs.len + 3);
    const kilobytes: xml.Options = .{ .features = log.options.features, .entity_bytes_max = 10_000 };
    try log.expect_refused_with(kilobytes, document, error.EntityLimitExceeded, laughs.len + 3);
    try log.expect_refused(laughs ++ "<a b='&l9;'/>", error.DecodedTextTooLong, laughs.len + 6);
    const strict: xml.Options = .{ .features = log.options.features, .entity_bytes_max = 10 };
    try log.expect_with(strict, "<!DOCTYPE a [<!ENTITY e '12345'>]><a>&e;&e;</a>", "doctype=a (a \"1234512345\" a)");
    try log.expect_refused_with(strict, "<!DOCTYPE a [<!ENTITY e '12345'>]><a>&e;&e;&e;</a>", error.EntityLimitExceeded, 43);
}

test "default attributes count as text that the document did not hold" {
    const strict: xml.Options = .{ .features = log.options.features, .entity_bytes_max = 10 };
    const head = "<!DOCTYPE a [<!ATTLIST b c CDATA '1234'>]>";
    try log.expect_with(strict, head ++ "<a><b/><b/></a>", "doctype=a (a (b c=\"1234\" b) (b c=\"1234\" b) a)");
    try log.expect_refused_with(strict, head ++ "<a><b/><b/><b/></a>", error.EntityLimitExceeded, head.len + 11);
}

/// The branches that the compiler takes to write a chain.
const chain_branches = 100_000;

/// Entities that each name the one before, `count` deep.
fn chain(comptime count: usize) []const u8 {
    @setEvalBranchQuota(chain_branches);
    comptime var text: []const u8 = "<!DOCTYPE a [<!ENTITY e1 'x'>";
    inline for (1..count) |index| text = text ++ comptime std.fmt.comptimePrint("<!ENTITY e{d} '&e{d};'>", .{ index + 1, index });
    return text ++ comptime std.fmt.comptimePrint("]><a>&e{d};</a>", .{count});
}

test "entities stand in each other as deep as the limit" {
    const deepest = comptime chain(constants.entity_depth_max);
    try log.expect(deepest, "doctype=a (a \"x\" a)");
    const too_deep = comptime chain(constants.entity_depth_max + 1);
    try log.expect_refused(too_deep, error.EntitiesTooDeep, std.mem.find(u8, too_deep, "]><a>").? + 5);
}

test "a refused document takes no more bytes" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    const source = "<a></b>";
    try testing.expectEqual(source.len, parser.feed(source));
    _ = try parser.next();
    try testing.expectError(error.MismatchedEndTag, parser.next());
    const place = parser.position();
    for (0..storage.input.len) |_| try testing.expectEqual(1, parser.feed("\n"));
    parser.end_input();
    try testing.expectEqual(place, parser.position());
    try testing.expectError(error.MismatchedEndTag, parser.next());
}

test "end_input does nothing for a whole document" {
    for ([_][]const u8{ "<a>x</a>", "\xFF\xFE<\x00a\x00/\x00>\x00", "<?xml version='1.1'?><a/>" }) |document| {
        var storage: xml.Storage(.{}) = undefined;
        var parser: xml.Parser = .init(storage.memory(), log.options);
        parser.set_input(document);
        parser.end_input();
        while (try parser.next()) |_| parser.end_input();
        parser.end_input();
        try testing.expectEqual(null, try parser.next());
    }
}

test "a second declaration of a name takes no memory" {
    var storage: xml.Storage(.{ .declarations_len = 28 }) = undefined;
    const again = "<!ENTITY e '0123456789'><!NOTATION n SYSTEM 's'><!ATTLIST a b CDATA '12'>";
    const document = "<!DOCTYPE a [" ++ again ** 8 ++ "]><a>&e;</a>";
    for ([_]bool{ false, true }) |is_whole| {
        var parser: xml.Parser = .init(storage.memory(), log.options);
        if (is_whole) parser.set_input(document) else {
            try testing.expectEqual(document.len, parser.feed(document));
            parser.end_input();
        }
        while (try parser.next()) |_| {}
    }
}
