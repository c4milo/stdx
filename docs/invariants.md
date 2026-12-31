# Invariants

[docs/decisions.md](decisions.md) answers "why is it built this way". This document answers "what
must a change never break". Every entry names the check that proves it.

Each entry has four fields. **Claim** is the invariant. **Mechanism** is what makes it true.
**Check** is what would catch a violation, graded on this scale, strongest first:

1. *type system*: a violation does not compile.
2. *comptime assert*: the property is pinned when the program is built.
3. *runtime assertion*: asserted on every execution, in production, at a contract point that input
   cannot reach (INV-13).
4. *seeded check*: a differential, round-trip or fuzz run over seeds and corpora; a violation
   names the seed and the input that produced it.
5. *lint rule*: a structural or syntactic rule over the tree.
6. *convention*: code review is the only check.

**Violation** is what a breaking change looks like, so review can recognise one.

Each entry names the step of design §8 that lands its check. Step 0's checks exist; every other
check lands with its step.

## Memory and the host

### INV-1: stdx never allocates

- **Claim.** No code under `src/` obtains memory. Every state, window, table and buffer is inside
  a struct the caller placed, or was handed in by the caller for one call.
- **Mechanism.** No module takes, holds or names an `Allocator`, and no source under `src/`
  references `std.heap` or the allocators of `std.testing` (decision 3). Each codec's size is
  `@sizeOf` of its type.
- **Check.** Lint rule `tools/lint/heap.zig`, step 0. A comptime assert pins each decoder's and
  each encoder level's size to its budget in decision 12, in the step that writes it.
- **Violation.** A "temporary" buffer for an oversized header field, or a test that reaches for
  `std.testing.allocator`.

### INV-2: stdx performs no I/O

- **Claim.** No code under `src/` opens, reads, writes or polls anything, starts a thread,
  prints, or makes a syscall. `src/platform/`'s detection reads the auxiliary vector, which is
  memory, and runs CPUID, XGETBV, `mrs` and `msr`, which are instructions (decision 40 as amended
  on 2026-11-26). On aarch64 Linux its `mrs` of MIDR_EL1 is an instruction that the kernel traps
  and emulates, where AT_HWCAP says that the kernel does. `platform.Clock` calls the function that
  the kernel maps into the process. It makes a system call by itself where the machine's counter is
  not for programs (decision 101).
- **Mechanism.** No source names `std.posix`, `std.os`, `std.c`, `std.fs`, `std.net`,
  `std.Thread`, `std.Io`, `std.process`, `std.log` or `std.debug.print` (decision 2), but for
  `getauxval`, which reads memory (decision 21), in `src/platform/` alone (decisions 21 and 40 as
  amended). The codecs import `platform` for the type `CpuFeatures`, and outside `platform` only a
  test calls `CpuFeatures.detect` (INV-14). Three chains under `std.Io` are allowed whole:
  `std.Io.Reader`, `std.Io.Writer` and `std.Io.Limit`. The adapters of decision 56 implement
  them, and they reach the host only through a vtable the caller supplies. One chain under
  `std.log` is allowed whole: `std.log.Level`, a type that reaches no host. The adapter of `log`
  to `std.log` names it in the signature of `std.options.logFn` (decision 91).
- **Check.** Lint rule `tools/lint/io.zig`, step 0. It reads `src/platform/` under a configuration
  of its own, and its tests require every other module's files to refuse `getauxval`, and
  `platform`'s to refuse every other chain on the list, `sysctlbyname` included (steps 20 and 29).
  They allow `std.log.Level`, and refuse each other name of `std.log` (step 49). Lint rule
  `tools/lint/cpu_probe.zig` refuses a call of the detection outside `platform` (INV-14).
- **Violation.** A debug print left in a decoder, a helper that decodes a file, or a codec that
  calls `platform.CpuFeatures.detect()` to read the CPU for each message.

### INV-3: no source reads a clock or randomness

- **Claim.** No code under `src/` reads the time or draws a random number, but for
  `platform.Clock.read`, which the program calls (decision 101). No other module names it.
- **Mechanism.** No source names `std.time`, `std.Random` or `std.crypto.random` (decision 5).
- **Check.** Lint rule `tools/lint/determinism.zig`, step 0. Lint rule `tools/lint/cpu_probe.zig`
  refuses `platform.Clock` outside `src/platform/`, step 66.
- **Violation.** An encoder that gives up on a slow match search after a deadline, or a hash seeded
  at random.

### INV-4: the library keeps no process-wide mutable state

- **Claim.** Two codec instances share nothing, so they run on any threads and compose, one's output
  feeding another's input.
- **Mechanism.** Every table stdx computes once is a comptime `const`. Everything a codec changes is
  in the struct the caller owns (decision 6).
- **Check.** Lint rule `tools/lint/global_state.zig`, step 0: no container-level `var` under
  `src/`.
- **Violation.** A table built lazily on first use into a global.

### INV-5: an output is a pure function of the input and the parameters

- **Claim.** A decoder's output and verdict depend on the input octets alone. An encoder's output
  depends on its input, its level and its flush points alone: not on the host, the CPU features
  the caller passes, the build mode, or how the caller split the input and the output across
  calls.
- **Mechanism.** INV-3 and INV-10; an encoder decides a block's contents from the octets it holds,
  never from how many arrived in the last call (decision 11).
- **Check.** Seeded check (decision 15): the same input under many seeded splits gives the same
  octets; the SHA-256 of every encoder output over the corpora is committed and must match on macOS
  arm64 and Linux x86_64, in Debug and ReleaseSafe. Steps 5 and 9. The `json` module's round trip
  requires the same octets and tokens under `platform.CpuFeatures.none()`, `target()` and `detect()`
  (decision 30, `src/encoding/json/round_trip_test.zig`). An indented text of the `json` module is
  the same bytes under each seeded split of the input and the output (decision 98,
  `src/encoding/json/encoder/encoder_whitespace_test.zig`).
- **Violation.** An encoder that ends a block when its input buffer runs dry, so a caller feeding
  one octet at a time gets different octets.

## The streaming call

### INV-6: every read is inside the input and every write inside the output

- **Claim.** A call reads only `input[0..input.len]` and history it has written, and writes only
  `output[0..output.len]` and its own state.
- **Mechanism.** The checked reader and writer of `codec`, and fast paths entered and continued only
  while their margins hold (decision 16). Zig's bounds checks stay on in ReleaseSafe (decision 17),
  but for the assembly loops of decisions 23 and 29, whose margins and checks of each sequence or
  match bound every access they make (decision 24).
- **Check.** Type system and the compiler's bounds checks for the access itself; seeded check for
  the margins: every fast path writes what the checked path writes, under the fuzzer. Steps 3 and 7.
- **Violation.** A copy that writes 16 octets when only 8 of `output` remain.

### INV-7: the counts stay inside the slices, and the status matches them

- **Claim.** On every return, `consumed <= input.len` and `written <= output.len`. A call that
  returns `needs_input` consumed all of `input`. A call that returns `needs_space` wrote all of
  `output`.
- **Mechanism.** The streaming call's exit (decision 11).
- **Check.** Runtime assertion at every public call's exit, step 3 for the shared helper and each
  codec's step for its call. The `json` decoder's `token` status is checked as `done` is: its
  counts stay inside the slices, and a kind names its token (decision 27, design §8 step 16).
- **Violation.** A decoder that stops at a block boundary with input left and reports
  `needs_input`, so a caller waits for input it already gave.

### INV-8: a call makes progress, or its status says why not

- **Claim.** A call consumes or writes at least one octet, or returns `done`, or returns
  `needs_input` with an empty `input`, or `needs_space` with an empty `output`. The `json`
  decoder's `token` counts as progress: a number the text's end ends may take no octet, and the
  token is what the call did (decision 27).
- **Mechanism.** The status rules of decision 11. It follows from invariant 7: a call that returns
  `needs_input` took all of its input, and one that returns `needs_space` filled all of its output,
  so either made progress unless its slice was empty. Step 3 found this when a test for a separate
  violation turned out to have no case.
- **Check.** Invariant 7's runtime assertion, `codec.check_progress`, at every public call's exit;
  the split driver's bound on calls per octet; seeded check with empty calls in the split
  schedule. Steps 3 and 5. `proof_a_call_makes_progress` proves that invariant 7 implies this one
  (decision 97 as amended).
- **Violation.** A decoder that returns `needs_space` with room left, so a caller loops forever.

### INV-9: every loop over input-derived counts is bounded

- **Claim.** No loop runs a number of times the input chooses without a limit stdx named.
- **Mechanism.** Loops run over slices of fixed length, or stop at a named constant (CLAUDE.md,
  Non-negotiables).
- **Check.** Lint rule `tools/lint/unbounded_loop.zig`, step 0, for the two shapes it can see;
  INV-17's count for the work.
- **Violation.** `while (reader.remaining() > 0)` over gzip's FEXTRA subfields with no limit.

### INV-10: a decoder reads no history octet it has not written

- **Claim.** A back-reference reads only octets this stream wrote since `init`, in this call's
  output or in the window. This is a boundary between messages, not only a format rule: `init`
  clears no window (decision 11), and a caller that keeps decoders in a pool and takes one per
  message, as colibri's h11 does (colibri's decision 91), hands the next message a window that
  still holds the last one's octets. On a server those can be another client's request body. A
  back-reference that reached them would copy one peer's data into another peer's output, and
  would make the output depend on memory the input never wrote.
- **Mechanism.** Each decoder counts the octets it has written since `init`, up to the window's
  size, and compares every distance with that count before it copies:
  - DEFLATE refuses a distance past the start of the output as `Corrupt` (RFC 1951 §3.2.3). Each
    gzip member starts at zero, because each starts with `init`.
  - Zstandard refuses an offset past the start of the frame (RFC 8878 §3.1.1.3, §3.1.1.4). Only
    a dictionary lets an offset reach past the output decoded so far (§5), and stdx takes none
    (decision 13). Repeat offsets are checked the same way: their first values reach 8 octets
    back before any are decoded, and an offset_value of 3 with a literals_length of 0 means
    Repeated_Offset1 minus 1 (§3.1.1.5), which is 0 when Repeated_Offset1 is 1. An offset counts
    octets back from the current position (§3.1.1.4), so an offset of 0 names no decoded octet.
    RFC 8878 does not name the case, so stdx refuses it as `Corrupt`, failing closed
    (decision 15).
  - brotli reads a distance past the octets produced as a reference into the static dictionary
    (RFC 7932 §8), never into the window. A dictionary reference whose copy length is under 4 or
    over 24, or whose transform_id is over 120, is `Corrupt` (§8), and never falls back to the
    window.
  - Every copy path makes the comparison: the checked path, and each fast path of decision 16,
    whose deliberate overrun writes past the match but never reads before the output's start.
    Zstandard's fast path makes it for a sequence the checked path decoded too: the checked path
    compares an offset with Window_Size when it decodes the sequence, and with the reach when the
    match starts. So the fast path compares the offset with the reach when it takes a sequence in
    progress (design §8 step 40).
- **Check.** Runtime assertion in each copy, after the comparison that refuses the input. And a
  seeded check at the codec's step, proposed by the colibri session, with a mutation that removes
  the comparison:
  1. Fill a decoder's window with a marker pattern.
  2. Call `init`.
  3. Decode a stream whose first back-reference reaches past the start of its output. For
     Zstandard, also one whose first sequence has an offset_value of 3 and a literals_length of
     0, an offset of 0. For brotli, also dictionary references with a copy length of 3 and of 25,
     and with a transform_id of 121.
  4. Each call must return a `Corrupt` error, except a valid brotli dictionary reference, which
     must write the dictionary word. The marker must appear in no output octet.

  It runs through the checked path and through every fast path, across a gzip member boundary,
  and across a Zstandard frame boundary. Steps 5, 6, 7, 11 and 12. The fuzzer's frame of step 40
  is a named test: a split that ends a call between a sequence's literals and its match.
  `proof_window_append` proves for `codec.Window` that each octet in its reach is one that `append`
  wrote since `init`, for a ring of 16 octets (decision 97 as amended).
- **Violation.** A distance checked against the window's size instead of the octets written since
  `init`, which lets a stream read the previous message's octets.

### INV-11: `done` follows every check the format carries

- **Claim.** A decoder reports `done` only after the stream's checksum, length and trailer have
  been compared.
- **Mechanism.** The container reads its trailer before it changes status (decision 15).
- **Check.** Runtime assertion at `done`; seeded check with corrupted checksums and sizes.
  Step 6. `proof_trailer` of `zlib` and of `gzip` prove it for each trailer, checksum and length, over
  each split into calls (decision 97 as amended).
- **Violation.** A gzip decoder that reports `done` at the last DEFLATE block and checks CRC32 on
  the next call, which a caller that stops at `done` never makes.

### INV-12: the state is a plain value

- **Claim.** A codec's state holds no pointer, into itself or elsewhere, so the caller may move or
  copy it between calls and continue from the copy.
- **Mechanism.** Positions are indices into arrays inside the struct (decision 11).
- **Check.** Seeded check: at a seeded call, the harness copies the state to another address and
  continues from the copy, and the output must not change. Step 5.
- **Violation.** A slice into the window kept in the state between calls.

### INV-13: no assertion is reachable from input

- **Claim.** Every refusal of input is an error value. No input, however formed, reaches an
  assertion, a bounds check or an overflow check.
- **Mechanism.** Every check an RFC demands comes before the code that relies on it, and returns
  an error (CLAUDE.md, Non-negotiables).
- **Check.** Seeded check: the fuzzer over arbitrary input, in each codec's step. A panic is a
  failure.
- **Violation.** An assertion that a Huffman code is complete, placed before the check that refuses
  an incomplete one.

## Structure

### INV-14: each library module imports only what design §3 gives it, and no package

- **Claim.** The wrappers build on `deflate` and never the reverse, the codecs do not reach one
  another, no codec reaches `json`, and no library module receives pepegrillo, an oracle or a
  corpus. A module reaches `platform` only for the type `CpuFeatures`, and outside `platform` only
  a test under `src/` calls `CpuFeatures.detect` (decisions 21 and 40 as amended on
  2026-11-24).
- **Mechanism.** A module can import only what `build/modules.zig` gives it. `platform` imports
  nothing, so a module that imports it reaches no other module through it. The graph gives the
  codecs `platform`, and with it the detection, so a lint rule refuses the call. `zig build verify`
  makes modules of its own over the files that `build/proofs.zig` lists, and gives each one sapo
  (decision 97 as amended). None is a library module: `build/modules.zig` gives the library's modules
  no package.
- **Check.** Lint rule `tools/lint/module_graph.zig` pins the graph; `zig build graph-check`
  compiles fixtures that import a wrapper, another codec, `json`, `base64`, `regex`, `utf8`,
  `unicode`, a package and the oracle bindings from inside `src/compress/deflate/`, and requires each
  compile to fail, beside controls that import `codec` and `platform` and must compile. A module
  with no fixture fails the check: until step 22 part 22k, `base64` and `regex` had none, and a
  compile of a file that is not there passed as a refusal. Lint rule `tools/lint/cpu_probe.zig`
  refuses `platform.CpuFeatures.detect` under `src/` outside `platform`, as
  written or through a file-level alias, and any call of a function named `detect`, with the test
  files and the `test` blocks left out. Steps 0, 2, 20 and 22.
- **Violation.** `deflate.addImport("checksum", checksum)` to share a helper, or a codec's `init`
  that calls `platform.CpuFeatures.detect()` in place of the features its caller passed.

### INV-15: no source names a consumer

- **Claim.** No `.zig` file in the tree spells the name of a project that consumes stdx.
- **Mechanism.** Decision 1.
- **Check.** Lint rule `tools/lint/denied_words.zig`, step 0.
- **Violation.** A comment explaining that a limit exists because a consumer's server needs it.

### INV-16: every check an RFC demands cites the RFC and the section

- **Claim.** Every `return error.X` under `src/` that refuses input carries `RFC <number> §<section>`
  on its statement or in the comment directly above.
- **Mechanism.** CLAUDE.md, Non-negotiables.
- **Check.** Lint rule `tools/lint/rfc_citation.zig`, step 0. It sees the citation, not whether the
  section says what the check does; review does that.
- **Violation.** A new refusal with a comment that names the RFC and no section.

### INV-17: work per call is linear in the octets consumed and written

- **Claim.** A call does at most a constant amount of work per octet consumed and per octet written,
  plus a constant per call. No stream, valid or not, makes a decoder spend more.
- **Mechanism.** Tables are built once per block, into only the entries the code uses, and a block
  costs input octets (decisions 12 and 14).
- **Check.** Seeded check: a test build counts table entries written and symbols decoded per octet
  consumed on the worst-case generators of decision 15, and `zig build test` bounds the count.
  Steps 5, 11 and 12.
- **Violation.** A brotli decoder that rebuilds a prefix-code table on every block switch.

### INV-18: a regular expression search does work linear in its text

- **Claim.** A search does at most a constant times the program's instructions of work for each
  octet of its text, whatever the pattern and the text. No search fails or grows its memory.
- **Mechanism.** The matcher holds each instruction once in a list, so one octet costs at most the
  program's instructions (decision 86). A lazy DFA reads its table once an octet, or builds one
  state as the matcher builds a position. A cache that fills again within
  `dfa_octets_per_state_min` octets a state gives up, and the search runs on the matcher.
  `repeat_max` and the caller's storage bound the program.
- **Check.** Seeded check: `Matcher.work` counts each byte, each thread that a byte is given to and
  each instruction that a thread tries. `zig build test` bounds the count, for each byte and
  for the text's end, at four times the program's nodes plus one unit, and under
  `Captures.groups` adds the copies of the slots. It does so on the patterns that make a backtracking
  matcher exponential, and on generated patterns, where the count must also be the same however
  the text is split. The cache's and the searcher's tests
  hold the rule that gives up. The DFA's own work is not counted. Step 22.
- **Violation.** A matcher that follows a loop over the empty string again and again at one
  position, or a searcher that tries the next start one octet later after a failed match.

### INV-19: every way to a regular expression's answer gives the matcher's answer

- **Claim.** `Searcher`'s lazy DFAs, with a cache of any size and through any number of clears,
  and `Matcher` over a text in any pieces, give the match and the groups that `Matcher` gives
  over the text whole.
- **Mechanism.** A DFA state is the matcher's list at one position, built by the same rules. The
  reverse program takes each match read backward, so the least start of a match that ends where
  the forward program ended is the start the matcher found (decision 86).
- **Check.** Seeded check: the tables of each form of the syntax under seeded splits; `Searcher`
  against `Matcher` from every offset under three cache sizes, for the tables and for generated
  patterns; and the fuzzer over both. Step 22.
- **Violation.** A DFA that lets a match start before a continuation octet where the matcher
  does not, or a cache that keeps a start state across a clear.

### INV-20: the octet ranges of a class hold the UTF-8 of its scalar values, and nothing else

- **Claim.** For a range of scalar values, the sequences of octet ranges that `regex` compiles it
  to take the UTF-8 of each scalar value of the range, of no surrogate, and no other octets.
- **Mechanism.** `utf8_ranges.Splitter` cuts a range at the surrogates, at each encoded length,
  and where a continuation octet is not whole (decision 86).
- **Check.** A theorem in Lean, `Stdx.Regex.Utf8.sequences_iff`, of the splitter's definitions,
  for every range. Seeded check: a Zig test replays the 630 ranges of `utf8_split_vectors.txt`,
  which the definitions give, against `utf8_ranges.Splitter`, and two tests count the scalar
  values of each sequence for the same ranges and for 4,096 seeded ones. Step 22.
- **Violation.** A splitter that keeps `ED A0 80`, a surrogate, in the range U+D000 to U+E000.

### INV-21: a regular expression's match is the one RE2 finds first

- **Claim.** For a pattern stdx takes and a text of UTF-8, the match and its groups are RE2's
  leftmost-first ones, but where RE2's match starts or ends between the octets of one scalar
  value.
- **Mechanism.** The program is Thompson's automaton with each split's preferred branch first,
  and the matcher keeps its threads in the order a backtracking matcher tries them (decision 86).
  No match starts before a continuation octet.
- **Check.** Seeded check: `zig build differential-regex -Doracles` compares stdx with Go's
  regexp over a million generated patterns and texts, and with the groups RE2 recorded for every
  case of its two test logs. A difference passes only by an entry of
  `tools/oracle/verdicts_regex.zig`, and each log's count of equal answers is pinned. Step 22.
- **Violation.** A matcher that keeps a thread after the match of a thread it prefers, so `a|ab`
  gives `ab`.

### INV-22: no value changes the shape of its log record

- **Claim.** A record of logfmt or JSON that `log` writes holds one line feed, its last byte,
  whatever bytes its values hold. A record of `.text` ends with a line feed, and each of its lines
  after the first starts with two spaces and no third (decision 94 as amended on 2026-12-07). So
  no value starts a line that reads as a record. No C0 or C1 control character and no DEL goes out
  raw, but the line feeds of `.text`'s lines. A reader of decision 94's grammar reads each value
  back as its bytes, or, for a cut value, as its first bytes and the cut mark. Each byte outside a
  UTF-8 character reads back as U+FFFD.
- **Mechanism.** Each name is comptime, and a name outside the grammar does not compile. Each
  string goes out bare when each of its characters is a `bare-char`, and quoted otherwise. A
  `bare-char` is no control character and no U+FFFD. Inside the quotes, each control character
  goes out as an escape, and each byte outside a UTF-8 character as the escape of U+FFFD
  (decision 94). A message that holds a control character does not compile. A message of the
  adapter to `std.log`, which the program knows at run time alone, goes out as a string value:
  escaped and cut. In `.text` it takes the escapes of a line of a block. In `.text`, a list
  and a string with a line feed go out as a block after the first line. Each line of a block
  starts with a line feed and two spaces, then a name or the mark, and a value's line feed ends a
  line of its block.
- **Check.** Seeded check: an independent reader of the grammar, written from its ABNF and not
  from the writer, reads back the records that the tests and the fuzzer write from values of any
  bytes (`src/log/logfmt_parser_test.zig`, `src/log/log_fuzz_test.zig`). The fuzzer's text
  records equal those of an oracle written from decision 94's rules, and each of their lines
  after the first starts with two spaces and no third (`src/log/log_fuzz_text_test.zig`). Type
  system: the fixtures of `zig build log-refusals-check` hold a refused name and a refused message
  to a compile error. Steps 43, 44 and 47.
- **Violation.** A writer that lets a line feed or ESC through inside the quotes, so a peer's
  value starts a record of its own or sends a terminal a control sequence.

### INV-23: each request that `trace` writes is one that a collector can read

- **Claim.** The body that `Batch.finish` gives is a valid `ExportTraceServiceRequest` of OTLP, and
  each `string` in it is UTF-8, whatever bytes the attributes, the names and the messages hold. The
  request holds each span whole or not at all. Each sampled span reaches a batch once, in the order
  of the ends, or `Tracer.dropped_spans` counts it.
- **Mechanism.** The drain makes each string UTF-8 before it writes it. A span that does not fit
  leaves the batch as it was. The producer stores its index with release order after the bytes of a
  record, and the consumer loads it with acquire order (decision 100).
- **Check.** Seeded check: a reader written apart from the encoder reads the requests of the tests
  and of the fuzzer (`src/trace/otlp_reader_test.zig`, `src/trace/trace_fuzz_test.zig`), and
  `zig build trace-ring-check` holds the order and the counts across threads. Step 65.
- **Violation.** A string cut in the middle of a character, which makes a collector refuse the other
  spans of the request.

### INV-24: what `toml` says of a document comes from the document alone

- **Claim.** `Parser.parse` gives the same verdict, the same place of a refusal and the same values for
  a document, whatever the seed, the CPU's features and the bytes that the memory held before. `get`
  finds each member that `members` gives. A document of `len` bytes that breaks no rule of TOML 1.1.0
  fits in `Storage(len)`.
- **Mechanism.** The seed enters the hash alone, and a search compares the bytes of the keys after it.
  Each short path gives null for a text that it does not take, and the long path decides
  (decision 105). A node takes 2 bytes of a document at least, and no text is longer without its
  escapes.
- **Check.** Seeded check: the fuzzer and 22,000 drawn documents parse each document twice, with other
  seeds, features and old bytes, and then parse what a writer of the tests made from the values
  (`src/encoding/toml/toml_properties_test.zig`). `zig build toml-suite -Doracles` holds the verdicts
  and the values to toml-test. Step 70.
- **Violation.** A member of an open table whose hash the parser does not keep, so a second definition
  of its key passes in some documents and not in others.

### INV-25: what `xml` says of a document comes from the document alone

- **Claim.** `Parser.next` gives the same events, the same refusal and the same places for a document, whatever
  the CPU's features and the bytes that the memory held before. The pieces that the document came in change only
  where a text is cut, and whether a limit of `Limits` applies. A whole document of XML 1.0 in UTF-8 needs less
  memory. The entities and the defaults of a document add at most `Options.entity_bytes_max` bytes to its events.
- **Mechanism.** The parser reads a token whole or starts it again, so no other event depends on where a piece ends
  (decision 109). A document that the parser copies has the same limit for a token, however its pieces are cut.
  Each expansion of an entity and each default attribute passes `count_expansion`.
- **Check.** Seeded check: `src/encoding/xml/properties_test.zig` reads the documents of the fuzzer, and 1,000 drawn
  ones, with other features, old bytes and pieces. When the parser takes a document, the test writes it again from
  its events, and reads that. It leaves out a document whose events cannot be written. The tests of
  `src/encoding/xml/parser/` read each short document cut at each byte. `zig build xml-suite -Doracles` holds the verdicts to the W3C's suite. Step 81.
- **Violation.** A character of UTF-16 that two pieces cut, and whose first half the parser drops.

### INV-26: a value of `xml` does not depend on how its document arrives

- **Claim.** With the same storage and limits, `ValueDecoder.decode` gives the same value for a document whole and in
  pieces. A refusal is the same too, with the same field and place. The pieces change only whether a limit of `Limits` applies,
  as in INV-25, and which part of a long text gives the place of `NoSpaceLeft`. The value points only into the storage
  and to default values.
- **Mechanism.** The decoder copies each text into its storage, and can stop after each event (decision 110).
- **Check.** Seeded check: `src/encoding/xml/value/value_fuzz_test.zig` reads the documents of the fuzzer, and 2,000
  drawn ones, whole and in pieces, into storage with other old bytes. `value_decoder_test.zig` cuts each document that
  must give a value into pieces of each length. It also gives the whole document storage of each length up to 4 KiB, at
  eight alignments. Step 82.
- **Violation.** A string that is a slice of an event, which the next piece overwrites.

### INV-27: the parser reads back what `xml`'s encoder writes

- **Claim.** `Encoder` either refuses a token with an error, or the parser reads the finished document back as the same
  tokens. This holds for a parser with the same option `namespaces`, that takes a document type and has enough
  memory. The parser can cut a text in other places, and gives no event for an empty text. The bytes of the document
  do not depend on how much space each call of `encode` had. After an error, each later call gives the same error.
- **Mechanism.** The encoder checks the bytes of a token before it writes one of them, by the parser's own tables of characters
  and rules of namespaces. It checks the prefixes of a tag at the token after the tag, since a declaration can follow
  its use. It writes a reference for each character that the parser would change (decision 111).
- **Check.** Fuzz property and seeded check: `src/encoding/xml/encoder/encoder_fuzz_test.zig` draws tokens, writes them
  whole and in pieces, and compares what the parser gives. Step 83.
- **Violation.** A carriage return that stands in the document as itself, which the parser reads as a line feed.

### INV-28: a `compile` stops at the work that its caller allows

- **Claim.** `regex.compile` counts its work as it does it, and gives `error.WorkTooLarge` past
  `Options.work_max`. It does one step past the limit at most. The longest step adds one item to a
  class under `(?i)`.
- **Mechanism.** `Builder.charge` adds to the count and compares it with the limit. `Builder.emit`
  calls it for each instruction, and `Builder.copy` for a block before it copies the block. The loops
  that write no instruction call it too: the items of a class, the ranges of its UTF-8, and each sort
  (decision 86).
- **Check.** Seeded check: each of 300 generated patterns compiles at a limit of its own work, to the
  same program. It stops at three smaller limits, one of them its work less one.
  `compile_work_test.zig` also stops a pattern that writes
  much and keeps little, and a class of many items under `(?i)`. Step 86.
- **Violation.** A loop over ranges or bytes that no unit counts, or a pass that starts its count
  again.
