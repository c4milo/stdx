//! The logfmt records of `src/log/testdata/`, which Charm's `log` v2.0.1 wrote, against the records
//! that stdx writes for the same calls (decision 94, **The checks**). `charm_cases_test.zig` holds
//! the calls and the differences that decision 94 keeps.

const constants = @import("constants.zig");
const Logger = @import("logger.zig").Logger;
const charm = @import("charm_cases_test.zig");
const testdata = @import("testdata_test.zig");

const Plain = Logger(.{ .level = .debug });

fn expect_case(comptime case: charm.Case, fields: anytype, context: anytype) !void {
    var output: [constants.record_len_max]u8 = undefined;
    const ours = try charm.format_case(Plain, case, fields, context, &output);
    var charm_buffer: [constants.record_len_max]u8 = undefined;
    _ = try charm.expect_case(.logfmt, case, ours, &charm_buffer);
}

test "each logfmt record of Charm's that stdx writes is Charm's bytes, or a kept difference" {
    inline for (charm.cases) |case| try expect_case(case[0], case[1], case[2]);
}

test "each recorded case is written or listed with its reason, and logfmt has no colors" {
    try charm.expect_listed(.logfmt);
}

test "each recorded value is Charm's bytes in logfmt, or a kept difference" {
    try charm.expect_values(Plain, .logfmt, testdata.logfmt_column);
}

test "a value longer than value_len_max is cut, where Charm writes it whole" {
    try charm.expect_cut(Plain, .logfmt, .{
        .charm = "s=" ++ "a" ** charm.long_len,
        .stdx = "s=" ++ "a" ** charm.cut_value_len_max ++ "...",
    });
}
