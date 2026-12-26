//! A record's time: milliseconds of Unix time, written as a `date-time` of RFC 3339 §5.6 in UTC
//! (decision 91, **Time**), or in a layout of `.text` at a fixed offset from UTC (decision 93,
//! **The time layout**). The caller reads its own clock, so the module reads none (decision 5).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const constants = @import("constants.zig");

/// A time, as the caller's clock gave it.
pub const Time = struct {
    /// The milliseconds since 1970-01-01T00:00:00Z, as Unix time counts them, with no leap
    /// seconds. It lies between `constants.unix_milliseconds_min` and `unix_milliseconds_max`,
    /// the years 0000 to 9999 that RFC 3339 §5.6's `date-fullyear` holds.
    unix_milliseconds: i64,
};

/// A day of the Gregorian calendar.
pub const Date = struct {
    year: u16,
    /// 1 to 12.
    month: u8,
    /// 1 to 31.
    day: u8,
};

/// The first and the last day that a `Time` holds, counted from 1970-01-01.
const days_min = @divFloor(constants.unix_milliseconds_min, constants.milliseconds_per_day);
const days_max = @divFloor(constants.unix_milliseconds_max, constants.milliseconds_per_day);

/// The date of the day that is `days` after 1970-01-01, or before it when `days` is below zero.
/// The count starts at 0000-03-01, so that the leap day of RFC 3339 Appendix C ends each year of
/// the count, and a year of the count is the same length as the calendar's. The two months
/// before 0000-03-01 fall in the era before the count's first, which floor division gives.
pub fn date_of(days: i64) Date {
    assert(days >= days_min and days <= days_max);
    const from_march = days + constants.days_from_march_0000;
    const era = @divFloor(from_march, constants.days_per_era);
    const day_of_era: i64 = from_march - era * constants.days_per_era;
    // Each fourth year adds a leap day, each hundredth takes it back, and the 400th adds it again.
    // Taking those days out leaves a count that 365 divides into years.
    const leap_days = @divFloor(day_of_era, constants.days_per_four_years - 1) -
        @divFloor(day_of_era, constants.days_per_century) +
        @divFloor(day_of_era, constants.days_per_era - 1);
    const year_of_era = @divFloor(day_of_era - leap_days, constants.days_per_year);
    const day_of_year = day_of_era - (constants.days_per_year * year_of_era +
        @divFloor(year_of_era, constants.leap_year_period) - @divFloor(year_of_era, constants.century_years));
    // March is month 0 of the count. The months from March repeat 31, 30, 31, 30, 31.
    const month_from_march = @divFloor(
        constants.months_per_five_months * day_of_year + constants.five_month_offset,
        constants.days_per_five_months,
    );
    const day = day_of_year + 1 - @divFloor(
        constants.days_per_five_months * month_from_march + constants.five_month_offset,
        constants.months_per_five_months,
    );
    const in_next_year = month_from_march >= constants.months_march_to_december;
    const month = if (in_next_year)
        month_from_march - constants.months_march_to_december + 1
    else
        month_from_march + constants.march;
    const year = era * constants.years_per_era + year_of_era + @intFromBool(in_next_year);
    assert(month >= 1 and month <= constants.months_per_year);
    return .{ .year = @intCast(year), .month = @intCast(month), .day = @intCast(day) };
}

/// The layout of a record's time in `.text` (decision 93, **The time layout**). `.logfmt` and
/// JSON write `.rfc3339` in UTC alone.
pub const Layout = enum {
    /// A `date-time` of RFC 3339 §5.6: `YYYY-MM-DDTHH:MM:SS.mmm`, then "Z", or the offset as
    /// `+HH:MM` or `-HH:MM`.
    rfc3339,
    /// The date and the clock to the second: `YYYY/MM/DD HH:MM:SS`.
    date_clock,
    /// The clock to the second: `HH:MM:SS`.
    clock,
};

/// Writes `time` as `YYYY-MM-DDTHH:MM:SS.mmmZ`, a `date-time` of RFC 3339 §5.6 whose
/// `time-offset` is "Z" and whose `time-secfrac` holds three digits.
pub fn write(writer: *codec.Writer, time: Time) error{NoSpaceLeft}!void {
    try write_layout(writer, time, .rfc3339, 0);
}

/// Writes `time` in `layout`, as the local time of `utc_offset_minutes`, from −1439 to +1439. A
/// local time outside the years 0000 to 9999 goes out in UTC, as with an offset of 0. So
/// `.rfc3339` then writes "Z", and the time stays exact (decision 93 as amended on 2026-12-07).
pub fn write_layout(writer: *codec.Writer, time: Time, layout: Layout, utc_offset_minutes: i16) error{NoSpaceLeft}!void {
    assert(time.unix_milliseconds >= constants.unix_milliseconds_min);
    assert(time.unix_milliseconds <= constants.unix_milliseconds_max);
    assert(@abs(utc_offset_minutes) <= constants.utc_offset_minutes_max);
    const local = time.unix_milliseconds + @as(i64, utc_offset_minutes) * constants.milliseconds_per_minute;
    const is_local = local >= constants.unix_milliseconds_min and local <= constants.unix_milliseconds_max;
    const offset: i16 = if (is_local) utc_offset_minutes else 0;
    const parts: Parts = .of(if (is_local) local else time.unix_milliseconds);
    var text: Text = .{};
    switch (layout) {
        .rfc3339 => {
            text.date(parts.date, '-');
            text.byte('T');
            text.clock(&parts);
            text.byte('.');
            text.digits(parts.millisecond, constants.millisecond_digits);
            text.offset(offset);
        },
        .date_clock => {
            text.date(parts.date, '/');
            text.byte(' ');
            text.clock(&parts);
        },
        .clock => text.clock(&parts),
    }
    try writer.write_all(text.written());
}

/// The parts of a time that a layout writes.
const Parts = struct {
    date: Date,
    hour: u64,
    minute: u64,
    second: u64,
    millisecond: u64,

    fn of(unix_milliseconds: i64) Parts {
        const days = @divFloor(unix_milliseconds, constants.milliseconds_per_day);
        const in_day: u64 = @intCast(unix_milliseconds - days * constants.milliseconds_per_day);
        const seconds = in_day / constants.milliseconds_per_second;
        const minutes = seconds / constants.seconds_per_minute;
        return .{
            .date = date_of(days),
            .hour = minutes / constants.minutes_per_hour,
            .minute = minutes % constants.minutes_per_hour,
            .second = seconds % constants.seconds_per_minute,
            .millisecond = in_day % constants.milliseconds_per_second,
        };
    }
};

/// The text of one time, which a layout fills from its first byte.
const Text = struct {
    bytes: [constants.time_offset_text_len]u8 = undefined,
    len: usize = 0,

    fn written(text: *const Text) []const u8 {
        return text.bytes[0..text.len];
    }

    fn byte(text: *Text, octet: u8) void {
        text.bytes[text.len] = octet;
        text.len += 1;
    }

    /// Appends `value` in exactly `count` decimal digits.
    fn digits(text: *Text, value: u64, comptime count: usize) void {
        assert(value < comptime std.math.powi(u64, constants.decimal_base, count) catch unreachable);
        var rest = value;
        var index = count;
        for (0..count) |_| {
            index -= 1;
            text.bytes[text.len + index] = '0' + @as(u8, @intCast(rest % constants.decimal_base));
            rest /= constants.decimal_base;
        }
        text.len += count;
    }

    /// Appends the year, the month and the day, with `separator` between them.
    fn date(text: *Text, day: Date, separator: u8) void {
        text.digits(day.year, constants.year_digits);
        text.byte(separator);
        text.digits(day.month, constants.two_digits);
        text.byte(separator);
        text.digits(day.day, constants.two_digits);
    }

    /// Appends the hour, the minute and the second, with a colon between them.
    fn clock(text: *Text, parts: *const Parts) void {
        text.digits(parts.hour, constants.two_digits);
        text.byte(':');
        text.digits(parts.minute, constants.two_digits);
        text.byte(':');
        text.digits(parts.second, constants.two_digits);
    }

    /// Appends "Z" for no offset, and else the `time-numoffset` of RFC 3339 §5.6: a sign, the
    /// hours and the minutes.
    fn offset(text: *Text, minutes: i16) void {
        if (minutes == 0) return text.byte('Z');
        text.byte(if (minutes < 0) '-' else '+');
        const size = @abs(minutes);
        text.digits(size / constants.minutes_per_hour, constants.two_digits);
        text.byte(':');
        text.digits(size % constants.minutes_per_hour, constants.two_digits);
    }
};

// Tests.

const testing = std.testing;

fn expect_text(expected: []const u8, unix_milliseconds: i64) !void {
    var buffer: [constants.time_text_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write(&writer, .{ .unix_milliseconds = unix_milliseconds });
    try testing.expectEqualStrings(expected, writer.written());
}

test "times write as RFC 3339 date-times in UTC" {
    try expect_text("1970-01-01T00:00:00.000Z", 0);
    try expect_text("1969-12-31T23:59:59.000Z", -1000);
    try expect_text("1969-12-31T23:59:59.999Z", -1);
    try expect_text("2000-02-29T12:00:00.000Z", 951_825_600_000);
    try expect_text("2026-12-06T17:04:05.123Z", 1_796_576_645_123);
    try expect_text("1900-03-01T00:00:00.000Z", -2_203_891_200_000);
    try expect_text("2100-02-28T23:59:59.000Z", 4_107_542_399_000);
    try expect_text("0001-01-01T00:00:00.000Z", -62_135_596_800_000);
    try expect_text("0000-01-01T00:00:00.000Z", constants.unix_milliseconds_min);
    try expect_text("9999-12-31T23:59:59.999Z", constants.unix_milliseconds_max);
}

fn expect_layout(expected: []const u8, unix_milliseconds: i64, layout: Layout, utc_offset_minutes: i16) !void {
    var buffer: [constants.time_offset_text_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_layout(&writer, .{ .unix_milliseconds = unix_milliseconds }, layout, utc_offset_minutes);
    try testing.expectEqualStrings(expected, writer.written());
}

test "each layout writes the local time of an offset" {
    // 2026-12-06T17:04:05.123Z, a time of the afternoon with milliseconds.
    const afternoon = 1_796_576_645_123;
    try expect_layout("2026-12-06T17:04:05.123Z", afternoon, .rfc3339, 0);
    try expect_layout("2026/12/06 17:04:05", afternoon, .date_clock, 0);
    try expect_layout("17:04:05", afternoon, .clock, 0);
    try expect_layout("2026-12-06T18:04:05.123+01:00", afternoon, .rfc3339, 60);
    try expect_layout("2026-12-06T11:34:05.123-05:30", afternoon, .rfc3339, -330);
    try expect_layout("2026-12-06T17:05:05.123+00:01", afternoon, .rfc3339, 1);
    try expect_layout("2026-12-05T23:59:05.123-17:05", afternoon, .rfc3339, -1025);
    try expect_layout("2026/12/05 23:59:05", afternoon, .date_clock, -1025);
    try expect_layout("23:59:05", afternoon, .clock, -1025);
    try expect_layout("2026-12-07T17:03:05.123+23:59", afternoon, .rfc3339, 1439);
    try expect_layout("2026/12/07 17:03:05", afternoon, .date_clock, 1439);
    try expect_layout("2026-12-05T17:05:05.123-23:59", afternoon, .rfc3339, -1439);
    try expect_layout("17:05:05", afternoon, .clock, -1439);
}

test "each layout at both ends of the range, with offsets of -1439, 0 and +1439 minutes" {
    const min = constants.unix_milliseconds_min;
    const max = constants.unix_milliseconds_max;
    // At the first millisecond, -1439 would give year -1, so the time goes out in UTC.
    try expect_layout("0000-01-01T00:00:00.000Z", min, .rfc3339, -1439);
    try expect_layout("0000-01-01T00:00:00.000Z", min, .rfc3339, 0);
    try expect_layout("0000-01-01T23:59:00.000+23:59", min, .rfc3339, 1439);
    try expect_layout("0000/01/01 00:00:00", min, .date_clock, -1439);
    try expect_layout("0000/01/01 00:00:00", min, .date_clock, 0);
    try expect_layout("0000/01/01 23:59:00", min, .date_clock, 1439);
    try expect_layout("00:00:00", min, .clock, -1439);
    try expect_layout("00:00:00", min, .clock, 0);
    try expect_layout("23:59:00", min, .clock, 1439);
    // At the last millisecond, +1439 would give year 10000.
    try expect_layout("9999-12-31T00:00:59.999-23:59", max, .rfc3339, -1439);
    try expect_layout("9999-12-31T23:59:59.999Z", max, .rfc3339, 0);
    try expect_layout("9999-12-31T23:59:59.999Z", max, .rfc3339, 1439);
    try expect_layout("9999/12/31 00:00:59", max, .date_clock, -1439);
    try expect_layout("9999/12/31 23:59:59", max, .date_clock, 0);
    try expect_layout("9999/12/31 23:59:59", max, .date_clock, 1439);
    try expect_layout("00:00:59", max, .clock, -1439);
    try expect_layout("23:59:59", max, .clock, 0);
    try expect_layout("23:59:59", max, .clock, 1439);
}

test "a time goes out in UTC from the first local millisecond outside the range" {
    const min = constants.unix_milliseconds_min;
    const max = constants.unix_milliseconds_max;
    const offset_max = constants.utc_offset_minutes_max * constants.milliseconds_per_minute;
    try expect_layout("0000-01-01T00:00:00.000-23:59", min + offset_max, .rfc3339, -1439);
    try expect_layout("0000-01-01T23:58:59.999Z", min + offset_max - 1, .rfc3339, -1439);
    try expect_layout("0000/01/01 23:58:59", min + offset_max - 1, .date_clock, -1439);
    try expect_layout("0000-01-01T00:00:00.000-00:01", min + 60_000, .rfc3339, -1);
    try expect_layout("0000-01-01T00:00:59.999Z", min + 59_999, .rfc3339, -1);
    try expect_layout("9999-12-31T23:59:59.999+23:59", max - offset_max, .rfc3339, 1439);
    try expect_layout("9999-12-31T00:01:00.000Z", max - offset_max + 1, .rfc3339, 1439);
    try expect_layout("00:01:00", max - offset_max + 1, .clock, 1439);
    try expect_layout("9999-12-31T23:59:59.999+00:01", max - 60_000, .rfc3339, 1);
    try expect_layout("9999-12-31T23:59:00.000Z", max - 59_999, .rfc3339, 1);
}

test "a time with no space fails at each length, and writes nothing past the buffer" {
    const layouts = [_]struct { Layout, i16, usize }{
        .{ .rfc3339, 0, constants.time_text_len },
        .{ .rfc3339, -1439, constants.time_offset_text_len },
        .{ .date_clock, 1439, constants.date_clock_text_len },
        .{ .clock, 0, constants.clock_text_len },
    };
    for (layouts) |each| {
        for (0..each[2]) |len| {
            var buffer: [constants.time_offset_text_len + 1]u8 = @splat('#');
            var writer: codec.Writer = .init(buffer[0..len]);
            try testing.expectError(error.NoSpaceLeft, write_layout(&writer, .{ .unix_milliseconds = 0 }, each[0], each[1]));
            try testing.expectEqual('#', buffer[len]);
        }
        try expect_layout_len(each[2], each[0], each[1]);
    }
}

fn expect_layout_len(len: usize, layout: Layout, utc_offset_minutes: i16) !void {
    var buffer: [constants.time_offset_text_len]u8 = undefined;
    var writer: codec.Writer = .init(buffer[0..len]);
    try write_layout(&writer, .{ .unix_milliseconds = 0 }, layout, utc_offset_minutes);
    try testing.expectEqual(len, writer.written().len);
}

test "each day from 0000-01-01 to 9999-12-31 follows the one before it" {
    // A calendar counted one day at a time by RFC 3339 Appendix C's rule, against `date_of` and
    // against the date of `.date_clock`.
    const calendar = struct {
        fn is_leap_year(year: u16) bool {
            return year % 4 == 0 and (year % 100 != 0 or year % 400 == 0);
        }

        fn days_in_month(year: u16, month: u8) u8 {
            const lengths = [12]u8{ 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };
            if (month == 2 and is_leap_year(year)) return 29;
            return lengths[month - 1];
        }
    };
    var expected: Date = .{ .year = 0, .month = 1, .day = 1 };
    const count: usize = @intCast(days_max - days_min + 1);
    for (0..count) |offset| {
        const days = days_min + @as(i64, @intCast(offset));
        try testing.expectEqual(expected, date_of(days));
        // `.date_clock` writes the day's date at its first millisecond, and at its last one.
        const in_day = @as(i64, @intCast(offset % 2)) * (constants.milliseconds_per_day - 1);
        var buffer: [constants.date_clock_text_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write_layout(&writer, .{ .unix_milliseconds = days * constants.milliseconds_per_day + in_day }, .date_clock, 0);
        try testing.expectEqual(expected.year, try std.fmt.parseInt(u16, buffer[0..4], 10));
        try testing.expectEqual(expected.month, try std.fmt.parseInt(u8, buffer[5..7], 10));
        try testing.expectEqual(expected.day, try std.fmt.parseInt(u8, buffer[8..10], 10));
        try testing.expectEqualStrings("//", &.{ buffer[4], buffer[7] });
        if (expected.day < calendar.days_in_month(expected.year, expected.month)) {
            expected.day += 1;
        } else if (expected.month < 12) {
            expected = .{ .year = expected.year, .month = expected.month + 1, .day = 1 };
        } else {
            expected = .{ .year = expected.year + 1, .month = 1, .day = 1 };
        }
    }
    try testing.expectEqual(Date{ .year = 10000, .month = 1, .day = 1 }, expected);
}
