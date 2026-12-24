//! A writer of documents for the tests: the values of a parsed document as TOML again, in one form
//! that is not the form that they were read from. It is written apart from the parser.

const std = @import("std");
const toml = @import("toml.zig");

pub const Error = error{WriteFailed};

const minutes_per_hour = 60;

/// Writes a document: each value of the root on a line of its own, and each table inline.
pub fn write(writer: *std.Io.Writer, root: toml.Table) Error!void {
    var members = root.members();
    while (members.next()) |member| {
        try write_member(writer, member);
        try writer.writeByte('\n');
    }
}

fn write_member(writer: *std.Io.Writer, member: toml.Member) Error!void {
    try write_string(writer, member.key());
    try writer.writeAll(" = ");
    try write_value(writer, member.value());
}

fn write_value(writer: *std.Io.Writer, value: toml.Value) Error!void {
    switch (value) {
        .string => |string| try write_string(writer, string),
        .integer => |integer| try writer.print("{d}", .{integer}),
        .float => |float| try write_float(writer, float),
        .boolean => |boolean| try writer.print("{}", .{boolean}),
        .offset_date_time => |moment| {
            try write_date(writer, moment.date);
            try writer.writeByte('T');
            try write_time(writer, moment.time);
            const minutes = @abs(moment.offset_minutes);
            const sign: u8 = if (moment.offset_minutes < 0) '-' else '+';
            try writer.print("{c}{d:0>2}:{d:0>2}", .{ sign, minutes / minutes_per_hour, minutes % minutes_per_hour });
        },
        .local_date_time => |moment| {
            try write_date(writer, moment.date);
            try writer.writeByte(' ');
            try write_time(writer, moment.time);
        },
        .local_date => |date| try write_date(writer, date),
        .local_time => |time| try write_time(writer, time),
        .array => |array| try write_array(writer, array),
        .table => |table| try write_table(writer, table),
    }
}

fn write_array(writer: *std.Io.Writer, array: toml.Array) Error!void {
    try writer.writeByte('[');
    var elements = array.elements();
    while (elements.next()) |element| {
        try write_value(writer, element);
        try writer.writeAll(",\r\n\t");
    }
    try writer.writeByte(']');
}

fn write_table(writer: *std.Io.Writer, table: toml.Table) Error!void {
    try writer.writeByte('{');
    var members = table.members();
    var is_first = true;
    while (members.next()) |member| : (is_first = false) {
        if (!is_first) try writer.writeByte(',');
        try write_member(writer, member);
    }
    try writer.writeByte('}');
}

/// Each byte below a space, and each quote and backslash, as an escape.
fn write_string(writer: *std.Io.Writer, bytes: []const u8) Error!void {
    try writer.writeByte('"');
    for (bytes) |byte| switch (byte) {
        '"', '\\' => try writer.print("\\{c}", .{byte}),
        0...' ' - 1, std.ascii.control_code.del => try writer.print("\\u{x:0>4}", .{byte}),
        else => try writer.writeByte(byte),
    };
    try writer.writeByte('"');
}

fn write_float(writer: *std.Io.Writer, float: f64) Error!void {
    if (std.math.isNan(float)) return writer.writeAll(if (std.math.signbit(float)) "-nan" else "nan");
    if (std.math.isInf(float)) return writer.writeAll(if (float < 0) "-inf" else "+inf");
    try writer.print("{e}", .{float});
}

fn write_date(writer: *std.Io.Writer, date: toml.Date) Error!void {
    try writer.print("{d:0>4}-{d:0>2}-{d:0>2}", .{ date.year, date.month, date.day });
}

fn write_time(writer: *std.Io.Writer, time: toml.Time) Error!void {
    try writer.print("{d:0>2}:{d:0>2}:{d:0>2}.{d:0>9}", .{ time.hour, time.minute, time.second, time.nanosecond });
}
