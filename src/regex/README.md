# stdx.regex

`stdx.regex` matches regular expressions in time linear in the text, in memory that the program
gives ([decision 86](../../docs/decisions.md)).

## Use

```zig
/// Counts the matches of `pattern` in `haystack`. The program gives the searcher its memory: 8 MiB
/// of it is the default cache, and a smaller cache costs speed, never an answer.
fn count_matches(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, pattern: []const u8, haystack: []const u8) !u64 {
    var storage: [instructions_len]stdx.regex.Instruction = undefined;
    const program = try stdx.regex.compile(pattern, .{}, &storage);
    const cache_words = stdx.regex.constants.cache_words_default;
    const memory = try gpa.alloc(u64, stdx.regex.Searcher.memory_len(program.forward_len, program.slot_count(), cache_words));
    defer gpa.free(memory);
    var searcher: stdx.regex.Searcher = undefined;
    searcher.init(&program, &.{ .features = features }, memory);
    var matches: stdx.regex.Matches = .{ .searcher = &searcher, .haystack = haystack };
    return matches.count();
}
```

```zig
/// The text that the first capture group of `pattern` took in its first match in `haystack`, or
/// null where no match holds the group.
fn first_group(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, pattern: []const u8, haystack: []const u8) !?[]const u8 {
    var storage: [instructions_len]stdx.regex.Instruction = undefined;
    const program = try stdx.regex.compile(pattern, .{}, &storage);
    const cache_words = stdx.regex.constants.cache_words_default;
    const memory = try gpa.alloc(u64, stdx.regex.Searcher.memory_len(program.forward_len, program.slot_count(), cache_words));
    defer gpa.free(memory);
    var searcher: stdx.regex.Searcher = undefined;
    searcher.init(&program, &.{ .features = features }, memory);
    const groups = searcher.captures(haystack, 0) orelse return null;
    const span = groups.get(1) orelse return null;
    return haystack[@intCast(span.start)..@intCast(span.end)];
}
```

```zig
/// Writes into `buffer` why `compile` refuses `pattern`, and where. Gives null for a pattern that
/// compiles.
fn pattern_mistake(pattern: []const u8, buffer: []u8) !?[]const u8 {
    var storage: [instructions_len]stdx.regex.Instruction = undefined;
    var diagnostics: stdx.regex.Diagnostics = .{};
    _ = stdx.regex.compile(pattern, .{ .diagnostics = &diagnostics }, &storage) catch |err| {
        return try std.fmt.bufPrint(buffer, "{t} at byte {d}", .{ err, diagnostics.offset });
    };
    return null;
}
```

- `compile` writes the pattern's program into `storage`. It returns a `stdx.regex.Error` for a
  pattern that it refuses, with one value for each cause.
- `Options.diagnostics` points to a `Diagnostics` that the program owns, where `compile` writes the place of an error.
  For `ab[c`, `pattern_mistake` gives `MissingBracket at byte 2`.
- The program reads `storage`, and the searcher reads `memory`. Keep both while the searcher runs.
- A cache smaller than the default 8 MiB costs speed, and never an answer.

Each example above is an excerpt of [`tools/consumer/main.zig`](../../tools/consumer/main.zig), a program
that `zig build test` builds against this tree and runs.

## Syntax

- The grammar is [RFC 9485](https://www.rfc-editor.org/rfc/rfc9485)'s, with RE2's anchors,
  groups, named groups, lazy quantifiers, flags and named classes, and `\p{...}` with Unicode's
  case folding.
- A match is the leftmost one, and among those the one that a backtracking matcher finds first, as
  in RE2 and in Go's regexp.
- stdx refuses the forms that need a backtracking matcher: a backreference
  (`error.UnsupportedBackreference`) and a lookaround (`error.UnsupportedLookaround`).
- `Options.encoding` reads the text as UTF-8, or as bytes. In bytes, `.`, a class and an escape
  such as `\xE9` each take one byte, UTF-8 or not, and `(?i)` folds ASCII alone.

## Where an error is

`Diagnostics.offset` counts the bytes of the pattern before the part that is wrong. It is never past the
pattern's length.

| Error | What starts at the offset |
| --- | --- |
| `InvalidUtf8` | The first byte that is not part of a whole UTF-8 character |
| `MissingParenthesis` | The innermost `(` that no `)` closes |
| `MissingBracket`, `ClassTooLarge` | The `[` of the class |
| `InvalidClass` | The `[` inside the class |
| `InvalidClassRange` | The first character of the range |
| `MissingOperand`, `NestedQuantifier`, `InvalidQuantifier`, `RepeatTooLarge` | The quantifier |
| `InvalidEscape`, `InvalidScalarValue`, `InvalidProperty` | The `\` of the escape |
| `InvalidGroup`, `UnsupportedLookaround`, `DepthTooLarge`, `GroupsTooMany` | The `(` of the group |
| `InvalidGroupName`, `DuplicateGroupName`, `GroupNameTooLong`, `GroupNamesTooMany` | The name of the group, after the `<` |
| `UnsupportedBackreference` | The `\`, or the `(` of `(?P=name)` |
| `UnmatchedParenthesis`, `UnescapedCharacter` | The character |
| `UnsupportedUnicode` | The character or the escape, also inside a class |
| `WorkTooLarge` | The part where `compile` stopped. The offset is the pattern's length when only the end of the program passes the limit. It is 0 for an alternation of more than 64 literals, and when the limit does not allow the next reading of the pattern |
| `NoSpaceLeft` | The part whose instructions do not fit `storage`, or the first name that does not fit `Options.names`. The offset is the pattern's length when only the end of the program does not fit |

## Limit the work of a compile

A short pattern can take long to compile: `(?:\pL\pL\pL){0}` 250 times is 4,000 bytes. `compile` writes
more than a million instructions for it, and drops almost all of them. A program that takes patterns from
its users gives `compile` a limit:

```zig
/// Compiles a pattern that a user wrote. One that takes more than `compile_work_max` gives
/// `error.WorkTooLarge`.
fn compile_limited(pattern: []const u8, storage: []regex.Instruction, diagnostics: *regex.Diagnostics) !regex.Program {
    return regex.compile(pattern, .{ .reverse = false, .work_max = compile_work_max, .diagnostics = diagnostics }, storage);
}
```

- `regex` is `stdx.regex`. `.reverse = false` leaves out the reverse program, which only a `Searcher` reads.
- `compile_work_max` is 100,000 here. In a forward program, `\pL` takes 6,308 units and `abc` takes 9.
- `Diagnostics.work` is the work of the call, also where it gave an error. A program can charge it to its user.
- The unit: one for each byte of the pattern that `compile` reads, one for each instruction that it writes, and one for
  each range that it goes through to build a class. The comment of `Diagnostics.work` has the whole list.
- An instruction that `{0}` drops counts, and so does each copy that a repeat makes.
- `compile` checks the limit at each instruction and at each item of a class, so it stops soon after the limit.
- The work depends on the pattern, the options and the length of `storage`. It is the same on every CPU and in every build mode.
- The work leaves out the tables that each call prepares. A short pattern takes more time than its work shows.

## Limit the work of a search

A matcher reads a text once, but a pattern of many instructions makes each byte cost more. `Matcher.work`
counts what the searches did, so a program can stop one that costs too much:

```zig
/// Whether `text` holds a match. Reads the work after each piece of `piece_len` bytes but the last,
/// and gives `error.TooMuchWork` where it is past `limit`.
fn is_match(matcher: *regex.Matcher, text: []const u8, limit: u64) !bool {
    const before = matcher.work;
    matcher.start(null, 0);
    var rest = text;
    while (rest.len > piece_len) {
        const step = matcher.search(rest[0..piece_len], .more);
        if (step.status != .needs_input) return step.status == .match;
        if (matcher.work - before > limit) return error.TooMuchWork;
        rest = rest[piece_len..];
    }
    return matcher.search(rest, .last).status == .match;
}
```

- The function `matches` in the same file makes the matcher and gives it its memory. `regex` is `stdx.regex`.
- `piece_len` is 256 bytes. With a smaller piece, a search stops sooner after its limit.
- A thread is one way to match that the matcher still follows.
- The unit: one for each byte taken, one for each thread that a byte is given to, and one for each instruction
  that a thread tries.
- `Matcher.init` is not in the count. It clears `8 * Program.forward_len` bytes. For many short texts, call `init` once
  and `start` for each text.
- The work depends on the program, the options and the text. It is the same on every CPU and in every
  build mode, and however the text is split into pieces.
- The bound: a search of `len` bytes does at most `(len + 1) * (4 * Program.forward_nodes + 1)` units.
- `start` does not reset the count. To get the work of one search, read `Matcher.work` before and after it.
- Under `Captures.groups`, a thread copies the offsets of every group. Each byte then adds
  `2 * Program.group_count / 8` units, rounded down, for each thread and once more. The bound grows by
  `(len + 1) * (Program.forward_nodes + 1)` times that number.
- `Searcher` has no such count. Its faster paths do other work, and most of them never call the matcher.

Both examples are excerpts of [`tools/consumer/regex.zig`](../../tools/consumer/regex.zig).

## What it holds

- `compile`: a `Program` from a pattern, in storage that the program owns. `compile_comptime`
  compiles a pattern of 4,096 instructions at most at compile time.
- `Diagnostics`: where the pattern is wrong and the work of the call, for `Options.diagnostics`.
- `Searcher`: `find`, `is_match`, and `captures`, over a text that one buffer holds. `Matches`
  gives each match in turn, and counts them.
- `Matcher`: the same answers for a text that arrives in pieces. Its memory depends on the
  program alone, and not on the text. `Matcher.work` counts what its searches did.
- `Searcher.memory_len`: the memory that a searcher takes for a program and a cache.

## Limits

| Limit | Value |
| --- | --- |
| A repeat's count, and the product of nested counts | 1,000 |
| The depth of nested groups | 96 |
| Capture groups, the whole match included | 4,096 |
| Named groups | 128, each name 64 bytes at most |
| Instructions of one program | 2^24 |
| Work of one `compile` | `Options.work_max`, with no limit by default |

A pattern past a limit returns an error value. The limits bound what a pattern from a source
that the program does not trust can cost (RFC 9485 §8).

## How it is checked

- `zig build differential-regex -Doracles` gives a million generated patterns and texts to stdx
  and to Go's regexp, and then every pattern and text of RE2's own two test logs to stdx.
- [`spec/lean`](../../spec/lean) holds a Lean model of the matcher, and of several of the
  searcher's faster paths, with a proof for each that it gives the matcher's answer.
  `tools/matcher_model_check.sh` holds the code to the model's answers on programs that a seed
  draws.

## Performance

stdx was tuned on each set that measures it. The chart is the latest release's: the median of 18
jobs on each of GitHub's runners, against Rust's regex crate and Go's regexp. The rows are rebar's
benchmarks outside its curated set and its tests whose engines name Go's regexp or RE2, each under
rebar's own model, pattern and haystack. A green ▲ or a red ▼ after a row's name marks a row 5% or
more faster or slower than at the previous release, where both ran on one CPU model.
[The page of the branch `charts`](https://github.com/c4milo/stdx/blob/charts/benchmarks.md) lists the counts of each panel.

stdx was tuned on these rows ([decision 86](../../docs/decisions.md)), so this chart can favor stdx. The runs
at commit 1df5f9f are the last that came before that work, and the README at commit
[1744e4a](https://github.com/c4milo/stdx/blob/1744e4a/README.md#regular-expressions) draws them.
One change came before those runs, for the answer of one row and on no speed: stdx runs each
benchmark that leaves `unicode` off in bytes, as Rust's crate runs it.

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-rebar-others-aarch64.svg)

<details>
<summary>x86-64: the CPU model that most of the release's jobs drew</summary>

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-rebar-others-x86_64.svg)

</details>

[`docs/benchmarks.md`](../../docs/benchmarks.md#regular-expressions) holds two more charts from the same runs: the
patterns written for this benchmark, and rebar's curated set. stdx was tuned on both too. That
page says how to read each chart and run the benchmark again.
