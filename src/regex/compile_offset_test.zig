//! `Diagnostics.offset`: where `compile` says that each error stands in the pattern.
const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const utf8 = @import("utf8");
const constants = @import("constants.zig");
const compiler = @import("compile.zig");
const errors = @import("errors.zig");
const generate = @import("generate_test.zig");
const program_file = @import("program.zig");
const Diagnostics = compiler.Diagnostics;
const GroupName = program_file.GroupName;
const Instruction = program_file.Instruction;

const storage_len = 4096;

/// A pattern that `compile` refuses, cut in two where the offset must be.
const Case = struct {
    before: []const u8,
    rest: []const u8,
    err: errors.Refused,
    encoding: program_file.Encoding = .utf8,
};

/// As many named groups as a pattern may hold, each with a name of three digits.
const names_allowed = names: {
    @setEvalBranchQuota(constants.comptime_branch_quota);
    var text: []const u8 = "";
    for (0..constants.group_names_max) |index| text = text ++ std.fmt.comptimePrint("(?P<{d:0>3}>)", .{index});
    break :names text;
};

/// The first character of `class_too_large`, and the step from each to the next, so that no two are one range.
const class_first = 0x100;
const class_step = 2;

/// A class of one range more than `class_ranges_max`.
const class_too_large = class: {
    @setEvalBranchQuota(constants.comptime_branch_quota);
    var text: ["[]".len + constants.utf8_len_max * (constants.class_ranges_max + 1)]u8 = undefined;
    text[0] = '[';
    var len: usize = 1;
    for (0..constants.class_ranges_max + 1) |index| {
        len += std.unicode.utf8Encode(class_first + class_step * index, text[len..]) catch unreachable;
    }
    text[len] = ']';
    const written = text[0 .. len + 1].*;
    break :class &written;
};

const cases = [_]Case{
    .{ .before = "", .rest = "\xFF", .err = error.InvalidUtf8 },
    .{ .before = "a\xC3\xA9", .rest = "\xC3", .err = error.InvalidUtf8 },
    .{ .before = "a[b", .rest = "\xFF]", .err = error.InvalidUtf8 },
    .{ .before = "a\\", .rest = "\xFF", .err = error.InvalidUtf8 },
    .{ .before = "a\\p", .rest = "\xFF", .err = error.InvalidUtf8 },
    .{ .before = "", .rest = ")", .err = error.UnmatchedParenthesis },
    .{ .before = "(a)b", .rest = ")", .err = error.UnmatchedParenthesis },
    // The innermost group that is open, whose `(` may be the pattern's last byte.
    .{ .before = "a", .rest = "(b(c)", .err = error.MissingParenthesis },
    .{ .before = "a(b", .rest = "(?:c", .err = error.MissingParenthesis },
    .{ .before = "a", .rest = "(", .err = error.MissingParenthesis },
    .{ .before = "(a", .rest = "(?", .err = error.MissingParenthesis },
    .{ .before = "(a", .rest = "(?i", .err = error.MissingParenthesis },
    .{ .before = "a", .rest = "[", .err = error.MissingBracket },
    .{ .before = "a", .rest = "[bc", .err = error.MissingBracket },
    .{ .before = "a", .rest = "[^b-", .err = error.MissingBracket },
    .{ .before = "a[b", .rest = "[c]]", .err = error.InvalidClass },
    .{ .before = "a[b", .rest = "[:letter:]]", .err = error.InvalidClass },
    // A range starts at its first character, also where its end is at fault.
    .{ .before = "a[b", .rest = "z-c]", .err = error.InvalidClassRange },
    .{ .before = "a[b", .rest = "\\x7A-c]", .err = error.InvalidClassRange },
    .{ .before = "a[b", .rest = "c-\\d]", .err = error.InvalidClassRange },
    .{ .before = "a[^", .rest = "]-A]", .err = error.InvalidClassRange },
    .{ .before = "", .rest = "*a", .err = error.MissingOperand },
    .{ .before = "a|", .rest = "+", .err = error.MissingOperand },
    .{ .before = "a*", .rest = "*", .err = error.NestedQuantifier },
    .{ .before = "a{2}", .rest = "{3}", .err = error.NestedQuantifier },
    .{ .before = "ab", .rest = "{", .err = error.InvalidQuantifier },
    .{ .before = "ab", .rest = "{3,2}c", .err = error.InvalidQuantifier },
    .{ .before = "ab", .rest = "\\", .err = error.InvalidEscape },
    .{ .before = "ab", .rest = "\\yc", .err = error.InvalidEscape },
    .{ .before = "[ab", .rest = "\\b]", .err = error.InvalidEscape },
    .{ .before = "[a-", .rest = "\\y]", .err = error.InvalidEscape },
    .{ .before = "a", .rest = "\\x{D800}", .err = error.InvalidScalarValue },
    .{ .before = "a", .rest = "\\p{Nope}", .err = error.InvalidProperty },
    .{ .before = "[a", .rest = "\\p{L]", .err = error.InvalidProperty },
    .{ .before = "a", .rest = "(?x)", .err = error.InvalidGroup },
    .{ .before = "a", .rest = "(?Px)", .err = error.InvalidGroup },
    // A name starts after its `<`, where the pattern may end.
    .{ .before = "a(?P<", .rest = "b-c>d)", .err = error.InvalidGroupName },
    .{ .before = "a(?<", .rest = "", .err = error.InvalidGroupName },
    .{ .before = "(?P<a>b)(?P<", .rest = "a>c)", .err = error.DuplicateGroupName },
    .{ .before = "ab", .rest = "]", .err = error.UnescapedCharacter },
    .{ .before = "a", .rest = "}b", .err = error.UnescapedCharacter },
    .{ .before = "ab", .rest = "{1001}", .err = error.RepeatTooLarge },
    .{ .before = "(?:a{100})", .rest = "{11}", .err = error.RepeatTooLarge },
    .{ .before = "a" ++ "(" ** constants.depth_max, .rest = "(b", .err = error.DepthTooLarge },
    .{ .before = "ab", .rest = class_too_large, .err = error.ClassTooLarge },
    .{ .before = "()" ** (constants.groups_max - 1), .rest = "()", .err = error.GroupsTooMany },
    .{ .before = "(a)", .rest = "\\1", .err = error.UnsupportedBackreference },
    .{ .before = "(?P<a>b)", .rest = "(?P=a)", .err = error.UnsupportedBackreference },
    .{ .before = "a", .rest = "(?=b)", .err = error.UnsupportedLookaround },
    .{ .before = "a", .rest = "(?<!b)", .err = error.UnsupportedLookaround },
    .{ .before = "a(?<", .rest = "n" ** (constants.group_name_len_max + 1) ++ ">b)", .err = error.GroupNameTooLong },
    .{ .before = names_allowed ++ "(?P<", .rest = "last>)", .err = error.GroupNamesTooMany },
    .{ .before = "a", .rest = "\\x{100}", .err = error.UnsupportedUnicode, .encoding = .bytes },
    .{ .before = "a[b", .rest = "\xC3\xA9]", .err = error.UnsupportedUnicode, .encoding = .bytes },
};

test "each refusal of a pattern gives the offset of the part that is wrong" {
    var storage: [4 * storage_len]Instruction = undefined;
    inline for (cases) |case| {
        const pattern = case.before ++ case.rest;
        var diagnostics: Diagnostics = .{};
        const options: compiler.Options = .{ .encoding = case.encoding, .diagnostics = &diagnostics };
        try testing.expectError(case.err, compiler.compile(pattern, options, &storage));
        try testing.expectEqualStrings(case.rest, pattern[diagnostics.offset..]);
        // With no diagnostics, the error is the same.
        try testing.expectError(case.err, compiler.compile(pattern, .{ .encoding = case.encoding }, &storage));
    }
}

comptime {
    // Each refusal has a case.
    @setEvalBranchQuota(constants.comptime_branch_quota);
    for (@typeInfo(errors.Refused).error_set.?) |refusal| {
        for (cases) |case| {
            if (std.mem.eql(u8, @errorName(case.err), refusal.name)) break;
        } else @compileError("no case for " ++ refusal.name);
    }
}

/// Requires `compile` to give `error.NoSpaceLeft` at `offset` in the first `len` of the storage.
fn expect_no_space(pattern: []const u8, reverse: bool, len: usize, offset: usize) !void {
    var storage: [storage_len]Instruction = undefined;
    var diagnostics: Diagnostics = .{ .offset = std.math.maxInt(usize) };
    const options: compiler.Options = .{ .reverse = reverse, .diagnostics = &diagnostics };
    try testing.expectError(error.NoSpaceLeft, compiler.compile(pattern, options, storage[0..len]));
    try testing.expectEqual(offset, diagnostics.offset);
}

test "a program past its storage gives the part that did not fit, or the pattern's end" {
    try expect_no_space("abc", false, 0, 0);
    try expect_no_space("abc", false, 2, 2);
    // The three characters fit, and the slots of the whole match and `match` do not.
    try expect_no_space("abc", false, 3, 3);
    try expect_no_space("abc", false, 5, 3);
    try expect_no_space("a(?:bc){9}d", false, 8, 7);
    try expect_no_space("a[b-d\\p{L}]", false, 8, 1);
    // The second reading starts after the 6 instructions of the first.
    try expect_no_space("abc", true, 7, 1);
    try expect_no_space("abc", true, 9, 3);
}

test "names past Options.names give the first name that did not fit" {
    var storage: [storage_len]Instruction = undefined;
    var names: [1]GroupName = undefined;
    var diagnostics: Diagnostics = .{};
    const options: compiler.Options = .{ .names = &names, .diagnostics = &diagnostics };
    try testing.expectError(error.NoSpaceLeft, compiler.compile("(?P<a>b)(?P<cd>e)", options, &storage));
    try testing.expectEqual("(?P<a>b)(?P<".len, diagnostics.offset);
}

test "a compile with no error gives the offset 0, also after an error and a second reading" {
    var storage: [storage_len]Instruction = undefined;
    var diagnostics: Diagnostics = .{ .offset = 7 };
    _ = try compiler.compile("a", .{ .diagnostics = &diagnostics }, &storage);
    try testing.expectEqual(0, diagnostics.offset);
    // `\p{Lu}` does not fit the small set of ranges, so `compile` reads the pattern again.
    _ = try compiler.compile("ab\\p{Lu}", .{ .reverse = false, .diagnostics = &diagnostics }, &storage);
    try testing.expectEqual(0, diagnostics.offset);
}

/// Every byte that means something in a pattern, and three that are no UTF-8 on their own.
const alphabet = "ab01()[]{}<>?*+-|^$.,:\\=!PpdxLi\xC3\xA9\xFF";

test "an offset is never past the pattern, and the pattern before a mistake in its UTF-8 is UTF-8" {
    var storage: [storage_len]Instruction = undefined;
    var buffer: [16]u8 = undefined;
    var generator = codec.testing.split.Generator.init(0x0FF5E7);
    var refused: usize = 0;
    for (0..20_000) |_| {
        const pattern = buffer[0..@intCast(generator.below(buffer.len + 1))];
        for (pattern) |*byte| byte.* = alphabet[@intCast(generator.below(alphabet.len))];
        var diagnostics: Diagnostics = .{};
        _ = compiler.compile(pattern, .{ .diagnostics = &diagnostics }, &storage) catch |err| {
            refused += 1;
            try testing.expect(diagnostics.offset <= pattern.len);
            if (err != error.InvalidUtf8) continue;
            try testing.expect(diagnostics.offset < pattern.len);
            try testing.expect(std.unicode.utf8ValidateSlice(pattern[0..diagnostics.offset]));
            try testing.expectEqual(null, utf8.character_len(pattern[diagnostics.offset..]));
        };
    }
    try testing.expect(refused > 0);
}
