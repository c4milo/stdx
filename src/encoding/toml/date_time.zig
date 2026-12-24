//! Dates and times (TOML §Offset Date-Time, §Local Date-Time, §Local Date, §Local Time, and
//! RFC 3339 §5.6). The parser checks the text of one, and `Value` reads its fields when asked.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const Kind = @import("node.zig").Kind;

pub const Date = struct {
    year: u16,
    /// From 1.
    month: u8,
    /// From 1.
    day: u8,
};

pub const Time = struct {
    hour: u8,
    minute: u8,
    /// 60 when a leap second is added (RFC 3339 §5.7).
    second: u8 = 0,
    /// The digits after the ninth are left out (TOML §Offset Date-Time: "the additional precision
    /// must be truncated, not rounded").
    nanosecond: u32 = 0,
};

pub const DateTime = struct { date: Date, time: Time };

pub const OffsetDateTime = struct {
    date: Date,
    time: Time,
    /// What the time is ahead of UTC.
    offset_minutes: i16,
};

/// Whether `text`, which starts with a digit, starts a date or a time and no number.
pub fn starts(text: []const u8) bool {
    return (text.len > constants.year_digits and text[constants.year_digits] == '-' and all_digits(text[0..constants.year_digits])) or
        (text.len > constants.field_digits and text[constants.field_digits] == ':');
}

/// Where the text of a date or a time ends, when its first word ends at `end`: a space may stand
/// between a date and a time (TOML §Offset Date-Time).
pub fn text_end(source: []const u8, start: usize, end: usize) usize {
    if (end - start != constants.date_len or source[start + constants.year_digits] != '-' or end + 1 >= source.len) return end;
    if (source[end] != ' ' or !std.ascii.isDigit(source[end + 1])) return end;
    var at = end + 1;
    while (at < source.len and (std.ascii.isAlphanumeric(source[at]) or std.mem.indexOfScalar(u8, "+-:._", source[at]) != null)) at += 1;
    return at;
}

/// What the whole of `text` is, or null when it is no date and no time.
pub fn kind_of(text: []const u8) ?Kind {
    var reader: Reader = .{ .rest = text };
    return if (reader.read()) |fields| fields.kind else null;
}

pub const Fields = struct { kind: Kind, date: Date, time: Time, offset_minutes: i16 };

/// The fields of a text that `kind_of` took. A date alone has no time, and a time alone no date.
pub fn fields_of(text: []const u8) Fields {
    var reader: Reader = .{ .rest = text };
    return reader.read().?;
}

fn all_digits(text: []const u8) bool {
    for (text) |byte| {
        if (!std.ascii.isDigit(byte)) return false;
    }
    return true;
}

const Reader = struct {
    /// What is left of the text.
    rest: []const u8,

    fn read(self: *Reader) ?Fields {
        var fields: Fields = .{
            .kind = .local_time,
            .date = .{ .year = 0, .month = 1, .day = 1 },
            .time = .{ .hour = 0, .minute = 0 },
            .offset_minutes = 0,
        };
        if (self.rest.len >= constants.date_len and self.rest[constants.year_digits] == '-') {
            fields.date = self.read_date() orelse return null;
            fields.kind = .local_date;
            if (self.rest.len == 0) return fields;
            // RFC 3339 §5.6: "T" or "t", and TOML's space.
            if (!self.take('T') and !self.take('t') and !self.take(' ')) return null;
            fields.kind = .local_date_time;
        }
        fields.time = self.read_time() orelse return null;
        if (self.rest.len == 0) return fields;
        // TOML §Local Time: a time alone has no offset.
        if (fields.kind == .local_time) return null;
        fields.offset_minutes = self.read_offset() orelse return null;
        fields.kind = .offset_date_time;
        return if (self.rest.len == 0) fields else null;
    }

    fn read_date(self: *Reader) ?Date {
        const year = self.read_field(constants.year_digits, 0, std.math.maxInt(u16)) orelse return null;
        if (!self.take('-')) return null;
        const month = self.read_field(constants.field_digits, 1, constants.month_max) orelse return null;
        if (!self.take('-')) return null;
        const day = self.read_field(constants.field_digits, 1, days_of(year, month)) orelse return null;
        return .{ .year = year, .month = @intCast(month), .day = @intCast(day) };
    }

    fn read_time(self: *Reader) ?Time {
        const hour = self.read_field(constants.field_digits, 0, constants.hour_max) orelse return null;
        if (!self.take(':')) return null;
        const minute = self.read_field(constants.field_digits, 0, constants.minute_max) orelse return null;
        // TOML §Local Time: "Seconds may be omitted, in which case :00 will be assumed."
        if (!self.take(':')) return .{ .hour = @intCast(hour), .minute = @intCast(minute) };
        const second = self.read_field(constants.field_digits, 0, constants.second_max) orelse return null;
        const nanosecond = if (self.take('.')) self.read_fraction() orelse return null else 0;
        return .{ .hour = @intCast(hour), .minute = @intCast(minute), .second = @intCast(second), .nanosecond = nanosecond };
    }

    fn read_fraction(self: *Reader) ?u32 {
        var value: u32 = 0;
        var len: usize = 0;
        for (self.rest) |byte| {
            if (!std.ascii.isDigit(byte)) break;
            if (len < constants.fraction_digits_kept) value = value * constants.decimal + (byte - '0');
            len += 1;
        }
        if (len == 0) return null;
        self.rest = self.rest[len..];
        for (@min(len, constants.fraction_digits_kept)..constants.fraction_digits_kept) |_| value *= constants.decimal;
        return value;
    }

    /// RFC 3339 §5.6: "Z", or a sign, an hour and a minute.
    fn read_offset(self: *Reader) ?i16 {
        if (self.take('Z') or self.take('z')) return 0;
        const is_negative = self.take('-');
        if (!is_negative and !self.take('+')) return null;
        const hour = self.read_field(constants.field_digits, 0, constants.hour_max) orelse return null;
        if (!self.take(':')) return null;
        const minute = self.read_field(constants.field_digits, 0, constants.minute_max) orelse return null;
        const minutes: i16 = @intCast(hour * constants.minutes_per_hour + minute);
        return if (is_negative) -minutes else minutes;
    }

    fn take(self: *Reader, byte: u8) bool {
        if (self.rest.len == 0 or self.rest[0] != byte) return false;
        self.rest = self.rest[1..];
        return true;
    }

    fn read_field(self: *Reader, comptime digits: usize, min: u16, max: u16) ?u16 {
        if (self.rest.len < digits) return null;
        const text = self.rest[0..digits];
        if (!all_digits(text)) return null;
        var value: u16 = 0;
        for (text) |byte| value = value * constants.decimal + (byte - '0');
        if (value < min or value > max) return null;
        self.rest = self.rest[digits..];
        return value;
    }
};

/// The days of a month (RFC 3339 §5.7, Appendix C).
pub fn days_of(year: u16, month: u16) u16 {
    assert(month >= 1 and month <= constants.month_max);
    const is_leap = year % constants.leap_period == 0 and
        (year % constants.century_period != 0 or year % constants.leap_century_period == 0);
    if (month == constants.february and is_leap) return constants.february_days_leap;
    return constants.month_days[month - 1];
}

const testing = std.testing;

test "each form of a date and a time has its kind" {
    const cases = [_]struct { []const u8, ?Kind }{
        .{ "1979-05-27T07:32:00Z", .offset_date_time },        .{ "1979-05-27t07:32:00z", .offset_date_time },
        .{ "1979-05-27 00:32:00.5-07:00", .offset_date_time }, .{ "1979-05-27T07:32Z", .offset_date_time },
        .{ "1979-05-27T07:32:00", .local_date_time },          .{ "1979-05-27 07:32", .local_date_time },
        .{ "1979-05-27", .local_date },                        .{ "2000-02-29", .local_date },
        .{ "07:32:00", .local_time },                          .{ "00:32:00.999999", .local_time },
        .{ "07:32", .local_time },                             .{ "1900-02-29", null },
        .{ "1979-02-29", null },                               .{ "1979-13-01", null },
        .{ "1979-00-01", null },                               .{ "1979-04-31", null },
        .{ "1979-05-00", null },                               .{ "1979-05-27T", null },
        .{ "1979-05-27T24:00:00Z", null },                     .{ "1979-05-27T07:60:00Z", null },
        .{ "1979-05-27T07:32:61Z", null },                     .{ "1979-05-27T07:32:00.Z", null },
        .{ "1979-05-27T07:32:00+24:00", null },                .{ "1979-05-27T07:32:00+07:60", null },
        .{ "1979-05-27T07:32:00+0700", null },                 .{ "1979-05-27T07:32:00ZZ", null },
        .{ "07:32:00Z", null },                                .{ "7:32:00", null },
        .{ "07:3", null },                                     .{ "1979-5-27", null },
        .{ "1979-05-27_07:32:00", null },
    };
    for (cases) |case| try testing.expectEqual(case[1], kind_of(case[0]));
}

test "the fields of a date and a time" {
    const fields = fields_of("1979-05-27T23:59:60.0123456789-07:30");
    try testing.expectEqual(Date{ .year = 1979, .month = 5, .day = 27 }, fields.date);
    try testing.expectEqual(Time{ .hour = 23, .minute = 59, .second = 60, .nanosecond = 12_345_678 }, fields.time);
    try testing.expectEqual(-450, fields.offset_minutes);
    try testing.expectEqual(500_000_000, fields_of("07:32:00.5").time.nanosecond);
}
