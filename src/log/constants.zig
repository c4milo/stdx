//! The limits of the `log` module (decision 91), and the numbers of RFC 3339's calendar.

const std = @import("std");

/// The bytes of a logger's prefix (decision 91, **The limits**).
pub const prefix_len_max = 32;

/// The bytes of the fields that `init_with` encodes once, which each record copies (decision 91).
pub const context_len_max = 512;

/// The bytes of the adapter's record on its stack, and the least storage of a ring (decision 91).
pub const record_len_max = 4096;

/// The alignment of each record in a ring, and of a ring's storage: that of the widest value that a
/// capture copies, a pointer or an integer of 64 bits (design §8 step 48).
pub const record_align = 8;

comptime {
    std.debug.assert(@alignOf(u64) <= record_align);
    std.debug.assert(@alignOf(usize) <= record_align);
}

/// The default of `Options.value_len_max`: the bytes of a string value that a record keeps.
pub const value_len_max_default = 1024;

/// The bytes a cut value ends with (decision 91, **Values from the network**).
pub const cut_mark = "...";

/// The least `Options.value_len_max`: a cut keeps one byte or more of a value.
pub const value_len_min = 1;

/// The mark that `.redact` writes in place of a value. `.keyed_hash` writes it too, with no key or
/// when HMAC fails (decision 92, **The masks**).
pub const redact_mark = "[redacted]";

/// The bytes of the key of `.keyed_hash`: SHA-256's output, the least length that RFC 2104 §3
/// recommends (decision 92, **The key**).
pub const keyed_hash_key_len = 32;

/// The bytes of HMAC-SHA-256's tag that a token keeps: half the hash's output, which RFC 2104 §5
/// allows. The token writes them as twice as many hex digits (decision 92, **The masks**).
pub const keyed_hash_tag_len = 16;

/// The hex digits of one byte, in a `Hex` value and in each byte of a `\u` escape.
pub const hex_digits_per_byte = 2;

/// U+FFFD, the character that a `\u` escape writes for each byte outside a UTF-8 character
/// (decision 94, **logfmt**).
pub const replacement_character: u21 = 0xfffd;

/// DEL, the one control character among the visible ASCII (ECMA-48 §5.2).
pub const del: u8 = 0x7f;

/// The C1 control characters, U+0080 to U+009F (ECMA-48 §5.3).
pub const c1_min: u21 = 0x80;
pub const c1_max: u21 = 0x9f;

/// The most bits of an integer value: those of `u64` and `i64`, which a JSON number of the `json`
/// module holds too (decision 91, **Field values**).
pub const integer_bits_max = 64;

/// The branches that the compiler may take to check and quote a comptime message: a base, and a
/// count for each byte of the message.
pub const message_quota_base = 10_000;
pub const message_quota_per_byte = 100;

/// The branches that the compiler may take to find the ranges of a general category, which
/// `.text` reads to test whether a character is printable.
pub const category_quota = 10_000;

/// The bytes of a `date-time` of RFC 3339 §5.6 as `log` writes it: `YYYY-MM-DDTHH:MM:SS.mmmZ`.
pub const time_text_len = 24;

/// The bytes of a `date-time` of RFC 3339 §5.6 with a `time-numoffset` in place of "Z":
/// `YYYY-MM-DDTHH:MM:SS.mmm+HH:MM`. It is the longest time that `.text` writes.
pub const time_offset_text_len = 29;

/// The bytes of the time of `.date_clock`, `YYYY/MM/DD HH:MM:SS`, and of `.clock`, `HH:MM:SS`
/// (decision 93, **The time layout**).
pub const date_clock_text_len = 19;
pub const clock_text_len = 8;

/// The largest `Options.utc_offset_minutes`, and the negative of the least: 23:59, the largest
/// offset that the `time-numoffset` of RFC 3339 §5.6 writes (decision 93, **The time layout**).
pub const utc_offset_minutes_max = 1439;

/// The milliseconds of a second, the seconds of a minute, the minutes of an hour and the hours of
/// a day. Unix time counts no leap second, so each day holds the same milliseconds.
pub const milliseconds_per_second = 1000;
pub const seconds_per_minute = 60;
pub const minutes_per_hour = 60;
pub const hours_per_day = 24;
pub const milliseconds_per_minute = milliseconds_per_second * seconds_per_minute;
pub const milliseconds_per_day = milliseconds_per_minute * minutes_per_hour * hours_per_day;

/// The first and the last millisecond that a `date-time` of four year digits holds:
/// 0000-01-01T00:00:00.000Z and 9999-12-31T23:59:59.999Z (RFC 3339 §5.6, `date-fullyear`).
pub const unix_milliseconds_min: i64 = -62_167_219_200_000;
pub const unix_milliseconds_max: i64 = 253_402_300_799_999;

/// The days from 0000-03-01 to 1970-01-01. A count of days from March 1 puts each leap day at the
/// end of its year (RFC 3339 Appendix C).
pub const days_from_march_0000 = 719_468;

/// The days and the years of one cycle of the Gregorian calendar: 400 years, of which 97 are leap
/// years (RFC 3339 Appendix C).
pub const days_per_era = 146_097;
pub const years_per_era = 400;

/// The days of a common year, of four years, and of a century whose first year is not a leap year.
pub const days_per_year = 365;
pub const days_per_four_years = 1461;
pub const days_per_century = 36_524;

/// The days of the five months from March to July, 31 + 30 + 31 + 30 + 31: the months of a year
/// from March repeat this length every five months, but for February at the end.
pub const days_per_five_months = 153;
pub const months_per_five_months = 5;

/// The months from March to December, which a year from March counts before January.
pub const months_march_to_december = 10;

/// The number of March, the first month of a year counted from March 1.
pub const march = 3;

/// The days that the count of five-month spans adds before it divides: with it, day 0 of a span
/// falls in its first month and day 152 in its last.
pub const five_month_offset = 2;

/// Every fourth year is a leap year, but a year that 100 divides is one only when 400 divides it
/// too (RFC 3339 Appendix C).
pub const leap_year_period = 4;
pub const century_years = 100;

/// The base of the digits a `date-time` writes.
pub const decimal_base = 10;

/// The months of a year.
pub const months_per_year = 12;

/// The digits of each part of a `date-time`.
pub const year_digits = 4;
pub const two_digits = 2;
pub const millisecond_digits = 3;

comptime {
    std.debug.assert(days_per_era == years_per_era * days_per_year + years_per_era / 4 - years_per_era / 100 + 1);
    std.debug.assert(days_per_four_years == 4 * days_per_year + 1);
    std.debug.assert(days_per_century == 100 * days_per_year + 24);
    std.debug.assert(days_per_five_months == 31 + 30 + 31 + 30 + 31);
    std.debug.assert(milliseconds_per_day == 86_400_000);
    std.debug.assert(time_text_len == "0000-01-01T00:00:00.000Z".len);
    std.debug.assert(time_offset_text_len == "0000-01-01T00:00:00.000+23:59".len);
    std.debug.assert(date_clock_text_len == "0000/01/01 00:00:00".len);
    std.debug.assert(clock_text_len == "00:00:00".len);
    std.debug.assert(utc_offset_minutes_max == 23 * minutes_per_hour + 59);
    std.debug.assert(value_len_max_default <= record_len_max);
    std.debug.assert(cut_mark.len < value_len_max_default);
    // RFC 2104 §5: a tag of at least half the hash's output, and of at least 80 bits.
    std.debug.assert(keyed_hash_tag_len * 2 == keyed_hash_key_len);
    std.debug.assert(keyed_hash_tag_len * 8 >= 80);
}
