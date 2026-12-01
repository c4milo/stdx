//! A positive control for tools/graph_check.zig. `fuzz_input` IS in `deflate`'s import set, for
//! the seeds of its fuzz properties (decision 90), so this MUST compile. A check that only
//! required failures would pass on a mistyped path or a broken invocation; this is what makes the
//! failures mean what they say.
comptime {
    _ = @import("fuzz_input").slice("");
}
