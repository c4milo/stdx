//! The styles of `.text` (decision 94, **Colors**). A style goes out as a control sequence of
//! ECMA-48, 5th edition, June 1991
//! (<https://ecma-international.org/publications-and-standards/standards/ecma-48/>): SGR, SELECT
//! GRAPHIC RENDITION. The profile that the program picks decides the parameters of each style, and
//! each text that a profile writes is a comptime string. With `.none`, a record holds no ESC byte.

const std = @import("std");
const assert = std.debug.assert;
const logfmt = @import("logfmt.zig");
const value = @import("value.zig");

/// What the program's terminal shows, which the program's own check of its terminal picks
/// (decision 94, **Colors**). Only `.text` writes styles.
pub const ColorProfile = enum {
    /// No style: a record holds no ESC byte.
    none,
    /// Bold and faint, with no color.
    ascii,
    /// Bold, faint and the 16 colors.
    ansi,
    /// Bold, faint and the 256 colors.
    ansi256,
    /// The same bytes as `.ansi256` (decision 94).
    true_color,
};

/// The count of profiles, the length of each table of texts that `styled`, `starts` and `ends`
/// give. A table holds the text of a profile at `@intFromEnum(profile)`.
pub const profile_count = std.enums.values(ColorProfile).len;

/// How a part of a record looks.
pub const Style = struct {
    bold: bool = false,
    faint: bool = false,
    /// A color of the 256: `debug_color`, `info_color`, `warn_color` or `error_color`. Each other
    /// color is a compile error (decision 94 as amended on 2026-12-06).
    color: ?u8 = null,
};

/// A name of `Styles.names`, and the style of the name of each field of that name.
pub const FieldStyle = struct {
    name: []const u8,
    style: Style,
};

/// `Config.styles`: a style for each level's word, and a style for the name of each field that
/// `names` holds (decision 94 as amended on 2026-12-07). Each default is decision 94's table.
pub const Styles = struct {
    debug: Style = .{ .bold = true, .color = debug_color },
    info: Style = .{ .bold = true, .color = info_color },
    warn: Style = .{ .bold = true, .color = warn_color },
    err: Style = .{ .bold = true, .color = error_color },
    /// The names whose fields take another style than `name_style`. The "=" after each name stays
    /// in `separator_style`.
    names: []const FieldStyle = &.{},

    /// The style of the word of `level`, a level that writes a word.
    pub fn of_level(comptime styles: Styles, comptime level: anytype) Style {
        return @field(styles, @tagName(level));
    }

    /// The style of the name of each field named `name`.
    pub fn of_name(comptime styles: Styles, comptime name: []const u8) Style {
        for (styles.names) |field_style| {
            if (std.mem.eql(u8, field_style.name, name)) return field_style.style;
        }
        return name_style;
    }
};

/// The four colors of decision 94's styles, of the 256: those of `DEBUG`, `INFO`, `WARN` and
/// `ERROR`.
pub const debug_color = 63;
pub const info_color = 86;
pub const warn_color = 192;
pub const error_color = 204;

/// The styles of decision 94's table that a program cannot change (decision 94 as amended on
/// 2026-12-07): the caller, the prefix and its colon, a field's name, and the "=" after it.
pub const caller_style: Style = .{ .faint = true };
pub const prefix_style: Style = .{ .bold = true, .faint = true };
pub const name_style: Style = .{ .faint = true };
pub const separator_style: Style = .{ .faint = true };
/// The mark before each line of a block of `.text` (decision 94 as amended on 2026-12-07), which
/// the program cannot change either (design §8 step 47, part 9).
pub const mark_style: Style = .{ .faint = true };

/// CSI, CONTROL SEQUENCE INTRODUCER, as ESC 05/11 in a 7-bit code (ECMA-48 §8.3.16).
const control_sequence_introducer = "\x1b[";

/// The final byte of SGR, 06/13 (ECMA-48 §8.3.117), and the separator of its parameters, 03/11
/// (ECMA-48 §5.4.2).
const select_graphic_rendition = "m";
const parameter_separator = ";";

/// SGR's parameters: 1 is bold, and 2 is faint (ECMA-48 §8.3.117).
const bold_parameter = "1";
const faint_parameter = "2";

/// ECMA-48 §8.3.117 keeps 38 for the colors of ISO 8613-6. Terminals take `38;5;N` for color N of
/// the 256, which `.ansi256` and `.true_color` write.
const color_256_parameters = "38;5;";

/// The codes of the 16 colors that `.ansi` writes in place of each of the four colors (decision
/// 94 as amended on 2026-12-06). ECMA-48 holds no code from 90 to 97: terminals take them for the
/// bright colors.
const bright_blue = "94";
const bright_green = "92";
const bright_red = "91";

/// SGR with no parameter, which ECMA-48 §8.3.117 reads as 0: the default rendition, which ends
/// each style.
pub const end_sequence = control_sequence_introducer ++ select_graphic_rendition;

/// Checks `styles`. A color outside the four, a name outside decision 94's grammar, a name that a
/// record writes itself, and a name twice are compile errors that name decision 94.
pub fn check(comptime styles: Styles) void {
    for ([_]Style{ styles.debug, styles.info, styles.warn, styles.err }) |level_style| check_color(level_style.color);
    for (styles.names, 0..) |field_style, index| {
        const name = field_style.name;
        if (!logfmt.is_name(name)) @compileError("decision 94: a styled name outside the grammar: \"" ++ name ++ "\"");
        if (value.is_reserved(name)) @compileError("decision 94: a styled name that a record writes itself: " ++ name);
        for (styles.names[0..index]) |before| {
            if (std.mem.eql(u8, before.name, name)) @compileError("decision 94: a name that the styles hold twice: " ++ name);
        }
        check_color(field_style.style.color);
    }
}

fn check_color(comptime color: ?u8) void {
    const number = color orelse return;
    switch (number) {
        debug_color, info_color, warn_color, error_color => {},
        else => @compileError(std.fmt.comptimePrint("decision 94: a color outside 63, 86, 192 and 204: {d}", .{number})),
    }
}

/// The code of the 16 colors that `.ansi` writes for `color`, one of the four.
fn bright_code(comptime color: u8) []const u8 {
    return switch (color) {
        debug_color => bright_blue,
        info_color, warn_color => bright_green,
        error_color => bright_red,
        else => unreachable,
    };
}

/// The sequence that starts `style` in `profile`: SGR with bold, faint and the color, in that
/// order (decision 94, **Colors**). A profile that writes no parameter of the style writes no
/// sequence.
pub fn start(comptime profile: ColorProfile, comptime style: Style) []const u8 {
    return comptime sequence: {
        if (profile == .none) break :sequence "";
        var parameters: []const u8 = "";
        if (style.bold) parameters = joined(parameters, bold_parameter);
        if (style.faint) parameters = joined(parameters, faint_parameter);
        if (style.color) |color| {
            switch (profile) {
                .none, .ascii => {},
                .ansi => parameters = joined(parameters, bright_code(color)),
                .ansi256, .true_color => parameters = joined(parameters, color_256_parameters ++ std.fmt.comptimePrint("{d}", .{color})),
            }
        }
        if (parameters.len == 0) break :sequence "";
        break :sequence control_sequence_introducer ++ parameters ++ select_graphic_rendition;
    };
}

fn joined(comptime parameters: []const u8, comptime parameter: []const u8) []const u8 {
    if (parameters.len == 0) return parameter;
    return parameters ++ parameter_separator ++ parameter;
}

/// The sequence that ends `style` in `profile`: `end_sequence` after a style that `start` started,
/// and nothing after none.
pub fn end(comptime profile: ColorProfile, comptime style: Style) []const u8 {
    return if (start(profile, style).len == 0) "" else end_sequence;
}

/// `text` in `style`, in each profile: the start of the style, `text`, and its end.
pub fn styled(comptime style: Style, comptime text: []const u8) [profile_count][]const u8 {
    return comptime table: {
        var texts: [profile_count][]const u8 = undefined;
        for (std.enums.values(ColorProfile)) |profile| {
            texts[@intFromEnum(profile)] = start(profile, style) ++ text ++ end(profile, style);
        }
        break :table texts;
    };
}

/// `before`, the text of each profile in `texts`, then `after`.
pub fn around(comptime before: []const u8, comptime texts: [profile_count][]const u8, comptime after: []const u8) [profile_count][]const u8 {
    return comptime table: {
        var result: [profile_count][]const u8 = undefined;
        for (&result, texts) |*each, text| each.* = before ++ text ++ after;
        break :table result;
    };
}

/// The start of `style` in each profile, for a part whose text the record writes at run time.
pub fn starts(comptime style: Style) [profile_count][]const u8 {
    return comptime table: {
        var texts: [profile_count][]const u8 = undefined;
        for (std.enums.values(ColorProfile)) |profile| texts[@intFromEnum(profile)] = start(profile, style);
        break :table texts;
    };
}

/// The end of `style` in each profile.
pub fn ends(comptime style: Style) [profile_count][]const u8 {
    return comptime table: {
        var texts: [profile_count][]const u8 = undefined;
        for (std.enums.values(ColorProfile)) |profile| texts[@intFromEnum(profile)] = end(profile, style);
        break :table texts;
    };
}

comptime {
    check(.{});
    assert(start(.none, prefix_style).len == 0);
    assert(std.mem.eql(u8, end_sequence, "\x1b[m"));
}

// Tests.

const testing = std.testing;

test "each level's style of decision 94's table goes out in each profile" {
    const styles: Styles = .{};
    const expected = [_]struct { Style, [profile_count][]const u8 }{
        .{ styles.debug, .{ "", "\x1b[1m", "\x1b[1;94m", "\x1b[1;38;5;63m", "\x1b[1;38;5;63m" } },
        .{ styles.info, .{ "", "\x1b[1m", "\x1b[1;92m", "\x1b[1;38;5;86m", "\x1b[1;38;5;86m" } },
        .{ styles.warn, .{ "", "\x1b[1m", "\x1b[1;92m", "\x1b[1;38;5;192m", "\x1b[1;38;5;192m" } },
        .{ styles.err, .{ "", "\x1b[1m", "\x1b[1;91m", "\x1b[1;38;5;204m", "\x1b[1;38;5;204m" } },
    };
    inline for (expected) |each| {
        const texts = comptime starts(each[0]);
        for (each[1], texts) |want, got| try testing.expectEqualStrings(want, got);
    }
}

test "the caller, the prefix, a name and its equals sign keep the table's styles" {
    const faint = [profile_count][]const u8{ "", "\x1b[2m", "\x1b[2m", "\x1b[2m", "\x1b[2m" };
    const bold_faint = [profile_count][]const u8{ "", "\x1b[1;2m", "\x1b[1;2m", "\x1b[1;2m", "\x1b[1;2m" };
    inline for (.{ caller_style, name_style, separator_style }) |style| {
        for (faint, comptime starts(style)) |want, got| try testing.expectEqualStrings(want, got);
    }
    for (bold_faint, comptime starts(prefix_style)) |want, got| try testing.expectEqualStrings(want, got);
}

test "a styled text ends with the default rendition, and a profile with no parameter writes none" {
    const texts = comptime styled(.{ .bold = true, .color = error_color }, "ERROR");
    try testing.expectEqualStrings("ERROR", texts[@intFromEnum(ColorProfile.none)]);
    try testing.expectEqualStrings("\x1b[1mERROR\x1b[m", texts[@intFromEnum(ColorProfile.ascii)]);
    try testing.expectEqualStrings("\x1b[1;91mERROR\x1b[m", texts[@intFromEnum(ColorProfile.ansi)]);
    try testing.expectEqualStrings("\x1b[1;38;5;204mERROR\x1b[m", texts[@intFromEnum(ColorProfile.true_color)]);
    // A color alone has no parameter in `.ascii`, and a style of nothing has none in any profile.
    const color_alone = comptime styled(.{ .color = warn_color }, "w");
    try testing.expectEqualStrings("w", color_alone[@intFromEnum(ColorProfile.ascii)]);
    try testing.expectEqualStrings("\x1b[92mw\x1b[m", color_alone[@intFromEnum(ColorProfile.ansi)]);
    try testing.expectEqualStrings("\x1b[38;5;192mw\x1b[m", color_alone[@intFromEnum(ColorProfile.ansi256)]);
    for (comptime styled(.{}, "n"), comptime ends(.{})) |text, end_text| {
        try testing.expectEqualStrings("n", text);
        try testing.expectEqualStrings("", end_text);
    }
    try testing.expectEqualStrings("\x1b[1;2;38;5;86m", comptime start(.ansi256, .{ .bold = true, .faint = true, .color = info_color }));
    try testing.expectEqualStrings("\x1b[2;92m", comptime start(.ansi, .{ .faint = true, .color = warn_color }));
}

test "a name takes its style from the list, and another name is faint" {
    const styles: Styles = .{ .names = &.{
        .{ .name = "status", .style = .{ .bold = true, .color = warn_color } },
        .{ .name = "path", .style = .{} },
    } };
    comptime check(styles);
    try testing.expectEqual(Style{ .bold = true, .color = warn_color }, comptime styles.of_name("status"));
    try testing.expectEqual(Style{}, comptime styles.of_name("path"));
    try testing.expectEqual(name_style, comptime styles.of_name("worker"));
    try testing.expectEqual(styles.err, comptime styles.of_level(.err));
}
