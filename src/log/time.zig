//! A record's time: milliseconds of Unix time, written as a `date-time` of RFC 3339 §5.6 in UTC
//! (decision 91, **Time**). The caller reads its own clock, so the module reads none (decision 5).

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

/// Writes `time` as `YYYY-MM-DDTHH:MM:SS.mmmZ`, a `date-time` of RFC 3339 §5.6 whose
/// `time-offset` is "Z" and whose `time-secfrac` holds three digits.
pub fn write(writer: *codec.Writer, time: Time) error{NoSpaceLeft}!void {
    assert(time.unix_milliseconds >= constants.unix_milliseconds_min);
    assert(time.unix_milliseconds <= constants.unix_milliseconds_max);
    const days = @divFloor(time.unix_milliseconds, constants.milliseconds_per_day);
    const in_day: u64 = @intCast(time.unix_milliseconds - days * constants.milliseconds_per_day);
    const date = date_of(days);
    const seconds = in_day / constants.milliseconds_per_second;
    var text: [constants.time_text_len]u8 = undefined;
    var at: usize = 0;
    at = put_digits(&text, at, date.year, constants.year_digits, '-');
    at = put_digits(&text, at, date.month, constants.two_digits, '-');
    at = put_digits(&text, at, date.day, constants.two_digits, 'T');
    const seconds_per_hour = constants.seconds_per_minute * constants.minutes_per_hour;
    const minute = seconds / constants.seconds_per_minute % constants.minutes_per_hour;
    at = put_digits(&text, at, seconds / seconds_per_hour, constants.two_digits, ':');
    at = put_digits(&text, at, minute, constants.two_digits, ':');
    at = put_digits(&text, at, seconds % constants.seconds_per_minute, constants.two_digits, '.');
    at = put_digits(&text, at, in_day % constants.milliseconds_per_second, constants.millisecond_digits, 'Z');
    assert(at == text.len);
    try writer.write_all(&text);
}

/// Writes `value` in exactly `digits` decimal digits at `at`, then `after`, and returns where the
/// next part starts.
fn put_digits(text: *[constants.time_text_len]u8, at: usize, value: u64, comptime digits: usize, after: u8) usize {
    assert(value < comptime std.math.powi(u64, constants.decimal_base, digits) catch unreachable);
    var rest = value;
    var index = digits;
    for (0..digits) |_| {
        index -= 1;
        text[at + index] = '0' + @as(u8, @intCast(rest % constants.decimal_base));
        rest /= constants.decimal_base;
    }
    text[at + digits] = after;
    return at + digits + 1;
}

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

test "a time with no room fails, and writes nothing past the buffer" {
    var buffer: [constants.time_text_len + 1]u8 = @splat('#');
    var writer: codec.Writer = .init(buffer[0 .. constants.time_text_len - 1]);
    try testing.expectError(error.NoSpaceLeft, write(&writer, .{ .unix_milliseconds = 0 }));
    try testing.expectEqual('#', buffer[constants.time_text_len]);
}

test "each day from 0000-01-01 to 9999-12-31 follows the one before it" {
    // A calendar counted one day at a time by RFC 3339 Appendix C's rule, against `date_of`.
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
        try testing.expectEqual(expected, date_of(days_min + @as(i64, @intCast(offset))));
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
