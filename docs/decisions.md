# Design decisions

Every entry here is a trade made on purpose: what it costs, and what it buys. Changing one means
re-arguing the trade, not editing the code. The README states what stdx does; this file states why.

Entries marked **owner** wait on a ruling and are not settled. Everything else is settled and is
re-argued, not edited. Entries 1 to 10 record the rules the owner set in the brief that started
stdx on 2026-09-25. Entries 11 to 18 were proposed the same day, as the decision records the
brief asked for before any codec code, and the owner ruled on each after reviewing it. Entries 19
and 20 came out of that review, entry 21 out of design §8 step 2, entries 22 to 25 out of step 11,
entry 26 out of the owner's review of CI, entry 27 out of the owner's request for JSON, entry 28
out of the owner's request that its state machines be proved, entry 29 out of [issue
13](https://github.com/c4milo/stdx/issues/13)'s DEFLATE decoder, entry 30 out of the JSON
baselines' numbers, entry 31 out of design §8 step 17's profile, entry 32 out of step 12's brotli
decoder, entry 33 out of the owner's ruling on what step 17's profile left, entry 34 out of the
losing files of [issue 13](https://github.com/c4milo/stdx/issues/13), entry 35 out of decision
17's json measurement, entry 36 out of design §8 step 9's comparison with libdeflate's output,
entry 37 out of design §8 step 18's non-ASCII rows, entry 38 out of the question entry 37 left,
how fast the check runs alone, entry 39 out of the owner's ruling on the gap entry 38 measured on
x86-64, entry 40 out of [issue 15](https://github.com/c4milo/stdx/issues/15)'s request for a
probe of the CPU, entry 41 out of the owner's ruling once the benchmarks carried a `memset` of
their own, entry 42 out of design §8 step 9's look at E.coli's parse beside libdeflate's, entry
44 out of the blocks that look counted, and entry 45 out of a probe of how the benchmarks time a
small file. Entry 86 came out of the owner's request for a regular expression engine, and its
last part lists what still waits on a ruling.

## Scope and shape

1. **stdx is a library of compression codecs, and it stands alone.** Ruled by the owner on
   2026-09-25. It holds DEFLATE with its zlib and gzip containers, Zstandard and brotli, each with
   an encoder and a decoder. colibri's decision 90 moved the DEFLATE decoder here from colibri, so
   that another project can take a codec without taking an HTTP library.
   - stdx never depends on colibri and never names a consumer in its source.
     `tools/lint/denied_words.zig` refuses the names in every `.zig` file (invariant 15).
   - colibri is the first consumer: its h11 decodes the `gzip` and `deflate` transfer codings of
     RFC 9112 §7.2 with stdx. Other projects want the encoders and decoders for the HTTP content
     codings of RFC 9110 §8.4: `gzip`, `deflate`, `br` and `zstd`.
   - Entry 27 amends this item: stdx also holds a JSON encoder and decoder, the `json` module.

   The alternatives refused, in colibri's decision 90: the decoder inside colibri, which makes
   every other project take HTTP to get a codec; and stdx holding colibri's `core` as well, which
   would have made stdx carry limits that belong to HTTP.

2. **No I/O.** Ruled by the owner on 2026-09-25. A codec reads octets the caller already has and
   writes into storage the caller owns. It opens no file or socket, starts no thread, and makes no
   syscall. Cost: a caller that has a file or a socket writes the loop that feeds the codec. Gain:
   the codec runs under any I/O model the caller has (blocking, `io_uring`, an event loop, a
   kernel bypass), and a test drives it with nothing but slices. `tools/lint/io.zig` refuses the
   syscall, filesystem, network, thread, process and logging surfaces of `std` under `src/`
   (invariant 2). Entry 40 names the one exception: `platform`, whose probe a program calls once
   when it starts, may read macOS's `sysctlbyname`, and no other module may import it.

   The alternative refused: the `std.Io.Reader` and `std.Io.Writer` interfaces of Zig 0.16, which
   `std.compress.flate` takes. They put a vtable call on every refill and a blocking model in the
   API, and colibri's survey found that `std.compress.flate` cannot resume when its input runs out.

3. **No heap.** Ruled by the owner on 2026-09-25, as colibri's decision 35 ruled it for colibri.
   There is no `Allocator` anywhere in `src/`: no parameter, no field, no `std.heap`, and no test
   that allocates. The caller owns every state, window, table and hash chain, and places each one
   where it chooses: static storage, its own arena, or memory it mapped. Each size is a comptime
   constant the codec exports, per codec and per encoder level (decision 12).

   Cost: a stream that asks for more than the size the caller chose is refused, never
   accommodated, and a decoder of a format whose window the stream chooses (brotli, Zstandard)
   holds the largest window it accepts. Gain: nothing to allocate, fail or leak; no
   `error.OutOfMemory` in any signature; and `@sizeOf` accounts for all of a codec's memory.

   The alternatives refused: an allocating constructor, which puts `error.OutOfMemory` into the
   API and makes stdx decide where memory lives; and allocation through callbacks the caller
   supplies (zlib's `zalloc`, libzstd's `customMem`), which keeps a failure path in every call
   that no format requires.

4. **Streaming, and able to resume.** Ruled by the owner on 2026-09-25. Every call takes whatever
   input the caller has and writes what fits. It ends by saying whether it needs more input, needs
   more room, or is done, and the next call resumes where it stopped. Work per call is bounded by
   the octets it consumed and wrote. A whole-buffer helper is built on the streaming call, never
   the reverse. Decision 11 proposes the call.

   The alternative refused: a whole-buffer core with a streaming wrapper, the shape of libdeflate,
   tinf and puff. It needs the whole coded body in memory at once, which a caller receiving a
   body in pieces cannot give. colibri's survey found that Zig's `std.compress.flate` cannot
   resume when its input runs out and never compares the checksums it reads, so a caller would
   hold the whole body and check the checksums itself.

5. **Deterministic.** Ruled by the owner on 2026-09-25. No clock, no PRNG, and no pointer value in
   any output. An encoder's output is a pure function of its input and its parameters, byte-identical
   across hosts and build modes. A decoder's output and verdict are a pure function of its input.
   Decision 11 adds that the way a caller splits the input and the output across calls is not a
   parameter: it changes no octet of the output (invariant 5).

   Cost: an encoder cannot adapt to elapsed time, and a heuristic that would read a pointer's
   alignment reads an offset instead. Gain: a failure found on one seed reproduces on every host,
   and a cache or a content hash over encoded output stays valid across hosts and releases of the
   same version.

6. **One module per codec, plus a checksum module, each exported by name.** Ruled by the owner on
   2026-09-25, as colibri's decision 86 exports colibri's modules. `build/modules.zig` creates
   `checksum`, `deflate`, `zlib`, `gzip`, `zstd` and `brotli` with `b.addModule`, so a dependent
   reaches one with `dependency.module("gzip")` and compiles no other codec. The library keeps no
   process-wide mutable state (invariant 4), so a dependent runs codecs on its own threads.
   Decision 11 proposes a seventh module, `codec`, for what the six share.

   The alternative refused: a dependent that imports stdx's source files by path. It would bypass
   the module graph that keeps each codec from reaching another (invariant 14).

   Entry 27 adds an eighth module, `json`, exported the same way, and entry 40 a ninth,
   `platform`, which no other module imports.

   Amended by the owner on 2026-11-22: stdx is no longer compression codecs alone, so its modules
   are grouped by category, as `std` groups its own. A module `stdx` names each under its category:
   `stdx.compress` holds `deflate`, `zlib`, `gzip`, `zstd` and `brotli`, `stdx.hash` is `checksum`,
   and `stdx.unicode` is `unicode`, which names `utf8` as `unicode.utf8` beside Unicode's tables
   (entry 86 as amended the same day), beside `stdx.json`, `stdx.base64`, `stdx.regex`,
   `stdx.platform` and `stdx.codec`. A program imports `stdx` alone and links every variant object,
   some 10 KB each since decision 21's amendment of the same day. Each module stays a module of its
   own, so the graph of design §3 still holds each codec to its imports, and each is still exported
   by name, so a dependent that imports one keeps working.
   - Those names are aliases for the move, ruled the same day: a new dependent imports `stdx`
     alone, and a later release removes the aliases once colibri, connect-zig, cocuyo and stompy
     import `stdx`. `src/` moves to the categories too: `src/compress/gzip/` and the like.
   - The alternative refused: a module for each category, as `@import("compress")`. It saves a
     program the objects of the other categories, which the same amendment made small, and asks
     a program for one import for each category.

   Amended by the owner on 2026-11-25: JSON and base 64 move under a category of their own,
   `stdx.encoding`, which will hold more encodings beside them, as Go's `encoding` does. The
   folders follow the categories (https://github.com/c4milo/stdx/issues/41):
   `src/compress/<codec>/`, `src/encoding/json/`, `src/encoding/base64/`, `src/hash/` and
   `src/unicode/utf8/`. The module `checksum` is `hash` now, as `stdx.hash` names it.
   - Every module keeps its own name as an export, `checksum` too, so a dependent that imports
     one keeps working. `stdx.json` and `stdx.base64` are gone from the module `stdx`, which no
     dependent imports yet.
   - The `relative-import` rule reads each category's folder as a folder of modules, so a gzip
     file that reaches into `deflate` by path is still a finding.
   - The alternative refused: `stdx.json` and `stdx.base64` at the top, as `std.json` and
     `std.base64` are. It matches `std`, and leaves a growing list of encodings at the top.

   Amended again by the owner the same day: the old names retire. The package exports `stdx` alone,
   and `build/modules.zig` asserts that it is the one export, so `dependency.module("gzip")` stops a
   dependent's build. Each module stays a module of its own inside the build, so the graph of
   design §3 still holds each codec to its imports. A dependent keeps working at the commit it pins,
   and moves to `stdx` in the commit that bumps its pin.
   - The alternative refused: keep the names until every dependent imports `stdx`, as the first
     amendment planned. A pin already holds a dependent to its commit, so the names protect no
     build, and while they stay, a new dependent can still import past `stdx`.

   Amended by the owner on 2026-12-03: the root of the module `stdx` is `src/stdx.zig`, from
   `src/stdx/stdx.zig`. The repository is stdx, so a folder `stdx` inside it named the project a
   second time. The root is the one file at the top of `src/`, and decision 88's folder
   `src/stdx`, which held no README, is gone. The coverage engine sums folders, so it counts no
   line of the root, which names the other modules and holds one test.

## Tooling and checks

7. **stdx's developer tooling comes from pepegrillo, a lazy Zig package pinned by hash.** Ruled by
   the owner on 2026-09-25, as colibri's decision 36 ruled it. The lint driver and its generic
   rules, the cognitive-complexity scorer, the commit-message linter and the pre-push hook come
   from github.com/c4milo/pepegrillo, pinned at `6fcb273`, its main branch on that date.
   `build.zig` requests it only when stdx is the root build, so a project that depends on stdx
   never fetches it. `tools/` keeps stdx's configuration of each rule with the fixtures that pin
   it, and the two rules only stdx has: `module-graph` and `rfc-citation`. `.githooks/pre-push` is
   a copy of pepegrillo's hook, and `zig build test` compares the two byte for byte.

   The alternatives refused are colibri's: a copy of the tooling per repository, which drifts
   within a day; a vendored copy with a sync step per change; a git submodule; and a `.path`
   dependency, which resolves wrong inside a worktree.

8. **Other implementations are test oracles and benchmark baselines, compiled in `tools/` and
   `bench/` only.** Ruled by the owner on 2026-09-25.
   - zlib and Wuffs are ruled in for the DEFLATE family (stdx issue 1, 2026-09-25). zlib is
     fetched from its release archive, and Wuffs as the single file `wuffs-v0.4.c` from
     github.com/google/wuffs-mirror-release-c. Each is a lazy package pinned by hash.
   - libzstd (github.com/facebook/zstd), Google's brotli (github.com/google/brotli), zlib-ng and
     libdeflate were proposed, and the owner ruled all four in on 2026-09-25. Each is a lazy
     package pinned by hash, and joins CLAUDE.md's list of ruled dependencies in the commit that
     adds it.
   - Each does two jobs. In `tools/`, it is an oracle: the same inputs through stdx and through it
     give the same octets, and stdx refuses what it refuses (decision 15). In `bench/`, it is a
     baseline, run in the same harness in the same run as stdx (decision 10).
   - Nobody working on stdx reads an oracle's source (decision 9). An oracle is a black box that
     takes octets and returns octets or a refusal.

   The alternative refused: linking any of them into the library. colibri's decision 89 weighed
   Wuffs, zlib, zlib-ng, zlib-rs and miniz_oxide as the library itself and refused each: C that
   every consumer would compile, Rust that every consumer would need a toolchain for, or four CVEs
   in zlib's decoder and checksums.

9. **The RFCs, never another implementation's source.** Ruled by the owner on 2026-09-25. stdx is
   written from RFC 1950, 1951, 1952, 7932, 8878 and 9659, copied unmodified into `docs/rfcs/` with
   `docs/rfcs/SHA256SUMS`. RFC 9841 is copied so stdx can refuse what it adds (decision 13). Each
   was checked for a later revision on 2026-09-25, and `docs/rfcs/README.md` lists the errata that
   change what a codec does. Every check that exists because an RFC demands it cites the RFC and
   the section on the line that does the checking (invariant 16).

   Cost: stdx cannot copy a known-good trick from a baseline, and must find each one again from
   the format and from first principles, then prove it with a measurement. Gain: every rule in
   the code traces to a sentence in a document the owner can read, and stdx inherits no defect
   and no licence from another codebase. Decision 18 asks about the one place an RFC defines a
   rule by reference to a document that is not an RFC.

10. **Real numbers come from Linux, measured one way.** Ruled by the owner on 2026-09-25, as
    colibri's decision 32 ruled it for colibri. Entry 20 amends it: the Linux hosts are GitHub's
    hosted runners, and a result is a ratio within one job. Entry 25 adds a literal-heavy text to
    its corpora. Entry 45 has the benchmarks time the 1 KiB and 16 KiB payloads as slices of the
    1 MiB payload.
    - Benchmarks run on Linux alone, with the machine written down beside the numbers: CPU model,
      core count, kernel, compiler versions. macOS publishes no number.
    - Each result is the median of five runs, with the spread.
    - Every candidate runs in the same harness in the same run, at a pinned version: zlib,
      zlib-ng, libdeflate, Wuffs, libzstd and brotli, as far as decision 8's rulings admit them.
    - The corpora are Silesia, Canterbury, and HTTP-shaped payloads (HTML, JSON, JavaScript and
      CSS) at 1 KiB, 16 KiB and 1 MiB (decision 15).
    - Each report gives decoding and encoding throughput, and the ratio per level, and includes
      the runs where stdx loses.
    - `docs/costs.md` holds the measured costs that every speed claim is priced against
      (decision 14).
    - Anything under about 5% is noise until shown otherwise, as colibri's decision 33 states.

    The alternatives refused: best-of-N, which reports the favourable tail of the noise; and a
    number from the development Mac, which predicts nothing about the Linux hosts stdx's
    consumers run on.

## The decision records

11. **The streaming contract every codec shares.** Proposed on 2026-09-25, the first decision record
    the owner asked for. Ruled by the owner on 2026-09-25, after a review of the proposal. The owner
    accepted the `codec` module, the overrun into the caller's output past `written`, and an
    assertion for a call after `done`. Amended by the owner on 2026-09-26, at design §8 step 9: an
    encoder's `init` clears its hash heads (under **State and sizes**).

    **A seventh module, `codec`.** Decision 6 names six modules. The status a call ends with, the
    counts it reports and the checked reader and writer are the same for all five codecs, so they
    need a home that every codec imports and that imports nothing. The proposal is a module named
    `codec`. The alternatives refused:
    - A copy of the types in each codec. A caller that dispatches on the HTTP content coding
      would switch over five `Status` types that only look alike, and the copies would drift.
    - The types in `checksum` or in `deflate`. `zstd` would then import a module whose concern it
      does not share, and `deflate` would stop being the smallest thing a DEFLATE user compiles.
    - The same shape in each codec with a comptime test that the shapes match. The types would
      still be distinct, so the dispatching caller keeps its five switches.

    **The call.** Every decoder and every encoder is a struct the caller places. One call:

    ```zig
    // In codec:
    pub const Status = enum { needs_input, needs_room, done };
    pub const Progress = struct { consumed: usize, written: usize, status: Status };
    pub const Flush = enum { none, flush, finish };

    // In each codec, for example gzip, as methods of `Decoder` and `Encoder` (entry 64):
    pub fn init(self: *Decoder, features: codec.Features) void;
    pub fn decode(self: *Decoder, input: []const u8, output: []u8) Error!Progress;

    pub fn init(self: *Encoder, features: codec.Features) void;
    pub fn encode(self: *Encoder, input: []const u8, output: []u8, flush: codec.Flush) codec.Progress;
    ```

    - `consumed` counts the octets of `input` the call took. The caller never presents them
      again: a call that returns `needs_input` took every octet of `input`, even when they end in
      the middle of a code, and the state holds the partial code.
    - `written` counts the octets of `output` that hold decoded or encoded data, from
      `output[0]`. A call may write any octet of `output` while it works, so the octets past
      `written` are scratch (decision 16); only `output[0..written]` carries meaning.
    - `needs_input`: the call took all of `input` and the stream is not finished. A caller with
      no more input has a truncated stream.
    - `needs_space`: the call filled all of `output` and has more to write, or input left to
      process. The caller gives more room, and may give more input.
    - `done`: the stream ended, and every check its format carries has passed (invariant 11).
      `consumed` stops at the stream's last octet. Octets after it stay in `input[consumed..]`
      for the caller: trailing data, the next gzip member, or the next Zstandard frame.
    - Read-ahead: a decoder may take up to 8 octets into its bit buffer before it knows it needs
      them. At the end of every call but one that returns `needs_input`, it hands back every whole
      octet it has not used, by leaving it out of `consumed`, so the caller presents it again. A
      call that returns `needs_input` keeps only the octets of the code it could not finish, and
      all of them belong to the stream. So the octets after the end of a stream are always in the
      input of the call that returns `done`, and never in the state.
    - Progress: a call either consumes or writes at least one octet, or returns `done`, or
      returns the status an empty slice explains (`needs_input` with empty `input`, `needs_space`
      with empty `output`). A caller loop therefore never spins (invariant 8).
    - An encoder cannot fail: every input is valid, and misuse is a programmer error that an
      assertion catches. `Flush.none` lets it hold input back to find matches; `Flush.flush` makes
      it write everything taken so far so that a decoder can produce all of it, and the stream
      continues; `Flush.finish` ends the stream. Once a call passes `finish`, every later call
      passes it too, with the input the earlier call did not consume.
    - After `done`, the caller calls `init` before the next stream. A `decode` or `encode` call
      after `done` without `init` is a programmer error, and an assertion catches it.
    - The call takes no flag for the end of input. Every format marks its own end: the last
      DEFLATE block, the zlib and gzip trailers, a Zstandard frame's last block, brotli's ISLAST.
    - `input` and `output` must not overlap, and an assertion checks it at entry.

    **Errors.** Each codec has its own error set, with one value per cause, each cited to the
    sentence that requires the refusal. The set is the union of two named sets, so a caller can
    tell the two kinds of refusal apart without listing names:

    ```zig
    // In codec:
    pub const Refusal = enum { corrupt, unsupported };

    // In each codec, for example zlib:
    pub const Corrupt = error{ InvalidHeaderCheck, InvalidWindowSize, ChecksumMismatch, ... };
    pub const Unsupported = error{PresetDictionary};
    pub const Error = Corrupt || Unsupported;
    pub fn refusal(err: Error) codec.Refusal;
    ```

    - `Corrupt` holds every way the input breaks its RFC: a bad header check, a malformed block, a
      wrong checksum, a distance past the output.
    - `Unsupported` holds every valid feature stdx refuses: `error.PresetDictionary` (RFC 1950
      §2.3), `error.DictionaryUnsupported` (RFC 8878 §3.1.1.1.3), `error.WindowTooLarge`
      (decision 12) and `error.LargeWindow` (RFC 9841 §6).
    - A refusal leaves the state unusable until `init`.

    **State and sizes.** The state is a plain value. It holds no pointer, not even into itself, so
    the caller may move or copy it between calls and continue from the copy (invariant 12). Its
    size is `@sizeOf`, known at comptime. Where a format leaves a size to the decoder or to the
    encoder's level, the type is a comptime function of the choice, with a named instance for the
    usual one:

    ```zig
    const Http = zstd.Decoder(.{ .window_len_max = zstd.constants.http_window_len });
    const Fast = deflate.Encoder(.{ .level = 1 });
    comptime std.debug.assert(@sizeOf(Http) <= 9 * 1024 * 1024);
    ```

    A decoder's `init` costs a constant. It writes the few dozen octets of state a stream starts
    from and does not clear the window or any table. No octet of history is read before this
    stream writes it (invariant 10), so neither uninitialised memory nor the octets of a previous
    stream in the same state is ever observed. That comparison is what makes a pool of decoders
    safe to share between messages from different peers, so invariant 10 tests it on every copy
    path.

    An encoder's `init` also clears its hash heads: `1 << hash_bits` positions of 2 octets, 32 KiB
    at level 1 and 64 KiB at levels 6 and 9. A head holds the last position with its hash, and each
    search for a match starts there. A head left by a previous stream, or never written, can name
    a position this stream has written, so the search would try it, and the output would depend
    on more than this stream's input (invariant 5). The clear is estimated at about one copy of
    32 KiB in docs/costs.md, 568 ns on x86-64 and 393 ns on aarch64, and has not been measured on
    its own. The alternatives it beat:

    - A sparse set recording which heads this stream wrote, so that `init` clears nothing: a second
      dependent load for each search, and a second table as large as the heads.
    - A head checked against the current position alone: a stale head below the position passes
      the check, so the search still depends on it.

    **Whole-buffer helpers.** Each codec builds these on the streaming call:

    ```zig
    pub const Whole = struct { consumed: usize, written: usize };
    pub fn decode_all(decoder: *Decoder, input: []const u8, output: []u8) (Error || error{ Truncated, NoSpaceLeft })!Whole;
    pub fn encode_all(encoder: *Encoder, input: []const u8, output: []u8) error{NoSpaceLeft}!usize;
    pub fn encoded_len_max(input_len: usize) usize;
    ```

    `decode_all` makes one streaming call with all the input and all the output, and turns
    `needs_input` into `error.Truncated` and `needs_space` into `error.NoSpaceLeft`, the two
    operational errors CLAUDE.md names. For gzip and Zstandard it calls `init` and continues while
    input remains, because a gzip file is a series of members (RFC 1952 §2.2) and Zstandard data is
    a series of frames (RFC 8878 §3). `encoded_len_max` bounds the encoded size of any input, so a
    caller sizes the output of `encode_all` once.

    **What colibri's h11 needs.** colibri's owner ruled on it on 2026-09-25, in colibri's decision
    91 (colibri commit `f925839`), after the colibri session read these questions. Each ruling, and
    what in this contract serves it:
    - At most one compression coding per body, so h11 holds one decoder per message. Instances
      still compose, one's output feeding another's input, because they share no state
      (invariant 4).
    - `deflate` is the zlib container alone, and a raw stream fails its header check. The raw
      `deflate` module stays for other callers.
    - No cap on the decoded size. h11 counts `written` per call, and the output goes into the
      application's buffers.
    - A `gzip` body may hold several members, each checked. The decoder reports `done` at the end
      of each member, with the octets after it left in `input`. h11 calls `init` and continues
      with them, as `decode_all` does. Octets that do not start a member fail the next member's
      header check.
    - Octets after the coded stream make the message malformed. `done` with `consumed` shows h11
      exactly where the stream ended and what input remains; stdx never swallows it.
    - Two verdicts: a corrupt body, and a feature refused. `refusal` gives the class of every
      error.
    - Decoders live in a pool the caller owns, taken per message. The state is a plain struct of
      comptime size that holds no pointer, so the caller places it in any slot, moves it, and
      resets it with `init` (invariant 12).
    - Earlier, the colibri session asked for input split anywhere down to one octet and output
      room down to one octet. `consumed` takes every octet and a partial code waits in the state,
      and the checked path writes one octet at a time when that is all the room there is
      (decision 16).

    The alternatives refused:
    - Cursor structs in the shape of Wuffs's I/O buffers, where history is read from the part of
      the output buffer the caller kept. It saves the copy into the window when a caller decodes
      into one large buffer. It costs a second API shape, unlike the slice-and-counts contract
      colibri's design §4.1 uses, and a caller must keep old output unchanged. The copy it saves is
      at most one copy per output octet, and at most 32 KiB per call for DEFLATE; decision 14 prices
      it. Reopen if step 7's benchmark shows the copy above the noise floor.
    - A decoder that pulls input through a callback, as uzlib and puff do. It inverts control and
      blocks, which decision 4 forbids.
    - A flag for the end of input on every decoder call. Every format marks its own end, so the
      flag would carry nothing a decoder uses, and a caller could set it wrong.
    - A window the caller hands to `init` as a separate slice, so one type serves every window
      size. The state would then hold a pointer and could move only with its window, and the ring
      buffer's mask would stop being a comptime constant.
    - An encoder that returns an error union. No input is invalid to an encoder, so the error set
      would be empty and every caller would handle it anyway.
    - One flat error set per codec, with each caller keeping its own list of which names mean a
      refused feature. Every caller would copy the list, and a name stdx adds would land in the
      wrong class until each caller noticed.
    - A fourth status for the end of a gzip member, so the decoder crosses members by itself. The
      caller would still need to know whether the body may end there, which `done` already says,
      and the owner fixed three statuses.

12. **The memory each decoder and each encoder level takes, and what happens when a stream asks for
    more.** Proposed on 2026-09-25, the second decision record the owner asked for. Ruled by the
    owner on 2026-09-25, after a review of the proposal. The owner accepted a Zstandard HTTP window
    of 2^23 for decoding and at most 8,000,000 octets for encoding, a brotli default of WBITS 24
    with every tree's table held, and the refusal of a distance past the window a zlib header
    declares.

    **Decoders.** The window is the history a back-reference reaches. The other state is tables,
    counters, and the buffers a format needs between calls. Budgets are upper bounds. The step
    that writes each decoder pins its exact `@sizeOf` with a comptime assert, and `bench/`
    measures each baseline's memory through its allocator hook, never an estimate.

    | Decoder | Window | Other state, budget | What a stream that asks for more gets |
    |---|---|---|---|
    | `deflate` | 32 KiB, fixed by RFC 1951 §3.2.5 | 16 KiB of tables and state | It cannot ask for more: no distance exceeds 32,768. A distance past the start of the output is `error.DistanceTooFar` (RFC 1951 §3.2.3) |
    | `zlib` | `deflate`'s | `deflate`'s plus 16 octets | CINFO above 7 is `error.InvalidWindowSize` (RFC 1950 §2.2). FDICT is `error.PresetDictionary` (RFC 1950 §2.3) |
    | `gzip` | `deflate`'s | `deflate`'s plus 32 octets | Nothing: the gzip header states no window |
    | `zstd`, HTTP instance | 8 MiB, 2^23 octets (RFC 9659 §3) | 128 KiB for a block that spans calls, 128 KiB of literals, 32 KiB of tables | A Window_Size over the instance's limit, or a single-segment frame whose Frame_Content_Size is over it, is `error.WindowTooLarge` (RFC 8878 §3.1.1.1.2 allows the refusal) |
    | `brotli` | 16 MiB, 2^24 octets for WBITS 24 (RFC 7932 §9.1) | 3 MiB of prefix-code tables for 256 trees of each kind; 17 KiB of context maps | WBITS over the instance's `window_bits_max` is `error.WindowTooLarge` (RFC 7932 §12 advises a constrained decoder to check the window against its limit). RFC 9841's large-window signature is `error.LargeWindow` (RFC 7932 §9.1 calls the pattern invalid; RFC 9841 §6 gives it its meaning) |

    What each row rests on:
    - **DEFLATE.** RFC 1951 §3.3 requires a decoder to accept every distance up to 32,768, so the
      window is fixed, and §3.2.3 forbids a distance past the start of the output. zlib's CINFO
      states the window the encoder used (RFC 1950 §2.2), and allows no value above 7, a window
      of 32 KiB. The decoder keeps 32 KiB whatever CINFO says. A distance past the window CINFO
      declares is refused as `error.DistanceTooFar`: RFC 1950 states no decoder rule for it, so
      stdx fails closed (decision 15), and step 6 records the oracles' verdicts on it.
    - **Zstandard, the HTTP instance.** RFC 9659 §3 says decoders of the `zstd` content coding
      MUST support a Window_Size up to and including 8 MB. It does not say whether a MB is 10^6 or
      2^20 octets. The instance holds 2^23 octets, which covers both readings. A Window_Size is
      2^(10+E) plus a multiple of 2^(7+E) (RFC 8878 §3.1.1.1.2), so the representable values
      nearest 8,000,000 are 7.5 MiB and 8 MiB, and a limit of 8,000,000 would refuse a frame that
      RFC 9659's other reading requires. The encoder takes the other side: its HTTP levels never
      require more than 8,000,000 octets.
    - **Zstandard, a larger instance.** `zstd.Decoder(.{ .window_len_max = ... })` takes any power
      of two, for a caller outside HTTP that wants more. The window and the size of the type grow
      with it. Nothing else changes.
    - **Zstandard block buffer.** A compressed block's sequences are read backward from the
      block's last octet (RFC 8878 §3.1.1.3.2.1.2), so a block must be whole before its sequences decode.
      When the caller's input holds the whole block, the decoder reads it in place; when a block
      spans calls, the decoder copies it into a buffer of Block_Maximum_Size, 128 KiB
      (RFC 8878 §3.1.1.2.4).
    - **brotli.** RFC 7932 §1.4 and §9.1 require a decoder to accept WBITS up to 24, so the
      default instance holds 16 MiB. A caller may build a smaller instance with
      `brotli.Decoder(.{ .window_bits_max = 22 })`, which refuses larger streams and no longer
      decodes every compliant stream. RFC 7932 §12 advises a decoder to grow its window as the
      stream grows. Without a heap, stdx cannot grow, but `init` touches no window octet, so a
      caller that maps the window lazily commits only the pages a stream writes.
    - **brotli tables.** A meta-block may carry up to 256 prefix codes each for literals,
      insert-and-copy lengths and distances (RFC 7932 §9.2, NTREESL, NBLTYPESI and NTREESD). A
      decoder that builds tables only for the tree a block switch selects would rebuild one per
      block switch, and a stream could switch every symbol, so the budget holds all of them. The
      exact worst-case table size for an alphabet, a root width and RFC 7932's canonical codes is
      computed by a tool at the brotli decoder's step and pinned there. The 3 MiB above assumes 8
      root bits, about 2.5 KiB per 256-symbol table, and is the number that step must beat.

    **Encoders.** Every encoder keeps a window of input (the history its matches reach plus the
    input it has not yet encoded), its match finder's tables, and the symbols of the block it is
    building. It writes a block into the caller's output as it goes, resuming where it stopped,
    so it holds no copy of its own output, except where a format needs the block's size before its
    content (Zstandard's Block_Size, RFC 8878 §3.1.1.2.3). Decision 13 proposes the levels.

    | Encoder level | Window of input | Match finder | Block state | Budget |
    |---|---|---|---|---|
    | `deflate` 1: greedy, one probe | 64 KiB: 32 KiB history, 32 KiB ahead | 16,384 hash heads of 2 octets: 32 KiB | 16,384 symbols of 4 octets: 64 KiB, and 3 KiB of counts and codes | 163 KiB |
    | `deflate` 6: lazy, hash chains | 64 KiB | 32,768 heads and 32,768 chain links of 2 octets: 128 KiB | 67 KiB | 259 KiB |
    | `deflate` 9: lazy, longer chains | 64 KiB | 128 KiB | 67 KiB | 259 KiB |
    | `zstd` 1: one hash table | 512 KiB window plus 128 KiB ahead | 2^16 entries of 4 octets: 256 KiB | 128 KiB of literals, 512 KiB of sequences, 128 KiB for the block's compressed octets | 1.6 MiB |
    | `zstd` 3: two hash tables | 2 MiB plus 128 KiB | 2^17 and 2^16 entries: 768 KiB | 768 KiB | 3.6 MiB |
    | `brotli` 1: one pass, no context modeling | 256 KiB | 2^15 entries of 4 octets: 128 KiB | 256 KiB of commands | 0.6 MiB |
    | `brotli` 5: hash chains and literal context modeling | 4 MiB | 2 MiB | 2 MiB of commands and histograms | 8 MiB |

    Each level also takes a smaller comptime window, `zstd.Encoder(.{ .level = 3, .window_log =
    17 })`, which shrinks the window and the tables with it for a caller whose messages are small.
    The brotli rows are the least certain: the brotli encoder's step writes its own record before
    any code, and may change them.

    The alternatives refused:
    - A decoder that sizes its window to what each stream declares. With no heap, that means a
      caller-supplied window per stream, which is the separate-slice API decision 11 refused.
    - A Zstandard HTTP instance of 8,000,000 octets. It refuses frames of 8 MiB, which one
      reading of RFC 9659 §3 requires a decoder to accept.
    - A brotli default below WBITS 24, which saves memory and fails RFC 7932's compliance clause.
    - A brotli decoder that rebuilds a table on each block switch, with a cache of built tables.
      It saves most of 3 MiB, and a stream that switches on every symbol makes it rebuild a
      table per output octet.

13. **The scope and order of version one.** Proposed on 2026-09-25, the third decision record the
    owner asked for. Ruled by the owner on 2026-09-25, after a review of the proposal: the DEFLATE
    encoder second, the levels as proposed, and nothing further into version one. The owner's brief
    proposed: the DEFLATE family decoder, then the Zstandard decoder, the brotli decoder, the
    DEFLATE encoder, the Zstandard encoder and the brotli encoder. This entry proposed one change:
    the DEFLATE encoder moves to second.

    **The order.**
    1. The gzip, zlib and DEFLATE decoder: stdx issue 1, which colibri waits on.
    2. The DEFLATE encoder, levels 1, 6 and 9, in all three containers.
    3. The Zstandard decoder.
    4. The brotli decoder.
    5. The Zstandard encoder, levels 1 and 3.
    6. The brotli encoder, levels 1 and 5.

    **Why the DEFLATE encoder moves to second.**
    - It completes one coding on both sides of HTTP. The HTTP clients in wide use accept `gzip`,
      so a server with a gzip encoder compresses for nearly all of them. A client needs a
      decoder only for the codings it lists in Accept-Encoding, so it can list `gzip` alone until
      the other decoders land.
    - It is the cheapest encoder to get right. It reuses what the decoder builds: the canonical
      codes of RFC 1951 §3.2.2, the bit order, the containers, the checksums, the oracles and the
      corpora.
    - It is where the encoder checks get built: the round trip through the reference decoders,
      the output hashes across hosts and modes, and the split independence of invariant 5. Every
      later encoder reuses them.
    - It widens the decoder's differential inputs. zlib's encoder makes one family of block
      splits, code lengths and match choices. A second encoder makes another, and stdx's decoder
      and both oracles must agree on both.
    - The cost: the Zstandard decoder waits one step, and a client that wants `zstd` responses
      waits with it.

    **Why the rest keep the owner's order.** Decoders come before their encoders because a
    decoder has a fixed finish line: every valid stream decodes, and every invalid one is refused.
    An encoder's finish line is a ratio and a speed, which the decoders are needed to check.
    Zstandard's decoder comes before brotli's because it is smaller: no 122,784-octet dictionary
    and no context modeling, and RFC 9659 fixed its memory for HTTP. The Zstandard encoder comes
    before brotli's because its fast levels are what a server uses for content it compresses per
    response, while brotli's strongest qualities are slow and mostly used ahead of time, where
    any tool will do. If a consumer needs `br` responses decoded before `zstd`, steps 3 and 4 swap
    without touching anything else.

    **Inside version one, because the formats require it.**
    - Multi-member gzip (RFC 1952 §2.2), multi-frame Zstandard and skippable frames (RFC 8878 §3
      and §3.1.2).
    - `Flush.flush` in every encoder, which a streamed HTTP response needs.
    - `encoded_len_max` for every encoder.

    **Out of version one.**
    - RFC 9841: shared dictionaries, large windows and the framing format. The `br` content coding
      is RFC 7932, and shared dictionaries serve Compression Dictionary Transport, which the owner
      left out. The decoder refuses the large-window signature by name.
    - Zstandard dictionaries (RFC 8878 §5). RFC 8878 §6 says content of the registered media type
      should not use one. A frame that names one is refused.
    - zlib preset dictionaries. RFC 1950 §2.3 requires a decoder to refuse FDICT when the
      enclosing format defines no dictionary, and HTTP defines none.
    - Dictionary training, multithreaded compression and Compression Dictionary Transport, which
      the owner left out. Threads also contradict decision 2.
    - Telling raw DEFLATE from zlib in the HTTP `deflate` coding. RFC 9110 §8.4.1.2 names the zlib
      format, and stdx fails closed. A caller that wants to accept raw streams can try both.
    - Zstandard's long-distance matching, negative levels, and brotli qualities above 5.
    - Formats that are not the four HTTP codings: Deflate64, LZW (`compress`), LZ4, Snappy, xz.

    Nothing else is argued in. Entry 27 argues JSON in, at the owner's request, and entry 96
    argues CRC-32C in, at the owner's request.

14. **Where the speed comes from.** Proposed on 2026-09-25, the fourth decision record the owner
    asked for. Ruled by the owner on 2026-09-25, after a review of the proposal. The owner chose
    checksum paths per architecture (x86-64 and aarch64, register operands only) with a table path
    for every other target and as the oracle, and the predictions stated before any code. Each claim
    below names the cost it removes, priced against a row of `docs/costs.md`, and the check that
    tests it. Each fast path is an A/B against the checked path on the Linux runners, five runs,
    median and spread (decision 10), and stays only when it wins by more than the noise. The last
    column names the baselines whose own documentation or published write-ups describe the same
    technique. It is a list of what to compare against, and nobody confirms it by reading their
    source (decision 9). A dash means none of them documents it that stdx found; the benchmark
    compares against all of them either way.

    DEFLATE decoder:

    | Claim | Cost it removes (`docs/costs.md` row) | Test | Baselines documented to do it |
    |---|---|---|---|
    | S1. A 64-bit bit buffer, refilled with one unaligned 8-octet little-endian load and no loop | A branch per octet refilled; one refill per several symbols (64-bit refill) | A/B against the octet-at-a-time refill of the checked path | libdeflate, Wuffs |
    | S2. Primary tables of 11 bits for literal/length and 8 for distance, whose entries carry the base and the count of extra bits, so most symbols take one lookup | A second lookup and its branch per symbol (L1 hit, branch mispredict) | The fraction of one-lookup symbols per corpus, counted in a test build; A/B against 9 and 6 bits | libdeflate; zlib documents 9-bit root tables |
    | S3. Two literals from one lookup when both codes fit the table width | One lookup and one data-dependent branch per literal pair (branch mispredict) | A/B with the pairing off | None of the baselines documents it |
    | S4. Match copies of 8 or 16 octets at a time, overrunning into the output's scratch room; a fill for distance 1 and a repeated pattern for distances under 8 | A branch per copied octet (memcpy of 64 octets) | A/B against the octet copy of the checked path | libdeflate, zlib-ng (chunk copy), Wuffs |
    | S5. Decoding straight into the caller's output, with one copy of the call's last 32 KiB into the window at the end of the call, and none at the end of the call that ends the stream | A second write of every output octet (memcpy of 32 KiB per call at most), and the one copy too of a stream that a call decodes to its end | Copies counted per call in a test build; A/B against decoding into the window and copying out | Wuffs |
    | S6. `init` writes a few dozen octets and clears no window or table | A 32 KiB clear per stream, which dominates a 1 KiB body (memcpy of 32 KiB) | Start-of-stream cost on the 1 KiB HTTP corpus against each baseline's reset | zlib.h: inflate defers allocating its window to the first call that needs it |
    | S7. The fixed codes of RFC 1951 §3.2.6 as comptime tables | A table build per fixed block; a small body is often one fixed block | The fraction of fixed blocks in the 1 KiB corpus from zlib's encoder; A/B with the tables built per block | — |
    | S8. A table build that writes only the entries the code uses | Clearing unused entries; bounds the cost of a stream of tiny dynamic blocks (invariant 17) | Entries written per octet consumed, counted in a test build, on the worst-case generators | — |
    | S9. CRC-32 by carry-less multiplication (x86 PCLMULQDQ, Arm PMULL) or Arm's CRC32 instructions; Adler-32 with vectors and a deferred modulo | A table-driven CRC-32 runs at about the speed of a fast decode, so it comes close to doubling the cost per output octet; step 4 measures both | Checksum throughput against each baseline; the checked table path is the oracle | zlib-ng, libdeflate, Wuffs |
    | S10. The checksum runs over each call's output once, while it is still in cache | A second pass over output that left L1 (cache miss) | A/B against checksumming after the whole stream | — |
    | S11. A length and its distance's code in one literal/length entry, when both fit the table, so one lookup decodes both | The distance's lookup, a second load each match waits on (L1 hit) | A/B with the entries of a length and its distance apart | — |
    | S12. A length's extra bits in its literal/length entry, when its code and the extra bits fit the table | Reading the extra bits of most matches: a shift and a mask each | A/B with every table built plain | — |
    | S13. A dynamic block's code lengths (RFC 1951 §3.2.7) read by a loop of their own: the bits from a 64-bit buffer refilled with one 8-octet load, and the code length code decoded by one lookup in a table of 7 bits, its longest code | For each code length symbol, 87 to 143 a block at the mean of entry 45's rows, the canonical code's branch a bit and the checked reader's branch an octet (branch mispredict), and 157 to 165 instructions where a lookup and a shift take a few | A/B with the loop off, on entry 45's rows of slices | — |
    | S14. A dynamic block's two codes built from a tally its lengths' read keeps: the count of each length in each alphabet, and each length that is not zero with its place. A build places the symbols that have a code and reads no length | Two reads of every code length a build, 258 to 318 lengths a block whatever codes it has, about 20 instructions a length, and the branch on each length of zero (branch mispredict): on the N2 the literal/length code's build takes 5,267 to 6,037 instructions and 1,964 to 2,310 cycles of a member of entry 45's rows | A/B with the tally off, on entry 45's rows of slices | — |
    | S15. The tail loop, which decodes what the symbol loop's margins leave out, refills with one 8-octet load while 8 octets of input remain, and copies a match in chunks while the room holds what the copy stores (entry 16) | A branch an octet refilled and an octet copied over a call's last 274 octets of room (branch mispredict): with S13 a buffer of the slice's length costs a 1 KiB member 1,210 of its 11,152 cycles on the N2, and libdeflate 447 | A/B with the tail's refills and copies an octet at a time, on entry 45's rows of slices | — |

    Zstandard and brotli decoders:

    | Claim | Cost it removes | Test | Baselines documented to do it |
    |---|---|---|---|
    | Z1. The four Huffman-coded literal streams of RFC 8878 §4.2.2 decoded in one interleaved loop | A serial dependency between lookups (L1 hit latency) | A/B against one stream at a time | libzstd |
    | Z2. A two-symbol table when the literal codes are short | One lookup per two literals | A/B | libzstd |
    | Z3. The default distributions of RFC 8878 §3.1.1.3.2.2 as comptime tables | A table build per block that uses them | A/B | — |
    | Z4. Sequence execution with 16-octet copies and overrun, as S4 | As S4 | As S4 | — |
    | Z5. Sequences read from the caller's input when the whole block is there | A copy of up to 128 KiB per block | Copies counted in a test build | — |
    | B1. RFC 7932's 122,784-octet dictionary and its transforms as comptime data, checked against Appendix A's CRC-32 0x5136cb04 | Generating or loading the dictionary per process | A comptime assert on the CRC-32 | Every brotli decoder carries the dictionary |
    | B2. The context lookup tables of RFC 7932 §7.1 as comptime data | A computation per literal | A/B | — |
    | B3. Every tree's table built once per meta-block (decision 12) | A table build per block switch | Entries written per octet consumed on a switch-per-symbol stream | — |

    Encoders:

    | Claim | Cost it removes | Test | Baselines documented to do it |
    |---|---|---|---|
    | E1. A 4-octet hash by one multiply and a shift; match length by 8-octet XOR and a count of trailing zeros | A compare and a branch per octet of every candidate | A/B against octet compares | zlib-ng (compare256) |
    | E2. One code path per level, chosen at comptime | A runtime switch on the level in the inner loop (branch mispredict) | The level's code size and speed against a runtime-dispatched build | — |
    | E3. The exact bit cost of a stored, fixed and dynamic block computed from the symbol counts before writing, so each block takes the cheapest (RFC 1951 §3.2.3) | Output larger than the stored form of the same input | Ratio per level against zlib at the same level | zlib |
    | E4. When the first call passes `finish` with all the input, matches are found in the caller's input with no copy into the window | A copy of every input octet | A/B on the 1 MiB corpora | libdeflate takes whole buffers only |
    | E5. A 64-bit bit writer that stores 8 octets at a time when the output has the room, resuming octet by octet when it does not | A branch per output octet | A/B against the checked writer | — |

    **Where stdx expects to win, match and lose,** reported all three ways, as colibri's decision
    31 does:
    - **Win, plausibly:** 1 KiB and 16 KiB messages, where starting a stream and crossing the
      call boundary dominate (S6, S7), and memory per stream, which is fixed, known and placed
      by the caller. Entry 45 changes the rows those messages are read on: slices in rotation.
    - **Match, at best:** 1 MiB DEFLATE decoding against libdeflate, which is years deep and needs
      the whole buffer; checksums against zlib-ng's and libdeflate's vector paths; Zstandard
      decoding against libzstd.
    - **Lose, probably:** every encoder's strongest levels against libzstd, Google's brotli and
      libdeflate's level 12; and anything a baseline does with AVX-512 that stdx has not written.

    The alternative refused: tuning before the checked path exists and is proved. Every claim
    above is measured against a correct path, never against a guess.

    **What design §8 step 7 found.** Recorded on 2026-09-26; step 7's entry holds the runs.
    - S1, S2, S4, S5 and S7 beat the noise on both runners and stay. S3 did not: with the pairs
      off, the median was 1.00 on both runners, and the 1 KiB bodies ran faster, so the pairs
      left with their code.
    - S10 beats the noise on the N2 and ties on the EPYC 7763. It stays, since a container sees
      one call's output at a time, and a checksum after the stream is the caller's to run.
    - S7's test as written finds nothing to time: zlib at level 6 writes no fixed block for the
      HTTP corpus. Step 7 times S7 over zlib's fixed strategy instead.
    - S4's repeated pattern for distances under 8 is not written: few matches take such a
      distance. Since decision 29, the assembly loops copy a match whose distance is below 16
      with one table lookup (TBL on aarch64, PSHUFB on x86-64); the Zig loop still leaves it to
      the step out of line.
    - The predictions: the 1 KiB bodies beat zlib, libdeflate and Wuffs on the N2 but lose to
      zlib-ng, and 1 MiB decoding stays behind libdeflate, at a median of 0.69 of its speed on
      the N2 and 0.66 on the EPYC 7763.

    **What [issue 13](https://github.com/c4milo/stdx/issues/13) found.** Recorded on 2026-09-28;
    design §8 step 7 holds the runs.
    - S12 beats the noise. With it off, the N2 runs at a median of 0.97 of all on and the EPYC
      7763 at 0.99, and all on wins by more than 5% on 14 and 12 files (run
      [36380436703](https://github.com/c4milo/stdx/actions/runs/36380436703)). It stays.
    - S11 tied with S12 alone in the Zig loop: 1.00 at the median on both runners. A table that
      mixes combined and plain entries makes the branch between the two mispredict, and building
      plain each block whose matches mostly would not combine removed those mispredictions and
      none of the cycles (runs [36412089015](https://github.com/c4milo/stdx/actions/runs/36412089015)
      and [36412091480](https://github.com/c4milo/stdx/actions/runs/36412091480)). The owner kept
      S11 until the assembly loops of decision 29 measured it again.
    - They did, and it stays. The combination read and branched on every entry of a block's
      table, in an order no predictor follows, and each extra pass cost the M1 2 to 4% of a text
      decode, so the tie had hidden S11's worth. Once it visits only the pairs it joins (dac6cd9),
      S11 off runs at a median of 0.96 of all on on both runners, and all on wins by more than
      5% on 16 of the N2's files and 18 of the EPYC 9V74's, off on none (run
      [36478169575](https://github.com/c4milo/stdx/actions/runs/36478169575)). S12 off runs at
      0.97 and 0.92.

    **What the small bodies' split found.** Recorded on 2026-10-04; design §8 step 7 holds the
    runs and the parts.
    - The prediction above, a win on 1 KiB and 16 KiB messages from S6 and S7, does not hold on
      entry 45's rows. stdx's gzip decoder stands at 0.67 to 0.78 of the fastest baseline over
      1 KiB slices on the N2 and at 0.82 to 0.85 over 16 KiB slices. zlib writes one dynamic block
      for all but 381 of the 4,096 slices of 1 KiB and for every slice of 16 KiB, and S6 and S7
      take nothing off a dynamic block's header.
    - On the N2 that header takes 60% to 69% of a 1 KiB member's cycles and 19% to 28% of a 16 KiB
      member's. Reading its code lengths takes 157 to 165 instructions and 0.44 to 0.88 branch
      misses a code length symbol: about a third of the instructions are the canonical decode a
      bit at a time, and about a quarter the checked reader's.
    - S13 is the owner's ruling of 2026-10-04 on that read. Design §8 step 7 had measured a lookup
      table for the code length code on the M1's 1 KiB bodies, found it 5% to 7% slower, and not
      kept it. Those rows repeated one body, and a CPU's branch predictor learns a header that
      repeats, as entry 45 found of every small input a row repeated. So that measurement priced
      the table's build against a decode whose branches cost nothing. The owner ruled that the
      table be measured again on entry 45's rows, inside a loop of its own under entry 16. The
      alternatives refused: the table alone, read through the checked reader, which keeps the
      reader's and the step's own instructions, about 100 a symbol; and the read left as it is.
    - The prediction, stated before the code. On the N2 the code lengths' read falls from 4,339
      cycles of one of html's 1 KiB members to about 1,500, and that member's decode from 15,083
      to about 12,300; a 16 KiB member's decode falls by about 7%. On x86-64 the read is 30% to
      34% of a 1 KiB member's time and 6% to 10% of a 16 KiB member's, and falls as far. No file
      taken whole moves past entry 20's floor: a block reads its header once in thousands of
      symbols.
    - S13 measured, the same day; design §8 step 7 holds the pairs under "The code lengths'
      loop". On the N2 a 1 KiB member of html takes 10.94 cycles an octet where it took 15.39,
      past the prediction. The rows of 1 KiB slices run 1.41 to 1.46 times as fast in both of
      the N2's jobs and the rows of 16 KiB slices 1.10 to 1.17; on an EPYC 9V74 and an EPYC 7763,
      1.38 to 1.46 and 1.10 to 1.16. The prediction for the files taken whole was wrong: 23 of
      26 rose on the N2, by 1.8% to 6.3%, on 2% to 12% fewer instructions. No row fell on any of
      the three CPUs. stdx over the fastest baseline stands at 0.94 to 1.10 over 1 KiB slices on
      the N2 and at 0.95 to 0.97 over 16 KiB slices, and on x86-64 at 0.90 to 1.06 and 0.67 to
      0.89.
    - The owner ruled three things on those numbers, on 2026-10-04. Invariant 17's count for a
      dynamic block's header, `block_table_work_max`, rises from 4,530 to 4,696 for S13's table,
      and S13 lands. The tail takes entry 16's amendment as written, under S15, to be paired on
      its own. And the two thresholds that keep S11 and S12 from a short stream,
      `combine_bits_min` and `combine_input_min`, may be measured at other values on branches
      that never land: with S12 off, html-1m, js-1m and css-1m run at 0.83 to 0.87 of all on on
      both EPYCs, and no 16 KiB slice ever takes S12 or S11. Neither limit changes on main
      without the numbers and a ruling, and the rows of 1 KiB slices and the N2 must not lose.
    - S14 is the owner's ruling of 2026-10-04 on the codes' builds, to be paired apart from S13.
      With S13 the two builds are the largest part left of a 1 KiB member: 6,022 of its 26,721
      instructions on the N2. A build reads every length twice, to count it and to place its
      symbol, and few lengths have a code: at the mean of entry 45's rows, 55 to 71 of a 1 KiB
      member's 275 literal/length lengths and 80 to 112 of a 16 KiB member's 282. The read of
      the lengths now counts each one as it writes it and lists those that are not zero, with no
      branch on the length, and the two builds place the listed symbols. Invariant 17's bound
      stands: the tally of a length stands for a build's two reads of it. The alternatives
      refused: both changes in one, whose loss could not be told from the loop's; and the
      builds left as they are.
    - S14's prediction, stated before its pairs. Counted on the owner's M1, a 1 KiB member of
      html takes 23,060 instructions with the tally and 25,801 without, and a 16 KiB member
      91,048 and 93,040. So the N2's rows of 1 KiB slices run about 8% faster and its rows of
      16 KiB slices about 2%, and the files taken whole gain less than entry 20's floor.
    - S14 measured, the same day; design §8 step 7 holds the pairs under "The codes built from a
      tally of the lengths". After the loop in the same job, the N2's rows of 1 KiB slices run
      1.18 to 1.25 times as fast in both jobs and its rows of 16 KiB slices 1.03 to 1.06, past
      the prediction: over 1 KiB slices the N2 misses 16% to 19% fewer branches, which a count of
      instructions on the M1 does not show. A Xeon 6973P-C runs the 1 KiB rows 1.17 to 1.27
      times as fast, and an EPYC 9V45 1.28 to 1.33 where its baselines' same rows rose 1.03 to
      1.08. No row fell on any of the three. The files taken whole gain nothing, as predicted:
      five of them take 0.3% to 0.5% more instructions, since a long block gives a code to
      nearly every length. stdx over the fastest baseline stands at 1.10 to 1.34 over 1 KiB
      slices on the N2 and at 0.98 to 1.02 over 16 KiB slices.
    - The thresholds measured, the same day; design §8 step 7 holds the runs under "The
      thresholds of S11 and S12 on a short stream". S12 from a stream's first block runs three
      of x86-64's four rows of 16 KiB slices 2.0% to 5.9% faster and its rows of 1 KiB slices
      2.6% to 5.1% slower, and all eight rows 2.8% to 5.8% slower on the N2. S11 and S12 in a
      call of 1,024 octets of input run x86-64's 16 KiB rows 1.0% to 14.3% slower. Neither is
      kept, and both limits stand. What holds x86-64's 16 KiB rows at 0.76 to 0.93 of the
      fastest baseline is still open.
    - S15 measured; design §8 step 7 holds the pairs under "The tail's words and chunks". After
      main in the same job, the rows of 1 KiB slices run 1.06 to 1.07 times as fast on the N2 in
      three jobs, on an EPYC 9V74 and on an EPYC 7763, and the rows of 16 KiB slices 1.01 to
      1.02. The N2 takes 5.6% to 6.4% fewer cycles an octet over 1 KiB slices. One file ran
      slower in one job, E.coli at 0.952 on the 9V74, on functions the change leaves instruction
      for instruction as they were: placement, by the comparison of the two programs' objects.
    - Where the four leave entry 45's rows, by one pair of main with S14 and S15 against main.
      stdx over the fastest baseline stands at 1.20 to 1.47 over 1 KiB slices on the N2 and at
      1.02 to 1.07 over 16 KiB slices, where it stood at 0.67 to 0.78 and 0.82 to 0.85. On an
      EPYC 9V45 it stands at 1.22 to 1.35 and 0.77 to 0.96, and on an EPYC 7763, in two pairs of
      the tip that lands against main, at 1.16 to 1.40 and 0.885 to 0.968, where it stood at
      0.68 to 0.75 and 0.71 to 0.76. No row fell in both jobs of a CPU. x86-64's rows of 16 KiB
      slices stay open: the header takes 9% of such a member there, and what follows it takes
      longer than libdeflate's whole decode.
    - The owner ruled on 2026-10-11 that S14 and S15 land. The reports of the two threshold
      probes and of one noisy job of S15's pairs stay with their runs, which design §8 step 7
      links, and are not filed in `bench/results/`.
    - S5 changed by the owner's ruling of the same day: the call that ends the stream copies
      nothing into the window, which no call reads after `done`. Called apart on the N2, that
      copy takes 2.3% to 3.6% of a 16 KiB member's cycles and under 1% of a 1 KiB member's.
      Measured the same day in two paired jobs a runner (design §8 step 7): over 16 KiB slices
      stdx's gzip decoder ran at 1.021 to 1.035 of main's speed on the N2 and at 1.016 to 1.027
      on an EPYC 7763, and no row ran slower in both jobs.

15. **The checks.** Proposed on 2026-09-25, the fifth decision record the owner asked for. Ruled by
    the owner on 2026-09-25, after a review of the proposal. The owner chose to fail closed where an
    RFC lets a decoder choose, and let a verdict entry land when it cites its RFC section and
    carries its mutation results, with no separate ruling per entry. The owner chose the payload
    sources below.

    **The corpora.** Each is a lazy package pinned by hash, fetched by `tools/` and `bench/` and
    never by the library:
    - Silesia, the 12-file corpus at `https://sun.aei.polsl.pl/~sdeor/corpus/silesia.zip`.
    - Canterbury: `cantrbry.tar.gz` and `large.tar.gz` from `https://corpus.canterbury.ac.nz`;
      since 2026-09-29 from the `corpora` release of this repository, a copy of the two tarballs
      that the pinned hashes verify, after canterbury.ac.nz put its site behind a bot-management
      rule that turns Zig's fetch away (every run failed at the fetch from 03:18 UTC that day; the
      copies came through the Internet Archive). The owner ruled the mirror the same day.
    - HTTP-shaped payloads: HTML, JSON, JavaScript and CSS, each cut to 1 KiB, 16 KiB and 1 MiB by
      a tool, from files whose licences let stdx fetch and run them. The owner chose the sources
      on 2026-09-25: the WHATWG HTML Standard's single page (CC-BY 4.0, about 13 MB); the Unicode
      CLDR JSON data (Unicode licence); three.js's `three.module.js` (MIT); and Bootstrap's CSS
      files (MIT), concatenated and repeated to reach 1 MiB. Each comes from its npm tarball where
      it has one, so the hash pins an archive. Bootstrap's 1 MiB piece repeats about 500 KB, a
      distance DEFLATE's 32 KiB window cannot reach and Zstandard's and brotli's can, so its ratios
      favour those two, and each report says so beside the number.
    - Entry 25 adds a literal-heavy text, derived from Silesia's dickens rather than fetched.
    - Entry 45 amends how the benchmarks take the HTTP payloads: a 1 KiB or 16 KiB piece is timed
      as the slices of its 1 MiB piece, in rotation. The checks read the pieces as before.

    **Decoders against the oracles.** `tools/oracle/` runs the same inputs through stdx and through
    every ruled oracle, and requires byte-identical output.
    - Inputs, DEFLATE family: every corpus file, encoded by zlib at every level (0 to 9) and every
      strategy (default, filtered, Huffman-only, RLE, fixed), in all three containers. A seed
      draws windowBits (9 to 15), memLevel (1 to 9), and flush points of every kind zlib offers,
      which put empty stored blocks and odd bit positions in the stream. Once stdx's encoder
      exists, its outputs join the inputs.
    - Inputs, Zstandard and brotli: every corpus file, encoded by the reference encoder at every
      level or quality, with the window, checksum and content-size options a seed draws.
    - Splits: a seed draws the size of each input piece and each output room from a mix of 0, 1,
      2 to 16, 17 to 4096 and the rest, so every stream is decoded one octet at a time somewhere,
      and with empty calls between. At a seeded call, the harness copies the state to another
      address and continues from the copy (invariant 12).
    - Each stream is decoded three ways: stdx's streaming call under the seeded split, stdx's
      whole-buffer helper, and each oracle. Output, verdict and the `consumed` count at `done` must
      agree.

    **Encoders against the reference decoders.** Every stdx encoder output decodes to its input
    through each ruled reference decoder and through stdx's own. Every level, every corpus file, a
    seed's flush points and a seed's splits. Beside the round trip:
    - The same input at the same level and flush points gives the same octets under every split
      (invariant 5).
    - The SHA-256 of each encoder output over the corpora is committed, and must match on macOS
      arm64 and Linux x86_64, in Debug and in ReleaseSafe.
    - `encoded_len_max` bounds every output, incompressible input included.
    - After `Flush.flush`, decoding the output so far gives exactly the input so far.

    **Corruptions.** A seed turns valid streams into invalid ones: flipped bits, from 1 to 8, at
    offsets weighted toward headers and trailers; a cut at every offset for streams under 4 KiB and
    at seeded offsets above; wrong checksums and sizes; header fields set to values the RFC
    forbids (CM, CINFO, FDICT, reserved flags, BTYPE 11, extreme HLIT and HDIST, the reserved bit
    of a Zstandard frame header, WBITS patterns); and octets appended after a valid stream. Each
    input gets a verdict from stdx and from every oracle: accepted with its output, refused, or
    incomplete (input ended first). Then:
    1. stdx accepts and an oracle refuses: a failure, unless a verdict entry allows it.
    2. stdx refuses and every oracle accepts: a failure, unless a verdict entry allows it.
    3. stdx and every oracle accept: the outputs must be identical.
    4. The oracles disagree: the RFC decides, not a vote. Where the RFC says must, stdx does what
       it says. Where the RFC lets a decoder choose, stdx refuses, because it fails closed, and a
       verdict entry records the case.

    A verdict entry lives in `tools/oracle/verdicts.zig`. It names the codec, the shape of the
    input, stdx's verdict, each oracle's verdict, the RFC section, and the decision behind stdx's
    choice. A disagreement with no entry fails the run until an entry is added, and adding one
    is a change to a check, so it carries its mutation results.

    **stdx's verdicts where an RFC lets a decoder choose.** These are the entries known before any
    code:
    - gzip: stdx checks CRC32 and ISIZE, which RFC 1952 §2.3.1.2 lets a decoder skip. It checks
      the header's CRC16 when FHCRC is set (RFC 1952 §2.3.1), which Wuffs skips. It refuses a
      reserved FLG bit, as the same section requires. It ignores FTEXT, MTIME, XFL and OS, and
      skips FEXTRA, FNAME and FCOMMENT without storing them, with no limit on their length but the
      input's.
    - gzip, whole-buffer helper: it decodes every member (RFC 1952 §2.2) and refuses octets after
      the last member that do not start another.
    - zlib: stdx checks FCHECK, CM, CINFO and ADLER32, as RFC 1950 §2.3 requires, refuses FDICT,
      and ignores FLEVEL, which §2.3 allows. It refuses a distance past the window CINFO declares
      (decision 12), on which RFC 1950 is silent.
    - DEFLATE: an over-subscribed code, a code with no end-of-block symbol, and a code-length
      repeat with nothing to repeat are refused. An incomplete code is refused, except the single
      one-bit distance code and the single zero-length distance code that RFC 1951 §3.2.7
      describes. Distance codes 30 and 31 and length codes 286 and 287 are refused when they
      appear, because RFC 1951 §3.2.6 says they never occur.
    - Zstandard: the reserved bit is refused (RFC 8878 §3.1.1.1.1.4) and the unused bit ignored
      (§3.1.1.1.1.3). A frame whose decoded size differs from its Frame_Content_Size
      (§3.1.1.1.4) is refused, as §8 warns. An offset of 0, which a repeat offset can produce
      (§3.1.1.5) and which names no decoded octet (§3.1.1.4), is refused; the RFC does not name
      the case. Content_Checksum is compared when present, and skippable frames are skipped
      (§3.1.2).
    - brotli: every "should be rejected as invalid" of RFC 7932 is a refusal, nonzero padding bits
      included.

    **Fuzzing, with Zig's fuzzer.**
    - In each codec's module, with no oracle: arbitrary input under a split the fuzzer draws. It
      checks that nothing panics, that the invariants' assertions hold, that the fast path writes
      what the checked path writes (decision 16), and, once the encoder exists, that
      decode(encode(x)) is x at every level and flush pattern.
    - In `tools/oracle/`, with the oracles linked: arbitrary input through stdx and every oracle,
      judged by the rules above.
    - The seed corpus is the committed fixtures of each module. A crash or a disagreement the
      fuzzer finds becomes a fixture and a named test. Entry 90 amends this item: each seed is
      written with the module `fuzz_input`, in the form `std.testing.Smith` reads.
    - Zig's fuzzer runs on Linux, so fuzzing runs there, and each step's entry in design §8
      records how long it ran and what it found. Entry 26 amends this item: fuzzing runs on macOS
      arm64 too.

    **Worst cases (invariant 17).** Generators build valid and invalid streams that maximize work
    per octet: a DEFLATE stream of minimal dynamic blocks, each forcing a full table build; a
    Zstandard frame of tiny blocks with new FSE tables; a brotli stream that switches block type
    every symbol. A test build counts table entries written and symbols decoded per octet consumed,
    which is deterministic, and `zig build test` bounds the count. `bench/` reports the octets per
    second on the same streams.

    **Mutations.** Every check lands with its mutations reported as `CAUGHT` or `NOT CAUGHT`
    (CLAUDE.md).

    The alternatives refused:
    - Majority vote among the oracles. Two oracles that share a lenience would outvote the RFC.
    - Following one oracle's verdict. zlib and Wuffs already disagree on the gzip header's CRC16,
      and stdx would inherit whichever lenience it followed.
    - Fuzzing without oracles. It finds crashes, and misses a decoder that accepts what it should
      refuse.

16. **Where a hot loop may leave the checked reader and writer.** Proposed on 2026-09-25, and ruled
    by the owner on 2026-09-25, after a review of the proposal: no safety turned off without a
    measurement and a ruling, and the `input-index` rule at step 3. It resolves the first conflict
    the owner named: fast decoders use table-driven multi-symbol lookups, wide bit buffers,
    word-at-a-time copies that overrun on purpose, and SIMD, while CLAUDE.md sends all parsing
    through a checked reader and all output through a checked writer.

    **The rule.**
    - The checked `codec` reader, writer and bit reader are the reference path. Every codec
      decodes and encodes through them alone, and each codec's checked path lands and passes
      every check of decision 15 before any fast path exists.
    - A fast path is a function this entry names, in the table below. Its caller enters it only
      after checking, once, that at least `input_slack` octets of input and `output_slack` octets
      of output remain. Both are named constants of the codec.
    - Inside, the loop checks the same two margins at the top of every iteration, one compare
      each, and returns to the checked path when either fails. The margins bound the most one
      iteration reads (a refill of 8 octets) and writes (a longest match plus its overrun), so
      every access in an iteration is in bounds by construction.
    - Zig's safety checks stay on (ReleaseSafe). Every slice access is still checked by the
      compiler, and a wide access is written `input[position..][0..8]`, so one check covers 8
      octets. The margin makes those checks predictable branches, and the checks turn a wrong
      margin into a panic instead of a write past the buffer.
    - A fast path writes the octets the checked path writes, on every input. A comptime field of
      the codec's options turns the fast paths off, the tests and the fuzzer build both, and the
      fuzzer runs the two against each other.
    - A fast path copies a long literal run or a long match in chunks of at most
      `chunk_len_max` octets, a named constant, so one iteration's writes stay bounded whatever
      length the stream asks for.
    - Overrun writes stay inside `output`. A call may write any octet of `output`, and only
      `output[0..written]` means anything (decision 11). Reads stay inside `input` and inside the
      history already written (invariant 10).
    - SIMD uses `@Vector` through the same slices. Inline assembly, for carry-less multiplication
      or the CRC32 instructions, takes register operands only, loaded through checked slices, and
      never an address.
    - `@setRuntimeSafety(false)` appears in two places, the brotli command loop, ruled below on
      2026-09-29, and the brotli encoder's parse and writer, ruled below on 2026-11-05; entries 35 and 49 let a caller choose it for the json encoder's token loop and
      for the DEFLATE encoder's loops. An exception needs an A/B of the same function with safety
      on and off on the Linux runners, five runs each over all three corpora, a gain above the 5%
      noise floor, a new row in this entry with the numbers, and the owner's ruling.
    - A lint rule, `input-index`, lands with the `codec` module (design §8 step 3). Outside the
      reader, the writer and the functions below, it refuses an index or a slice bound derived
      from a value the reader produced, as colibri's `peer-index` rule does for peer input.

    **The brotli command loop without Zig's checks.** Ruled by the owner on 2026-09-29, after the
    A/B the rule above asks for: the claim then named `loop_checks`, off against on in one job on
    both runners (runs [36542507833](https://github.com/c4milo/stdx/actions/runs/36542507833) and
    [36542514694](https://github.com/c4milo/stdx/actions/runs/36542514694), at 0957f69). The N2
    decodes the command-heavy files 1.10 to 1.22 times as fast without the checks, 1.11 and 1.12 at
    the corpus's median, the 1 KiB bodies 1.03 to 1.06, whose time is the header's, and the
    all-literal text 1.04; an EPYC 9V74 1.10 at the median, css-1m 1.31 and E.coli 0.90. The
    proposal came after the by-construction work decision 17 puts first (design §8 step 12): the
    straight loop in a frame of its own and the cuts around it.
    - Every function under `decoder_fast.run`, the straight loop, the chain and what they inline,
      runs with `@setRuntimeSafety(false)`: no bounds, overflow or `unreachable` check, the loop's
      own assertions among them. The margins and the per-write checks of this entry and decision 32
      stay, as does the checked path, which every refusal still reaches.
    - The claim `unchecked_loop` of `src/compress/brotli/claims.zig` holds it, on by default. Off, the checks
      return: bench-brotli prices them in each run, and the tests and the fuzzer compare both
      settings with the checked path.
    - Decision 24's measures, once ruled, cover this loop as they cover the assembly loops.

    **The brotli encoder's parse and writer without Zig's checks.** Proposed on 2026-11-05, after
    the owner asked for this entry the same day, and ruled by the owner the same day after the
    measurement below: on by default. It names the functions of
    level 1 (entry 62) that run with `@setRuntimeSafety(false)` when `EncoderOptions.unchecked_loops`
    is on: the shared match finder's parse, through `Level.runtime_safety`; the `Commands` methods
    that record a match and its literals; and the meta-block writer's loops over commands and
    literals. Their room checks stay: `check_space` before each command and each chunk of
    literals, and the bit writer's `put`, which keeps its assertions.
    - The measurement. Run [42153595323](https://github.com/c4milo/stdx/actions/runs/42153595323),
      at 71ab85b, times both settings beside Google's quality 1 in one job on each runner. The
      N2 encodes 1.05 to 1.22 times as fast without the checks, 1.16 at the median; an EPYC 7763
      1.04 to 1.29, 1.16 at the median. Under callgrind on the M1 the checks are 23% to 27% of
      level 1's instructions.
    - The checked path stays the reference. A test requires both settings to write the same
      octets for every input it codes, and `differential-brotli-encode` holds the hashes.
    - What it leaves. Unchecked, level 1 is 0.61 to 1.52 of Google's speed on the N2, 0.74 at
      the median, and 0.45 to 1.35 on the EPYC 7763, 0.61 at the median.

    **DEFLATE's tail takes words and chunks while the input and the room hold them.** Proposed on
    2026-10-04, after the split of design §8 step 7, and ruled by the owner the same day, who read
    this text before any code and approved it as written. It amends this entry for one function,
    the DEFLATE tail loop (`fast_step.decode_tail`), as decision 32 amended it for the brotli
    command loop.
    - The cost it removes. The symbol loop's output margin, 258 plus 16, leaves the last 274
      octets of a call's room to the tail: 27% of a 1 KiB body decoded into a buffer of its own
      length. The tail refills its bit buffer an octet at a time and copies each match an octet at
      a time. With S13, on the N2, one dynamic member of html's 1 KiB slices takes 11,152 cycles
      into a buffer of its own length and 9,943 into one with room past it, where libdeflate
      takes 10,801 and 10,353. valgrind counts 2,273 of the member's 26,721 instructions in the
      tail's copies and 771 in its refills.
    - The rule, for the DEFLATE tail loop alone:
      - A refill takes one 8-octet load while at least `input_slack` octets of input remain, which
        one compare a refill checks, and whole octets one at a time after that, as now.
      - A match copies in chunks (S4) while the room holds what the copy stores: its length
        rounded up to a whole chunk, and at least the two chunks it writes first. One compare a
        match checks that. With less room the match copies an octet at a time, as now, and a
        match longer than the room goes to the checked path, as now.
      - A literal stores one octet and checks the room for one, as now.
      - Zig's safety checks stay on. Each wide access is a slice of the length it reads or stores,
        taken after the compare that admits it.
      - The symbol loop keeps its margins and its code, the assembly of decision 29 included.
      - A claim of decision 14 holds it, S15, on by default. Off, the tail refills and copies an
        octet at a time; the tests and the fuzzer compare both settings with the checked path.
      - Each compare has a test that decodes a stream into every room up to its length, and from
        every input length.
    - The measurement that admits it: two paired bench-deflate jobs a runner. Entry 45's rows of
      1 KiB slices run ahead by more than their spread in both jobs, and no file runs behind by
      more than entry 20's floor.
    - The alternatives refused: the tail as it is; a smaller output margin for the symbol loop,
      which would put checks at each write into the loop every large file runs and into the
      assembly; and slack the caller provides, which this entry refused.

    **The fast paths, with the measurement each must show.** The DEFLATE rows exist since design
    §8 step 7, which records their A/Bs. Each row's numbers are filled in by the step that writes
    it, and a row whose A/B does not beat the checked path by more than the noise is deleted with
    its code.

    | Function | Step | Input slack | Output slack | Measurement that admits it |
    |---|---|---|---|---|
    | DEFLATE symbol loop (S1, S2) | 7 | 8 octets, one refill per iteration | 258 plus 16 | Throughput against the checked path on all three corpora: a median of 11.68 times on the N2 and 9.29 on the EPYC 7763 in step 7 |
    | DEFLATE and brotli match copy (S4) | 7, 12 | none | 258 plus 16 for DEFLATE; `chunk_len_max` plus 16 for brotli | As above |
    | DEFLATE code lengths, in a dynamic block's header (S13) | 7 | 8 octets per refill | none: the lengths go to the state's array, whose size is fixed | Throughput with the loop over main's without it, the change after its base in one job (entry 20), at cbb1353 against 9f728fe (runs [37244993630](https://github.com/c4milo/stdx/actions/runs/37244993630) and [37244996296](https://github.com/c4milo/stdx/actions/runs/37244996296)): entry 45's rows of 1 KiB slices 1.41 to 1.46 on the N2 in both jobs, 1.38 to 1.44 on an EPYC 9V74 and 1.39 to 1.46 on an EPYC 7763; its rows of 16 KiB slices 1.10 to 1.17, 1.10 to 1.15 and 1.11 to 1.16; and none of the 39 rows slower on any of the three |
    | DEFLATE tail loop (S15) | 7 | none: a refill takes 8 octets while 8 remain, and one at a time after | none: each write checks the room it stores into | Throughput with it over main's without it, the change after its base in one job (entry 20), at d8eb2e8 against c33aab1 (runs [37254086506](https://github.com/c4milo/stdx/actions/runs/37254086506), [37254088899](https://github.com/c4milo/stdx/actions/runs/37254088899) and [37257457811](https://github.com/c4milo/stdx/actions/runs/37257457811)): entry 45's rows of 1 KiB slices 1.06 to 1.07 on the N2 in three jobs, on an EPYC 9V74 and on an EPYC 7763; its rows of 16 KiB slices 1.01 to 1.02; and one file slower in one job, E.coli at 0.95 on the 9V74, which the objects' comparison of design §8 step 7 shows as placement |
    | Zstandard literal decoding, four streams (Z1, Z2) | 11 | 8 octets before each stream's position, read backward | none: literals go to the state's literal buffer, whose size is fixed | As above |
    | Zstandard sequence execution (Z4) | 11 | none | `chunk_len_max` plus 16 | As above |
    | brotli command loop | 12 | 8 octets per refill | `chunk_len_max` plus 16 | As above |
    | brotli code lengths, in the header | 12 | 8 octets per refill | none: the lengths go to the state's array, whose size is fixed | Throughput against the loop off, two N2 jobs a side at 442ea0c against d478f94 (runs 36503381259 and 36503386029 against 36501231721 and 36501237307): the 1 KiB HTTP bodies +2.7 to +4.0%, json-16k +2%, xargs.1 +3 to +5%, no file behind by more than 1% in both; the x86-64 jobs drew different CPUs. The experiment the owner allowed on 2026-09-28; the owner approved the row on the N2 numbers the same day, and the x86-64 pair follows from the workflow's `base` input |
    | Every encoder's bit writer (E5) | 9, 13, 14 | none | 8 octets | Encode throughput against the checked writer |
    | JSON encoder token loop (J11) | 18 | none: an item's octets are its own slice, read inside it | none: it checks the room an item takes before it writes the item | Throughput of batches against every item through `run` in encoder.zig, over bench-json's workloads |
    | JSON encoder token loop with runtime safety off, at the caller's choice (J11, decision 35) | 18 | as J11 | as J11 | Throughput with safety off over on in the loop's two files, run [36515654643](https://github.com/c4milo/stdx/actions/runs/36515654643): CLDR's texts 1.071 and qlog's records 1.053 on the N2, 1.057 and 1.089 on the EPYC 9V45 |
    | DEFLATE encoder's match finder, appender and symbol writer with runtime safety off, at the caller's choice (decision 49) | 9 | none: the matcher reads its own window | none: the appender's block, and the writer's 8 octets (E5) | Throughput with safety off over on in the encoder's five inner files, the probe after its base in one job, run [38172161400](https://github.com/c4milo/stdx/actions/runs/38172161400): levels 1, 6 and 9 at 1.049, 1.044 and 1.067 at the median on the N2 and at 1.044, 1.037 and 1.050 on a Xeon 8573C; since then each bench-deflate report's `stdx unchecked` column beside `stdx` |
    | JSON decoder token loop (J10) | 18 | none: it checks a token's octets are there before it reads them, and a string's a block of 16 at a time, or of 32 in the AVX2 variant object's walk (entry 47) | 16 octets, and 32 in that walk: a string's last block, stored past its end | Throughput of batches (decision 33) against every token through `run` in decoder.zig, over bench-json's workloads |
    | DEFLATE encoder's level 6 lazy loop in aarch64 assembly (decision 53) | 9 | none: every position lies below the window's end less the lookahead, and a match's compare reads inside the window | none: each symbol goes below the block's room, which the loop tests at each position | Throughput with the loop over main's without it, the change after its base in one job (entry 20), at be101d8 against 5fd03aa (runs [40261381739](https://github.com/c4milo/stdx/actions/runs/40261381739) and [40261383705](https://github.com/c4milo/stdx/actions/runs/40261383705)): level 6 at 1.064 and 1.068 at the median on the N2, 36 rows faster in both jobs and none slower |
    | base 64 encoder's whole groups (`fast.encode_groups`, decision 68), 24 octets a vector step (`fast_vector.zig`) | none | none: it counts its groups and its steps once from the input's length | none: it counts its groups once from the output's room | Throughput against the checked path, Rust's base64 crate and Go's encoding/base64, `bench-base64` on the runners: decision 68's table |
    | base 64 decoder's whole quanta (`fast.decode_quanta`, decision 68), 32 letters a vector step (`fast_vector.zig`) | none | none: it counts its quanta and its steps once from the input's length, and stops at the first it cannot take whole | none: it counts its quanta once from the output's room | As above |

    The alternatives refused:
    - The checked reader and writer everywhere, with no fast path. It is the simplest, and
      colibri's survey shows what it gives up: Wuffs, which has a fast path, decodes at 1.5 to 1.9
      times zlib's speed, and the decoders without one run at zlib's speed or below.
    - Raw pointers with safety off in every hot loop, as C decoders do. It is the fastest, and a
      wrong margin becomes memory corruption. That is the class of CVE-2016-9841 and
      CVE-2022-37434 in zlib's decoder, which colibri's survey lists.
    - Slack the caller provides: buffers that carry extra octets past the length they report. It
      changes every caller's contract, and it breaks the output room of one octet h11 asked for.

17. **Assertions in production, and what they cost in the inner loops.** Proposed on 2026-09-25, to
    resolve the second conflict the owner named. Ruled by the owner on 2026-09-25, after a review of
    the proposal: no assertion per symbol in a fast path, and a proposal whenever the safety checks
    cost more than 5% on any corpus.

    **What stays on.** The build offers Debug and ReleaseSafe only. In ReleaseSafe the compiler
    keeps three kinds of check: slice bounds, integer overflow, and `unreachable`, which is what
    `std.debug.assert` compiles to. stdx adds its own assertions, about two per function. One
    exception stands, ruled under decision 16 on 2026-09-29: the brotli command loop runs without
    them, its margins and per-write checks in force.

    **Where assertions live.**
    - At every public call's entry and exit: the state is valid, `input` and `output` do not
      overlap, the counts are inside the slices, and the status matches the counts (invariants 7
      and 8).
    - At every fast path's entry and exit: the margins hold, and the bit buffer holds at most 64
      bits.
    - Once per block: a built table's counts sum to what the code lengths say, and a block's
      decoded length fits what its header declared.
    - None per symbol and none per copied octet inside a fast path. The checked path may assert
      per symbol, because it runs only for the last octets of a call, within the fast path's
      margins.
    - Arithmetic in the inner loops uses `usize` positions and a `u64` bit buffer, so the
      overflow checks the compiler keeps are branches that never fire. The wrapping operators
      appear only where the format itself wraps: CRC and Adler arithmetic, and hash multiplies.

    **The measurement,** made by each codec's fast-path step on the Linux runners, and written
    into this entry:
    1. The same benchmark built ReleaseSafe and ReleaseFast. The difference bounds the cost of
       every safety check together. ReleaseFast is a measuring device only, and never offered to
       a caller.
    2. A test build that counts the assertions executed per octet decoded. The count times the
       `docs/costs.md` row for a predicted branch prices stdx's own assertions apart from the
       compiler's checks.
    3. When the first measurement shows more than 5% on any corpus, the entry says which checks
       cost it, and proposes either moving assertions out of a loop or an exception under decision
       16. The owner rules on either.

    **brotli's measurement, 2026-09-28**, at 7520761 in run
    [36487926168](https://github.com/c4milo/stdx/actions/runs/36487926168): built ReleaseFast, the
    decoder runs at a median of 1.17 of its ReleaseSafe speed on the N2 and 1.23 on the EPYC 9V74,
    and at up to 2.40 on the 1 KiB HTTP bodies, past this entry's 5% (design §8 step 12). The owner
    ruled the same day on the route: remove the cost by construction first, rewriting the hot code
    so the compiler proves its bounds and writes nothing it need not, with every check still on;
    measure on the runners; and propose an exception under decision 16 only for what remains.

    **json's measurement, 2026-09-28**, counted with perf's counters on the N2 in one run of each
    build, not decision 20's five (design §8 step 18). Built ReleaseFast, bench_json's stdx takes
    16% to 18% fewer cycles a token decoding CLDR's texts and qlog's records, and 29% to 36% fewer
    encoding them (runs [36508599164](https://github.com/c4milo/stdx/actions/runs/36508599164)
    and [36508601413](https://github.com/c4milo/stdx/actions/runs/36508601413)), past this entry's
    5%. With stdx's own assertions turned off and the compiler's checks on, it takes 1% to 3% fewer
    decoding and 6% to 10% fewer encoding (runs
    [36509679849](https://github.com/c4milo/stdx/actions/runs/36509679849) and
    [36509681736](https://github.com/c4milo/stdx/actions/runs/36509681736)): the rest is the
    compiler's bounds and overflow checks. With safety off in the files of claims J10's and J11's
    token loops alone, it takes 13% fewer cycles decoding and 11% to 12% fewer encoding (runs
    [36511601584](https://github.com/c4milo/stdx/actions/runs/36511601584) and
    [36511603467](https://github.com/c4milo/stdx/actions/runs/36511603467)). The json fast paths
    take the route the owner ruled for brotli's. Construction took the decoder loop's share first:
    it reads and writes slices whose lengths the compiler knows, where indices into the whole input
    and output cost each access a check (design §8 step 18). The owner ruled on 2026-09-28: once
    construction has taken what it can, propose an exception under decision 16 for the token loops
    of claims J10 and J11, with the A/B that entry asks for.

    **The DEFLATE encoder's measurement, 2026-10-11**, at 0b53229 in run
    [38170242086](https://github.com/c4milo/stdx/actions/runs/38170242086), both builds in one
    job: built ReleaseFast, the gzip encoder runs at a median of 1.095, 1.052 and 1.114 of its
    ReleaseSafe speed at levels 1, 6 and 9 on the N2, and of 1.077, 1.039 and 1.055 on an EPYC
    9V45, past this entry's 5% at levels 1 and 9 on both and at level 6 on the N2. Construction
    came first there too: level 6's search (entry 48) took a quarter of its instructions with
    every check on. Entry 49 holds the A/B entry 16 asks for and the owner's ruling.

    **regex's measurement, 2026-11-23**, on x86-64 Linux 6.18 in a cloud container, by a driver
    built for the baseline CPU in turns (design §8 part 22n). Built ReleaseFast, rebar's
    unstructured log ran at 1.80 times its ReleaseSafe speed, the lexer at 1.21, `Sherlock Holmes`
    at 1.20, `\p{L}{8,13}` at 1.17 and `(?i)Sherlock Holmes` at 1.07, past this entry's 5%. Under
    ReleaseSafe the log's pass took 7.07 million instructions, and under ReleaseFast 5.10 million.
    - The backtracker's checks are not most of it. With safety off in its functions and in
      `step_ranges`, as an experiment, a pass took the ReleaseFast build's instructions, and the
      row ran at 47 MB/s in place of 44, where ReleaseFast ran it at 77. Cachegrind counted the
      same branches mispredicted in both, and the frame pointer and the memory's placement each
      moved the row by 2% or less. What takes the rest is not yet known.
    - The checks of a step went by construction first: the backtracker's helpers are inline, a
      visited pair's bit is a sum of u32 values, and `step_ranges` asserts nothing per octet.
    - bench-regex holds no ReleaseFast program, as bench-deflate does, so the runners have no
      measure of it yet.

    **The DEFLATE encoder's writer, ruled by the owner on 2026-10-17.** The store loop of
    `write_symbols_stored` asserted each pair's two code entries, against the rule above. The
    checked path keeps those assertions. Once a coded block, `check_entries` requires code bits for
    each length and distance code the block counts, and as many lengths as distances. The store
    loop no longer checks that a value lies in its entry's range. A test of
    `encoder_block.zig` proves that each value gets the code whose range holds it. Design §8
    step 9 holds the pairs.

    **Amended by the owner on 2026-10-12, on the wrapping operators.** The rule above kept them
    for where the format itself wraps. The DEFLATE encoder holds others, which landed with its
    steps (design §8 step 9), each where a bound shows the sum cannot overflow and a checked add
    costs a branch that never fires. The rule now reads: a wrapping operator may stand where the
    format wraps, or where a bound stated beside it shows the sum cannot overflow, asserted at
    comptime where a constant gives the bound. The ones that stand so:
    - The appender's three counts of a block's symbols (`Appender.literal`, `Appender.pair`): a
      block holds at most `block_symbols_max` symbols, and a comptime assert requires that many
      and end-of-block's one to fit a count's 16 bits.
    - The chain walk's count of candidates (`Walk.step`): the walk stops at its budget, at most
      `candidates_max`, which fits the count's 16 bits.
    - The tail walk's sum of a link and its `shift` (`best_by_tail`): a link is a position of
      the window, 16 bits, and the shift is less than a match's length.
    - A block's coded bits (`coded_bits`): each count times its code's length and extra bits,
      summed over a block's symbols, which a comptime assert requires to fit 32 bits.
    - The block checks' vector sums (`encoder_split_price.zig`): a block's counts sum to
      `total_max` at most, so no lane wraps, neither a count's 16 bits nor a product's 32, and
      each difference is of counts that are part of the counts they are taken from.
    - The counts of the 3-octet matches a block takes (`Three.tally`, entry 50): a block holds
      at most `block_symbols_max` symbols, each a match of three octets at most, and a comptime
      assert requires three times that many to fit a count's 16 bits.
    - The two differences of positions that tell how far a 3-octet candidate lies (`probe`,
      entry 50): the table names a position before the one asked about, or 0, and that one is
      not 0, as a block that takes these matches follows a block with a literal and a slide
      leaves the position past `window_len` less the lookahead.
    - The brotli encoder's counts of a meta-block's symbols (`Commands.add_literals`,
      `Commands.record`, entry 62): a meta-block holds at most `encoder_meta_block_len_max`
      literals and `encoder_commands_max` commands, and a comptime assert requires each to fit a
      count's 16 bits. They cut 1% of level 1's instructions on alice29.txt.
    - Made plain adds, the five of the first three cost the default build 1.2% to 4.9% of level
      1's instructions on the M1 over seven rows, up to 2.5% of level 6's and up to 2.8% of
      level 9's, x-ray the most at each. With entry 49's choice off they cost nothing.
    - The alternative refused: the five as plain adds, which follows the rule as it was written
      and pays those instructions in every default build.

    The alternatives refused:
    - Safety off in the hot functions only, with `@setRuntimeSafety(false)`. It turns every
      assertion there into an assumption the optimizer relies on, which is the opposite of a
      check. Decision 16 admits it only function by function, with a measurement and a ruling.
    - A build option that turns assertions off for callers. A caller would ship with it off, and
      the invariants would stop being checked where it matters.
    - Assertions per symbol in the fast paths. On a 1 MiB body, that is millions of branches per
      call to check what the margin already proves.

18. **XXH64, which RFC 8878 defines by reference.** Proposed on 2026-09-25. Ruled by the owner on
    2026-09-25, after a review of the proposal: read xxHash's specification document. A Zstandard
    frame's Content_Checksum is the low 32 bits of XXH64 with seed 0 (RFC 8878 §3.1.1). RFC 8878
    cites xxHash by a URL and gives no algorithm, and no RFC defines it. Decision 9 allows the RFCs
    alone.

    Proposal: read xxHash's own specification document (`doc/xxhash_spec.md` in
    github.com/Cyan4973/xxHash), which is a specification in prose and not an implementation's
    source. Copy it unmodified into `docs/specs/`, pinned by commit and SHA-256 like the RFCs, and
    check stdx's XXH64 against libzstd's checksums through the oracle.

    The alternatives refused:
    - Skipping the check. It is what decision 4 names as a defect of Zig's DEFLATE decoder.
    - Reading libzstd's or xxHash's source. Decision 9 forbids it.

19. **Every check that needs no fixed machine runs on each push to main.** Ruled by the owner on
    2026-09-25, during the review of entries 11 to 18, as colibri's decision 47 rules it for
    colibri.
    - `tools/ci.sh` runs the lint, the tests, the graph check and the oracle checks, and writes a
      report. `.github/workflows/main.yml` runs it on a hosted runner on each push to main. A new
      check joins `tools/ci.sh`, never the workflow file, so CI and a person run the same thing.
    - Entry 20 amends this item. Published numbers were to come from a machine of the owner's; the
      owner then ruled that costs, benchmarks and fuzzing run on the hosted runners too, in jobs of
      their own.
    - Both land with design §8 step 2.
    - Entry 26 amends this item: `main.yml` runs `tools/ci.sh` on three runners, macOS arm64 among
      them.
    - Amended on 2026-12-23: a new commit on a pull request cancels the runs of its older commits.
      Those runs held hosted runners that newer commits waited for. A run on main is never
      cancelled this way.
    - Amended on 2026-12-29, after the owner asked for a faster CI and for test impact analysis, which
      runs only the tests that a change can affect. In runs 52573504355, 52585273642 and 52603632880, a
      job took 49 to 66 minutes, with every check one after another.
      - `tools/ci.sh` groups its checks in five parts: tests, native, proofs, fuzz and oracles. Each
        part has a job of its own on each runner, and all of them run at once.
      - The short fuzz pass fuzzes one module on each core at once. Zig 0.16.0 uses one thread for a
        pass with a limit of runs, so the pass left three of the four cores idle.
      - Zig has no command that lists the tests that a change affects. Its build cache gives the same
        result: a test program that passed runs again only when a file that it is built from changed.
        `zig build` gives each run a new seed, which makes every test run again, so `tools/ci.sh` passes
        one seed.
      - A run on main starts with no compiled output, runs every check, and keeps Zig's cache. A pull
        request starts from the newest cache of main, so it skips a test or a model check that passed on
        main with the same bytes. Any other program runs every time, such as the fuzz runs, the
        Lean proofs and the differential checks against the oracles. A run on main never reads the cache,
        so a wrong entry cannot hide a failure there.
      - The hosted runners of one architecture have different CPU models, and a program
        that Zig builds for the CPU of one runner is of no use on another model. In run 52617697905, five of eight jobs got a cache from another model. So
        `tools/ci.sh` names one model for each architecture in `STDX_CPU`, which `build.zig` reads. The
        part native runs the unit tests and the short fuzz pass built for the CPU of the runner, and a
        pull request does not run it. `differential-checksum` builds without the variable too, because it
        compares stdx's detection of the CPU with Zig's. The programs of the benchmarks still build for
        the baseline CPU of the architecture (decision 75).
      - Each run on main keeps about 3 GB, and GitHub holds 10 GB of caches for a repository. So a job on
        main deletes the older entries.
      - The longest job of a pull request that changes no source of the library took 7.4 minutes, in run
        52625500798. With no cache, as on main, the longest job took 22.5 minutes, in run 52621215453,
        which had no part native. Both are the fuzz part on x86-64.

    The alternative refused: every check run by hand, with each step's entry recording what was run.
    A check nobody runs between steps drifts, and the owner asked for CI.

20. **Costs, benchmarks and fuzzing run on GitHub's hosted Linux runners.** Ruled by the owner on
    2026-09-25, when asked which Linux machine decision 10 needs. It amends entry 10, which asked
    for a machine written down beside the numbers, and entry 19, which kept published numbers off
    the hosted runners.
    - The jobs run on pinned runner labels, never `ubuntu-latest`: `ubuntu-24.04` for x86-64 and
      `ubuntu-24.04-arm` for aarch64, both free for a public repository, with 4 virtual CPUs and
      16 GB each. Both architectures are measured, so both checksum paths of decision 14 are.
    - Entry 26 amends this item: since 2026-11-19, the jobs run on `ubuntu-26.04` and
      `ubuntu-26.04-arm`.
    - A hosted runner is a virtual machine on shared hardware. Its CPU model can change from one
      run to the next, other tenants load the host, nobody pins a governor, and it may expose no
      performance counters. So the method changes in four ways:
      - Every comparison happens inside one job. stdx and each baseline run on the same virtual
        machine in the same run, interleaved candidate by candidate, so a slowdown lands on all of
        them alike. A result is a ratio against a baseline in that job. An absolute number from one
        run is never compared with another run's.
      - Each report records the runner label, the image version, the CPU model and core count from
        `/proc/cpuinfo`, the kernel, the Zig version and the run's URL, and is committed under
        `bench/` with that record.
      - The noise floor is the larger of 5% and the spread the job measured for that candidate. A
        claim of decision 14 must beat it, in the same job, on both architectures it applies to.
      - `docs/costs.md` is filled from one named run per architecture, in nanoseconds. Cycles are
        filled only where the runner exposes the counters, and marked unavailable otherwise.
    - Fuzzing runs in scheduled jobs of fixed length per target, within the runner's job time
      limit. The corpus a run grows is kept between runs, and a finding becomes a committed
      fixture and a named test (decision 15).
    - Entry 26 amends this item: fuzzing runs on macOS arm64 too. The costs and the benchmarks stay
      on Linux.
    - Amended by the owner on 2026-09-28, for [issue 13](https://github.com/c4milo/stdx/issues/13)'s
      losing DEFLATE files and again for the brotli decoder, in two ways. A change may stay when
      it beats the target files' own run-to-run spread in two jobs and costs no other file more
      than the larger of its spread and 1% in both, in place of the 5% floor above; the 1% is for
      the shifts of code placement, which measured 0.6 to 1.0% on 1 MiB files whose decode never
      ran the changed code. And a temporary `perf-*` branch may run the bench workflow for a
      change's A/B, deleted once its numbers are recorded. The x86-64 runner draws a different CPU
      from run to run, four models on 2026-09-28, and a ratio against Google's brotli differs by
      12% between two of them, so the workflow's `base` input benchmarks the change's base first
      in the same job, and an x86-64 pair counts only when one job holds both.
    - Amended by the owner on 2026-09-29, after design §8 step 18's UTF-8 run: a file that moves
      past the larger of its spread and 1% in both jobs counts as placement, neither the change's
      loss nor its gain, when the bench program built at both commits runs that file on code
      identical apart from its addresses. The change is then judged on the code it touches. The
      proof builds the benchmark for the runner's target at both commits with `zig build-exe` and
      the module flags `build/` gives it, the C baselines replaced by stand-ins, and compares every
      function with its addresses masked; a file whose path runs a function that differs still
      counts. There, `content_len_vector` shrank by 52 octets and moved the 167 functions after
      it, the walks among them, by 48 or 52 octets: on the N2, five text files lost 1.2% to 4.3%
      in both runs and bible.txt encoded 12% to 15% faster, on the walks' unchanged instructions.
      The alternatives refused: counting such a move as a loss on its architecture, which blocks a
      change for where the linker placed code the change did not touch; and reading "every job"
      across both architectures alone, which lets a real loss on one of them pass.
    - Amended by the owner on 2026-09-30, after design §8 step 12's header cuts for the small
      bodies: a file whose ratio to the baseline moves past the larger of its spread and 1% in
      both jobs is not the change's loss when stdx's own speed on that file stays within its
      spread in every job and the baseline's speed moved instead. The proof splits the move into
      both decoders' speeds, the change phase's over the base phase's, in every table of the job
      that times them. There, E.coli's ratio to Google's brotli fell 1.4% and 1.5% in both N2 runs
      of the cuts (36648491985 and 36648500622), and 1.8% and 2.0% in the fill's own pair, because
      Google's decoder ran 1.4% to 2.3% faster in the job's second phase; stdx's E.coli speed moved
      under 0.4% in the decoding table, the fast path's and the ReleaseFast table, where Google's
      own speed held within 0.3%. The alternatives refused: a one-time exception, which leaves the
      next change to argue the same case; and holding the change for a third pair, which would
      time Google's second phase again.
    - Amended by the owner on 2026-09-30, after the brotli benchmark's detection fix: a change to a
      benchmark's harness alone, with the library's functions identical apart from their addresses
      on a runner, is judged there on the library, so the harness's own functions are not the
      function that differs of the placement amendment above. There, the harness stopped running
      `codec.Features.detect()` for each decode (13dc23a): x86-64's small bodies gained 7% to 62% in
      both jobs of runs 36676450570 and 36676457924, while on the N2 xargs.1 fell 1.5% and 1.6%, its
      library functions identical, stdx's unchanged checked path moving the same 1.1% to 1.3%, and
      only `run_once`, two instructions shorter, differing. The alternatives refused: landing it as
      a one-off, which leaves the next harness change to argue the same case; and holding it, which
      keeps charging stdx a cost a caller pays once.
    - Amended by the owner on 2026-09-30, after the brotli decoder's context map loop: a change that
      only moves code, every function's body the same apart from its addresses, need not win; it
      lands when its pair shows no loss past placement, and a change measured on top of it is judged
      on its own code. There, the context map loop won on both runners and lost world192.txt on the
      N2 on hot code it had only moved; 3abeeda started the decoder's hot functions on 64-octet
      lines, as the json module's kernels are, and its pair (runs 36733153860 and 36733165581) moved
      no file in both jobs. The alternatives refused: amending the placement rule for files whose
      changed function runs only in the header, which leaves every later change moving the hot
      loops; and holding the map loop.
    - Amended by the owner on 2026-09-30, after design §8 step 11's fill of repeated blocks: a
      change whose code no corpus file runs is judged on a probe, inputs that run that code, which
      a branch that never lands adds to the benchmark beside the corpus, in the base and the
      change alike. The change stays when the probe's inputs win past the larger of their spread
      and 1% in two paired jobs on each architecture, and no corpus file loses by its ratio to the
      baseline in both. There, libzstd writes no repeated block (RFC 8878 §3.1.1.2.2) for any
      corpus file at level 3, so no file ran the fill that `codec.fill` took over; the probe's
      1 MiB of zeros decoded at 3.40 and 3.04 times its speed on the N2 and at 1.79 and 1.78 on an
      EPYC 7763, in runs 36669197603 and 36669203656. The alternatives refused: keeping the
      probe's inputs in the benchmark for good, which times inputs outside decision 15's corpora in
      every run; and leaving the fill as it was, an octet at a time on Linux for every repeated
      block.
    - Amended by the owner on 2026-10-03, after design §8 step 18's walk of the grammar: a file
      that moves past the larger of its spread and 1% in both jobs also counts as placement when
      callgrind counts the functions that differ at under 1% of the file's instructions at both
      commits, and every other function the file runs is identical apart from its addresses.
      There, the walk rewrote `take`, which every decode runs, so the amendment of 2026-09-29
      exempted no file. On the N2 three hex strings of 512 KiB lost 1.2% to 3.3%, and alice29.txt
      as a string 2.1% and 2.2%, in both runs (37162989866 and 37162995161). callgrind counted
      688,756 and 688,757 instructions a hex decode at the two commits, 316 and 424 of them in
      `take`, and 528,014 and 528,042 for alice29.txt, 268 and 308 in `take` and 527,440 in
      `copy_rest`, identical. In the same jobs the candidate with the token loop off, whose code
      is unchanged, lost 1.9% to 2.9% on the three hex rows, and the 39 hex rows' geometric mean
      held at 0.999 and 0.995. The alternatives refused: a third pair, which this binary's layout
      would repeat; and holding the walk for a layout that keeps those four rows.
    - Amended by the owner on 2026-10-04, after design §8 step 18's stack on an escape's
      instructions: a row that moves past the larger of its spread and 1% in both jobs counts as
      the branch predictor's, neither the change's loss nor its gain, when the runner's counters
      put the move in branch misses and the change altered no branch of the code the row runs.
      The proof counts the row's cycles, instructions and branch misses at both commits with
      bench-json's `--profile` on the runner, a probe branch adding the row to the profile's list
      where it is not there, and compares the branch instructions of each function that differs
      in the bench program built at both commits. There, 3b2105b took two vector instructions
      out of the block loop of the encoder's walk and left the function's 177 branch
      instructions as they were. On the N2 bible.txt as a string encoded at 0.938 to 0.958 of
      main's speed in four jobs: on 7% fewer instructions, an encode took 10,220 branch misses
      against 7,093 and 649,002 cycles against 621,586, while the same commit took the decoder's
      misses on that text from 12,389 to 7,826. The x86-64 runners expose no counters, so the
      rule exempts no row there: the owner landed the stack with an AMD EPYC 7763's rows below
      main recorded in the design, beside the baselines, which moved past their own floors on up
      to 41 of 60 rows in the same jobs. The alternatives refused: keeping the compare on aarch64
      alone, which gives up an AMD EPYC 9V45's encoding gains of 4% to 18% and leaves the N2's
      row as it is; and holding the stack for a form that loses no row on any CPU drawn, which
      no measurement found, since each change to these loops moved the predictor on some row.
    - Amended by the owner on 2026-10-04, after design §8 step 9's read of short chains: a row
      that moves past the larger of its spread and 1% in both jobs counts as placement when a
      null build of the change moves that row as far on the same CPU model. A null build holds
      the change's code behind a test that never holds, so every file runs the base's
      instructions, and the code beside them sits where the change puts it. It is paired with
      the base as the change is, on a branch that never lands. There, the read added 20
      instructions on aarch64 to level 6's lazy loop, the one function that differs, and on the
      N2 five rows ran 1.0% to 2.8% slower in both runs (37243295479 and 37243297116): css's
      16 KiB slices at 0.982 and 0.989, fields.c at 0.974 and 0.981, grammar.lsp at 0.972 and
      0.983, kennedy.xls at 0.985 and 0.980, and nci at 0.990 and 0.989. The null build ran
      those rows at 0.994 and 0.982, 0.992 and 0.984, 1.009 and 0.981, 0.990 and 0.985, and
      0.992 and 0.989 (runs 37242315624 and 37242317768), level 6 at 0.993 and 0.991 of main's
      speed at the median, and five other rows more than 1% slower in both runs; at level 1,
      whose code no build changed, bible.txt ran at 0.981 and 0.982. The owner ruled the five
      rows placement on those numbers. The alternatives refused: landing the five rows as losses
      the owner accepts, which leaves the next change to that function the same question; and
      holding the read for a form that loses no row on the N2, when a build that changes no
      instruction a file runs moves the rows about as far.
    - Entry 45, ruled by the owner on 2026-10-04, changes the rows the rule reads: a 1 KiB or
      16 KiB HTTP body is timed as the slices of its 1 MiB payload, in rotation, where a row
      repeated one file. A small-body row of a report published before it compares with none
      after it, and the rule still reads the rows of the seven files of 256 KiB or less that a
      row repeats.
    - Amended by the owner on 2026-11-19, when asked which versions the README's charts compare:
      - Each report names the version of every baseline it times, beside the record above.
        `bench/run.sh` reads each from what builds the baseline: the URL `build.zig.zon` pins, the
        crate's `Cargo.lock`, and the rustc and the Go that build it. A chart reads the versions
        from its report.
      - The Rust and Go baselines build with pinned toolchains, so a new runner image cannot move
        them. Each crate's `rust-toolchain.toml` names its Rust release, and each Go module's
        `toolchain` line names its Go release. Before, the image gave rustc 1.100.0 on
        `ubuntu-24.04-arm` and 1.99.1 on the other images. It gave encoding/base64's baseline Go
        1.24.13 on `ubuntu-24.04` and 1.26.11 on the others.
      - The alternatives refused: a table of versions in the README, which can differ from the
        runs after a pin changes; and the image's toolchains, which a new image moves.
    - Ruled by the owner on 2026-11-27, when the regex branch went to main: the branch goes to
      main with seven rows slower in all four jobs, and the owner accepts the trade. The branch at
      `d2d9fef` against `fdfbb70` ran 36 rows faster in all four jobs and 7 slower (design §8
      part 22q, "The branch against main's head, after the fixes").
      - Five of the seven compile a pattern, with 0.8% to 5.2% more instructions. The 16 bytes of
        `Instruction` carry part of the cost, for decision 86's DFA lists sized by nodes, and
        `Fragment.least` carries most of the rest, for claim R13. Each was ruled before.
      - `class: a number` is placement by the rule. `rsc/easy0-32` takes fewer instructions and
        more time, which no count explains.
      - The alternatives refused: an `Instruction` of 12 bytes that packs `lo`, `hi` and `look`
        into `arg`, which changes the program's layout; and main held until `rsc/easy0-32` is
        explained.

    - Amended by the owner on 2026-11-26 (entry 85): the bench workflow also runs on each release
      tag, with no person to start it, and runs every benchmark that `bench/charts.txt` names. A
      release's reports stay with its GitHub release and on the branch `charts`, and no longer go
      under `bench/results/`. A person still starts a run of one benchmark by hand.

    Cost: no absolute number is stable from run to run, and the noise floor can sit above 5% on a
    busy host, so a small gain may not be provable. Gain: no machine to keep, both architectures,
    and a run anyone can repeat from the workflow file.

    The alternatives refused: a machine of the owner's, which the owner declined; and a bare-metal
    cloud instance, which is steadier and costs money per run.

21. **SIMD wherever it measurably speeds a loop up.** Ruled by the owner on 2026-09-25, during
    design §8 step 2: "use SIMD to accelerate anything that can be accelerated". It amends entry
    14, which named SIMD for the checksums alone.
    - Every hot loop gets a SIMD path beside its scalar one. The candidates known now: CRC-32 and
      Adler-32 (claim S9); match copies, runs of one octet and short repeated patterns (S4, Z4);
      the copy into the window at the end of a call (S5); stored blocks and raw Zstandard blocks;
      the replicated entries of a Huffman or FSE table fill (S8, Z3); match-length compares 16 or
      32 octets at a time (E1); hashing several positions at once in the encoders' match finders;
      Zstandard's literal copies; and brotli's word transforms, which change the case of up to 24
      octets (RFC 7932 Appendix B).
    - A SIMD path is written with `@Vector` wherever Zig can express it, so one source serves
      x86-64 and aarch64. Instructions `@Vector` cannot express, carry-less multiplication and
      Arm's CRC32, use inline assembly with register operands only (decision 16).
    - The scalar path stays. It is the oracle the fuzzer runs the SIMD path against, and the path on
      a target without the instructions.
    - "Anything that can be accelerated" is read as anything measurably accelerated. A SIMD path
      must beat its scalar path by more than the noise, in the same job, on each architecture it
      applies to (decision 20), or it is removed with its code, as every claim of entry 14 is.
    - `docs/costs.md` prices a 32-octet vector compare beside the scalar costs, so a SIMD claim
      states what it replaces in the same units.

    **How the instructions are chosen.** Ruled by the owner on 2026-09-25: at run time, from what
    the hardware supports, and not from the build target alone. Two rules shape how, and the owner
    ruled on each:
    - The caller detects, and passes the result in. `codec.Features.detect()` reads the CPU once,
      and the caller hands the value to each codec's `init`, which keeps it in the codec's state.
      Invariant 4 forbids a process-wide cache, and detecting in every `init` would pay for it on
      every message a pooled decoder starts: CPUID leaves a virtual machine on a cloud host, about
      half a microsecond. A caller may pass `codec.Features.target()` instead, what the build
      target guarantees with no detection, and a test may pass any set, so one machine exercises
      every path its CPU supports.
    - One object per feature level. Zig 0.16 cannot compile one function for more CPU features
      than the module's target. So the build compiles each SIMD path's source once per feature
      level, as a separate object linked into the module, and a codec calls the variant its
      features allow, once per call and never per octet. The SIMD stays in `@Vector` code at every
      level. The levels are x86-64 with SSE4.1 and carry-less multiplication, x86-64 with AVX2,
      x86-64 with AVX-512, and aarch64 with the CRC32 and PMULL instructions; the target's own
      level is the module itself.
    - Amended by the owner on 2026-11-22: a level of x86-64 with SSSE3 alone, for claim R5's
      Teddy (entry 86), which `codec.Features.ssse3` names. It serves a CPU with SSSE3 and no
      AVX2. Its object builds from x86-64's baseline and SSSE3, whatever the module's CPU, so it
      holds no instruction of AVX, and the tests on a host with AVX2 run its PSHUFB too.
    - Amended by the owner on 2026-12-16: a level of x86-64 with SSE4.2, for CRC-32C's CRC32
      instruction (entry 96), which `Features.sse4_2` names. Its object builds from the module's
      CPU and SSE4.2. A CPU with SSE4.2 and no PCLMULQDQ runs it.
    - Amended on 2026-11-22: each variant object's root sets its panic handler to
      `std.debug.FullPanic` over a function that traps. Each object is a compilation of its own,
      and with std's default handler each carried its own copy of std's stack-trace code, some
      430 KB of text. A program that used CRC-32, regex and json carried 2.36 MB of text, and now
      carries 0.67 MB. A kernel's panic traps with no message, and the program's handler reports
      the stack through the kernel. Each check still calls a panic function, so decision 51's
      count still reads it.
      - The alternatives refused: a handler that each module exports and its objects call, which
        fails to link where a program gives a module and never analyzes its root; a weak
        reference to it, whose null check the optimizer removed; `std.debug.simple_panic`, whose
        writer to standard error is 170 KB in each object; and `std.debug.no_panic`, whose checks
        call nothing, so decision 51 counts none.
    - Detection reads no file and makes no syscall. On x86-64 it runs the CPUID and XGETBV
      instructions. On aarch64 Linux it reads the kernel's hardware capability words with
      `getauxval`, which reads the auxiliary vector the kernel wrote into the process's memory at
      start: Zig's `std.os.linux.getauxval`, or libc's `std.c.getauxval` in a program that links
      libc, where Zig's finds nothing. `tools/lint/io.zig` allows those two calls and nothing else
      under `std.os` or `std.c`, and `src/codec/features.zig` is their one caller. On macOS, every
      aarch64 machine has CRC32 and PMULL. Entry 40 makes `src/platform/` a second caller, and
      allows it `sysctlbyname` besides.
      Elsewhere, `detect()` gives the build target's features.

    The alternatives refused:
    - Comptime from the target alone, which stdx proposed. A consumer shipping one generic x86-64
      binary would get SSE2 paths where zlib-ng and libdeflate use AVX2.
    - A write-once global cache of the features, which invariant 4 forbids.
    - Detection in every `init`, which pays a virtual machine exit per message.
    - Inline assembly for every path above the baseline. It needs no build change, but each SIMD
      path becomes hand-written assembly per architecture, which is more code to review and test.
    - `@Vector` at the baseline alone, with assembly only for carry-less multiplication and CRC32.
      It needs the least machinery and gives up AVX2 and AVX-512.

    **What design §8 step 4 found.** Recorded on 2026-09-25; the rulings above stand, and these
    are what applying them to the checksums took. Step 4's entry holds the measurements.
    - Seven levels, not four: x86-64 with PCLMULQDQ; with AVX2; with AVX2 and VPCLMULQDQ; with
      AVX-512 and VPCLMULQDQ; with AVX-512 and VNNI; aarch64 with CRC32 and PMULL; and aarch64
      with DotProd. Each exists because a path on it measured faster on a hosted runner than the
      level below it.
    - Inline assembly also carries the dot products of Adler-32: UDOT, VPDPBUSD, VPMADDUBSW with
      VPMADDWD, and VPSADBW. `@Vector` cannot write a sum of products into wider lanes, and the
      shuffles that describe a pairwise sum measured slower than the scalar-reduction path they
      were meant to replace.
    - The level objects are compiled by LLVM in every build mode: Zig's own x86-64 backend, which
      Debug builds use on Linux, cannot place a 512-bit operand of inline assembly.
    - The checksum module imports nothing (design §3), so it names the fields of
      `codec.Features` it reads in a `Features` of its own, and the caller copies them.
    - A path is chosen by length as well as by features where the measurement asks for it:
      CRC-32 below one AVX-512 step takes the VPCLMULQDQ object.
    - Detection reads libc's `getauxval` in a program that links libc; Zig's reads a vector only
      Zig's own start code fills.

    **What design §8 step 10 found.** Ruled by the owner on 2026-09-26: where the same instructions
    measure faster on one vendor's cores and slower on another's, a path is chosen by the vendor as
    well as the features. Step 10's entry holds the measurements.
    - XXH64's AVX-512 path holds its four accumulators in one 256-bit register and multiplies them
      with VPMULLQ. From 16 KiB it ran at 1.27 times the scalar path on an AMD EPYC 9V74 runner and
      at 0.47 on an Intel Xeon 6973P-C, whose VPMULLQ takes about 15 cycles to AMD's 3. Both CPUs
      report the same AVX-512 features.
    - `codec.Features.vpmullq_fast` holds on an AMD CPU with AVX-512, which detection reads from
      CPUID leaf 0's vendor string. `Xxh64Path.fastest` takes the AVX-512 path only with it, and
      only for 1 KiB of stripes or more. `runs_on` holds on Intel as well, so the differential
      check and the benchmark run the path there.
    - `codec.Features.lazy_loop_fast` holds on an Intel CPU, from the same vendor string, and
      chooses level 6's x86-64 assembly loop (decision 54).
    - `avx512` now requires DQ with F, BW and VL, as the AVX-512 level objects are compiled for it.
    - NEON has no multiply of 64-bit lanes, so XXH64 stays scalar on aarch64.

    The alternatives refused:
    - XXH64 scalar everywhere, which gives up the 27% on AMD.
    - The AVX-512 path kept for callers that name it, with `fastest` always scalar.

    **Amended by the owner on 2026-11-24: the type is `platform.CpuFeatures`.** The owner ruled in
    a session, through the question prompt: "That name isn't great, it is CPU Features! No codec
    features! The platform module should have it."
    - `codec.Features` moves to `src/platform/platform_cpu_features.zig` as `CpuFeatures`, and the
      `platform` module exports it. Its fields, its calls, its detection and its tests move whole:
      `none`, `target`, `detect`, `intersect` and `with`. `codec` exports no `Features`.
    - A caller calls `platform.CpuFeatures.detect()` once, or passes `target()` or `none()`, and
      gives the value to each codec's `init`, as before. Each module whose calls take the value
      imports `platform`: `codec`, `deflate`, `zlib`, `gzip`, `zstd`, `brotli`, `json`, `base64`
      and `regex`. Entry 40's amendment of the same day says what keeps the probe out of them.
    - Detection's `getauxval` now sits in `src/platform/`, so `tools/lint/io.zig` allows it there
      alone, beside `sysctlbyname`. Every other module refuses it.
    - `checksum` still imports nothing. Its own `Features` keeps the fields its paths read, and
      the caller copies them from its `platform.CpuFeatures`.
    - A dependent moves from `codec.Features` to `platform.CpuFeatures`, and from
      `stdx.codec.Features` to `stdx.platform.CpuFeatures`. A removed public name makes the next
      release a MINOR one (decision 65).
    - The text above, and other entries, name `codec.Features`: that is the type's name before
      this amendment.
    - The alternatives refused:
      - `codec.Features`, which names the codecs where the type holds the CPU's features.
      - `codec.CpuFeatures`. It fixes the name, but keeps the CPU's reads in two modules.

22. **An offset equal to Window_Size is accepted.** Ruled by the owner on 2026-09-26, during design
    §8 step 11. RFC 8878 §3.1.1.4 says that "all offsets leading to previously decoded data must be
    smaller than Window_Size". libzstd 1.5.7 writes offsets equal to Window_Size. The differential
    check found 38 such frames among 669. Each was encoded at level 9 or 19 with a window log of 10,
    and each held an offset of 1024 in a window of 1024.
    - stdx's decoder refuses an offset larger than Window_Size as `error.OffsetTooFar`, and accepts
      one equal to it.
    - Invariant 10 holds. An offset still reaches no octet written before the frame's first.
      `codec.Window` keeps the last `capacity` octets, and Window_Size is at most `capacity`, so an
      offset equal to Window_Size reads the oldest octet the window holds.
    - The evidence the owner weighed:
      - libzstd's maintainers say that its decoder accepts any offset inside its history buffer,
        even past Window_Size, because the check costs speed
        ([facebook/zstd#3482](https://github.com/facebook/zstd/issues/3482),
        [facebook/zstd#3151](https://github.com/facebook/zstd/issues/3151)). In the first of the
        two, they also say that a conforming compressor sends only what the format allows. By that
        rule, these frames come from a defect in libzstd's encoder.
      - Since [facebook/zstd#1624](https://github.com/facebook/zstd/pull/1624), libzstd's
        strategies from greedy up take match candidates up to the maximum window size. Levels 9
        and 19 use those strategies, and levels 1 and 3 do not, which fits where the frames came
        from.
      - RFC 8878 §5 lets a frame reach its dictionary "as long as the amount of data decoded from
        this frame is less than or equal to Window_Size". That sentence treats Window_Size as
        inclusive.

    Cost: stdx accepts frames that RFC 8878 §3.1.1.4 calls invalid, by one octet of distance. Gain:
    stdx decodes what libzstd writes at level 9 and above for any input longer than its window.

    The alternatives refused:
    - Refusing an offset equal to Window_Size, as RFC 8878 §3.1.1.4 says. stdx would refuse frames
      the reference encoder writes, which libzstd's own decoder accepts.
    - Accepting any offset inside the window's `capacity`, as libzstd's decoder does. It decodes no
      more of the frames libzstd writes, and it lets a frame reach octets past the Window_Size it
      declared.

23. **An assembly sequence loop for the Zstandard decoder, speed first.** Ruled by the owner on
    2026-09-27, during design §8 step 11, in the owner's words: "let's try assembly, once we match
    or exceed performance, we can see how to make it safe." The runners had shown the Zig sequence
    loop at 0.72 of libzstd's speed on the N2 (run 36323029517), at the same instructions per cycle
    as libzstd and 24 to 67% more instructions (run 36323476089), and three changes to its source
    that each dropped instructions ran 4% slower.
    - It amends decision 16 for one function: the Zstandard sequence execution fast path (Z4) may
      run as hand-written assembly that reads and writes memory by address, without the bounds
      checks Zig adds, inside the margins the checked Zig code sets up. aarch64 comes first, then
      x86-64.
    - It is an experiment. The Zig fast path stays for every other target and every other claim
      setting, as the reference the assembly must match: the tests and the fuzzer run the assembly
      wherever the CPU does, and the differential check compares it with libzstd.
    - Safety comes after speed. Once the loop matches or beats libzstd on the runners, a proposal
      says how it is made safe, and the owner rules on it. Until then, decision 16's refusal of raw
      memory access stands for every other loop.
    - Extended by the owner the same day, after the N2 reached 0.94 of libzstd's speed: "use
      assembly where you can't get the zig compiler to do better", in the Zstandard decoder's hot
      paths. The target is to beat libzstd on every corpus file on an aarch64 Mac first, the owner's
      M1 Pro, and port to the other architectures after. Published numbers still come from the
      runners (decision 20).
    - Extended by the owner to the brotli decoder on 2026-09-28, during design §8 step 12, in the
      owner's words: "Remember that you can write assembly once you cannot get the zig compiler to
      do better." Asked when, the owner ruled the same day to record it now and keep to Zig first:
      the brotli command loop moves to aarch64 assembly only once changes in Zig stop gaining on the
      runners. The Zig fast path stays the reference, as it does for Zstandard.
    - The condition met for brotli on 2026-09-29, and the loop begun on the owner's ruling that day:
      the header's cuts left the HTTP bodies at 0.77 to 0.90 of Google's speed on the N2 for 1 KiB,
      0.83 to 0.88 for 16 KiB and 0.91 to 0.97 for 1 MiB, with the straight command loop at about
      255 instructions per command against Google's about 175 on html-16k (M1 Pro, literals and
      words excluded), and every Zig cut left in it worth 1 to 3%. The loop follows decision 29's
      shape: the Zig loop stays the reference and runs on x86-64 and under every other claim
      setting; words and block switches leave the assembly for Zig at first.
    - The x86-64 port ruled by the owner on 2026-09-30, once the header's cuts left every corpus
      file at or above Google's speed on the N2 and 16 of 39 below it on an EPYC 9V45 (json-1k
      0.57, js-1k 0.61, html-1k 0.65, css-1k 0.69, kennedy.xls 0.72): the straight command loop in
      x86-64 assembly, in files of its own beside the aarch64 loop's, which stay as they are. As
      decision 29's x86-64 DEFLATE loop does, it runs where LLVM assembles it and on a CPU with
      BMI2, which the caller's `codec.Features` names at `init`; the Zig loop stays the reference
      and runs everywhere else. The x86-64 runner exposes no hardware counters, so paired runs alone
      judge it. The alternatives refused: chasing the small bodies on x86-64 in Zig first, and
      leaving x86-64 as it stands.

24. **How the assembly loops are shown safe.** **owner** Proposed on 2026-09-27, as decision 23
    asks once its loops match or beat libzstd on the runners: at 3a45936 the decoder runs at a
    median of 1.13 to 1.19 of libzstd's speed on the x86-64 runners and 1.01 on the N2 (design §8
    step 11).

    **What runs without Zig's checks.** Five loops read and write memory by address:
    - The Zstandard sequence loop, in aarch64 and in x86-64 assembly.
    - The four-stream literal loops, in aarch64 and in x86-64 assembly.
    - XXH64's stripe loop, on Apple's cores.
    - The brotli straight command loop, in aarch64 assembly (decision 23's brotli extension, landed
      2026-09-29) and in x86-64 assembly (its port, landed 2026-09-30), whose access tables their
      first template files carry.

    Each loop checks, once a sequence or a pass, the conditions that keep its accesses inside the
    stream, the tables, the literals and the output: the checked path's checks, and the margins
    the Zig code around it sets up (decision 16). Nothing checks each access. Only the tests check
    the checks: the loops must write what the Zig fast path and the checked path write, and
    libzstd's verdicts must hold.

    **The proposal.** Four measures, none of which adds an instruction to a loop:
    1. An access table in each loop's file: every load and store, the range it touches, and the
       check or entry condition that bounds it. A commit that changes a loop changes its table,
       and review compares the two.
    2. Guard pages, in a tool under `tools/`, where mapping memory is allowed. It decodes the
       differential check's frames and corruptions with every buffer a loop touches placed
       between two pages that fault on any access: the input, the output, the window, the
       literals buffer and the tables. An access past a bound then stops the tool, where
       octets a loop read or wrote past a bound could otherwise go unnoticed. It joins
       `tools/ci.sh` (decision 19) and runs on every runner of decision 26.
    3. Boundary tests: one per check of each loop, with the checked value on each side of its
       bound, as c6197bf's test does for an output below Window_Size.
    4. The Zig fast path stays the reference on every target: each test and the fuzzer compare
       the loops' octets and verdicts with it and with the checked path.

    The alternatives refused:
    - Dropping the assembly. Before it, the x86-64 runners measured stdx at 0.69 and 0.80 of
      libzstd's speed (runs 36328791718 and 36347478310), and the N2 at 0.72 with the Zig
      sequence loop (run 36323029517).
    - A bounds check on each access in the assembly. It repeats what the per-sequence checks
      prove, at a cost per octet.
    - A proof of each loop. No tool here reads Zig's inline assembly, and a proof by hand would be
      the access table with less to check it.

25. **A literal-heavy text joins the corpora.** Ruled by the owner on 2026-09-27, during design §8
    step 11. It amends entries 10 and 15.
    - `tools/corpus/shuffle.zig` writes the first MiB of Silesia's dickens in the order a
      Fisher-Yates shuffle draws from a fixed seed, and `zig build corpus` installs it as
      `shuffled/dickens-1m`. Every check and benchmark over the corpora takes it.
    - `codec.testing.split.Generator` draws the order, so every host writes the same octets. A host that
      wrote others would fail differential-encode, whose recorded hashes cover the file.
    - The shuffle keeps the text's octet frequencies and breaks its repeated strings: libzstd at
      level 3 leaves 868,620 of its 1,048,576 octets as literals, with Huffman codes of many
      lengths.
    - The reason: matches cover most of every other file at level 3, so no file measured claim Z2
      of decision 14, which decodes two literals a lookup. The owner keeps Z2 for text that
      compresses poorly, as long as it costs nothing where it does not apply.

    The alternatives refused:
    - Random dictionary words: the word list differs from host to host.
    - Base64 or hexadecimal text: every literal takes a code of one length, and Z2 pairs no two.
    - A fetched file: none of the corpora holds text that level 3 leaves mostly as literals.

26. **The checks and the fuzzer run on macOS arm64 too.** Ruled by the owner on 2026-09-27, who
    asked that stdx be tested on Linux on x86-64 and aarch64 and on macOS on arm64. It amends
    entries 15, 19 and 20.
    - `.github/workflows/main.yml` runs `tools/ci.sh` on `ubuntu-24.04`, `ubuntu-24.04-arm` and
      `macos-26` on each push to main, and the `fuzz` workflow fuzzes each module on the same
      three. The labels are pinned, as entry 20 pins Linux's: `macos-latest` moves to each new
      macOS. macOS 26 is the owner's.
    - Some code runs on macOS alone. There, `codec.Features.detect()` returns a fixed set, since
      every aarch64 Mac is an Apple M-series part, and the set's `madd_addend_slow` makes the
      Zstandard decoder check Content_Checksum with XXH64's aarch64 path. On Linux the decoder
      takes the scalar path, and only `differential-checksum` calls the aarch64 path, directly.
      Before this entry, only a person's run on the Mac ran the one or the decoder's use of the
      other.
    - Zig 0.16's fuzzer runs on macOS as well as on Linux, so fuzzing need not stay on Linux, as
      entry 15 had it.
    - Numbers stay on Linux (decision 10): macOS runs the checks and the fuzzer, never the costs or
      the benchmarks.

    Cost: a macOS runner has 3 virtual CPUs, so its CI job takes the longest; like the Linux
    runners, it is free for a public repository.

    The alternatives refused:
    - macOS by hand alone: a check nobody runs between steps drifts (entry 19).
    - `macos-latest`: the macOS under the checks would change without a commit.

    **Amended on 2026-11-02: Ubuntu 26.04.** The owner asked each repository to move its jobs to
    the latest Ubuntu LTS.
    - The checks and the fuzzer run on `ubuntu-26.04` and `ubuntu-26.04-arm`. The labels stay
      pinned.
    - The costs and the benchmarks stay on `ubuntu-24.04` and `ubuntu-24.04-arm`, the labels entry
      20 pins. The published numbers came from those runners. The owner ruled on 2026-11-03 to
      keep them there.
    - Each fuzz job keeps its corpus under a key that names its runner. So the first night on the
      new labels starts from an empty corpus.
    - `tools/install_zig.sh` already creates the `tmp` directory of Zig's global cache, which a
      fresh runner does not have.

    **Amended on 2026-11-19: the costs and the benchmarks on Ubuntu 26.04.** The owner ruled to
    move them, after runs of one commit on both images priced the move.
    - The costs and the benchmarks run on `ubuntu-26.04` and `ubuntu-26.04-arm`. This replaces
      the ruling of 2026-11-03 above and the labels entry 20 pins.
    - Two rounds of `bench` runs at commit d56478e put each benchmark on all four labels in one
      run: runs 44664552382 to 44664571585, and 44670479866 to 44670495618.
    - On the N2, 46 of stdx's 50 columns in each round moved 1.6% or less. UTF-8's check moved
      as much as 6.5% one way in one round and 3.0% the other way in the next. Zstandard's encoder
      moved 3.8% and base64's checked decoder 4.5%, each in one round only. CRC-32's armv8 path
      ran 3% faster in both rounds; the N2 runs the pmull path, which moved 0.4% or less.
    - Google's brotli encoder ran 2.3% to 6.3% faster on 26.04 in both rounds, so stdx over it
      fell 3.5% to 6.5%. libzstd's encoder ran 5% faster in one round only, and the costs moved
      about 4% in opposite directions.
    - On x86-64, only jobs on one CPU model compare. On the Xeon 6975P-C, each DEFLATE section
      moved 1.3% or less in two pairs. On the EPYC 9V74, stdx over libzstd moved 1.6% or less.
    - The image's rustc and Go no longer build a baseline: entry 20's amendment of 2026-11-19
      pins them.
    - A report from before the move compares with none after it. The first runs on 26.04 at
      main's commit are the new baseline, and `docs/costs.md` is filled from them.

    **Amended on 2026-12-23: macOS fuzzes twice a week.** The `fuzz` workflow fuzzes on Linux every
    night, and on macOS on Sunday and Wednesday. A run that a person starts still uses all three
    runners.
    - An account runs few macOS jobs at once, and each night's fuzzing queued one for each fuzzed
      module. The checks of pull requests waited behind them for hours.
    - The alternative refused: macOS once a week. GitHub deletes a cache entry that no job read for
      7 days, so a weekly job could find its corpus gone.

    **Amended by the owner on 2026-12-23: no job runs on macOS.** GitHub rarely has a free macOS
    runner. Jobs waited for hours or were cancelled, and pull requests waited with them. This
    replaces the macOS parts of this entry and of entries 15, 19 and 20, and the amendment above.
    - `main.yml` and the `fuzz` workflow run on `ubuntu-26.04` and `ubuntu-26.04-arm` alone.
    - A person runs `tools/ci.sh` on the owner's Mac before each release, as for 0.9.0 (entry 65).
    - The cost is the one that this entry named: the code that runs on macOS alone has no check
      between two runs by hand.

27. **A JSON module, `json`: RFC 8259's encoder and decoder, with RFC 7464's text sequences.**
    Ruled by the owner on 2026-09-28, who asked for it. colibri writes qlog
    (draft-ietf-quic-qlog-main-schema-14) as JSON text sequences, and today carries its own small
    JSON writer; the owner wants that code to come from stdx, so that colibri's `qlog` module
    imports `json`. It amends entry 1, which held stdx to compression codecs, entry 6, which listed
    the modules, and entry 13, which left every format but the four HTTP codings out of version one.
    - `json` imports `codec` alone, and no module imports it (design §3, invariant 14). It is
      exported by name as every module is (entry 6).
    - Every non-negotiable holds as for the codecs: no heap, no I/O, calls that stream and resume,
      output that is a pure function of the input, and each refusal citing its RFC section.
    - What colibri needs shaped three parts of the API, each one any writer of structured records
      needs: a whole-buffer writer that fails whole, hex strings, and fixed-point decimals. It
      shaped nothing else, and no source names it (invariant 15).

    **The encoder.** A struct the caller places, started by `init(framing)`, and one call:
    `encode(token, input, output)`, which returns decision 11's `codec.Progress`.
    - A token is the start or the end of an object or an array, a name, a string, a hex string, a
      number's text, an unsigned or a signed integer, a fixed-point decimal, a boolean or null. A
      name's, a string's, a hex string's or a number's octets are the call's input, all at once
      (`Piece.last`) or over several calls (`Piece.more`).
    - `needs_input` says the token is written, or all of a token's input so far is taken, and the
      text goes on; `needs_space` says the output filled first, and the next call passes the same
      token with the input not consumed; `done` says the token ended the text.
    - The encoder writes the value separators and the name separators itself, and no insignificant
      whitespace, so its output depends on the tokens and the framing alone, never on how the
      caller split the input and the output (invariant 5).
    - A string escapes what RFC 8259 §7 requires and nothing else: the quotation mark, the reverse
      solidus, and U+0000 to U+001F, in the two-character form where one exists and as `\u00` and
      two lowercase digits where none does. Every other character is written as its UTF-8.
    - It refuses input three ways: a name or a string that is not UTF-8, as `error.InvalidUtf8`
      (RFC 8259 §8.1, RFC 3629 §4); a number's text that is not one number, as
      `error.InvalidNumber` (§6); and a container past `depth_max`, as `error.DepthTooLarge` (§9).
      Unlike entry 11's encoders, this one can fail: its input is text in a grammar, not octets
      that are all valid. A token the grammar does not allow where it comes is a programmer error,
      which an assertion catches.
    - Numbers come from integers and from fixed-point decimals, never from floating point. A
      decimal is an integer part and a fraction of a fixed number of digits, so "1234.567" is 1234,
      567 and 3 digits: qlog's milliseconds with three digits of microseconds, with no rounding and
      the same text on every host. A `number` token writes a caller's own text, checked against §6.
    - A hex string holds two lowercase hexadecimal digits for each octet, the more significant
      first: qlog's hexstring.
    - The whole-buffer helper, `TextWriter`, hands each token all of its octets and all the room
      left, so each token fits whole or the call fails with `error.NoSpaceLeft`, writing nothing
      past the buffer. `written` gives the text. A caller that writes one record into the free part
      of a buffer keeps it only when `written` returns, as colibri does.

    **The decoder.** A pull reader: a struct the caller places, started by `init(framing)`, and one
    call: `decode(input, output, piece)`, which returns a `Progress` whose status adds `token` to
    decision 11's three. A call returns at most one token, and `kind` names it.
    - A name's or a string's octets, unescaped into UTF-8, and a number's text are written into the
      caller's output, over several calls when it fills (`needs_space`). Numbers are not converted:
      their range and precision are the caller's to choose (§9), and no floating point enters.
    - `piece` says whether the input holds the text's last octets. Entry 11 refused a flag for the
      end of the input, because every compression format marks its own end. A JSON text does not:
      a number, or the whitespace after the text's value, can go on in the next call, so only the
      caller knows where the text ends.
    - It follows RFC 8259's grammar strictly and refuses, with a distinct error each, what §2 to §7
      refuse. Where the RFC lets a parser choose, it fails closed (entry 15):
      - a byte order mark, which §8.1 lets a parser ignore, is `error.ByteOrderMark`;
      - an escape of a surrogate that no other completes, which §8.2 leaves unpredictable and UTF-8
        cannot hold (RFC 3629 §3), is `error.LoneSurrogate`;
      - a text deeper than `depth_max` is `error.DepthTooLarge` (§9).
    - It reports every member of an object, duplicate names included, in order. Refusing a
      duplicate would take storage for every name of every open object; §4 says names should be
      unique, not must, and the caller holds the names.
    - `error.DepthTooLarge` and `error.LoneSurrogate` are `Unsupported`, texts RFC 8259 allows that
      stdx refuses; every other refusal is `Corrupt`. `refusal` gives the class (entry 11).
    - The whole-buffer helper, `TextReader`, gives each token with its octets in the caller's
      storage, and turns the operational statuses into `error.Truncated` and `error.NoSpaceLeft`.
      Since decision 74, octets the text holds as they are stay in its input.

    **Text sequences.** `Framing.sequence` delimits a text as RFC 7464 does. The encoder writes a
    record separator, the text and a line feed (§2.2). The decoder reads one text per `init`: one
    record separator or more, then the octets up to the next one or the input's end (§2.1). Its
    `done` leaves the next record separator in the input, as a gzip member's `done` leaves the next
    member. A text a record separator cuts is `error.IncompleteText`, and a text whose number or
    literal name has no whitespace after it is `error.UndelimitedValue`, which §2.4 requires a
    parser to drop. §2.1 asks a parser to go on after a text it cannot read; the decoder refuses the
    text, and a caller that wants the rest calls `init` at the next record separator.

    **The limit.** `json.constants.depth_max`, 1,024 levels, one bit of state each in the encoder
    and in the decoder: 128 octets.

    **SIMD, as entry 21 asks.** Each loop below has a vector path of 16 octets, SSE2's and NEON's,
    the baseline of both architectures, so no feature detection chooses it. The vector paths take a
    slice and return a count; the encoder and the decoder take the counted octets through
    `codec.Reader` and write them through `codec.Writer`, so no bound goes unchecked (entry 16), and
    the `input-index` rule reads them. The scalar paths stay as the reference, and `claims.zig`
    switches each claim at comptime, as entry 14's claims are.

    | Claim | Cost it removes | Test |
    |---|---|---|
    | J1. The encoder finds the run of a string's octets that need no escape a vector at a time | A compare and a branch per octet of a string | A/B against the octet-at-a-time path |
    | J2. The encoder writes a hex string's digits a vector of octets at a time | Two table loads and two stores per octet | A/B |
    | J3. The decoder finds the run of a string's octets up to the next quotation mark, reverse solidus, control character or non-ASCII octet a vector at a time | As J1, in the decoder | A/B |
    | J4. The decoder skips whitespace a vector at a time | A compare and a branch per octet of whitespace | A/B on pretty-printed texts |
    | J5. Inside J1's and J3's runs, UTF-8 is validated a vector at a time, so a run goes on past non-ASCII characters | A state machine step per non-ASCII octet | A/B on text of two- and three-octet characters |
    | J12. Inside claim J10's loop, two `\u` escapes that follow each other are read at once, their reverse solidi and `u`s checked in one word and their eight digits turned into two code units in another, and the plain ASCII and the letters' escapes between escaped words stay in the loop | Four table loads and a store by length an escape, and a return to the walk at each word's end | A/B on text of `\u` escapes |
    | J13. Inside claim J10's loop, a long string's stretches whose letters' escapes come close together are taken a block of 16 at a time: each escaped letter becomes its character where it stands, and one shuffle a half leaves the reverse solidi out | A stop at each escape and a scan from the octet after it, about 25 cycles an escape on the N2 | A/B on a text with an escape every 8 octets |
    | J14. Inside claim J11's loop, past an escape that ends an ASCII run, a string is written a block of 16 at a time: a plain block as it is, a block with one or two characters a letter escapes with each escape written where it stands (aarch64), and a block with more by one lookup a half, each character written as its letter with a reverse solidus before it | A stop at each octet to escape and a scan from the octet after it, 57 to 62 instructions and a branch the predictor misses an escape | A/B on a text with an escape every 7 octets, and on the corpus's texts |

    A claim stays only where `bench-json` shows its vector path faster than the scalar path by more
    than the noise, on each runner of entry 20; design §8 step 16 records the runs. J12 joined on
    2026-09-30, when the owner chose the `\u` escapes, and design §8 step 18 records its runs. On
    2026-10-04 its loop took in a letter's escape between two `\u` escapes and went out of line
    on every target. J13 joined on 2026-10-04 by the owner's ruling, which reverses the rejection
    of 2026-09-30 that design §8 step 18 records. J14 joined on 2026-10-05 by the owner's ruling;
    design §8 step 18 records its forms, the two that lost on the N2, and its runs. On
    2026-10-09 the owner ruled that on x86-64 its blocks go two a pass, a pair of plain ASCII as
    it is and any other pair through one lookup, where a pair with no branch on its octets lost.
    Wider vectors behind entry 21's per-level objects wait until a measurement asks for them.

    **The checks, with no oracle.** A conformance corpus such as JSONTestSuite and an oracle are
    each a dependency, which CLAUDE.md asks the owner about; neither is added. In their place:
    - an independent recursive-descent parser in the tests, written from RFC 8259 §2 to §7 and RFC
      7464 §2.1 and §2.4, whose verdict and tokens the decoder must match on every seeded and fuzzed
      input;
    - round trips: seeded and fuzzed lists of tokens encode to a text the parser accepts and decode
      back to the same tokens;
    - every text under seeded splits of the input and the output with the state moved between
      calls (invariants 5 and 12), and every vector path against its scalar one;
    - the fuzzer over every property above, on each runner of entry 26.

    **The baselines.** Ruled by the owner on 2026-09-28, after the first A/Bs: simdjson, yyjson
    and Zig's std.json time beside stdx in `bench-json`, in the same interleaved run as the claims'
    candidates. Each reaches the benchmark through its documented API alone, and nobody working on
    stdx reads its source (entry 9).
    - simdjson 5.4.1 and yyjson 0.13.0 are lazy packages pinned by hash, compiled in `bench/` for
      the host in ReleaseFast, as the codecs' baselines are. simdjson picks its kernel at run time.
      simdjson was 4.6.11 until 2026-10-05, when the owner asked for 5.0.2; every number recorded
      before that day is against 4.6.11. On 2026-11-10 the owner asked for each baseline's latest
      release: simdjson 5.1.1, where yyjson 0.13.0 was the latest already. Every number recorded
      from 2026-10-05 to that day is against 5.0.2. bench-json ran beside both in one job (run
      [42766046990](https://github.com/c4milo/stdx/actions/runs/42766046990)): 5.1.1 decoded at
      0.987 to 1.008 of 5.0.2 on the N2, median 0.992, and at 0.944 to 1.033 on an EPYC 7763,
      median 1.003, and it encoded at a median of 0.978 and 0.994, where yyjson, which did not
      change, moved as much. So the rows beside simdjson stand.
    - On 2026-12-09 the owner asked again for each baseline's latest release: simdjson 5.4.1,
      and serde_json 1.0.157 (entry 69). yyjson 0.13.0 and simdutf 9.5.1 were the latest
      already. Every number recorded from 2026-11-10 to that day is against simdjson 5.1.1.
      bench-json ran beside both in one job, run
      [48318146683](https://github.com/c4milo/stdx/actions/runs/48318146683). On the N2:
      - simdjson 5.4.1 decoded 8 of the 19 corpus files as one string 1.35 to 1.78 times as
        fast as 5.1.1, and the text of Cyrillic and CJK characters 1.15 times. The other 10
        files moved by 0.99 to 1.08. stdx and yyjson moved 4% or less on every string row.
      - Its hex strings and its rows of short tokens moved 2% or less, decoded and encoded, but
        for qlog's records: it encoded them 1.09 times as fast, as stdx's encoder stayed level.
      - So stdx's median over the 19 strings went from 2.36 to 1.75 times simdjson's speed. No
        row became a loss to simdjson.
      - serde_json 1.0.157 decoded each row at 0.97 to 1.03 of 1.0.154's speed. It encoded the
        strings at a median of 0.964 of it, and json-1m at 0.891.
      - An AMD EPYC 9V45 showed the same, from 0.641 to 2.293 on the strings. There yyjson,
        which did not change, encoded the hex strings at 1.15 to 1.45 of its speed in the
        first program, so no row of that job stands alone. Two string rows became losses to
        simdjson there: samba at 0.932, and the text of Cyrillic and CJK characters at 0.874.
        js-1m fell to 0.951, inside simdjson's spread of 57.6%.
      - So the rows of strings beside simdjson do not stand across the change. The others do.
    - std.json comes with Zig 0.16.0, so it adds no package; the benchmark builds it for the host in
      ReleaseFast.
    - Decoding visits every value of each text: names and strings unescaped, numbers checked, and
      the text's end checked. Every baseline must count what stdx counts before any is timed.
    - Encoding writes each text from its tokens. A hex string's digits and a decimal's text are
      formatted as a caller of that library would, since none has either, and yyjson writes
      numbers from values, as its API documents no raw number for a document it builds. Each
      baseline's text must decode, through stdx, to what stdx's own text decodes to.
    - Zig 0.16.0 builds no libc++ for macOS 26, so a macOS host builds the benchmark without
      simdjson; the benchmark's numbers come from the Linux runners (entry 10).

    The alternatives refused:
    - A JSON writer in each project that needs one, colibri's today. Each copies the escapes and
      the UTF-8 rules, and each copy drifts.
    - Zig's std.json in the library. Its scanner takes an allocator, and its writer a `std.Io`
      writer, which entries 2 and 3 refuse.
    - A decoder that writes every token of a text into one buffer in one call. It crosses the call
      boundary in bulk, but a caller then parses a second format to read the tokens.
    - A decoder that builds a tree of the text. It needs the heap.
    - Floating point in the encoder or the decoder. The shortest text of a float needs an algorithm
      no RFC gives, and a decimal of fixed digits writes what a log means.
    - Accepting a byte order mark or a lone surrogate, as RFC 8259 §8.1 and §8.2 allow. stdx fails
      closed (entry 15).
    - Framing left to the caller, with RS and LF written and split by hand. RFC 7464 §2.4's check
      needs the decoder to know where a text ends.

    **What design §8 step 16 found.** Recorded on 2026-09-28; the rulings above stand, and these
    are what measuring the claims changed. Step 16's entry holds the runs and the numbers.
    - The benchmark first measured a fault of its own. LLVM inlines a function by how many callers
      it has, and building the workloads called two candidates' codecs a second time: every claim
      on read CLDR's texts, and every claim off built the other texts. Those two codecs alone then
      paid a call for each token, which slowed them by 14 to 26% on texts of short tokens, CLDR's
      and qlog's, on the N2, and every claim's column on those texts carried it. The workloads now
      take claims no candidate takes, and each candidate's loop inlines its codec. `run`, each
      call's loop, is inline in `encode_with` and `decode_with`, so a caller's build cannot pay the
      same call.
    - J4 left with its code on runs that carried that fault. It ran CLDR's texts and qlog's records
      at 1.14 to 1.18 of all on with J4 off, on the N2, about what the fault alone gave every
      column there, so those runs cannot show whether J4 wins or loses. It stays out: entry 21
      keeps a path only where a measurement shows it faster, and none does.
    - J5 starts only where the scalar path would check a non-ASCII octet: past the encoder's
      escapes and past the decoder's delimiters. Inside J1's run, as the table has it, it tested
      the end of each run, and cost the encoder 3 to 4% on ASCII strings on the N2. In the
      decoder, J5 left, and came back once the fault above was gone: J5 off ran CLDR's texts at 1.18
      of all on, but that was the fault's call, and with it gone J5 changes no workload but the text
      of non-ASCII characters, which it decodes 5 to 6 times as fast.
    - J3's run starts only after an ASCII octet, and only at a plain one. Tested before every
      octet, it found no run at each character of a non-ASCII text, and the decoder ran such text
      at 0.71 of the scalar path's speed on the N2.
    - The vectors hold 16 octets on every target. `constants.vector_len` first took the width the
      build target suggests, 32 or 64 octets for AVX2 or AVX-512: widths no benchmark measured,
      chosen from the build target, which entry 21 refuses. At 64 octets, a string shorter than a
      vector, as most of qlog's are, never reaches one.
    - Every function that takes or returns a vector of bool is inline. LLVM keeps such a vector in
      AVX-512's mask registers, and its Debug build cannot pass one across a call: it stopped with
      "Cannot emit physreg copy instruction" in CI run 36377079320. `zig build test-avx512` builds
      every module's tests for an AVX-512 CPU in Debug, since the hosted x86-64 runner draws one
      only now and then.
    - Zig's own x86-64 backend, a caller's Debug default on x86-64 Linux, indexes a vector only at
      a lane known at comptime, so `first_lane`'s fallback runs `inline for` over the lanes.

    The alternatives refused:
    - J5 out of the decoder, as it was from cbea12b to 4721a9f. Text of non-ASCII characters then
      decoded at 81 MB/s on the N2, where J5 decodes about 600, and no text measured faster
      without it once the benchmark was fixed.
    - J4 kept, as the faulty runs cannot show it slower either. Entry 21 asks the reverse: a path
      shows itself faster before it stays.
    - Each target's own width. It needs a measurement of its own, and entry 21's objects to choose
      it at run time.

    **Amended on 2026-12-20 by entry 98.** The encoder writes insignificant whitespace where its
    caller asks for an indented text: `Encoder.init` takes a `Whitespace`. Its output then
    depends on the tokens, the framing, the escapes and the whitespace. No split of the input
    or the output changes it (invariant 5). With `.minified` it writes the bytes it wrote before.

28. **The `json` module's state machines, proved in Lean.** Ruled by the owner on 2026-09-28, who
    asked for the proofs design §10 had left open after entry 27. The UTF-8 machine of
    `src/encoding/json/utf8.zig` and the number machine of `src/encoding/json/number.zig` each have a twin in
    `spec/lean/`, a Lake package built with Lean's core alone, and each twin is proved against its
    RFC's grammar, transcribed one ABNF rule to one definition:
    - `Utf8.accepts_iff`: from the start, the UTF-8 machine ends between characters exactly on the
      sequences RFC 3629 §4's `UTF8-octets` derives. `Utf8.refuses_iff`: it refuses an octet exactly
      when no such sequence starts with the octets up to it, so it refuses at the first octet that
      rules a text out.
    - `Number.accepts_iff`: from the start, the number machine takes every octet and ends whole
      exactly on the texts RFC 8259 §6's `number` derives. `Number.refuses_iff` is its
      `refuses_iff`.
    - `Number.accept_taken`, `ended_spec` and `invalid_spec`: what each verdict of `Number.accept`
      tells the decoder, which ends a number at the first octet the machine does not take. A number
      it ends is whole, and no number goes on with the octet it ends before; after an octet it
      refuses, no number goes on at all.

    **What ties a proof to the Zig code.** `spec/lean/Vectors.lean` writes every step of each proved
    machine, from every state and for every octet, into `src/encoding/json/utf8_vectors.txt` and
    `src/encoding/json/number_vectors.txt`. A unit test of each Zig machine replays every line: the same
    verdict, and the same state after it, and for UTF-8 an unchanged state after a refused octet. The
    number machine has nine states, and the UTF-8 machine reaches eight from its start, so the
    replay covers every step either Zig machine can take, and what is proved of the Lean machines
    holds of the Zig ones.
    - `zig build lean` builds the proofs through pepegrillo's `lean` engine, then checks the vector
      files are what the proved machines give; `zig build lean -- write` rewrites them.
      `zig build test` replays them, with no Lean needed.
    - `spec/lean/Stdx/Axioms.lean` pins each theorem's axioms with `#guard_msgs`, so a proof left as
      `sorry` fails `lake build`. Each rests on Lean's standard axioms alone.
    - `spec/lean/lean-toolchain` pins Lean 4.34.0, the release colibri's proofs pin. On each push,
      `tools/install_lean.sh` installs it on the x86-64 Linux runner, checked against the SHA-256
      GitHub records for the release, and `tools/ci.sh` builds the proofs where lake is on the path.

    **As entry 86 moved it, 2026-11-21.** The UTF-8 machine is `utf8.Validator` in
    `src/unicode/utf8/validator.zig`, which `json` and `regex` both import. Its twin is
    `spec/lean/Stdx/Utf8.lean`, its theorems are `Stdx.Utf8.accepts_iff` and `refuses_iff`, and its
    vectors are `src/unicode/utf8/utf8_vectors.txt`. The machine, the proofs and the steps are the same.

    The alternatives refused:
    - A Zig tool that writes the Zig machines' tables into Lean, with the proofs about those tables.
      It ties the proofs to the code as tightly, but puts the code under test in the grammar's
      place: the proofs would start from the code, not from the RFC.
    - Mathlib, whose tactics would shorten the proofs, at the cost of a package of gigabytes for a
      proof of two small machines; Lean's core, `omega` included, is enough.
    - The vector UTF-8 check of claim J5 proved equal to the scalar one on every window of four
      octets, which design §10 first listed with these proofs. The owner asked for the machines;
      design §10 keeps it open.

29. **An assembly symbol loop for the DEFLATE decoder.** Ruled by the owner on 2026-09-28, after a
    review of the proposal, during [issue 13](https://github.com/c4milo/stdx/issues/13), which asks
    the DEFLATE decoder to beat libdeflate's on both hosted runners. The owner had asked for
    assembly once the Zig compiler gives no more gains, as decision 23's extension asked for the
    Zstandard decoder. The Zig loop had stopped gaining:
    - At fbcaf44, stdx decoded gzip at a median of 0.662 of libdeflate's speed on the EPYC 7763 and
      0.696 on the N2 (run
      [36372046166](https://github.com/c4milo/stdx/actions/runs/36372046166)).
    - Five commits to the Zig loop took that to 0.856 and 0.862 at 402c953 (run
      [36378152449](https://github.com/c4milo/stdx/actions/runs/36378152449)). The next two
      measured 0.840 and 0.873 at b735d6a (run
      [36380031615](https://github.com/c4milo/stdx/actions/runs/36380031615)), inside the noise.
    - In that run, the program built ReleaseFast runs the fast path at 1.084 of its ReleaseSafe
      speed on the EPYC and 1.119 on the N2. Without Zig's checks, the loop would reach about 0.91
      and 0.98 of libdeflate.
    - On the N2, stdx executes 1.27 to 1.50 times libdeflate's instructions per octet on the files
      where it loses most (run
      [36378148401](https://github.com/c4milo/stdx/actions/runs/36378148401)).

    **The rule.**
    - It amends decision 16 for one function: the common loop of the DEFLATE decoder's fast path
      (`decode_common` in `fast.zig`: S1, S2, S4 and S11) may run as hand-written assembly. The
      assembly reads and writes memory by address, without the bounds checks Zig adds, inside the
      margins the checked Zig code sets up. aarch64 comes first, then x86-64.
    - The assembly takes the symbols the Zig common loop takes, and leaves every other symbol to
      `decode_rare`, in Zig: a code longer than the table, a block's end, a match that reaches the
      window, and a value the checked path refuses.
    - The Zig loop stays for every other target and every other claim setting. It is the
      reference the assembly must match: the tests and the fuzzer run the assembly wherever the
      CPU does, and `differential-deflate` compares it with zlib and Wuffs.
    - Its loads read only the input, the tables and octets this call already wrote (invariant
      10), a match whose distance is below a chunk included; its stores write only the room the
      output margin holds.
    - Decision 24's measures, once ruled, cover this loop as they cover the Zstandard loops.

    The alternatives refused:
    - `@setRuntimeSafety(false)` in the Zig loop, the exception decision 16 allows. It leaves the
      code to the compiler, which reaches ReleaseFast's speed at best: about 0.91 and 0.98 of
      libdeflate.
    - Staying in Zig: the last two commits measured inside the noise.
    - C compiled into the library. Its compiler would be LLVM, as Zig's is, so it would reach
      about ReleaseFast's speed, and the library would hold a second language.

30. **A structural index for the `json` decoder, and the module's vector paths picked at run
    time.** Ruled by the owner on 2026-09-28, after entry 27's baselines measured stdx at a sixth or
    a seventh of simdjson's and yyjson's speed on texts of short tokens: a structural index for the
    decoder, and every vector path chosen at run time, by the caller's `codec.Features` passed to
    `init` as the codecs pass theirs. The design below is proposed with those rulings, and design
    §8 step 17 measures it before any of it stays.

    **The structural index.** Each decoder call classifies the next block of its input, 64 octets
    or what the call holds, a vector at a time, into masks of its octets:
    - the octets inside strings, found from the quotation marks and the parity of the reverse
      solidi before each, carried from the decoder's state;
    - the structural characters outside strings, and whitespace;
    - the octets that start and end a number or a literal name.

    The call finds its token's start and end with bit scans of those masks, not an octet at a time.
    - The index holds no octet the call has not consumed. A call builds it from its own input,
      since the streaming contract lets a caller pass other octets past the ones consumed (entry
      11).
    - It locates, and checks nothing. A string's, a number's and a literal name's octets go through
      the checks they go through today, so every refusal and every theorem of entry 28 stands.
    - It is claim J6, switched at comptime as J1 to J5 are, and the decoder without it stays the
      reference (entry 16).
    - One token per call stays (entry 27). The index removes the scans between tokens, not the call
      each token costs. On compact texts such as qlog's records those scans are short, and step 17's
      profile says how much of a token's cost each part is before the index is built.

    **Picked at run time.** The vector paths of J1, J2, J3, J5 and J6 are compiled once per feature
    level of entry 21, by build/variants.zig: x86-64 with AVX2, 32 octets a block, and with
    AVX-512, 64. The module's own target keeps SSE2's and NEON's 16.
    - `Encoder.init`, `Decoder.init`, `TextWriter.init` and `TextReader.init` take a
      `codec.Features`, and each keeps the level those features allow, which each call reads once.
      A caller passes `codec.Features.detect()`, read once per process, or `codec.Features.target()`.
    - Each level is claim J7's candidate, timed against the 16-octet paths on the same machine.
    - It changes the API entry 27 gave: each caller adds the argument.

    The alternatives refused:
    - A tape of the whole text's structure, as simdjson builds. It needs the whole text at once and
      storage that grows with it, which entries 2 and 3 refuse.
    - An index kept from one call to the next over octets not yet consumed. A caller may pass other
      octets there.
    - The width the build target suggests. Entry 21 refuses choosing instructions from the build
      target alone, and entry 27 found that width measured by nothing.
    - `init` keeping its arguments, with an `init_with` that takes the features. The owner ruled for
      one way to start each type.

    **What design §8 step 17 measured, and the owner's rulings on it, 2026-09-28.**
    - J6 is dropped, ruled by the owner. The step's profile put the scans at a quarter of a token's
      time on the N2, and at 10% to 15% once entry 31's fast paths had cut the calls. An index built
      within one call does more vector work for a token than the 16-octet scan it replaces, and one
      kept across calls is refused above. It returns only if a call ever takes many tokens. Entry
      33's batches take many; the owner ruled on 2026-09-29 that J6 returns as an experiment over a
      batch's input, design §8 step 19, landed on its A/B alone. Built that day, it decoded CLDR's
      texts and qlog's records 36% to 41% slower on both runners, and left with its code.
    - J7 stays, for a name's or a string's run and a hex string's digits. On an AMD EPYC 9V74 it ran
      the runs of plain ASCII and the hex strings 1.3 to 1.45 times as fast.
    - J5's UTF-8 scan stays at 16 octets. At 64 it ran text of Cyrillic and CJK characters 37% slower,
      as each escape that stops a run sends the whole block to the scalar path. Entry 47 reopened
      this for the walks in the AVX2 variant object: the decoder's takes 32 since 2026-10-10 and
      the encoder's since 2026-10-11.
    - A run takes the 16-octet path for its first 64 octets (`constants.wide_run_len_min`) before a
      kernel takes the rest. English text encoded 5% to 8% slower with the kernels from the 17th
      octet, its lines ending before a call paid for itself.
    - J7 takes AVX2's 32 octets alone, on a CPU with AVX-512 too. On an Intel Xeon Platinum 8573C
      its 64-octet kernels ran hex strings 14% slower than 16 octets, and English text 5% to 12%
      slower, where the AMD EPYC 9V74's won and AVX2's won on the EPYC 7763 (design §8 step 18).

31. **A fast path for each token of the `json` decoder and encoder (claims J8 and J9).** Ruled by
    the owner on 2026-09-28, who accepted both after design §8 step 17 measured them; proposed the
    same day from that step's profile. On the N2, stdx's decoder took 600 to 625 instructions a
    token, five to six times simdjson's and yyjson's. perf put about a quarter of them in the scans
    entry 30's index would replace, and the rest in the calls and switches each token passes
    through.

    **The fast path.** At the start of a call between tokens, the decoder takes the next token in
    one straight line, when the input holds all of it and the output has room for its octets:
    - whitespace, and at most one separator;
    - then a structural character, a name or a string of plain ASCII, a whole number with the
      octet that ends it, or a literal name.

    Every other case returns having consumed nothing and changed nothing, and the checked path takes
    the call from its start: an escape, a non-ASCII octet, a record separator, a token the input
    cuts, an output without the room, and every refusal.
    - It reads through the checked reader and writes through the checked writer. It reads each
      octet the grammar turns on with `take_octet`, counts each run with a scan of `scan.zig` or
      `number.zig`, and takes the run with `take`. So entry 16 needs no new exception, and the
      input-index rule reads it.
    - It leaves the state the checked path leaves, field for field. The tests require the same
      progress and the same state after every call with J8 on and off, whole and under seeded
      splits.
    - It is claim J8, switched at comptime as J1 to J5 are. Off, every token takes the checked path,
      the reference (entry 16).

    **J9, the encoder.** The encoder's profile had the same shape, with up to five calls of
    `memcpy` a token, each copying a few octets held in `pending`. At the start of a token, when
    the call's input holds all of its octets and the output has room for every octet it writes,
    the encoder writes them in one straight line, holding none:
    - the record separator that starts a sequence's text, the value separator before a value, the
      token, and the line feed that ends a sequence's text;
    - a structural character, a name or a string of plain ASCII, a hex string, a number's text that
      is one whole number, a number it formats, or a literal name.

    Every other case writes nothing and changes nothing, and the checked path takes the call: an
    octet to escape, a non-ASCII octet, a token whose octets go on in a later call, an output
    without the room, and every refusal. It leaves the state the checked path leaves, and the tests
    require that as they require it of J8.

    The alternatives refused:
    - Inlining the checked path's functions alone. The calls go, but each token still passes the
      same switches, and what LLVM inlines changes with the callers each build gives it, the fault
      entry 27's benchmark found.
    - Many tokens a call. The owner kept one token a call (entry 30).
    - A fast path that indexes the input itself, as DEFLATE's does. Entry 16 would have to name it,
      and the profile did not find the checked reader's cost.

32. **brotli's fast path checks the room of each write, and runs to a call's last octets.**
    Proposed on 2026-09-28, during design §8 step 12. Ruled by the owner the same day: the owner
    chose to amend decision 16 for it, reviewed this text before any code, and approved it as
    written. The code then revised the rule in two places, the second mode and the copy one octet
    at a time, and the owner had the revision committed with it. It amends decision 16 for one
    function: the brotli command loop.

    **The cost it removes.** Decision 16's output margin for the brotli command loop,
    `chunk_len_max` plus 16, is 272 octets, so the checked path decodes the last 272 octets of
    every call: a quarter of a 1 KiB body, at about 90 instructions an octet. On the owner's M1
    Pro, decoding the corpus's 1 KiB HTTP files into an output 512 octets longer than they need
    takes 15 to 25% fewer instructions and 12 to 19% fewer cycles than into one that holds them
    exactly, and html-16k 3% fewer of each. Numbers for publication come from the runners.

    **The rule.** For the brotli command loop alone:
    - The input margin stands as decision 16 sets it: 8 octets, checked where the loop refills.
    - While at least `chunk_len_max` plus 16 octets of room remain, one check at the top of a chain
      and one after its literals cover every write the chain makes, as decision 16's margin does.
    - Below that, the loop runs in a second mode, where each write checks the room it stores into,
      against the most it stores:
      - a literal run stores its batch, which the run bounds by the room left;
      - a copy in chunks (S4) stores its length rounded up to a whole chunk of 16 octets, and at
        least the two chunks it writes first; with less room it copies its octets one at a time,
        as with S4 off;
      - a dictionary word's wide transform stores `transform.wide_output_len`, 64 octets, and its
        exact transform, near DICT's end, `transformed_word_len_max`;
      - the rest of a word the checked path started stores what is left of it.
    - A write whose room is short returns to the checked path, as a failed margin does now, so the
      checked path decodes at most the last write's octets, not 272.
    - Each mode is its own instance of the loop, so the margin's mode compiles as though the other
      did not exist. The checks at each write cost the common case nothing: on the owner's M1 Pro
      they cost command-heavy files 3% when every chain made them.
    - Zig's safety checks stay on (decision 16). Each check is one compare against the room the
      loop already holds in a register, and the slice checks behind it still turn a wrong bound
      into a panic.
    - Every write's check has a test that decodes a stream into every room up to its length, as
      the fast path's margin tests do now.

    **The measurement that admits it:** bench-brotli on both runners, the 1 KiB and 16 KiB HTTP
    files ahead of the fixed margin by more than the noise, and no corpus file behind it.

    **Measured** on 2026-09-28, at d238737 against 5bf6b54, two jobs a side (runs
    [36497674142](https://github.com/c4milo/stdx/actions/runs/36497674142), [36497679595](https://github.com/c4milo/stdx/actions/runs/36497679595),
    [36497685015](https://github.com/c4milo/stdx/actions/runs/36497685015) and [36497690375](https://github.com/c4milo/stdx/actions/runs/36497690375)). On the N2: the 1 KiB HTTP
    bodies +4 to +13%, json-1k -0.6%; the 16 KiB bodies tie, json-16k and json-1m -0.7%;
    grammar.lsp +3%, dickens-1m +2%, the rest within the noise. The x86-64 jobs drew two CPUs, so
    one pair compared like with like: html-1k +9%, css-1k +7%, css-1m -8%. The json files never
    run the second mode, decoded whole in one call, so their loss is the margin instance's
    placement; the owner kept the decision the same day under decision 20's 1% floor, and the
    x86-64 pair waits for the workflow's `base` input. Inlining the wide transform into both
    instances, which two instances had left out of line, gained nothing on the N2 and cost
    html-16k 2% (runs [36501364058](https://github.com/c4milo/stdx/actions/runs/36501364058) and [36501370200](https://github.com/c4milo/stdx/actions/runs/36501370200)); dropped.

    **The assembly loops**, 2026-10-04 (842f015). The loops of decision 23's brotli extension ran in
    the margin's mode alone and left with 272 octets of room, to the second mode in Zig. They now go
    on below the margin in the one instance they have: a block the common path never enters takes
    the room, less the two chunks a copy may store past its length, as the meta-block's octets left,
    so the loop's checks of RFC 7932 §9.3 are the checks of each write; a dictionary word checks the
    room its wide transform stores into; and with less room than the two chunks the loop leaves to
    Zig's second mode, as a write whose room is short does. An exit below the margin hands Zig a
    phase and no link, since Zig's margin instance checks no room. The margin's mode keeps every
    instruction in its place, which is what an instance of its own gave the Zig loop. Design §8 step
    12 holds the runs and the mutations.

    The alternatives refused:
    - The fixed margin, as decision 16 ruled it: every call's last 272 octets at the checked path's
      speed.
    - A faster checked path. It is the reference, one octet a step; making it fast writes the fast
      path a second time.
    - Slack the caller provides, which decision 16 refused.

33. **Many tokens a call for the `json` codecs.** Ruled by the owner on 2026-09-28, who lifted the
    one token a call that entries 27 and 30 kept: "everyone knows batching is good for
    performance". Design §8 step 17 had put about a third of a decoded token's time on the N2 at the
    call's boundary once entry 31's fast paths ran: loading and storing the decoder's state,
    invariant 7's checks at the call's entry and exit, building its `Progress`, and the caller's
    dispatch on it. simdjson and yyjson pay that once a text.

    **The decoder.** `Decoder.decode_batch` decodes tokens one after another into slots the caller
    owns, until the slots are full, the input or the output runs out, or the text ends. The output
    holds the octets of the call's names, strings and numbers one after another, and each slot holds
    its token's kind, where its octets start in the output and how many there are.
    - A call that ends inside a name, a string or a number fills its last slot with what it wrote,
      marked as not ended. The next call's first slot holds the rest of that token.
    - Its status adds `needs_slots` to `decode`'s: every slot is filled, and the text goes on.

    **The encoder.** `Encoder.encode_batch` writes a list of items, each a token with its octets as
    `encode` takes them, until the list ends, the output is full, or the text ends. It returns how
    many items it wrote whole and how many octets of the next it took, so the caller passes the rest
    of the list, and the rest of that item's octets, to the next call.

    Both keep the streaming contract:
    - A call takes what the caller has, says whether it needs input, room or slots or is done, and
      the next call resumes where it stopped (non-negotiable 3).
    - A token takes at least one octet of input decoding, and writes at least one octet encoding, so
      a call's work stays bounded by the octets it consumes and writes (invariant 17). Invariant 7's
      checks run at each batch's exit.
    - A refused text fails the call, as with one token a call. The tokens the call took before the
      refusal are not reported, since the text is refused whole.
    - `decode` and `encode` stay, one token a call, and are the reference: a batch gives their
      tokens, octets and verdicts, whatever the slots, the items and the splits (invariant 5).

    Entry 30's structural index was dropped for one token a call. Its question reopens with batches,
    and design §8 step 18 asks it again from its profile.

    The alternatives refused:
    - A callback for each token, through a pointer: a call a token, the cost this entry removes. A
      comptime callback inlines, but compiles every caller's handling into the decoder's loop.
    - An iterator over a whole text: it needs the whole text in one call, which the streaming
      contract refuses (non-negotiable 3).

34. **The DEFLATE decoder's losing files: smaller gains, a wider table measured, and an x86-64-v3
    benchmark.** Ruled by the owner on 2026-09-28, during
    [issue 13](https://github.com/c4milo/stdx/issues/13). At 11b5b8a, stdx decoded gzip faster than
    libdeflate at the median on every runner CPU drawn: 1.101 of libdeflate's speed on the N2, 1.028
    on an AMD EPYC 9V74 and 1.005 to 1.021 on Intel Xeons. It was slower on 13 to 20 of the 39
    corpus files, depending on the CPU. The owner asked for every file ahead of libdeflate, and was
    asked which rules to relax for it. The rulings:
    - A change for the losing files may stay when it beats those files' own run-to-run spread in
      two jobs and costs no other file more than that file's spread. It amends decision 20's noise
      floor, the larger of 5% and the job's spread, for this work: the losing files need several
      gains of 1 to 3%.
    - The fast path's literal/length table may be measured at 12 bits (`literal_length_table_bits`,
      decision 14's S2), with the decoder's state budget of decision 12 raised to hold it. The
      limits change only if the runners' numbers earn it and the owner rules on it.
    - On x86-64, `bench-deflate` also times the gzip decoders with stdx built for x86-64-v3, beside
      the build for the architecture's baseline, which decision 21's caller ships: what a caller
      that builds for its servers' CPUs gets. The program runs where the host has x86-64-v3's
      instructions.

    Kept as they were: assertions in production (decision 17), the RFCs as the only source
    (decision 9), and decision 16's margins.

35. **Runtime safety off in the `json` encoder's token loop (claim J11), at the caller's choice.**
    Proposed on 2026-09-28, as decision 17's json measurement asks once construction has taken what
    it can (design §8 step 18). Ruled by the owner the same day, who asked whether it could be the
    caller's choice: a caller chooses it at compile time, and every check stays on unless it does.
    It is decision 16's first exception.

    **The measurement.** One A/B of the four files of claims J10's and J11's token loops, with
    runtime safety on, at d2998c4, and off, at 43698a9, where every function of the four starts
    with `@setRuntimeSafety(false)`: bench-json's workloads, five runs a side, both builds in one
    job on each runner (run [36515654643](https://github.com/c4milo/stdx/actions/runs/36515654643)).
    Throughput with safety off over throughput with it on:

    | Workload | N2, decoding | N2, encoding | EPYC 9V45, decoding | EPYC 9V45, encoding |
    |---|---|---|---|---|
    | CLDR's texts | 1.025 | 1.071 | 1.044 | 1.057 |
    | qlog's records | 1.024 | 1.053 | 0.987 | 1.089 |
    | The 17 text files as strings, median | 0.995 | 1.025 | 1.100 | 1.030 |
    | The same, lowest to highest | 0.931 to 1.022 | 1.000 to 1.054 | 0.981 to 1.184 | 0.985 to 1.209 |
    | The non-ASCII text | 0.982 | 0.998 | 1.020 | 1.082 |

    The larger spread of each token row was under 1% on the N2, but for qlog's decoding at 10.7%,
    and 2.8% to 8.3% on the EPYC.

    **What it shows.**
    - The encoder's loop gains 5.3% to 8.9% on the token workloads on both runners, past decision
      16's 5% floor. On the EPYC, CLDR's 5.7% is inside that row's 6.0% spread, decision 20's
      floor for the job.
    - The decoder's loop gains 2.4% and 2.5% on the N2, and −1.3% to +4.4% on the EPYC, under the
      floor. Its text files gain a median of 10% on the EPYC and nothing on the N2: escapes
      decoded on x86-64, which design §8 step 18 takes up by construction.

    **The ruling.**
    - `Claims` gains `encoder_token_loop_runtime_safety`, true by default. A caller that sets it
      false in the claims it passes `Encoder.encode_batch_with` runs the loop at that call site with
      Zig's runtime safety checks off in every function of `encoder_loop.zig`,
      `encoder_loop_string.zig` and, since claim J14, `encoder_loop_escapes.zig`. `encode_batch`
      and every other call keep them.
    - A test build, the fuzzer's included, and a Debug build keep the checks whatever the field
      says. A test of `encoder_loop_test.zig` requires every `@setRuntimeSafety` of those files to
      take the field, and the decoder's loop and the string walk to hold none.
    - bench-json times the encoder with the field false beside every claim on, and puts both beside
      the baselines.
    - Decision 16 gains a row with these numbers.
    - The decoder's loop keeps every check.
    - It amends decision 17's refusal of a switch that turns checks off for callers, for this loop
      alone: the switch is a call site's, and stdx's assertions stay on.

    What stays checked in the encoder's loop: Zig turns safety off in the function that says so, and
    a function it calls, inline or not, keeps its own, so `scan.zig`, `wide.zig` and
    `string_walk.zig` keep their checks. `std.debug.assert` keeps its check too, as its `unreachable`
    lies in its own function. An `unreachable` written in the loop's own functions becomes an
    assumption, as decision 17 warns.

    What it risks: a wrong room check in the loop writes past `output` instead of panicking. The loop
    reads the caller's items and not a peer's octets, and it checks the room an item takes before it
    writes the item (decision 16's J11 row).

    The alternatives refused:
    - The checks off in every ReleaseSafe build, stdx's choice and not a caller's, as first
      proposed.
    - The caller's choice with the checks off by default.
    - A switch at run time. It compiles the loop twice, and every binary carries both.
    - Both loops. The decoder's gain on the token workloads is under the floor, and the decoder
      reads a peer's octets, where a wrong margin reads or writes outside the buffers.
    - Neither. Every check stays, and the encoder gives up 5% to 9% on the token workloads.

36. **The finder's two rules that spend speed on size: the greedy level's covered inserts, and the
    lazy step's distance penalty.** Ruled by the owner on 2026-09-29, from a comparison of
    libdeflate's output with stdx's that keeps decision 9: the symbols of each stream, parsed and
    counted by a scratch tool, and never its source.

    What the comparison found, on the corpus of decision 15:
    - Level 1 emitted twice libdeflate's literals on dickens. A position a match covers never
      entered the hash heads, so a later match could not start there, and a head named a farther
      position than the nearest.
    - Levels 6 and 9 paid 13.3 bits a distance on json-1m against libdeflate's 10.6. The lazy step
      took the longer of its two matches whatever their distances, and a distance 8 KiB back costs
      13 more extra bits (RFC 1951 §3.2.5) than one under 32.

    The rules:
    - The greedy level makes every position a match covers, after its first, its hash's head, for
      a match of `covered_insert_len_max` octets or fewer, 8 at level 1: the 4 octets slide through
      a word, one octet loaded a position. Output over libdeflate's, the median of dickens,
      json-1m, css-1m, html-16k, x-ray, mozilla, E.coli, webster, kennedy.xls and nci: 1.121 to
      1.054, E.coli 1.215 to 1.016.
    - The lazy step compares the match waiting from the position before with the next position's
      by length less `lazy_distance_penalty_octets`, octets of literals a distance costs: 0 under
      32, 1 under 512, 2 under 4096, 3 beyond. Level 6's median goes from 1.017 to 1.007 and
      json-1m from 1.077 to 0.994; level 9's from 1.029 to 1.026 and json-1m from 1.108 to 1.013.
      No file grows more than 0.5%.
    - What they cost, run [36559451595](https://github.com/c4milo/stdx/actions/runs/36559451595)
      against run 36556604513 on the same CPU models, a Neoverse N2 and an EPYC 7763: level 1 at
      0.91 and 0.93 of its speed, the text files 0.80 to 0.88 and E.coli 0.68 and 0.73; level 6 at
      0.98 and 0.97, json-1m 0.75 on both; level 9 at 0.98 and 0.99, json-1m 0.63 and 0.66, samba
      0.70 and 0.74. The 39 files' median output over libdeflate's: level 1 1.101 to 1.055, level
      6 1.000 to 0.999, level 9 1.011 to 1.010.

    The alternatives refused, each measured on the same ten files (speed on the M1, which publishes
    no number, decision 10):
    - Inserting every covered position at level 1: 1.048, and json-1m a quarter slower, as its
      matches run long.
    - 15 and 16 hash bits at level 1, 64 and 128 KiB of heads against the 32 of decision 12: 1.048
      and 1.047 with the inserts above. Not worth the state.
    - The same penalty inside the chain walk, a farther candidate having to beat the found match by
      it: nothing on json-1m, E.coli 0.5% worse. The walk visits candidates nearest first and keeps
      the nearer of two equals already.
    - A `lazy_len` of 16 or 8 at level 6, the waiting match's length that skips the next search:
      json-1m 3.9% and 6.5% larger.
    - The four most recent positions of each hash in one row of the heads, with a 13-bit hash so
      the heads keep their 64 KiB: four times the false candidates, level 6 a fifth slower, level
      1's output 5% larger.
    - A second table keyed by 8 octets, another 64 KiB, so one probe finds a long match: skipping
      the walk after a match of 16 octets or more cost json-1m 3.2%, and after 32 or more the walk
      ran anyway for the table's insert.
    - A budget of 64 candidates at level 6 instead of 128, its cut 16: the M1 put it at 0.3 to
      0.6% larger for 12 to 27% of the time, and the owner asked for the runners' numbers. Run
      [36568474837](https://github.com/c4milo/stdx/actions/runs/36568474837), main (bb0d5c8) and
      the budget in one job: level 6 at 1.12 times its speed on the N2 and 1.15 on an EPYC 7763,
      no file slower, E.coli 1.7, reymont and json-1m 1.3; output over libdeflate's at the median
      from 0.999 to 1.000, a median 0.15% larger, 16 of 39 files by more than 0.2%, E.coli 1.6%,
      reymont 1.2%, xml 1.1%. Ruled adopted on 2026-09-29.

37. **A table lookup in the `json` module's UTF-8 check (claim J5).** Proposed on 2026-09-29,
    from design §8 step 18's non-ASCII rows, once construction in plain vectors had taken what it
    could. Ruled by the owner the same day: as an experiment first, on an unmerged branch with the
    A/B below, and landed only on its numbers. At 1247c3e stdx decodes the non-ASCII text at 0.866 of simdjson's speed on
    the N2 and 0.643 on an Intel Xeon Platinum 8573C, and encodes it at 0.757 and 0.662 (run
    [36522098273](https://github.com/c4milo/stdx/actions/runs/36522098273)). The encoder writes
    its input's UTF-8 as it is and the decoder writes a string's as it is, so on that text the
    check is the work.

    **The check today.** `scan.utf8_error_lanes` judges a block of 16 octets with each rule of RFC
    3629 §4 as a compare against a splat: about 14 compares, 3 shuffles that bring in the previous
    block's last octets, and 10 ANDs and ORs, before the stop test every block pays. With the
    check skipped, an experiment never merged (run
    [36522631693](https://github.com/c4milo/stdx/actions/runs/36522631693), branch
    `exp-json-utf8-ceiling` against 1247c3e), the non-ASCII text decoded 2.21 times as fast on
    the N2 and 1.83 times on the Xeon, and encoded 1.94 and 1.87 times as fast, with every other
    row inside its spread: the check is more than half of the time on that text, and that is the
    most a faster check can give.

    **The proposal.** Three lookups of 16 entries each, indexed by the high nibble of the octet
    before, its low nibble, and the high nibble of the octet itself, ANDed together: a lane left
    nonzero is an octet RFC 3629 §4 rules out within a window of two octets, which covers C0, C1
    and F5 up, a continuation octet after an octet that asks for none, an octet that is no
    continuation after one that asks for it, and the narrower second octet after E0, ED, F0 and F4.
    A character's third and fourth octets are judged as today, from whether the octet two or three
    back asks for them. About 9 vector operations a block against 27. The technique is Keiser and
    Lemire's, from their paper "Validating UTF-8 In Less Than One Instruction Per Byte" (2021); no
    implementation's source is read (entry 9).
    - The lookup is `tbl` on aarch64, in NEON's baseline, and `pshufb` on x86-64, which needs
      SSSE3, above the baseline: there it goes in the variant object claim J7's kernels already
      build for AVX2 (`build/variants.zig`), at 16 octets, and the baseline keeps the compares.
      Both are inline assembly with register operands only, as entry 16 admits.
    - The three tables are comptime data built from RFC 3629 §4's rules in `constants.zig`, and a
      test requires the lookup to judge every pair of octets, 65536 cases, as `utf8.zig`'s machine
      does, entry 28's reference; the existing tests over every sequence of three octets and the
      fuzzer cover the rest.
    - It is measured as entry 16 asks: the A/B of the lookup against the compares on both runners,
      five runs a side, and the gain must pass the noise on the non-ASCII text with no loss past
      the noise elsewhere. Below that, it leaves with its code.
    - The compares stay as the reference for every target without a kernel, and the tests run both.

    What it costs: a second kernel per architecture for one function, assembly that no lint reads,
    and a build variant on x86-64 the lookup alone needs; the module's first inline assembly.

    **The measurement, 2026-09-29.** The lookup against the compares alone, on the N2 (run
    [36558384471](https://github.com/c4milo/stdx/actions/runs/36558384471), before the x86-64
    kernel existed): the non-ASCII text decoded 1.333 times as fast and encoded 1.332, every other
    row inside its spread, and the J5 loss on samba gone. The batch that carried it, against main
    at 1247c3e (run [36568234592](https://github.com/c4milo/stdx/actions/runs/36568234592)): the
    non-ASCII text decoded 1.668 times as fast on the N2 and 1.443 on an AMD EPYC 9V45, and
    encoded 1.332 and 1.433; the text with its characters as `\u` escapes, which the module's own
    UTF-8 writer in the same batch serves, decoded 1.228 and 1.218 times as fast; tokens, ASCII
    text and hex strings stayed inside the noise on both. stdx decodes the non-ASCII text at 1.441
    of simdjson's speed on the N2, from 0.864, and encodes it at 1.008, from 0.756; on the EPYC
    9V45, at 0.744 from 0.516 and 0.929 from 0.648. Landed at c134f2c.

    **What was built, 2026-09-29.** `scan_utf8.zig` holds the check apart from `scan.zig`, in both
    forms, and takes the lookup where the target has one: every aarch64 target, and x86-64 with
    AVX2, which the module's baseline target lacks and its AVX2 variant object has. There the
    loops' string functions compile into the object whole (`variants/loop_string.zig`), and each
    loop calls its kernel once a string when the caller's level is AVX2. A first cut called the
    walk's block loop from inside the string function, and on an AMD EPYC 7763 the text files
    decoded at 0.62 to 0.83 of main's speed and encoded at 0.52 to 0.72, ASCII files included,
    the kernel called or not (run
    [36558900057](https://github.com/c4milo/stdx/actions/runs/36558900057)): x86-64 saves no
    vector register across a call, so a call inside the block loop kept the walk's state in memory
    through the loop. The call now sits outside every loop. The tables are built from RFC 3629 §4's
    constants at compile time. Two tests pin them: every pair of octets judged as utf8.zig's
    machine judges it, an octet UTF-8 never holds counted by its place alone since the tables flag
    it on the lane after; and every sequence of an edge octet and two more, at six places across
    two blocks of letters, run to the length the machine gives (`scan_test.zig`). Nine mutations
    were CAUGHT (commits b7baada and 7957e71).

    The alternatives:
    - The compares, as today. The reference, and the non-ASCII rows stay where the table above
      puts them.
    - The check at 32 or 64 octets a block. Refused by entry 30's measurement: at 64, each escape
      that stopped a run sent the whole block to the scalar path, 37% slower. Entry 47 takes 32 in
      the decoder's walk and the encoder's in the AVX2 variant object.
    - No check. RFC 8259 §8.1 requires UTF-8, and entry 27's decoder refuses a text that is not.
    - A lookup written in plain Zig from selects. Sixteen selects a lookup, more than the compares
      it replaces.

38. **simdutf as the baseline of the `json` module's UTF-8 check.** Proposed and taken on
    2026-09-29, from the question entry 37 left. Entry 37 measured the check inside the loops, where
    it is one cost among the stops, the copies and the escapes, against simdjson's and yyjson's
    whole parsers. The owner asked how the check itself compares with simdutf, the library that
    publishes the fastest UTF-8 validation and the algorithm entry 37 built from its paper. Only a
    check run alone answers that, so the module exports one, and bench-json times it beside
    simdutf's.
    - `json.is_utf8(octets)`, `scan_utf8.valid`: whether a buffer is UTF-8 whole (RFC 3629 §4),
      through the same `error_lanes` the loops run a block of 16 octets at a time, and utf8.zig's
      machine, entry 28's reference, over the character the last block cuts and the octets after
      it. It is a function of its input alone, keeps no state, and follows the module's rules: no
      heap, no I/O, a loop bounded by the input.
    - simdutf 9.2.1, 9.3.3 since 2026-11-10 when the owner asked for each baseline's latest
      release, and 9.5.1 since 2026-12-02 for the same reason, joins bench-json's baselines as a
      lazy package pinned by hash (entry 8), built from its sources with Zig's clang as simdjson
      is, its AVX-512 kernel left out on an x86-64 host without `evex512` for entry 27's reason,
      and absent on macOS with simdjson (entry 10).
      Its binding calls `validate_utf8` and nothing else (`bench/json/baselines/`).
      Beside both releases in one job (run
      [42766046990](https://github.com/c4milo/stdx/actions/runs/42766046990)), 9.3.3 validated at
      1.025 to 1.206 of 9.2.1 on the N2, median 1.096, and at 0.959 to 1.089 on an EPYC 7763,
      median 1.021. So on the N2 stdx's check, at 1.010 to 1.066 of 9.2.1 in that job, runs at
      0.879 to 1.014 of 9.3.3, median 0.939, below it in 17 of 18 rows
      ([issue 25](https://github.com/c4milo/stdx/issues/25)).
      Beside 9.3.3 in one job (run
      [46995678762](https://github.com/c4milo/stdx/actions/runs/46995678762)), 9.5.1 validated at
      0.996 to 1.060 of 9.3.3 on the N2, median 1.016, and at 0.965 to 1.076 on an Intel Xeon
      6975P-C, median 1.026. Each ratio divides simdutf's change by that of stdx's check, the same
      code in both trees, so the noise between the job's two runs drops out. So on the N2 stdx's
      check runs at 0.829 to 1.015 of 9.5.1, median 0.911, below it in 17 of 18 rows. On the Xeon
      6975P-C, which has AVX-512, the 64-lane copy runs at 1.104 to 1.338 of 9.5.1, median 1.275,
      above it in every row.
    - bench-json's section "UTF-8 validation against simdutf" (`bench/json/json_utf8.zig`) runs
      both over each string workload's octets, the ASCII texts and the non-ASCII one, interleaved
      in one run, the median of five with the spread, and lists the losses under entry 20's floor.
      Before it times anything, both must judge every buffer alike.
    - Nothing in `src/` reads simdutf's source or its output; the bench holds the only call.

    What it costs: a third C++ baseline in `bench/`, about 4 MB of source the first `-Doracles`
    build fetches, and one public function the module must keep.

    **What was built, 2026-09-29.** `is_utf8(octets, features)` is `scan_utf8.valid` at the level
    the caller's features pick. `valid` takes the buffer a group of `utf8_group_blocks` blocks at a
    time, four blocks and 64 octets: a group with no octet from 0x80 up costs its four loads, three
    ORs and one test, and its one possible fault, a character the block before it cut, is found on
    that block's last three lanes (`incomplete_octets`, `cut_character_len` as lanes); any other
    group runs the lookup a block at a time and ORs the verdicts as octets, which are read once,
    after the last group. The blocks after the last group run one at a time, and the last octets
    through utf8.zig's machine. Two costs were found on the way. LLVM split each block's load into
    a load of 13 lanes and three loads of one lane, with a copy between them, for the shuffles that
    read a block's low lanes: 24 loads and 12 copies a group in place of 4 loads. An empty assembly
    statement that takes the block in a vector register and gives it back (`loaded`) stops it. And
    the lookup's verdict took five vector instructions to become bools; XORing the lanes asked into
    the bit that marks a continuation octet after one leaves a nonzero octet on exactly the lanes
    that break a rule, in two (`error_octets_lookup`), and `error_lanes` now reads it with one
    compare, so the loops' block walk shares the saving. On x86-64 the check runs in the AVX2
    variant object when the caller's features name the level (`variants/scan_utf8.zig`,
    `wide.is_utf8`), where it takes the lookup; the module's own x86-64 target keeps the compares.
    Tests: `valid` against utf8.zig's machine with a sequence of edge octets at every offset of a
    buffer of two groups and a block, the ASCII group's cases by hand, and one verdict at the
    target's level and the features' (`wide.zig`), and the fuzzer draws buffers of up to four
    groups against the machine. Six mutations of `valid`: the cut before an ASCII group ignored,
    the asked lanes ORed, 0x80 let through, the last group's verdict alone kept and the thresholds
    one too high were CAUGHT; `previous` left behind an ASCII group was NOT CAUGHT and is
    equivalent, since a block that ends between characters asks nothing of the next, and a group
    of ASCII after one that ends inside a character is refused for the cut (commit 5369a3c).

    **Measured, 2026-09-29.** Paired against 0551a38, the check as the walk ran it, in run
    [36603861241](https://github.com/c4milo/stdx/actions/runs/36603861241). On the N2, `is_utf8`
    runs the ASCII text files at 1.005 to 1.083 of simdutf's speed (median 1.037; 30.0 to 43.6
    GB/s against simdutf's 34.0) and the non-ASCII text at 1.039 (5.77 GB/s against 5.56), from
    0.075 to 0.100 and 0.542 before: 10 to 14 times its old speed on ASCII and 1.9 on the
    non-ASCII text. On an Intel Xeon Platinum 8370C, the AVX2 object's copy runs the ASCII files
    at 0.340 to 0.460 of simdutf (36.2 to 47.4 GB/s against 106.2) and the non-ASCII text at 0.407
    (7.24 GB/s against 17.8), from 0.019 to 0.038 and 0.116: 17 to 23 times its old speed, and
    simdutf's AVX-512 kernel, 64 lanes to the object's 16, holds the rest. The loops share the
    lookup's shorter verdict: the non-ASCII text decodes at 1.098 and encodes at 1.101 of 0551a38
    on the N2, 1.056 and 1.045 on the Xeon; the ASCII files move within their noise, the hex
    strings among them, whose path the change does not touch. The second paired run,
    [36605683401](https://github.com/c4milo/stdx/actions/runs/36605683401), drew the N2 again and
    an AMD EPYC 7763: on the N2 the ASCII files at 1.012 to 1.083 (median 1.047) and the non-ASCII
    text at 1.039; on the EPYC 7763, where simdutf runs its AVX2 kernel of 32 lanes against the
    object's 16, at 0.575 to 0.844 (median 0.824; 43.2 to 50.4 GB/s against 59.4) and 0.520 (7.99
    GB/s against 15.4), from 0.027 to 0.034 and 0.151. In the loops there, the non-ASCII text
    decoded at 1.026 and encoded at 0.988; on the N2 at 1.100 and 1.101. bible.txt and html-1m
    decoded at 0.951 to 0.957 and 0.948 to 0.951 on the N2 in both runs, past their spread, and
    within 1.5% on both x86-64 CPUs, while the hex strings, whose path the change does not touch,
    moved 2 to 5% up on the N2 in both runs: the binary's layout moved with the change, not the
    loops' work. By decision 20's rule no file loses in every job, and the change stays. What the
    x86-64 gap wants, a copy of the check at 32 lanes for AVX2 and 64 for AVX-512, is a width the
    json module's variant object does not build (wide.zig), and is left to the owner.

    **What changed, 2026-12-03 ([issue 25](https://github.com/c4milo/stdx/issues/25)).** On the
    N2, `utf8.is_valid` ran the ASCII files at 0.879 to 0.983 of simdutf 9.3.3 in run
    [46962349391](https://github.com/c4milo/stdx/actions/runs/46962349391). A group of ASCII cost
    eight vector instructions where simdutf's costs six. The two more were the test of the block
    before the group (`incomplete_octets`) and a copy of the group's last block into `previous`.
    `groups_errors` now tests each group once. A group of other text goes to the lookup, as
    before. A group of ASCII starts a run, which `ascii_groups_rest` takes in a loop of its own,
    whose groups change no vector. The run ORs `incomplete_octets` of `previous` into the
    verdicts once, and leaves `previous` behind, which the equivalence above allows.
    - On llvm-mca 18's models, with each loop's lines chosen by hand, a group of ASCII costs 3.0
      cycles on the Neoverse N2, from 4.0; simdutf 9.5.1's own loop costs 3.0. The AVX2 copy's
      group costs 2.7 cycles on Zen 3 and 3.0 on Ice Lake, from 3.9 and 4.8. The AVX-512 copy's
      costs 2.5 on Zen 4 and 3.8 on Ice Lake, from 3.4 and 5.0.
    - A group of other text costs what it cost before: 36.5 cycles on the N2, from 37.0. The
      AVX2 copy's costs 24.0 on Zen 3 and 31.0 on Ice Lake, from 25.0 and 31.5. The AVX-512
      copy's costs 33.4 on Zen 4 and 40.0 on Ice Lake, from 34.5 and 40.0.
    - Run [47013226023](https://github.com/c4milo/stdx/actions/runs/47013226023) measured this
      form against c2fa7fe, the loop before it, in one job on each runner. simdutf 9.5.1's ratio
      between the two trees is the control for the runner's drift.
      - On the Neoverse N2 the 18 files ran at 1.151 of the old loop, median, from 0.996 to
        1.308. The non-ASCII text ran at 0.996. stdx ran at 1.005 to 1.085 of simdutf, median
        1.04, where the old loop ran below simdutf on 17 of the 18 files.
      - On an AMD EPYC 9V74 the 64-lane copy ran at 1.031 of the old loop, median, from 0.996 to
        1.064. The AVX2 copy ran at 1.061, from 0.997 to 1.105. The non-ASCII text ran at 1.031
        and 0.998. The 64-lane copy ran at 1.110 to 1.303 of simdutf, median 1.24.
    - The first form, which run
      [46999714535](https://github.com/c4milo/stdx/actions/runs/46999714535) measured, took
      every group through the run's loop. It ran the ASCII files at 1.145 of the old loop on the
      N2, median, and 1.030 of simdutf 9.5.1. It also ran the non-ASCII text at 0.904 of the old
      loop there, and at 0.935 in the AVX2 copy on an AMD EPYC 9V74. A group of other text took 11
      branches in place of 3, and a move from a general register to a vector one. It cost 39.5
      cycles on the N2 model and 32.0 on Zen 3 with AVX2.
    - An index that grows a group a pass added ReleaseSafe's overflow check, a fourth branch a
      group of ASCII, so each loop takes the groups left as a slice.
    - Tests: a sequence at the end of a group and one after a group of ASCII, at each width and
      level, and `groups_errors` alone after a block that cuts a character. Six mutations were
      CAUGHT: the run's OR of `incomplete_octets` dropped, that OR made for every group, the
      ASCII test on a group's first block alone, `previous` not moved, a run that reaches the end
      not ending the pass, and the group after a run not taken. One is equivalent: a run that
      keeps its last group of ASCII sends that group to the lookup, which gives the same verdict.

    The alternatives:
    - No measurement of the check alone: entry 37's rows against simdjson and yyjson stand for it.
      Refused because they mix the check with the rest of the loop, and a check slower than the
      state of the art would hide behind a faster copy.
    - simdjson's `validate_utf8`, already built. It is the same family of algorithm in a copy
      simdjson keeps, not the library that leads on UTF-8, and the owner named simdutf.
    - Timing the check through the walk with the copies and stops taken out. The walk's shape is
      the walk's; a validator that a caller may run over a buffer is what a caller compares.

39. **A wider copy of the `json` module's UTF-8 check on x86-64.** Ruled by the owner on
    2026-09-29, from the gap entry 38 measured. There `is_utf8` ran 16 lanes a block in the AVX2
    object, while simdutf ran 32 on an AMD EPYC 7763 and 64 on an Intel Xeon Platinum 8370C: stdx
    ran the ASCII text files at 0.575 to 0.844 and 0.340 to 0.460 of simdutf's speed, and the
    non-ASCII text at 0.520 and 0.407 (runs
    [36603861241](https://github.com/c4milo/stdx/actions/runs/36603861241) and
    [36605683401](https://github.com/c4milo/stdx/actions/runs/36605683401)). The owner ruled to
    build the wider copies.
    - `scan_utf8.valid_by(width, form, octets)` holds the check at any width: groups of
      `utf8_group_blocks` blocks, then blocks of the width, then blocks of 16, and the last octets
      through utf8.zig's machine. The variant object runs it by the lookup at AVX2's 32 lanes and at
      AVX-512's 64, a level it now builds for the check alone (`variants/scan_utf8.zig`,
      `build/modules.zig`). VPSHUFB looks each 16 lanes up in their own 16 entries, so each table
      repeats once for each 16 lanes.
    - `wide.CheckLevel` picks the width from the caller's features: AVX-512's, then AVX2's, then
      the module's own 16. The loops keep `Level`, whose AVX-512 kernels ran hex strings slower
      (entry 30), and the walk keeps 16 lanes, which step 17 measured against 64 (37% slower on
      non-ASCII text, a rescan for each escape); the check has no octet to stop at, and takes the
      widest.
    - Zig's own x86-64 backend cannot place a 512-bit operand of inline assembly, so the lookup at
      32 and 64 lanes compiles in the variant object alone, which LLVM builds. The module's own
      code runs those widths by the compares, the reference, and its tests hold them to utf8.zig's
      machine on every target (`scan_utf8.Form`).
    - Tests: each of 25 characters and faults on every lane of a buffer that crosses every
      boundary a width has, at 32 and 64 lanes by the compares on every target, by the lookup where
      LLVM builds it for the CPU, and through each kernel at every level the CPU runs; the fuzzer
      does the same with its own buffers. The AVX-512 kernel runs only on a CPU with AVX-512, which
      the M-series host and Rosetta lack. So bench-json requires every copy of the check to judge
      20000 seeded buffers and each workload, whole and with an octet changed, as the module's own
      16 lanes and simdutf do before it times anything, and every run on such a runner checks it.
    - The wider copies start their loads on a line of their width (`aligned_start`): they judge
      one block from the buffer's first octet, unaligned, then load every block from the next line
      on, the three octets before it placed in one shuffle. A first cut loaded from the buffer's
      first octet, and on an Intel Xeon Platinum 8370C the 64-lane copy ran 16 files at 55 GB/s and
      the one whose buffer sat on a line at 163, while simdutf ran the same files at 107 and 55 (run
      [36628661670](https://github.com/c4milo/stdx/actions/runs/36628661670)). bench-json now times
      the check at six offsets from a line. On an AMD EPYC 9V45 the aligned start took an ASCII
      text at those offsets from 142 to 147 GB/s up to 199 to 207, with simdutf at 132 to 140 (run
      [36634334010](https://github.com/c4milo/stdx/actions/runs/36634334010)). A buffer under
      `utf8_aligned_len_min`, 1 KiB, keeps its unaligned loads, where the setup costs more than the
      loads it saves.
    - The same run decoded the hex strings at 0.62 to 0.79 of their speed on the EPYC 9V45 with
      the decoder's code unchanged: the variant object's text was aligned to 16 octets, so every
      change to the module's own code moved the object and its kernels within their lines. Each
      kernel and each of the loops' string functions now starts on a 64-octet line
      (`kernel_alignment`), and its loops sit where its own code puts them.

    **Measured, 2026-09-29.** Two paired runs of ee0f015 against main at 6fa420f,
    [36643926336](https://github.com/c4milo/stdx/actions/runs/36643926336) and
    [36643928058](https://github.com/c4milo/stdx/actions/runs/36643928058), drew the N2 twice, an AMD
    EPYC 9V45 and an AMD EPYC 7763.
    - On the EPYC 9V45, with AVX-512, `is_utf8` ran the ASCII text files at 1.206 to 1.603 of
      simdutf's speed (median 1.422) and the non-ASCII text at 1.087: 1.86 to 2.46 times main's
      speed on the ASCII files and 3.84 on the non-ASCII text. Its 64 lanes ran the ASCII files at
      1.08 to 1.57 of its own 32 in the same job (median 1.42) and the non-ASCII text at 2.12, so a
      CPU with AVX-512 keeps the 64-lane copy.
    - On the EPYC 7763, with AVX2, the 32-lane copy ran the ASCII files at 0.950 to 1.190 of
      simdutf's speed (median 1.008) and the non-ASCII text at 0.952, from 0.596 to 0.979 and
      0.521 at main.
    - The N2's copy, which the batch leaves as it was, stayed at 1.01 to 1.08 and 1.04.
    - No Intel Xeon was drawn after the aligned start. Before it, the Xeon 8370C ran the 64-lane
      copy at 0.511 to 0.551 of simdutf's speed on the 16 files off a line (run 36628661670).
    - The placement proof (entry 20) built bench-json for both runners' targets at both commits.
      Outside the check and bench-json's own UTF-8 section, every function of stdx and of the
      benchmark's timing loop is identical apart from its address. So the decoder's and encoder's
      rows moved by placement alone, the kernels now each on a line: on the EPYC 9V45 the hex
      strings decoded 1.27 to 1.65 times as fast and E.coli 1.45, and on the N2 bible.txt and
      html-1m decoded at 0.95 in both runs.

    What it costs: two kernels more in the variant object, the AVX-512 level built for the json
    module, a width through the check, and up to 63 octets of padding before each aligned kernel.

    The alternatives:
    - The check at 16 lanes on x86-64, as entry 38 built it. simdutf stays 1.2 to 2.9 times as fast
      there.
    - A 32-lane copy alone, for every x86-64 CPU with AVX2. Measured against the 64-lane copy in the
      same job on a CPU with AVX-512; the numbers decide.
    - The walk at the wider widths too. Refused by step 17's measurement above, and reopened by
      entry 47 for the decoder's walk and the encoder's at 32 in the AVX2 variant object.

    **Amended on 2026-12-21: one block over the last octets, in place of `Validator`.** The owner
    ruled it through the question prompt, from a proposal that measured two ends.
    - Why. The octets after the last block went through `Validator`, 9 instructions for each octet
      of ASCII. With the aligned start, they are `(len - start) % 16` octets, so the address of a
      buffer set their count. On `x86_64_v3`, a call over 1 KiB of ASCII took 255 to 549
      instructions by its address alone. In connect-zig, a change that moved a 1 KiB text added 72
      instructions to an echo of 3,305, past that project's gate of 2%.
    - What. `valid_by` ends with one block of its own width over the last octets
      (`last_block_valid`). `block_before` gives it the octets before its start, and
      `incomplete_octets` refuses a character that the end cuts. The block may overlap the blocks
      before it. The check of an octet reads at most the three octets before it, so an octet that
      two blocks judge gets the same verdict from each.
    - The 32- and 64-lane copies take no blocks of 16 now. A buffer shorter than the width goes at
      16 lanes, and a buffer under 16 octets goes through `Validator`. simdutf 9.5.1 ends its check
      the same way: it checks its last 64 bytes in place.

    **Measured, 2026-12-21.** connect-zig's run
    [50821226924](https://github.com/c4milo/connect-zig/actions/runs/50821226924) counted `is_valid`
    under callgrind on an AMD EPYC 9V74, built with `-Dcpu=x86_64_v3`, so the 32-lane copy ran. Each
    cell is the least, the median and the most instructions of one call over 32 offsets from a line.

    | text | octets | the tail | the last block |
    | --- | ---: | ---: | ---: |
    | ASCII | 1,020 | 481 / 481 / 481 | 329 / 329 / 329 |
    | ASCII | 1,024 | 255 / 466 / 549 | 253 / 372 / 372 |
    | ASCII | 1,104 | 353 / 439 / 511 | 316 / 344 / 359 |
    | French | 1,026 | 1,057 / 1,184 / 1,310 | 1,013 / 1,035 / 1,055 |

    - One step stays. An aligned buffer of 1 KiB takes 253 instructions, and each other offset 370
      to 372: the others judge the unaligned first block, and blocks of 32 after the groups.
    - Before each count, the probe held each verdict to `std.unicode.utf8ValidateSlice`, for the
      text and for a fault at each of its first and last 40 octets.
    - Mutations of the tests, 4 CAUGHT: no `incomplete_octets` in the last block, zeros as its block
      before, no last block, and the verdict of the blocks ignored.
    - Timed against main, 2026-12-21. Two bench-json runs, one for each build, first showed
      bible.txt about 20% slower on an AMD EPYC 9V45. The two builds had the same group loop apart
      from registers, and main's own run timed one buffer at 157,666 and at about 200,000 MB/s. So a
      probe linked main's copy (ca70f688) into one program beside this one, and timed the two in
      turns over the same buffers.
    - The probe ran in [50853916164](https://github.com/c4milo/stdx/actions/runs/50853916164) and
      [50853966761](https://github.com/c4milo/stdx/actions/runs/50853966761), on an AMD EPYC 9V45,
      an Intel Xeon Platinum 8573C, a Neoverse-N2 and a Neoverse-V3. It timed 180 rows: each
      workload and each offset from a line, at the host's width and, on x86, at 32 lanes. No row
      was slower than main past decision 20's noise floor. The lowest ratio was 0.9725, at 32
      lanes over bible.txt at offset 1 on the 9V45, with spreads of 3.5% and 5.3%. Before it
      timed, each job held each copy's verdicts to the module's own 16 lanes.

    What it costs: one block where a buffer that ends on a block had no octets for the machine, and
    an aligned buffer of 1 KiB took 255 instructions with the tail and takes 253.

    The alternatives:
    - One block of 16 at the end, with the blocks of 16 kept. Measured in the same run: the median at
      1 KiB fell to 407, and two steps stayed, at 272, 391 and 426.
    - The tail as it was, with the cause recorded.
    - The last octets copied into a block of zeros, as simdutf does for a short input. It adds a copy
      that an overlapping block does not need.
    - A higher `aligned_len_min`. The spread starts at the new minimum, and a buffer under it loses
      the aligned start.

40. **`platform`: what the CPU offers, probed once when a program starts, and the one module that
    may make a syscall.** Ruled by the owner on 2026-09-29, in colibri's session, as [issue
    15](https://github.com/c4milo/stdx/issues/15) records. The owner confirmed each point below on
    2026-09-30, through the question prompt.

    **What it is.** A program calls `platform.probe()` once, at start, and passes the fields of the
    `Cpu` it returns down its stack: to a TLS stack's configuration, for example, which hands them
    to each session. It is the shape of `codec.Features.detect()` (entry 21). No library calls it,
    and stdx keeps no copy of the answers (invariant 4).

    ```zig
    pub const Answer = enum { yes, no, not_known };
    pub const Cpu = struct { aes_clmul: Answer, dit: Answer, sha256: Answer, sha512: Answer, sha3: Answer };
    pub fn probe() Cpu;
    ```

    - `aes_clmul` says whether the CPU has the AES instructions and a carry-less multiply of two
      64-bit values. It is `yes` only when the CPU has both.
    - `dit` says whether the CPU has Arm's FEAT_DIT: the PSTATE.DIT bit, under which Arm's timing
      statement for instructions such as MADD and UMULH holds.

    **Where each answer comes from.**
    - x86-64, on every system: CPUID leaf 1, ECX bit 25 (AES-NI) and bit 1 (PCLMULQDQ). `dit` is
      `not_known`: x86-64's matching mode, DOITM, is one the operating system sets on Ice Lake and
      later parts, and user code cannot read it.
    - aarch64 Linux: the AT_HWCAP word through `getauxval`, bit 3 (HWCAP_AES), bit 4 (HWCAP_PMULL)
      and bit 24 (HWCAP_DIT).
    - aarch64 macOS: `sysctlbyname` of `hw.optional.arm.FEAT_AES`, `hw.optional.arm.FEAT_PMULL`
      and `hw.optional.arm.FEAT_DIT`. All three read 1 on the owner's M1 Pro, under macOS 26.6.2.
    - Any other aarch64 system: `yes` for a feature the build target guarantees, and `not_known`
      otherwise.
    - Any other architecture: `not_known`.

    Where Linux's or macOS's source gives no answer, the target's guarantee stands in, as on any
    other aarch64 system. `getauxval` returns 0 when it finds no AT_HWCAP entry, which Zig's reader
    does in a program that starts in libc but whose Zig code was built without it. A macOS release
    older than a sysctl name has no value for it.

    **The one module that may make a syscall.** macOS's `sysctlbyname` is a syscall; Linux's
    `getauxval` reads memory the kernel wrote at start, and CPUID is an instruction. `platform` may
    make the syscall because a program makes the call once, and no codec path runs it.
    - `tools/lint/io.zig` reads `src/platform/` under a configuration of its own. It allows
      `std.c.sysctlbyname` beside `getauxval` and refuses every other chain the rule's list names,
      so the probe opens no file, starts no thread and prints nothing. Every other directory under
      `src/` refuses `sysctlbyname` as before (invariant 2).
    - No module imports `platform`, and `platform` imports nothing (invariant 14). The module-graph
      rule's table gives no module an edge to it, and `zig build graph-check` requires an import of
      it from `src/compress/deflate/` to fail.

    **It only reads.** `platform` changes no CPU state. It offers no call that sets PSTATE.DIT for
    the calling thread (`msr dit, #1`). The owner revisits this only if [chapulin issue
    186](https://github.com/c4milo/chapulin/issues/186) rules that the caller sets PSTATE.DIT.

    **Its own CPUID.** `platform` runs CPUID in a function of its own and does not import `codec`,
    whose `Features` runs the same instruction. The copy is one function of a dozen lines, and the
    module graph gains no edge from `platform`.

    **The check.** `zig build platform-check`, which `zig build test` runs, so it runs on every
    runner of entry 26. `tools/platform_check.zig` requires `probe()` to give the answers the host
    reports through a source the probe does not read: on Linux, /proc/cpuinfo's `flags` line on
    x86-64 and its `Features` line on aarch64; on macOS, `sysctl hw.optional.arm`.
    - The build compiles `platform` for the generic CPU of the host's architecture, so no answer
      comes from the target. The check refuses to run when built for a CPU that guarantees a feature
      it reads.
    - On Linux it runs twice, without libc and with it: the probe reads the auxiliary vector through
      Zig's `getauxval` in one and libc's in the other.
    - It is a tool and not a unit test because it reads a file and runs a process, which no source
      under `src/` may do. The unit tests hold each bit, each sysctl value and each target's
      guarantee to its answer.

    What it costs: a syscall inside stdx, a second configuration of the io rule, and a ninth module.

    The alternatives refused:
    - Fields in `codec.Features`, the issue's first form. `Features` chooses the codecs' SIMD paths
      and makes no syscall (entry 21). macOS's sysctl would put a syscall in the module every codec
      imports, and neither answer chooses a codec path.
    - A module of the caller's own. Each program that needs the answers would write the CPUID,
      AT_HWCAP and sysctl reads again.
    - One call per answer. A program passes one value down its stack, as it passes
      `codec.Features`, and one call reads each source once.
    - A call that sets PSTATE.DIT, above.
    - A compile error on any other system. A program built for one would fail to build to learn what
      it can do without, and `not_known` says what the program cannot read.
    - Importing `codec`'s CPUID. It adds an edge to the module graph, which CLAUDE.md asks the owner
      about first, to save a dozen lines.
    - `src/platform/` left out of the io rule. The probe could then open a file, start a thread or
      print, and it needs none of them.
    - `sysctlbyname` added to the io rule's shared exceptions. Every module could then call it.
    - The comparison as a unit test of the module, above.

    **Amended on 2026-10-24: three SHA answers.** colibri asked for them in [issue
    19](https://github.com/c4milo/stdx/issues/19), and the owner approved the request. colibri
    states chapulin's SHA bits from them; chapulin measured one TLS 1.3 handshake on the N2 at
    1.36 times OpenSSL's instructions without them and 0.97 with them.
    - `Cpu` gains `sha256`, `sha512` and `sha3`, each an `Answer`, read with the others.
    - aarch64 Linux: AT_HWCAP bits 6 (`HWCAP_SHA2`), 21 (`HWCAP_SHA512`) and 17 (`HWCAP_SHA3`),
      as the kernel's `arch/arm64/include/uapi/asm/hwcap.h` numbers them.
    - aarch64 macOS: `hw.optional.arm.FEAT_SHA256`, `FEAT_SHA512` and `FEAT_SHA3`.
    - x86-64: `sha256` from CPUID leaf 7, EBX bit 29 (SHA, the SHA-1 and SHA-256 instructions).
      `sha512` from leaf 7's subleaf 1, EAX bit 0 (SHA512), and `yes` only when leaf 1 reports
      AVX and OSXSAVE and XCR0 holds the SSE and AVX state: the instructions take YMM registers. A
      leaf or subleaf past the CPU's last reads as 0. `sha3` is `no`: x86-64 has no SHA-3
      instructions.
    - From the target, on any other aarch64 system and where a source gives nothing: Zig's `sha2`
      guarantees `sha256`, and its `sha3` both `sha512` and `sha3`.
    - The check compares them with /proc/cpuinfo (`sha2`, `sha512` and `sha3` on aarch64,
      `sha_ni` and `sha512` on x86-64) and with macOS's sysctl values (`leaf7_features`' `SHA` on
      x86-64, where no Intel Mac has the SHA-512 instructions).

    **Amended on 2026-10-25: SSSE3 and SSE4.1.** The owner filed [issue
    20](https://github.com/c4milo/stdx/issues/20) for colibri. chapulin's SHA-256 code on x86-64
    runs SSSE3 and SSE4.1 instructions beside the SHA ones. The x86-64 baseline holds neither, and
    a hypervisor can hide them while it shows the SHA extensions.
    - `Cpu` gains `ssse3` and `sse4_1`, Zig's names for the features, each an `Answer`.
    - x86-64: CPUID leaf 1, ECX bit 9 (SSSE3) and bit 19 (SSE4.1).
    - aarch64, on every system: `no`. No aarch64 source reports them, and a target never answers
      `no`, so `probe` sets them after it reads the source.
    - The check compares them with /proc/cpuinfo's `ssse3` and `sse4_1` on x86-64, and with
      `machdep.cpu.features`' `SSSE3` and `SSE4.1` on an Intel Mac.

    **Amended on 2026-11-01: AVX2 and VAES.** The owner filed [issue
    16](https://github.com/c4milo/stdx/issues/16) for colibri, and approved the work on
    2026-11-01. chapulin 0.2.0's `CH_CPU_AVX2` and `CH_CPU_VAES` bits pick its 256-bit kernels.
    - `Cpu` gains `avx2` and `vaes`, each an `Answer`, under the definitions chapulin's
      `cpu_cfg.h` gives the two bits.
    - x86-64: `avx2` from CPUID leaf 7, EBX bit 5. `vaes` from leaf 7's ECX bits 9 (VAES) and 10
      (VPCLMULQDQ), and `yes` only when the CPU has both and `avx2` is `yes`. chapulin's VAES bit
      states both instructions on the 256-bit registers, as `aes_clmul` pairs AES with PCLMULQDQ.
    - Each takes YMM registers, so each is `yes` only when leaf 1 reports AVX and OSXSAVE and XCR0
      holds the SSE and AVX state, as for `sha512`.
    - aarch64, on every system: `no`, as for `ssse3` and `sse4_1`.
    - The x86-64 probe moves to `src/platform/platform_x86.zig`, to keep each file under 500
      lines. Its read takes CPUID and XGETBV as a parameter, so a unit test gives it fixed
      registers.
    - The check compares them with /proc/cpuinfo's `avx2`, `vaes` and `vpclmulqdq` on x86-64, and
      with `machdep.cpu.leaf7_features`' `AVX2`, `VAES` and `VPCLMULQDQ` on an Intel Mac.
    - Not in this amendment: a call that sets PSTATE.DIT. `probe` still changes no CPU state.

    **Amended on 2026-11-19: SVE2 and the core's MIDR_EL1.** colibri asked for two answers for
    chapulin v0.10.0, and the owner confirmed the work and ruled each point below on 2026-11-19,
    through the question prompt. chapulin's new `CH_CPU_SVE2` bit runs ChaCha20 on SVE2's XAR. Its
    decision 240 asks a caller to leave `CH_CPU_CONSTANT_TIME_SHA3` clear on Arm's Neoverse N2
    (implementer 0x41, part 0xd49), where the SHA-3 instructions run Keccak 1.8 times slower.

    ```zig
    pub const Midr = struct { implementer: u8, variant: u4, architecture: u4, part: u12, revision: u4 };
    pub const Cpu = struct { ..., sha3: Answer, sve2: Answer, ..., vaes: Answer, midr: ?Midr };
    ```

    - `sve2` says whether the CPU has Arm's FEAT_SVE2. aarch64 Linux: AT_HWCAP2 bit 1
      (HWCAP2_SVE2). Where an AT_HWCAP word came, an AT_HWCAP2 of 0 is a CPU without SVE2.
      aarch64 macOS: `sysctlbyname` of `hw.optional.arm.FEAT_SVE2`. macOS 26 does not define the
      name, so a Mac answers `not_known`. x86-64: `no`.
    - `midr` holds MIDR_EL1's five fields, where Arm's Architecture Reference Manual places them.
      A caller tells a core by its implementer and part, so stdx keeps no list of cores. It is null
      on x86-64, on macOS, and on Linux without HWCAP_CPUID.
    - **MIDR_EL1 with no I/O.** On aarch64 Linux the probe runs `mrs` on MIDR_EL1 where AT_HWCAP
      has HWCAP_CPUID, bit 11. Without the bit, the read raises SIGILL. The kernel traps the read,
      emulates it, and returns the value of the core where the read ran (the kernel's
      Documentation/arch/arm64/cpu-feature-registers.rst, sections 2 and 4). So the probe opens no
      file and makes no syscall.
    - On a system with cores of more than one kind, a thread may move to another kind after the
      probe. The field names the core where the probe ran.
    - A target guarantees features and names no core. So where the system gives nothing, the
      target's answer fills `sve2`, and `midr` stays the system's.
    - Linux's reading moves to `src/platform/platform_linux.zig`, to keep `platform.zig` under 500
      lines. Its read takes the MIDR's reader as a parameter, so a unit test shows that a word
      without HWCAP_CPUID reads no MIDR.
    - **The check.** /proc/cpuinfo's `Features` line answers `sve2`. Where it names `cpuid`, the
      MIDR is the one that a core's `CPU implementer`, `CPU variant`, `CPU part` and `CPU
      revision` lines give: the core whose values match the probe's, or the first core. Linux
      prints `CPU architecture: 8` for every core, which stands for MIDR_EL1's 0xf. On macOS,
      `sysctl hw.optional.arm`'s `FEAT_SVE2` answers `sve2`. In a Linux container on the owner's
      M1 Pro, the probe and /proc/cpuinfo both gave implementer 0x61 and part 0, without libc and
      with it. On the hosted aarch64 runner of CI run
      [44650971945](https://github.com/c4milo/stdx/actions/runs/44650971945), both gave
      implementer 0x41, part 0xd49 and `sve2` `yes`: a Neoverse N2.
    - The alternatives refused:
      - A `core` enum of named cores. stdx would keep a list of cores and add one for each caller.
      - A `neoverse_n2` answer. It names one core for one caller's rule.
      - A read of `/sys/devices/system/cpu/cpu0/regs/identification/midr_el1`, as chapulin's
        `examples/cpu_probe.c` does. It is a file read, which non-negotiable 1 refuses.
      - `no` for SVE2 on macOS. It states an answer that the probe did not read.
    - A new field of `Cpu` changes the public API, so the next release is a MINOR one (decision 65).

    **Amended by the owner on 2026-11-24: the codecs import `platform`, and a lint rule keeps the
    probe out of them.** The owner ruled the same day that `CpuFeatures` belongs in `platform`
    (entry 21 as amended), and that this entry changes with it. The ruling replaces "No module
    imports `platform`" above, and entry 6's "which no other module imports". Invariant 14
    changes with it.
    - `platform` holds both reads of the CPU. `probe` gives the `yes`, `no` and `not_known`
      answers a TLS stack asks for. `CpuFeatures.detect` gives the booleans a codec's fast paths
      read. `Cpu`, `Answer` and `probe` do not change.
    - `platform` still imports nothing, so a module that imports it reaches no other module
      through it. Each module whose calls take `CpuFeatures` imports it.
    - The import ban kept the probe's syscall out of every codec path. A lint rule keeps it out
      now: `cpu-probe`, pepegrillo's `forbidden_references` as `tools/lint/cpu_probe.zig`
      configures it. Under `src/`, outside `src/platform/`, it refuses `platform.probe` and
      `platform.CpuFeatures.detect`, as written or through a file-level alias. It also refuses a
      call of any function named `detect`, the name of no other function in stdx.
    - The rule leaves out each test file and each `test` block: a test reads the host's CPU to
      reach every path the host has. The tools and the benchmarks are programs, and the rule
      reads neither.
    - `getauxval` joins `sysctlbyname` as a call that `src/platform/` alone may make (entry 21 as
      amended).
    - `zig build graph-check` compiles `@import("platform")` from `src/compress/deflate/` as a second
      control, which must compile. It no longer requires that compile to fail.
    - "Its own CPUID" above: `platform` now holds two CPUID functions, the probe's in
      `platform_x86.zig` and the detection's in `platform_cpu_features.zig`. The move kept each
      function as it was.
    - Design §8 step 20's entry, amended the same day, records the check and its mutations.
    - The alternatives refused:
      - The import ban, with the type in `codec`. The owner ruled that the type belongs in
        `platform`.
      - A module of its own for `CpuFeatures`. It adds a module, and the ruling names `platform`.
      - The graph alone, with no rule. It gives a codec `probe` with the type.
      - A rule that reads a codec's tests too. A test would lose the detection that reaches every
        path of its host.

    **Amended by the owner on 2026-11-25: `platform` reads and sets a thread's data-independent
    timing.** The owner asked whether stdx can detect the timing mode, and chose a read and a set
    when told that Linux and macOS start each thread with PSTATE.DIT clear. "It changes no CPU
    state" above stays true of `probe`.
    - `data_independent_timing(cpu)` reads the calling thread's PSTATE.DIT on arm64 with one
      `mrs`. It answers `no` on a core whose `dit` is `no`, and `not_known` where `dit` is
      `not_known`, because the read faults on a core without FEAT_DIT. On x86-64 it answers
      `not_known`: DOITM is a bit of IA32_UARCH_MISC_CTL, which only the operating system reads.
    - `set_data_independent_timing(cpu, enabled)` sets or clears it with one `msr`, checks the
      mode it wrote, and returns true. It returns false where the read would answer anything but
      `yes` or `no`, and on x86-64, where user code cannot set DOITM. A `bool` and not an error:
      no RFC states the refusal, and a program reads the result as the timing it states.
    - Neither call is a syscall, and each acts on the calling thread alone. The `cpu-probe` rule
      refuses both outside `src/platform/` and the tests: a library call runs on a thread it did
      not start, so only the program sets the mode. `stdx.crypto.init` takes the program's
      statement, which the program makes after it sets the mode (entry 87 as amended again).
    - Each instruction names the register by its encoding, `s3_3_c4_c2_5`, which an assembler
      takes for any CPU model. The name `DIT` needs the target feature `dit`.
    - The alternatives refused:
      - A read alone. On a thread the program has not set, it answers `no`, so a program would
        still write the `msr` itself.
      - `init` that sets the mode. It would set it on the calling thread alone, and the rule above
        keeps library code from it.
      - A read of DOITM through `/dev/cpu/*/msr`. It is a file read, which non-negotiable 1
        refuses, and it needs root.

    **Amended again by the owner on 2026-11-25: `CpuFeatures` is the one CPU type a program
    passes.** The owner chose to consolidate on `platform.CpuFeatures` as the API a program
    names, and to enhance it first, so that it serves what `Cpu` serves.
    - `CpuFeatures` gains `aes`, `sha256`, `sha512`, `sha3`, `sve2`, `dit` and `vaes`, each read
      as `probe` reads it. On x86-64 that is CPUID leaves 1 and 7 and leaf 7's subleaf 1, with
      XCR0. On aarch64 Linux it is AT_HWCAP and AT_HWCAP2. On a Mac it is the M-series facts,
      which Zig's targets for Apple's cores guarantee. Detection still makes no syscall.
    - A field is a boolean: false where the CPU lacks the feature or nothing says. `probe`'s
      `not_known` becomes false, which fails closed. MIDR stays `probe`'s alone, because no
      program reads it.
    - `data_independent_timing` and `set_data_independent_timing` take `CpuFeatures`, and the
      read returns a `bool`. `crypto.init` takes `.features` in place of `.probe` (entry 87 as
      amended a fifth time). A program then detects once, for its codecs and for `stdx.crypto`.
    - `probe`, `Cpu` and `Answer` stay until colibri, cocuyo, stompy and connect-zig read
      `CpuFeatures`. A test holds `CpuFeatures.detect()` to `probe()` on each field both read, on
      every host the tests run on.
    - x86-64's detection moves to `platform_cpu_features_x86.zig`, so that each file stays under
      500 lines.

    **Amended a third time by the owner on 2026-11-26: library code may read a thread's mode.**
    `stdx.crypto` states the timing of the thread that runs each call, so it reads PSTATE.DIT at
    each call (entry 87 as amended a sixth time).
    - The `cpu-probe` rule now refuses `set_data_independent_timing` alone outside
      `src/platform/` and the tests.
    - A read is one `mrs`, which changes nothing, and it runs only where `dit` holds.
    - The set stays the program's: a library call runs on a thread it did not start.

    **Amended a fourth time by the owner on 2026-11-26: `probe`, `Cpu`, `Answer` and `Midr` are
    gone.** The owner ruled `CpuFeatures` and `CpuFeatures.detect()` the only CPU API a program
    names, in every library (design §8 step 29).
    - `platform` exports `CpuFeatures`, the read and the set of a thread's timing, `memset` and
      `memset_applies`. platform_answer.zig, platform_linux.zig and platform_x86.zig are gone, and
      so are their constants: macOS's sysctl names, MIDR_EL1's fields and HWCAP_CPUID.
    - `platform` makes no syscall. Detection on a Mac states the M-series facts, so the probe's
      `sysctlbyname` was its one syscall. The io rule now refuses `sysctlbyname` in `platform` too.
    - `zig build platform-check` holds `CpuFeatures.detect()` to the host's report. A report covers
      the fields its source names, and the fields of the other architecture as absent. On a Mac it
      leaves out `avx512` and `vnni`, whose registers macOS saves only after a thread's first use.
    - x86-64's test of detection reads CPUID itself, in place of the probe's reader, and holds leaf
      1, leaf 7 and leaf 7's subleaf 1 to it.
    - The alternatives refused:
      - `probe` kept beside `CpuFeatures`. A program would name two CPU types, and the owner named
        one.
      - `CpuFeatures` read from macOS's sysctl names. It would make the syscall that the M-series
        facts avoid, and only `platform-check` needs the names, as a reference.

    **Amended a fifth time by the owner on 2026-11-26: `CpuFeatures` holds every answer `probe`
    gave.** The owner asked why the fourth amendment removed features, and ruled that
    `CpuFeatures` gains them instead (design §8 step 30). `probe`, `Cpu` and `Answer` stay
    removed.
    - `CpuFeatures` gains `sse4_1`, CPUID leaf 1's ECX bit 19, which it read before only inside
      `pclmul` and `sha256`.
    - `CpuFeatures` gains `midr: ?Midr`, and `platform.Midr` returns as the amendment of
      2026-11-19 ruled it. The amendment of 2026-11-25 that made `CpuFeatures` the one CPU type
      kept MIDR with `probe` "because no program reads it". That was wrong: chapulin's decision 240 asks a caller to tell an Arm
      Neoverse N2 by its MIDR, and `stdx.crypto` now maps for every caller (entry 87 as amended a
      seventh time).
    - On aarch64 Linux, detection reads MIDR_EL1 with `mrs` where AT_HWCAP has HWCAP_CPUID. Linux
      traps the read and emulates it, so detection still makes no syscall. `midr` is null on
      x86-64, on macOS, on Linux without the bit, and in `target()`.
    - `intersect` keeps the core both sets name, and null where they name two. `with` keeps the
      core of `self`, or else that of `other`. A codec's `features.intersect(target())` therefore
      names no core, which no codec reads.
    - `platform-check` compares `sse4_1`, and on aarch64 Linux the MIDR of the core whose
      /proc/cpuinfo lines match detection's, as it did for `probe`.

    **Amended a sixth time by the owner on 2026-11-26: FEAT_DIT from the core's MIDR, where a
    hypervisor hides it.** GitHub's arm64 Linux runners are Neoverse N2 virtual machines whose
    AT_HWCAP and /proc/cpuinfo lack FEAT_DIT. So `stdx.crypto` stated no timing there, and
    chapulin ran ChaCha20 and its portable code. colibri asked for a ruling, since its benchmark
    judge is such a runner. The owner ruled that detection reports FEAT_DIT by the MIDR only where
    a probe shows that the mode works.
    - The probe, stdx CI run 551 on ubuntu-24.04-arm and ubuntu-26.04-arm: MIDR_EL1 0x410fd490,
      HWCAP_DIT clear, and PSTATE.DIT set, read back and cleared on the main thread and on a new
      one, with no fault.
    - platform_midr.zig lists the cores that implement FEAT_DIT, `dit_cores`: Arm's Neoverse N2
      alone, by implementer and part. On aarch64 Linux, `dit` holds where AT_HWCAP has HWCAP_DIT
      or the MIDR names a listed core. A core joins the list only with a probe of its own.
    - `stdx.crypto`'s statement is unchanged: on arm64 it still needs the thread's PSTATE.DIT,
      which the program sets. Arm's timing guarantee stays the one it rests on.
    - `platform-check` cannot confirm the field from /proc/cpuinfo there. Where the report lacks
      FEAT_DIT and detection has it, the check sets PSTATE.DIT on two threads, yields the core 1,000
      times, reads the bit back and clears it, and passes the field only if each step holds.
    - The alternatives refused:
      - The rule as it was. Every Arm machine that hides FEAT_DIT would run ChaCha20 and the
        portable code, and colibri's judge would measure a path no deployment on such a core takes.
      - A statement by the MIDR with no PSTATE.DIT. It would rest on a part number, and Arm
        guarantees the timing only under the mode.

    **Amended a seventh time by the owner on 2026-12-06: the Neoverse V3 joins `dit_cores`.**
    GitHub's arm64 runners now draw a Neoverse V3 beside the N2, and the V3 hides FEAT_DIT too. So
    `stdx.crypto` stated no timing there, and colibri's benchmark jobs on a V3 held ChaCha20 alone.
    The owner ruled that the V3 joins the list if a probe of its own shows the mode working.
    - The probe, `tools/dit_probe.zig` on the branch `dit-probe-v3`, stdx CI run 47687527736. It
      ran 36 jobs in three attempts, on ubuntu-24.04-arm and ubuntu-26.04-arm. Two jobs drew a
      V3: MIDR_EL1 0x410fd841, HWCAP_DIT clear, and PSTATE.DIT set, held across 1,000 yields, read
      back and cleared on the main thread and on a new one, with no fault. The other 34 drew an
      N2, and the probe passed on each.
    - `constants.zig` names the V3's part, 0xd84, and `dit_cores` lists Arm's V3 beside the N2.
      No public name changes.
    - The alternatives refused:
      - The list as it was. A program on a V3 would run ChaCha20 and the portable code, and a
        benchmark's numbers would change with the core its runner drew.
      - A benchmark that offers ChaCha20 where the core is not listed. Its runs would mix two
        suites across runners, and still measure a path no deployment on a V3 needs.

    **Amended an eighth time by the owner on 2026-12-14: BMI1, ADX and AVX-512 IFMA.** The owner
    asked for `stdx.crypto` to run chapulin's AVX-512 kernels. In the question prompt the owner
    chose that it sets each x86-64 bit of chapulin's (entry 87 as amended a fifteenth time).
    Three of those bits name a feature that `CpuFeatures` did not hold.
    - `CpuFeatures` gains `bmi1`, `adx` and `avx512_ifma`, each false by default. No codec reads
      them.
    - x86-64: `bmi1` from CPUID leaf 7, EBX bit 3, and `adx` from EBX bit 19. Neither needs a
      register that the operating system saves.
    - x86-64: `avx512_ifma` from EBX bits 16 (AVX-512 F) and 21 (IFMA). It is true only when
      XCR0 holds the opmask and ZMM state, as for `avx512`. chapulin's `CH_CPU_AVX512_IFMA`
      states those two features alone, so the field does not read `avx512`.
    - aarch64, on every system: false, as for `avx2`.
    - `target()` gives them from the build target's `bmi`, its `adx`, and its `avx512f` with
      `avx512ifma`.
    - The check compares them with /proc/cpuinfo's `bmi1`, `adx`, and `avx512f` with
      `avx512ifma` on x86-64, and with `machdep.cpu.leaf7_features`' `BMI1` and `ADX` on an Intel
      Mac. It leaves `avx512_ifma` out there, as it leaves `avx512`.
    - The tests of `tools/platform_check.zig` move to `tools/platform_check_test.zig`, to keep
      each file under 500 lines.
    - The alternative refused: one field for BMI2 with ADX, as chapulin's bit pairs them.
      The DEFLATE, Zstandard and brotli decoders read `bmi2`, and it must not need ADX.

    **Amended a ninth time by the owner on 2026-12-16: SSE4.2.** The owner asked for CRC-32C with
    SSE4.2's CRC32 instruction (entry 96), and `CpuFeatures` held no field for it.
    - `CpuFeatures` gains `sse4_2`, false by default. `hash` reads it.
    - x86-64: CPUID leaf 1, ECX bit 20. SSE4.2 adds no register, so the field needs no check of
      XCR0.
    - aarch64, on every system: false.
    - `target()` gives it from the build target's `sse4_2`.
    - The check compares it with /proc/cpuinfo's `sse4_2`, and with `machdep.cpu.features`'
      `SSE4.2` on an Intel Mac.

41. **Fills go through `@memset`, and the program that links stdx owns `memset`.** Ruled by the
    owner on 2026-09-30, after 97e42ca gave every benchmark program a vector `memset` of its own.
    Zig 0.16's compiler runtime defines `memset` one octet at a time, and on Linux that copy serves
    every `memset` call in a program, glibc linked or not (design §8 step 9); Zig's next release
    stores vectors. `codec.fill` (b47400b) kept stdx's clears and fills out of that loop: the
    DEFLATE encoder's clear of its heads at each stream's start, which took 33,500 cycles on a
    Neoverse N2 at level 1 and 66,000 at level 6 through it, the encoder's counts at each block, the
    Zstandard decoder's repeated blocks, which decoded 3.40 times as fast through `codec.fill` on
    the N2 (design §8 step 11), and brotli's runs of zeros in a context map. With their own
    `memset`, the benchmarks no longer show those costs. So stdx calls `@memset`, and a program on
    Linux under Zig 0.16 that wants these fills fast exports a `memset` of its own, as the
    benchmarks do (pepegrillo's `performance_zig.md`, "Copies and fills"). A library exports none,
    since its caller's program owns the symbol.

    **Amended by the owner on 2026-11-22: the program exports `platform.memset`.** Five projects
    each kept a copy of the same vector `memset` for their programs: stdx's benchmarks, colibri's
    test endpoints, cocuyo's and rotor's benchmarks, and stompy's roles. A dependent that wanted
    the fills fast had to write a sixth. stdx's `platform` module, which a program calls once at
    start and no library module imports, now holds one: `platform.memset`, with
    `platform.memset_applies` true on Linux under Zig 0.16. A program exports it from its root,
    `if (platform.memset_applies) @export(&platform.memset, .{ .name = "memset" })`. Each call to
    `memset` in the program then runs it, from stdx's modules and from the program's C code.
    `bench/timing/timing.zig` exports it for every benchmark program. The library still exports
    none. The alternative refused: a `memset` that `platform` exports itself, which would collide
    with a program that exports its own.

    **Amended on 2026-12-22: the barrier of `platform.memset` takes the pointer in a register.**
    `std.mem.doNotOptimizeAway` puts a pointer in a stack slot. In ReleaseSafe with libc, that slot
    gives the function a stack protector, whose guard is in thread-local storage. musl calls
    `memset` before it sets up that storage, so a static x86-64 program stopped with SIGSEGV before
    `main`. An empty `asm volatile` that clobbers memory keeps the stores and needs no slot.
    `zig build platform-check` runs such a program on x86-64 Linux. The alternative refused:
    `-fno-stack-protector`, which each dependent's build would have to pass.

    Measured with the benchmarks' own `memset` (design §8 step 11), the removal encoded the 1 KiB
    bodies 2% to 15% faster on both architectures, and fields.c and js-16k at level 9 4% to 6%
    slower on x86-64 in both jobs; the owner ruled it in with those losses.

    Cost: a program on Linux under Zig 0.16 without a `memset` of its own pays the octet loop in
    these fills, and no benchmark shows it. Gain: the library fills one way, and no code in it
    answers one Zig release's runtime.

    The alternatives refused: keeping `codec.fill` until stdx moves to a Zig release whose `memset`
    stores vectors; and keeping it with its vector path limited to Zig 0.16, so that the upgrade
    turns it into `@memset`.

42. **A lazy level prices its matches after a block of cheap literals.** Ruled by the owner on
    2026-10-01, from a comparison of libdeflate's output with stdx's that keeps decision 9: the
    symbols of each stream, parsed and priced by a scratch tool, and never its source.

    What the comparison found, on the corpus of decision 15:
    - E.coli came out 7.4% larger than libdeflate's at level 6 and 5.9% at level 9. libdeflate's
      parse was 71% literals at 2.24 bits each, with matches of 9 octets or more; stdx's was 4%
      literals at 4.0 bits, with matches of 5 to 8 octets about 14 bits back.
    - Both parses keep themselves. A literal's code carries the bits of the literals' share of the
      block's literal/length symbols, log2 of the symbols over the literals: a parse of many short
      matches makes literals rare, and so costly, and a parse priced by them takes as many.

    The rule:
    - At a block's end, a lazy level works out what the block's literals cost among themselves:
      their average code length less the share. When that is at most `cheap_literal_cost_max`,
      2.25 bits, the next block prices its matches by this block's codes, each literal's less the
      share. Its lazy step takes a match only when the match costs fewer bits than the literals it
      covers, the first `priced_len_max` octets priced one by one and the rest at the literals'
      average, and its searches try `cheap_candidates_max` candidates, 16 at level 6 and 32 at
      level 9: with the full budget, each literal walked 53 of E.coli's candidates.
    - On the corpus, E.coli's blocks alone qualify, at 15 to 17 eighths of a bit; the next
      cheapest block, one of xml's at level 9, costs 19, and css-1m's 22.
    - Output over libdeflate's on E.coli: level 6 1.074 to 1.001, level 9 1.059 to 1.007. No other
      file of the 39 changes.
    - The priced steps are a copy of their own, which the encoder's step chooses, and the prices
      live in the encoder, outside the match finder: every other block runs the instructions it ran
      before. The prices take 548 octets at levels 6 and 9, whose budgets go from 259 to 260 KiB.
    - What it costs, runs [36863971833](https://github.com/c4milo/stdx/actions/runs/36863971833)
      and 36863984298, main and the change in each job, on a Neoverse N2 and an EPYC 7763: E.coli
      at level 6 at 0.89 of its speed on the N2 and 0.96 on the EPYC, still 1.52 and 1.36 times
      libdeflate's; at level 9 1.78 and 1.93 times its speed. No other file ran slower in both
      jobs but js-1k at level 9 on the EPYC, 0.965 and 0.887, which runs the instructions it ran
      before.

    The alternatives refused, each measured on the M1, which publishes no number (decision 10):
    - Every lazy decision priced in bits, octet by octet: the 39 files' geometric mean over
      libdeflate 1.0059 to 1.0034, shuffled dickens 6.1% smaller, ptt5 1.1% and nci 0.9%, but level
      6 2.5% to 17% slower and real text 0.1% to 0.2% larger.
    - The same with the literals' average for every octet: 0.99 to 1.03 of the time, but css-1m
      1.3% larger, its rare characters mispriced, and most of shuffled dickens' gain lost.
    - 3-octet matches from a 32 KiB table of the latest position for each 3-octet hash, 8191
      octets back at most: x-ray and sum 3.6% smaller, ooffice 2.6%, mozilla 2.0%, but text 0.3%
      to 1.3% larger, and keeping the table current alone cost 4% to 9% of level 6's speed.
      Entry 50 takes them up for the blocks that follow costly literals.
    - Literal prices from the block's octets rather than its codes: E.coli right, mr 0.8% larger,
      its zeros cheap as octets and mostly inside matches.
    - The share taken off whenever it is large beside the literals' own cost: it fired on css-1m
      and bible, whose literals are rare because they compress well, and css-1m grew 1.2%.
    - The full walk budget in a block of cheap literals: E.coli's time at level 6 1.88 times
      libdeflate's, and at level 9 1.22 times.
    - Both copies of the lazy loop in one function, and the prices in the match finder: runs
      36856227214 and 36856238411 put level 6 at 0.98 of its speed on x86-64 where the output was
      the same, 16 files slower in both jobs, as the larger function's registers fell out
      differently.

43. **A batch's exit checks its ends, not each slot.** Ruled by the owner on 2026-10-01, from
    callgrind's count of a decoded token's instructions (design §8 step 18).

    What the exit did:
    - `check_batch` read every slot of a batch back before `Decoder.decode_batch` returned: each
      slot started where the one before it ended, each but the last had ended, and the last ended
      where the batch's octets do.
    - The read cost 11 instructions a token, about a tenth of a decoded token. qlog's records took
      103 instructions a token with it and 92 without on aarch64, and 114 and 103 on x86-64;
      CLDR's texts 87 and 76, and 101 and 90.

    The rule:
    - A batch's exit checks invariant 7's counts, the slots filled against the slots given, the
      last slot's `ended` against the batch's status, and the last slot's octets ending where the
      batch's do.
    - The slots before the last are as the token loop and `run` in decoder.zig wrote them, each from the
      one position in the output that the call only moves forward. decoder_loop_test.zig's lockstep
      requires every slot of every batch to equal the checked path's, whole, under seeded splits
      and slot counts, and over seeded corruptions.

    The alternatives refused:
    - The read kept as it was: a tenth of decoding qlog's records and CLDR's texts.
    - The read with no branch a slot, its mismatches gathered into one test: estimated at 8
      instructions a token where the read took 11, and not built.

44. **A lazy level's block ends where its codes stop paying, and may cross a slide of the window.**
    Ruled by the owner on 2026-10-01, from the comparison of decision 42. It amends what decision
    14's E3 rested on until now: a block ended before each slide of the window, so that its input
    stayed in the window and its stored form stayed a choice.

    What the comparison found, on the corpus of decision 15:
    - libdeflate's blocks ran two to three times as long as stdx's: mr's first MiB in 9 blocks
      against 31, asyoulik in 2 against 4. Each block pays a header, 0.7% of mr's and x-ray's
      output against libdeflate's 0.2%.
    - Longer blocks alone are not the gain. stdx's own parse, cut into blocks at other places and
      priced with the codes each block would get, came out 0.19% to 0.60% smaller with the best
      cuts at 1024-symbol marks within the 16,384 symbols a block already holds (mr, lcet10,
      dickens, x-ray, mozilla), and 0.04% to 0.15% smaller again with 65,536. Cut every 16,384
      symbols whatever the slides, mr came out 0.62% larger, as its statistics change.
    - sum, one block of 38 KiB, came out 2.3% smaller as three, where libdeflate cuts it too.

    The rule, at levels 6 and 9 (`Level.block_checks`):
    - Every `block_chunk_symbols` symbols, 4096, a check prices the block's newest symbols apart
      from the rest and together with them: each side's entropy from its counts, in eighths of a
      bit, and a dynamic header estimated at `header_estimate_symbol_bits` a symbol with a code
      and `header_estimate_bits` more. When apart costs less, the block ends before its newest
      symbols, and they start the next block.
    - The newest symbols are checked too where a block would otherwise go on unchecked: at a slide
      of the window, at a flush and at the stream's end. Fewer than a check's worth must save 1
      part in `partial_chunk_margin_divisor`, 256, of the price together, as few symbols' entropy
      undercounts what their codes cost.
    - At a slide, a block whose fixed code prices below its stored form, or failing that whose
      plan does, goes on across it. Its symbols before the slide can then only be coded, as their
      octets leave the window. If the block's end finds the stored form cheapest, those symbols go
      out alone, coded, as the slide found them cheaper so, and the rest starts the next block. So
      every block still costs at most its octets stored and a stored block's header.
    - The match finder's loops and the block writer stay the code they were. A wrapper calls the
      loops in rounds, and shows each round the window only as far as the lookahead of as many
      positions as the block takes symbols before its next check: a position decided adds a
      symbol at most. To the loops a round is a call whose input ended there, which changes no
      decision (invariant 5). The last positions before a flush or the end, fewer than
      `lookahead_min`, are decided a step at a time as before, and may pass a check by as many
      symbols. The checks' state lives in the encoder, outside the block, so the block's fields
      stay at the offsets the loops and the writer read.
    - `encoded_len_max` at these levels counts a block for every 4096 octets of input where it
      counted one for every 16,384, and three for each slide where it counted one: 40 octets more
      for every 32 KiB of input, 0.17% of the input in all against 0.05%.
    - The checks' state, the counts of the symbols before the newest and three prices, takes 688
      octets: level 6's budget goes from 260 to 261 KiB, and level 9's 260 KiB hold it.

    What it gains, the 39 files' geometric mean over libdeflate's output: level 6 1.0041 to
    1.0016, level 9 1.0122 to 1.0098. sum comes out 2.3% smaller, kennedy.xls 1.5% at level 6,
    nci, asyoulik and xml 0.5% to 0.6%, and 27 files are smaller at level 6. The largest growth
    is cp.html's 0.09% at level 6 and E.coli's 0.09% at level 9.

    What it costs. A check takes about 2000 instructions and a block about 58,000 whatever it
    holds, so a file pays where the checks add blocks and gains where they take blocks away.
    Callgrind's count of one encode of each file against main, on aarch64: level 6's median is
    0.07% fewer instructions, from nci's 2.0% fewer to sum's 4.2% more, kennedy.xls 2.6% more and
    cp.html 2.0%; level 9's is 0.06% fewer, from osdb's 1.3% fewer to E.coli's 4.2% more, its
    matches priced (decision 42) from blocks that end elsewhere. Runs
    [37173839885](https://github.com/c4milo/stdx/actions/runs/37173839885) and
    [37173841351](https://github.com/c4milo/stdx/actions/runs/37173841351) paired the change with
    its base, whose hot functions start on 64-octet lines (design §8 step 9), on a Neoverse N2 and
    on an EPYC 7763 and an EPYC 9V74. The medians held: level 6 at 1.002 and 1.001 of its speed
    on the N2 and 1.000 and 1.004 on the EPYCs, level 9 at 1.000 and 0.997 and at 1.000. The files
    that ran slower in both runs are files that run more instructions: at level 6 sum at 0.95 on
    the N2 and 0.95 and 0.87 on the EPYCs, for 2.3% less output, cp.html at 0.96 to 0.97, for
    0.09% more, and on the N2 kennedy.xls at 0.96, for 1.5% less, and dickens-1m at 0.99; at level
    9 E.coli at 0.97 on the N2 and 0.98 on the EPYCs, and on the N2 cp.html at 0.98 and sum at
    0.99. The owner accepted these costs on 2026-10-04.

    Level 1 keeps its blocks, its output, its bound and its 163 KiB. With the checks it came out
    0.2% smaller at the mean, 1.0570 to 1.0549 of libdeflate's, sum and kennedy.xls 2.1%, and runs
    [37164372472](https://github.com/c4milo/stdx/actions/runs/37164372472) and 37164373926 put
    nine files slower in both jobs on the Neoverse N2: text at 0.98 of its speed, kennedy.xls at
    0.94 and sum at 0.96. A check costs about 2000 instructions and a block about 58,000 whatever
    it holds, which level 1 spends on fewer octets of work than the lazy levels.

    The alternatives refused:
    - The checks inside the loops, a bound of positions or a count of symbols tested each turn,
      and the state inside the block, where it moved the block's symbols 688 octets: the same
      runs put level 6 at 0.981 of its speed on an EPYC 9V74, 21 files slower in both jobs, while
      it ran 2% to 7% fewer instructions there. The loops' code had changed, and instruction
      counts did not predict it.
    - No check at a slide, on the M1 at level 6 (decision 10): json-1m 2.3% larger and css-1m
      1.3%, as a block that crosses a slide mixes statistics that change, and kennedy.xls 0.5%.
    - A check that ends a block only once it holds 4096 symbols: json-1m and css-1m 1% larger.
    - A margin on every check, 1 part in 32 to 128 of the price: sum's gain and json-1m's lost.
    - 6 or 7 header bits a symbol: sum 1.7% smaller where 5 bits give 2.3%.
    - No margin on a check of few symbols: dickens 0.10% smaller where the margin gives 0.22%, and
      asyoulik 0.37% where it gives 0.57%.
    - 32,768 or 65,536 symbols a block, 64 or 192 KiB more state: 0.02% to 0.15% in the best
      cuts' count.

45. **The benchmarks time a small HTTP body as slices of its 1 MiB payload, in rotation.** Ruled by
    the owner on 2026-10-04, from a probe of how bench-deflate times a small file (design §8 step
    9). It amends what entries 10 and 15 give the benchmarks as the 1 KiB and 16 KiB payloads, the
    rows entry 14's predictions for those sizes are read on, and the rows entry 20's rule reads.

    What a row did until now: it timed one file by coding it again and again, for 50 ms a run. A
    CPU's branch predictor learns a small file coded that way, so the row measured a state that
    a caller who codes payloads that differ never reaches.

    What the probe found. It cut each HTTP payload of 1 MiB into 1024 slices of 1 KiB and into 64
    of 16 KiB, and timed zlib, zlib-ng, libdeflate, Wuffs and stdx over them four ways: the first
    slice alone, again and again, as a row was timed; copies of the first slice, one after
    another in memory; each slice 64 times before the next; and every slice once a round, in
    rotation. The last two code the same octets. Runs
    [37219738358](https://github.com/c4milo/stdx/actions/runs/37219738358) and
    [37219744137](https://github.com/c4milo/stdx/actions/runs/37219744137) ran it on main (5da4397,
    the probe at 046c4c7 on its branch), on a Neoverse N2 in both, an EPYC 9V45 and an EPYC 7763.
    - Every candidate ran slower in rotation on every CPU. A candidate's speed in rotation over
      its speed with each slice repeated, at the median of the four payloads: 0.61 to 0.95 on the
      N2, 0.55 to 0.91 on the EPYC 7763 and 0.39 to 0.84 on the EPYC 9V45. stdx's encoder ran at
      0.78 to 0.82 over 1 KiB slices on the N2 and 0.62 to 0.64 on the 9V45; over 16 KiB slices at
      0.72, 0.89 and 0.94 at levels 1, 6 and 9 on the N2, and 0.48, 0.57 and 0.66 on the 9V45.
      Its decoder ran at 0.77 on the N2 over both lengths, and at 0.63 and 0.57 on the 9V45.
    - The N2's counters put the whole gap in branch misses. Each slice repeated and the rotation
      counted the same instructions an octet, within 0.04% in each of 136 cells, and the rotation
      took 1.1 to 15.8 times the misses, 6.7 at the median: stdx's encoder at level 1 over 16 KiB slices 37 a KiB
      against 188, zlib's over 1 KiB slices 103 against 1370. Each added miss cost 11 to 26
      cycles, 16 at the median.
    - Copies of one slice at other addresses ran at 0.99 to 1.00 of the slice's own speed, at the
      median of each candidate's rows on every CPU: where an input lies plays no part.
    - In rotation the predictor learns nothing: over 16 KiB slices stdx's decoder took 37 to 80
      misses a KiB, where bench-profile's report of 2026-09-28 had counted 22 to 56 for the HTTP
      payloads of 1 MiB whole and 1.7 to 12 for the files of 16 KiB.
    - The rows misstated where stdx stands. With each slice repeated, stdx's level 1 encoder over
      16 KiB slices ran at 1.06 to 1.11 of zlib-ng's speed on the N2 and at 0.93 to 1.07 on the
      EPYCs; in rotation, at 0.90 to 1.01 and at 0.71 to 0.93, for output of 23.5% of html's
      octets against zlib-ng's 28.9%. Its decoder over 16 KiB slices ran at 0.87 to 0.89 of
      libdeflate's on the N2 and 0.86 to 0.92 on the EPYCs; in rotation, at 0.84 to 0.87 and at
      0.63 to 0.78.
    - The corpus's 1 KiB and 16 KiB files are each payload's first octets, and not its mean: zlib
      at level 6 codes html's first KiB to 49.4% of its length, and its 1024 slices to 38.0%.
    - Rotation steadies a pair and does not make it immune. Runs
      [37219749131](https://github.com/c4milo/stdx/actions/runs/37219749131) and
      [37219754894](https://github.com/c4milo/stdx/actions/runs/37219754894) paired ccb4b1b, which
      only moved the encoder's code, with its parent, on a Neoverse N2 in both, an EPYC 9V74 and a
      Xeon 6973P-C. The baselines are the same C in both programs. On the N2, 15 of their 104
      cells moved past the larger of their spreads and 1% in both jobs with the first slice
      repeated, the largest by 5.5%, and 8 in rotation, the largest by 1.9%; on x86-64, 13 and 6,
      the largest by 9.4% and 8.6%.
    - The learning shrinks with an input's length and has no edge. Runs
      [37224864097](https://github.com/c4milo/stdx/actions/runs/37224864097) and
      [37224868777](https://github.com/c4milo/stdx/actions/runs/37224868777) cut the same payloads
      into slices of 64, 128 and 256 KiB, and runs
      [37227179878](https://github.com/c4milo/stdx/actions/runs/37227179878) and
      [37227185061](https://github.com/c4milo/stdx/actions/runs/37227185061) cut dickens and
      webster into slices of 64 KiB to 4 MiB for the decoders, on a Neoverse N2, an EPYC 7763
      and a Xeon 8573C. In rotation the decoders ran slices of 64 KiB at 0.57 to 0.97 of their
      repeated speed, slices of 128 KiB at 0.64 to 0.98, slices of 256 KiB at 0.75 to 0.99, and
      slices of 1 MiB and 4 MiB at 0.98 or more. The encoders came back sooner: at level 1 0.68
      to 0.97 at 64 KiB and 0.90 or more at 256 KiB, at level 6 0.90 or more from 64 KiB on.
    - stdx's decoder gains the most from a repeated input. Over dickens in slices of 64 KiB it
      ran at 1.24 of libdeflate's speed with each slice repeated and at 1.11 to 1.12 in rotation
      on the N2, and at 1.38 to 1.40 and at 1.03 on the Xeon 8573C. In rotation it took 95 branch
      misses a KiB there on the N2 against libdeflate's 83, and 82 against 70 at 256 KiB.

    The rule:
    - Every benchmark program times a corpus file named `<kind>-1k` or `<kind>-16k` as the slices
      of that file's length of `<kind>-1m`, whose first octets the file holds: 1024 slices of
      1 KiB, 64 of 16 KiB. The row takes the file's name, `x` and the count of slices:
      `http/html-1kx1024`. bench-json, whose rows of those files are hex strings, takes each slice
      as a hex string in a text of its own.
    - One repetition codes every slice once, in the payload's order, each from a state started
      anew. An encoder writes one stream a slice. A decoder takes one stream a slice, each
      encoded once before any candidate is timed, by the encoder the table names. Every candidate
      takes the same slices in the same order, into one buffer of a slice's length.
    - Throughput counts the slices' octets, and a row's compression is its streams' octets over
      its slices'.
    - The 1 KiB and 16 KiB files stay in the corpus: the differential checks and the tests read
      them as before.
    - A file that a row still takes whole and repeats is learned the more the shorter it is, and
      none has a larger file to cut. Each table names, beneath its heading, the files of
      `learned_len_max` octets, 256 KiB, or less: Canterbury's grammar.lsp, xargs.1, fields.c,
      cp.html and sum, 3.7 to 38 KiB, and asyoulik.txt and alice29.txt, 125 and 152 KiB. Entry
      20's rule reads their rows as before, with its amendment of 2026-10-04 for a move the
      counters put in branch misses. lcet10.txt, plrabn12.txt and ptt5, 427 to 513 KiB, carry no
      mark: text measured 0.94 to 0.99 at 256 KiB and 0.98 or more at 1 MiB.

    The owner ruled three times: for the slices in place of the eight rows of one file repeated;
    for the five Canterbury files of 38 KiB or less kept and marked; and, once the longer slices
    were measured, for the mark at 256 KiB.

    Cost: a small-body row published before this entry compares with none after it; a slice
    starts and ends where the cut falls, inside an element or a token; and a pair still moves
    with placement. Gain: the small-body rows measure a payload the CPU has not seen, as a caller
    codes one; they rank the candidates as a caller finds them; and fewer rows move in a pair on
    code a change leaves alone.

    The alternatives refused:
    - The rotation rows beside the repeated ones: eight more rows a table and about a fifth more
      run time, to keep publishing rows that overstate every candidate.
    - The benchmarks as they were, with the pitfall written in docs/performance.md.
    - The five Canterbury files taken out of the timing tables, which removes five of the
      corpus's 39 files from the rows the per-file standard reads.
    - The same five timed unlearned: a clock read around each coding, and other data through the
      candidate in between. Estimated at 20 times the wall time a row, and not built.
    - The mark at 64 KiB, which leaves asyoulik.txt and alice29.txt unmarked where slices of
      128 KiB measured 0.64 to 0.98; and the mark under 1 MiB, which names ten files, three of
      them where text measured 0.94 or more.

46. **Level 9's search moves to the chain of its match's tail.** Proposed on 2026-10-05, from a
    profile of the files level 9 encoded slower than libdeflate (design §8 step 9). Ruled by the
    owner on 2026-10-11: what improves main lands. It adds nothing to decision 12's state,
    changes none of level 9's limits, and changes 33 of the 468 recorded outputs.

    What the profile found, on main (c33aab1):
    - Level 9 led libdeflate's at the median and trailed on 15 of the 39 files on a Neoverse N2:
      ptt5 at 0.37 of its speed, sum at 0.51, mozilla at 0.54, json-1m at 0.59 and kennedy.xls
      at 0.80; on an EPYC 9V74, at 0.31, 0.39, 0.45, 0.54 and 0.59.
    - callgrind counted 1.18 to 4.67 times libdeflate's instructions over the first MiB of 38
      files, E.coli alone under it: 564 an octet against 121 on ptt5, 589 against 182 on sum, 533
      against 205 on json-1m, and 1,434 against 664 on kennedy.xls.
    - The instructions were candidates. A walk read 315 on kennedy.xls, 223 on json-1m, 210 on
      ptt5, 114 on nci, 92 on mozilla and 77 on sum, and the 4 octets that decide a candidate
      turned all but about one a walk away, 4 on nci and 14 on ptt5. A quarter of kennedy.xls's
      walks and 12% of ptt5's read their whole budget, 4,096 candidates, or 1,024 after a match
      of 8 octets.
    - The candidates a walk reads hold its position's first 4 octets. In a JSON text those are a
      key's, which thousands of positions hold, and the octets that would make a match longer
      are a value's, which few hold.

    The rule (`best_by_tail`, `encoder_match_walk_tail.zig`):
    - A candidate longer than the match found holds the match's tail, the 4 octets that end one
      past it, at the same place in its own match. Every inserted position that holds those
      octets is on their hash's chain. So each candidate left is named twice: by the chain the
      walk follows, and by the tail's chain, each position of it as many octets after its
      candidate's start as the tail lies into the match.
    - After each longer match the walk reads the tail's chain from its head, past at most
      `tail_skips_max` positions of candidates it has passed, 4, and moves there when that
      chain's next candidate lies farther back than the next of the chain it follows. A chain
      that ends, or leaves the reach, ends the walk: no candidate left is longer.
    - The walk has passed every candidate as near as the match is long, as none of them holds a
      longer one. Were one to, the octets from the match's candidate to its end would repeat at
      both distances, so at their greatest common divisor's (Fine and Wilf's theorem), and the
      octet after the match at its candidate would equal the octet after it at the position,
      where the match ended because the two differ. So the tail of each candidate left lies
      before the position, at a position the lazy loop has inserted.
    - A move is tried only where the walk's own chain names its next candidate near enough that
      `tail_move_candidates_min` more, 16, could follow at that gap before the reach's edge. A
      chain of fewer costs less to read than a move costs to try: the tail's head, the links
      it passes, and a branch that goes either way.
    - `candidates_max` and `cut_candidates_max` now bound the links a walk reads, the ones a
      move passes included. A block of cheap literals (decision 42) keeps the plain walk and its
      32 candidates: there every 4 octets recur about as often as any other.
    - Nothing is added to the state: the tail's chain is the hash heads and the chain the level
      keeps. Levels 1 and 6 run the instructions they ran: the bench, built for both targets at
      both commits, differs in level 9's search alone.

    What it gives:
    - Links read an octet, over each whole file: 75.4 to 1.6 on kennedy.xls, 34.3 to 1.9 on
      mozilla, 27.2 to 1.4 on sum, 26.9 to 1.4 on json-1m, 22.6 to 2.2 on ptt5 and 9.3 to 1.3 on
      nci; over the 38 files that run it, from as many, on html's first KiB, to 46 times
      fewer, 4.1 at the median. Walks that read their whole budget went from 25.5% to 0.02% on
      kennedy.xls and from 11.9% to 0.6% on ptt5.
    - Output: 12 files change. ptt5 comes out 0.39% smaller, nci 0.30%, sum 0.016%, and
      world192.txt, json-1m, mozilla, samba, ooffice, lcet10.txt and xml 0.009% or less; mr 0.005%
      larger, and js-1m by one octet. The 39 files' geometric mean over libdeflate's goes from
      1.0098 to 1.0097.
    - Speed. Runs [37270186280](https://github.com/c4milo/stdx/actions/runs/37270186280) and
      [37270188195](https://github.com/c4milo/stdx/actions/runs/37270188195) paired the walk
      with the commit before it, level 9's read of short chains, on a Neoverse N2 in both, an
      EPYC 7763 and an EPYC 9V74. Level 9 ran at 1.41 and 1.40 of its speed at the median on
      the N2, and at 1.61 and 1.72 on x86-64: kennedy.xls at 15 times its speed on the N2 and
      at 18 and 22 on x86-64, json-1m at 7.6 and at 7.4 and 8.3, mozilla at 4.9 and at 5.4 and
      6.0, sum at 4.7 and at 5.1 and 6.5, ptt5 at 3.9 and at 4.1 and 4.8, and nci at 3.0 and
      at 2.9 and 3.2. 31 rows ran faster in both N2 jobs and 32 in both x86-64 jobs.
    - stdx over libdeflate at level 9 went from 1.14 to 1.73 at the median on the N2, and from
      1.09 to 1.81 and from 1.05 to 1.93 on x86-64. Of the 39 files, 35 stand at or above
      libdeflate on the N2 where 25 did, and 38 and 37 on x86-64 where 27 and 26 did.
    - Three rows ran slower than the read alone in both N2 jobs, files of few matches whose
      chains a move cannot shorten: osdb, x-ray and shuffled dickens, each at 0.986 to 0.988.
      With the read they stand at 1.04, 1.21 and 1.12 of main's speed, the two pairs' ratios
      multiplied, as no job ran the walk against main. No row ran slower in both x86-64 jobs.
      The owner's ruling admits the three: with the read, the walk leaves each faster than
      main.

    The alternatives refused, each measured on the M1, which publishes no number (decision 10),
    as speed over libdeflate's at the median of the 39 files and output over its at their
    geometric mean, where main reads 1.06 and 1.0098:
    - A budget of 1,024 candidates and a cut of 256: 1.19 and 1.0107, ptt5 1.5% larger and nci
      1.0%. One job each on a Neoverse N2 and an EPYC 9V74
      ([37255608067](https://github.com/c4milo/stdx/actions/runs/37255608067)) ran kennedy.xls
      at 3.0 times main's speed, ptt5 at 2.7, mozilla at 2.0 and json-1m at 1.5 to 1.7: less
      than the rule gives on each, for output the rule makes smaller.
    - A budget of 2,048 and a cut of 512: 1.06 and 1.0101; run
      [37255613952](https://github.com/c4milo/stdx/actions/runs/37255613952) ran ptt5 and
      kennedy.xls at 1.7 times main's speed.
    - A walk ended 256 candidates after its last longer match: 1.23 and 1.0114, the trade a
      budget of 512 makes.
    - The chain of 4 octets inside the match, entered at the candidate that gave it, which
      needs no head: 1.16 and 1.0097, json-1m at 0.92 of libdeflate and kennedy.xls at 0.86.
      Those octets are as common as the position's first.
    - A move at every longer match, past however many positions of candidates passed: ptt5 at
      0.34 of libdeflate's speed, from main's 0.44, and nci at 0.67 from 0.82. A run of zeros
      has a tail as common as its start.

    And on the M1 against the rule itself:
    - The move chosen by a select in place of a branch: 0.96 of the rule's speed at the median
      of 21 files' first MiB, kennedy.xls 0.88. The branch, mostly predicted, lets the chain's
      reads run ahead of the loads that decide the move.
    - `tail_skips_max` of 1, 2 or 8: within 2% of 4 at the median, text 3% to 5% faster at 1,
      and json-1m and nci 2% to 3% slower.

    And one on the runners:
    - `tail_move_candidates_min` of 4, runs
      [37269201602](https://github.com/c4milo/stdx/actions/runs/37269201602) and
      [37269203304](https://github.com/c4milo/stdx/actions/runs/37269203304) against the same
      base: level 9 ran 1% faster at the median, and 24 files 0.6% to 2.8% faster on the N2,
      but the three rows that run slower than the read stood at 0.966 to 0.985 there, and
      x-ray at 0.985 on an EPYC 7763, where 16 leaves no such row. At 16 the files of few
      matches, the ones nearest libdeflate's speed, lose the least.
    - The move in a block of cheap literals too: E.coli at 0.56 of its speed.

47. **The decoder's walk and the encoder's take their UTF-8 blocks 32 octets at a time in the AVX2
    variant object.** Ruled by the owner on 2026-10-09 for the decoder's walk, as an experiment
    landed on its pairs, from an analysis of the rows still below a baseline at c5e619e
    (design §8 step 18), and amended on 2026-10-11 for the encoder's. It reopens three refusals
    for the walks in that object: entry 30's "J5's UTF-8 scan stays at 16 octets", entry 37's
    check at 32 or 64 octets a block, and entry 39's walk at the wider widths. Each rested on one
    measurement at 64 octets, where each escape that stopped a run sent the whole block to the
    scalar path, 37% slower on text of Cyrillic and CJK characters; no walk at 32 had run on a
    runner. At 16 the decoder's walk decoded that text at 0.84 to 0.86 of simdjson's speed on an
    AMD EPYC 9V45, the check alone ran 1.8 times as fast at 32 as at 16 on an EPYC 7763 and, by
    entry 39's ratios, on the 9V45, and the analysis found no cheaper change that closed the row.

    What changed:
    - Past a run's ASCII, the decoder's walk in the AVX2 variant object's `copy_rest` takes its
      blocks 32 octets at a time, judged by entry 37's lookup at 32 lanes (string_walk_wide.zig).
      The variant object names the width as a comptime value. Every other caller and every other
      target keep 16: entry 30 refuses a width the build target suggests. The encoder's walk kept
      16 until the amendment below.
    - The blocks run out of line, in `string_walk_wide.take_blocks`. Its loop keeps its eleven
      constants in registers, and the walk's function holds no register of 32 lanes.

    What it gave, and the rows the owner accepted below main, are in design §8 step 18:
    - The Cyrillic and CJK text decoded at 1.37 to 1.50 of main's speed on an EPYC 7763, an EPYC
      9V74 and a Xeon 8370C, above simdjson's speed on each, where it stood at 1.02 to 1.19.
    - The EPYC 7763 decoded nine ASCII texts with escapes at 0.92 to 0.99 of main's speed. A null
      build moved them as far, so they count as placement (entry 20, amended 2026-10-04); the
      null build keeps the change's walk, and so does not tell that function's new form from its
      new place.
    - The Xeon 8370C decoded js-1m at 0.97 and world192.txt at 0.99 in both jobs, with no null
      build there. A single job on an EPYC 9V74 decoded reymont at 0.85 of main's speed, 0.74 of
      simdjson's. The first form's single job on a 9V45 decoded reymont at 0.83 and bible.txt at
      0.51, which are 0.56 and 0.72 of simdjson's.

    Amended by the owner on 2026-10-11: the encoder's walk takes the same blocks, in the AVX2
    variant object's `copy_escaped`. The owner allowed it on 2026-10-10 as an experiment, and it
    landed on its pairs. The same text encoded at 0.905 to 0.920 of simdjson's speed on the EPYC
    9V45, the one CPU drawn that the row still lost on.
    - On x86-64 the encoder's walk was one loop, the ASCII question asked inside it. Two loops
      inline spilled its state to the stack, and the loops out of line, once a run, read and
      wrote it through memory (design §8 step 18, "The transfers"). The wide blocks run out of
      line and take their slices by value, so the walk that calls them holds one loop, the ASCII
      one. The variant object's walk takes that loop (`encoder_loop_string.ascii_loop`); the
      baseline target's keeps one loop and 16.
    - The row encoded at 1.377 to 1.544 of main's speed in five jobs on the EPYC 9V45, 1.385 to
      1.408 of simdjson's speed after, and at 1.333 to 1.554 in one job each on an EPYC 9V74, an
      EPYC 7763, a Xeon 6973P-C and a Xeon 8370C. No row moved down in all five; design §8 step
      18 holds every row, and what the four single jobs read.
    - The EPYC 9V74's one job decoded qlog's records at 0.916 of main's speed, 0.903 of yyjson's,
      on functions the change leaves the same. The owner landed the change with that row recorded
      as one job reads it, while a draw of that CPU was measuring. Its two jobs then read the row
      at 1.003 and 1.000. Over the three jobs bible.txt decoded at 0.955 to 0.986 of main's speed
      and a hex string of json-1m encoded at 0.978 to 0.983, each on functions the change leaves
      the same, which counts as placement (entry 20).
    - What it costs: `copy_escaped` grows from 602 instructions to 710, by a second copy of the
      run's scan.

    The alternatives refused:
    - Keeping 16. The row stayed below simdjson on the EPYC 9V45 and near it on the 9V74, at
      1.02, and the analysis found no other change that closed it.
    - 64 octets on a CPU with AVX-512. Entry 30's loss at 64, and the Xeon 8573C's 64-lane kernels
      ran hex strings 14% slower; `codec.Features` cannot tell the CPUs where 64 would gain.
    - The blocks inline in the walk, the first form measured. It decoded the row at 1.41 to 1.43
      of main's speed on the EPYC 7763, where the form that landed reads 1.37; it held eight
      constants of 32 lanes across the walk's other loops and read three more from memory on each
      pass, and no null build priced its rows.
    - The encoder's walk kept at 16, as this entry first ruled it, since that walk had spilled the
      last time it took a second loop. Its row stayed below simdjson on the EPYC 9V45.
    - The encoder's two loops inline, or its loops and its run out of line once a run: the two
      forms design §8 step 18's "The transfers" measured on an EPYC 9V74. The first encoded
      bible.txt at 0.705 of main's speed, and the second the text files at a median of 0.752 of
      the first's.

48. **Level 6 searches by its match's tail, and reads 24 links a search.** Proposed on 2026-10-11,
    the day the owner set the encoder's bar: no level writes more than libdeflate or runs slower
    (design §8 step 9). Ruled by the owner the same day, twice. First: the search lands with
    entry 46's limit of 16 on its moves, the three rows it ran slower than main on a Neoverse N2
    ruled in. Then, when the check on the owner's M1 found that form slower than main on nine
    rows: it lands with that limit at 48 for level 6, if its pairs show no row slower than main in
    both jobs beyond those three. They showed two of the three. The entry extends entry 46's
    search to level 6, takes level 6's pair walk out, and changes three of level 6's limits:
    `candidates_max` from entry 36's 64 candidates to 24 links, `cut_candidates_max` from its 16
    to 8, and `tail_move_candidates_min`, now a level's own, to 48 where level 9 keeps 16.

    What level 6 was, on main (0b53229):
    - It ran at 0.95 of libdeflate's speed at the median on a Neoverse N2, at 0.84 on an EPYC
      7763 and an EPYC 9V74, at 0.81 on an EPYC 9V45 and at 0.79 on a Xeon 8573C, under it on 24
      to 27 of the 39 rows on the N2 and on 32 to 34 on x86-64. It wrote 1.0015 of libdeflate's
      octets at the rows' geometric mean, and more on 15 rows.
    - callgrind, on aarch64 over dickens's first MiB, counted 151.6 instructions an octet where
      libdeflate retires 87.3. 26 of them were the pair walk's: the two searches after a taken
      match walked their chains in one loop (entry 14, E2's history), and one search at a time
      retires 125.6.
    - Text's time was not those instructions. One search at a time ran the nine text files at
      0.84 of libdeflate's speed on the M1 at the median, where the pair walk ran them at 0.87.
      callgrind's branch model counted 1.38 mispredicted branches an octet on dickens against
      libdeflate's 0.82.

    The rule:
    - Outside a block of cheap literals, level 6's lazy step runs `best_by_tail` at each position
      that searches, inline in its loop, one search at a time. `best_pair` is gone, and with it
      the cut that followed the first walk's match into the second.
    - A search reads at most 24 links, the ones a move passes included, and 8 once a match of
      `cut_len` octets waits. The tail's chain names the candidates that can be longer, so 24
      links find more than 64 candidates of the position's own chain found.
    - A search tries a move where 48 more candidates could follow on its own chain before the
      reach's edge (`Level.tail_move_candidates_min`). Level 9 keeps entry 46's 16.
    - A block of cheap literals keeps the plain walk and its 16 candidates (entry 42), each
      search alone. `cheap_candidates_max` no longer stays under `cut_candidates_max`: one counts
      candidates and the other links.
    - `Level.walks_inline` names what `pair_walks` also stood for, the padded window and the
      search inline in the lazy loop. `tail_skips_max` stays what entry 46 made it, for both
      levels.

    What it gives:
    - Output. 132 of the 156 recorded outputs of level 6 change, and none of levels 1 and 9. The
      39 rows' geometric mean over libdeflate's goes from 1.0015 to 0.9998, and the rows that
      write more than libdeflate from 15 to 11. 24 rows come out smaller than main's: ptt5 by
      2.1%, json-1m by 1.0%, nci and xml by 0.8%, and reymont and json's 16 KiB slices by 0.5%.
    - Instructions. callgrind counts 105.2 an octet over dickens's first MiB, from 151.6. On the
      M1, over each whole row, level 6 retires 0.74 of main's instructions at the median, and
      1.01 of libdeflate's, from 1.40.
    - Speed. Runs [38186691384](https://github.com/c4milo/stdx/actions/runs/38186691384) and
      [38186693796](https://github.com/c4milo/stdx/actions/runs/38186693796) paired the search
      with main on a Neoverse N2 in both, an EPYC 7763 and an EPYC 9V74. Level 6 ran at 1.086 and
      1.088 of main's speed at the median on the N2, and at 1.139 and 1.132 on x86-64: json-1m at
      1.48 and at 1.51 and 1.55, kennedy.xls at 1.22 and at 1.38 and 1.37, reymont at 1.23 and at
      1.31, and ptt5 at 1.20 and at 1.20 and 1.23. 29 rows ran faster in both N2 jobs and 31 in
      both x86-64 jobs.
    - stdx over libdeflate at level 6 went from 0.95 to 1.07 at the median on the N2, and from
      0.84 to 0.98 and to 1.02 on x86-64. Of the 39 rows, 26 and 27 stand at or above libdeflate
      on the N2 where 15 and 13 did, and 19 and 20 on x86-64 where 7 did. The nine text files
      stand at 0.96 to 1.02 of libdeflate's speed on the N2, from 0.80 to 0.94, and at 0.87 to
      0.94 on x86-64, from 0.70 to 0.84.

    What it costs:
    - Two rows ran slower than main in both N2 jobs: osdb at 0.959 and x-ray at 0.990, each the
      same in both. The EPYC 9V74's job ran them at 0.976 and 0.978, and the EPYC 7763's at 1.007
      and 1.003. The owner's first ruling admits both. osdb retires 6% fewer instructions than on
      main, and callgrind's model counts no more mispredicted branches for it. Neither count
      explains the row; what is left is the pair walk, which read two chains side by side.
    - 13 rows come out larger than main's: css-1m by 0.84%, where it stands 0.4% under
      libdeflate's, mr by 0.33%, sum by 0.13%, json's 1 KiB slices by 0.12%, E.coli by 0.11%, and
      eight rows by 0.04% or less. E.coli's blocks that are not priced searched 64 candidates of
      four letters; it stands at 1.0018 of libdeflate's, from 1.0008.
    - callgrind's branch model counts more mispredicted branches an octet on text, 1.57 on
      dickens from 1.38: after each longer match the search tests whether a move could pay, and
      on text that test goes either way.
    - On the M1, which publishes no number (entry 10), two rows ran slower than main past 1% in
      both of two passes: mr at 0.976 and 0.981, and html's 1 KiB slices at 0.989 and 0.953. The
      39 rows' median reads 1.044, and the nine text files 1.003 to 1.122.
    - Three recorded test outputs change at level 6: the seeded input from 46,111 octets to
      45,802, two seeded letters from 4,009 to 4,132, and seeded DNA from 26,296 to 26,876. Two
      letters and four make every tail as common as its start, and 24 links reach less far there
      than 64 candidates did.
    - Levels 1 and 9 run main's functions, and on the N2 seven of their rows moved in both jobs
      all the same: level 1's nci, osdb, fields.c, grammar.lsp and xargs.1 at 0.956 to 0.988, and
      level 9's grammar.lsp and xargs.1 at 0.980 to 0.985. zlib-ng's level 1, whose code no
      commit touched, ran seven rows 1% to 6% slower and four 1% to 5% faster in the same jobs.
      Entry 20 counts such moves as placement; design §8 step 9 holds the proof.

    The alternatives refused. On the runners, against main:
    - The limit on a move at 16, level 9's, the form the owner first ruled in (runs
      [38174634741](https://github.com/c4milo/stdx/actions/runs/38174634741) and
      [38183329992](https://github.com/c4milo/stdx/actions/runs/38183329992)): 1.079 and 1.077 of
      main's speed at the median on the N2, with mr slower than main in both jobs too, at 0.987
      and 0.986; 1.148 on an EPYC 7763 and 1.084 on a Xeon 8573C; output 0.9993 of libdeflate's,
      ten rows above its. On the M1 it ran nine rows slower than main past 1% in both passes: mr
      at 0.93, osdb at 0.94 to 0.95, dickens, asyoulik.txt, alice29.txt and lcet10.txt at 0.95
      to 0.97, x-ray at 0.97 to 0.98 and two rows of 1 KiB slices at 0.97 to 0.99, and the 39
      rows' median read 1.015. callgrind's model counts 1.64 mispredicted branches an octet on
      dickens there. The limit at 48 gives back 0.05% of output for those rows.
    - The limit at 32, on the M1 alone: the median at 1.032, eight rows slower than main past 1%
      in its one pass, and output 0.9996 of libdeflate's.
    - The limit at 64 (run [38174636586](https://github.com/c4milo/stdx/actions/runs/38174636586),
      one job a CPU): 1.087 on the N2 and 1.154 on an EPYC 7763, and 1.055 at the M1's median,
      but the output at 1.0001 of libdeflate's. At 256 (run
      [38174638329](https://github.com/c4milo/stdx/actions/runs/38174638329)): 1.086 on the N2,
      1.116 on a Xeon 8573C, and the output at 1.0024. osdb ran at 0.95 to 0.96 of main's speed
      on the N2 at every limit: its loss is not the moves'.
    - The same search with level 6's old limits, 64 links and 16, and moves at 16 (run
      [38166811149](https://github.com/c4milo/stdx/actions/runs/38166811149), one job a CPU):
      1.046 of main's speed at the median on the N2 and 1.074 on an EPYC 7763, where 24 and 8,
      with 8 candidates in a block of cheap literals too, gave 1.095 and 1.151 in the same hour
      (run [38166813121](https://github.com/c4milo/stdx/actions/runs/38166813121)); output 0.9969
      of libdeflate's, and mr at 0.81 and 0.85 of main's speed.
    - The pair walk kept for blocks of cheap literals (runs
      [38171566022](https://github.com/c4milo/stdx/actions/runs/38171566022) and
      [38171568728](https://github.com/c4milo/stdx/actions/runs/38171568728)): every recorded
      output the same, and E.coli at 0.986 of main's speed in both N2 jobs.
    - 8 candidates in a block of cheap literals, where 16 stay: E.coli at 1.42 of main's speed on
      the N2 for 0.02% more output, and seeded DNA 3.6% larger than main's against 2.2%.
    - stdx built for x86-64-v3 (run
      [38174701845](https://github.com/c4milo/stdx/actions/runs/38174701845), an EPYC 7763):
      0.985, 0.991 and 1.022 of the baseline build's speed at levels 1, 6 and 9. What level 6
      still gives libdeflate on x86-64 is not the baseline CPU's instructions.

    And on the M1, each with moves at 16, as speed over libdeflate's at the median of the 39 rows
    and of the nine text files, and output over its at the geometric mean, where main reads 0.92,
    0.87 and 1.0015 and the search with 24 links and 8 reads 0.99, 0.87 and 0.9993:
    - One search at a time on the position's own chain, 64 candidates and 16: 0.93, 0.84 and
      1.0015. With 24 and 8: 1.11, 1.02 and 1.0077, the output a search by the tail takes back.
    - The search with no move: 1.10, 0.99 and 1.0077. No form measured that writes no more than
      libdeflate ran text faster than 0.87, and the four that ran text at 0.99 or above wrote
      0.8% to 1.0% more.
    - 16 links and 8: 1.01 and 1.0014. 32 and 8: 0.99 and 0.9984. `lazy_len` 16: 1.04, 0.88 and
      1.0032, and 8: 1.12, 0.99 and 1.0076. `nice_len` 64: 0.97 and 1.0001. `cut_len` 4: 1.00 and
      1.0005.
    - One branch for a candidate's deciding octets and its first octets together: 0.98, with 0.23
      more mispredicted branches an octet on dickens. A move chosen by selects: 0.83, text at
      0.69. The search by the tail in the single searches and the pair walk at a fresh start:
      1.02, 0.97 and 1.0062.
    - A lazy check that starts on the chain of the waiting match's tail and looks only for a
      longer match: 1.07, 0.95 and 1.0043; bounded by what the waiting match is worth in the lazy
      step's comparison, so that the choice is an unbounded search's: 0.97, 0.85 and 1.0006.
    - The next position's head read while a search runs, and its candidate's octets and link
      prefetched: 11 rows at 0.97 to 1.08 of the search's speed, on 0.3% to 5.4% more
      instructions.

49. **Runtime safety off in the DEFLATE encoder's loops, at the caller's choice.** Proposed on
    2026-10-11, as entry 17's measurement of the encoder asks, and ruled by the owner the same
    day: the caller's choice, as entry 35 made it for `json`. It is a compile-time option, the
    checks stay on unless the caller turns them off, a test build, the fuzzer's included, and a
    Debug build keep them, and the benchmark prints both. It joins entry 16's exceptions, after
    the brotli command loop and entry 35's.

    **The measurement.**
    - Entry 17's, the benchmark built ReleaseFast over ReleaseSafe in one job, at 0b53229 (run
      [38170242086](https://github.com/c4milo/stdx/actions/runs/38170242086)): the gzip encoder
      at levels 1, 6 and 9 ran at 1.095, 1.052 and 1.114 of its ReleaseSafe speed at the median
      of the 39 rows on a Neoverse N2, and at 1.077, 1.039 and 1.055 on an EPYC 9V45.
    - Entry 16's A/B, every function of the encoder's five inner files with
      `@setRuntimeSafety(false)` after the same code with it on, in one job (run
      [38172161400](https://github.com/c4milo/stdx/actions/runs/38172161400), on the form of
      level 6's search entry 48 first ruled): 1.049, 1.044 and 1.067 at the median on the N2,
      where 38, 39 and 39 of the 39 rows ran faster past their spread and none slower, and 1.044,
      1.037 and 1.050 on a Xeon 8573C, where 11, 6 and 12 did and none ran slower.
    - Level 9 passes entry 16's 5% floor on the N2 and stands at it on the Xeon. Levels 1 and 6
      gain 3.7% to 4.9%, under it. The owner ruled the choice in for the encoder as a whole: a
      caller sets it for an encoder's type, and measures its own level and input.
    - On the M1, which publishes no number (entry 10), the encoder retires fewer instructions with
      the checks off over seven rows: 0.87 to 0.93 of its count at level 1, 0.88 to 0.96 at level
      6 and 0.75 to 0.84 at level 9.

    **The ruling.**
    - `EncoderOptions` gains `runtime_safety`, true by default. gzip's and zlib's encoders take the
      same options, so the choice reaches them.
    - With it false, in a build that is neither a test nor Debug, these run with Zig's runtime
      safety checks off: every function of the match finder (`encoder_match.zig` and its pieces
      for the greedy level and the two walks), the block's appender and its code lookups
      (`Appender`, `Block.add_literal`, `Block.add_pair`, `length_code`, `distance_code`), and
      every function of the block writer under `write` (`encoder_emit.zig`).
    - Everything else keeps its checks: the encoder's entry and its steps, the block's plans and
      prices, the codes, the `codec` writer, and the decoder.
    - The block writer's functions all take the flag, the header's phases too, so that each
      choice has its own copy of them. With the flag on the symbols' loop alone, a program that
      held both choices called the phases from two copies of `write`, and the compiler stopped
      holding them inline in either: 1,236 instructions to 358 on aarch64.
    - `Encoder` joins the caller's choice with the build's in one place, its level's
      `runtime_safety`, and each function the choice reaches starts with a `@setRuntimeSafety` of
      that field, or of the flag a caller copied from it. A test of `encoder_safety.zig` requires
      every `@setRuntimeSafety` of those files to take one of the two, and every other file of the
      encoder and the decoder to hold none.
    - differential-encode encodes each of its inputs with the choice off too and requires the
      checked encoder's octets. bench-deflate times `stdx unchecked` beside `stdx`, once it has
      written the same members.
    - The default build is main's. bench-deflate, which holds both choices, holds every function
      of the library it held before, unchanged, on both targets, but one on aarch64, the
      decoder's `execute`, whose padding follows its address. The functions that take the flag
      became instances and changed their names alone.
    - Entry 16 gains a row. It amends entry 17's refusal of a switch that turns checks off for
      callers, for these functions, as entry 35 amended it for json's loop: the switch is a
      type's, and stdx's assertions stay on.
    - Ruled by the owner on 2026-10-12, with the pairs of design §8 step 9 in hand: the change
      lands, and the encoder's bar, no slower than libdeflate, reads `stdx`, the checked column,
      which a caller gets without asking. `stdx unchecked` is reported beside it.

    What stays checked in those functions: `std.debug.assert`, as its `unreachable` lies in its
    own function, and every function they call that the choice does not reach, the `codec` writer
    among them. An `unreachable` written in them becomes an assumption, as entry 17 warns.

    What it risks: a wrong bound in the match finder reads or writes outside the encoder's state
    instead of panicking. The octets an encoder is given may be a peer's, a server compressing
    what a client sent, and their values steer the search: which chains it follows, how far a
    match runs. The fuzzer runs that code with the checks on, and differential-encode and the
    benchmark run it with them off over the corpora.

    The alternatives refused:
    - The checks off in every ReleaseSafe build, stdx's choice and not a caller's, and the
      caller's choice with the checks off by default: entry 35 refused both.
    - A switch at run time. It compiles the loops twice, and every binary carries both.
    - The choice at level 9 alone, where the A/B passes entry 16's floor: a caller would meet an
      option that works at one level of three, for a floor its own input may pass at the others.
    - Every function of the five files, the block's plans and prices among them, as the A/B
      built it: the flag would thread through every plan and price for the instructions of a
      stream's one block.
    - Neither. Every check stays, and the encoder gives up 4% to 7% on the N2.

50. **A lazy level takes matches of 3 octets after a block of costly literals.** Proposed on
    2026-10-11, the day the owner set the encoder's bar (entry 48), from the rows that wrote the
    most over libdeflate. Ruled by the owner three times. On 2026-10-11: such matches may be
    tried only in blocks whose literals cost many bits, so that text never takes them and their
    table is kept only there, measured first, and brought back before anything lands, as they
    add state. On 2026-10-12, with the measurements below: levels 6 and 9 take them, from a
    table of 32 KiB. And the same day, with the pairs at the commit that lands: the rows whose
    tries the verdict turned off go in too. The entry takes up an alternative entry 42 refused,
    for the blocks where it pays, and changes two of entry 12's budgets: level 6's state goes
    from 261 KiB to 294, and level 9's from 260 to 293.

    What the levels wrote, on main (3cba95d), in octets of raw DEFLATE counted on the M1:
    - x-ray came out 4.3% larger than libdeflate's at level 6 and 4.5% at level 9, sum 3.6% and
      2.2%, ooffice 2.8% and 2.9%, mozilla 1.9% and 2.2%, and sao 1.7% and 1.8%.
    - The match finder hashes 4 octets (`hash_len`), so it finds no match of 3. A scratch count
      of libdeflate's symbols (entry 9) found 22% of its matches on sum 3 octets long at level 9.
    - Entry 42 tried such matches in every block and refused them: text came out 0.3% to 1.3%
      larger, and keeping the table cost 4% to 9% of level 6's speed.

    The rule:
    - `Three`, beside the match finder in the encoder as entry 42's prices are, holds the latest
      position with each hash of 3 octets: 14 bits of hash (`three_hash_bits`), a table of 32
      KiB. A level keeps it only in blocks that take these matches. It is cleared when a block
      first keeps it, so a stream that never does pays for no clear, and it slides with the
      window.
    - The trigger, at the end of a block that took none (`costly`): the next block takes them
      when this block's literals were costly. Their codes took 6.5 bits or more a literal at the
      mean (`costly_literal_cost_min`), and 5 bits or more for each of the block's literal/length
      symbols (`costly_symbol_cost_min`): each literal costs many bits, and literals are most of
      the block's symbols.
    - The verdict, at the end of a block that took them (`Three.paid`): the next block takes
      them too when they saved 1% of the block (`three_saving_divisor`). The block's symbols
      are priced by their own frequencies twice: as they are, with the extra bits of the
      matches' distances, and with each 3-octet match turned back into its three literals. The
      encoder counts the octets inside the matches it takes, and their distance codes, for that.
    - After a block they did not pay in, the level waits one block end before literals may
      trigger them again, and twice as many after each such block in a row, 64 at most
      (`three_wait_growth`, `three_wait_max`).
    - A block of cheap literals takes none (entry 42). Level 1 takes none.

    A block that takes them runs a third copy of the lazy steps (`encoder_match_costly.zig`), as a
    block of cheap literals runs its own (entry 42), so every other block runs the instructions
    it ran before. In that copy:
    - Every position joins the table beside its chain.
    - A position after a literal, or after a 3-octet match that waits, reads no short chain. It
      reads its chain's nearest candidate and the table's, each on no branch, and searches where
      either holds its 4 octets. Where neither does, a position after a literal takes the
      table's candidate as a match of 3 octets, when it holds the 3 within 8,191 octets
      (`three_distance_max`).
    - The lazy step takes a 3-octet match that waits unless the next position's search finds a
      match that scores more.
    - A position after a match of 4 octets or more searches as in any other block.

    The entries it touches:
    - Entry 12. The table and the counts take 33,344 octets. Level 6's state is 299,760 octets
      and level 9's 299,504, from 266,416 and 266,160.
    - Entry 49. The caller's choice reaches the new steps: every function of
      `encoder_match_costly.zig`, and the table's `insert`, `tally` and `probe`, start with their
      level's flag. The trigger, the verdict and the wait keep their checks.
    - Entry 17. Its list of wrapping operators gains two, each with its bound beside it:
      `Three.tally`'s counts, and the two differences of positions in `probe`.
    - Entry 42. Its refusal of these matches stands for every block but these.

    Where the trigger fires, counted by a scratch build over the 39 rows as the share of a
    row's octets the copy decides, at levels 6 and 9:
    - x-ray 99.8% at both, ooffice 98.7% at both, sao 81.0% and 85.7%, and mozilla 54.3% and
      60.7%: the four rows the matches pay on.
    - sum 38.4% and 38.5%, osdb 4.8% at both, mr 2.0% and 2.2%, samba 1.6% and 0.8%, and
      reymont 0.7% and 0.3%. There every try ended at its first verdict: 1, 8, 7, 9 and 2 tries
      at level 6.
    - The other 30 rows never trigger them: the eight other text files, the twelve rows of HTTP
      bodies, nci, xml, kennedy.xls, ptt5, E.coli, cp.html, fields.c, grammar.lsp, xargs.1 and
      shuffled dickens.

    What it gives, in the same octets:
    - Level 6: x-ray comes out 2.86% smaller than main's, ooffice 2.11%, sao 1.40%, mozilla
      1.24% and sum 0.06%. They stand at 1.0133, 1.0062, 1.0027, 1.0067 and 1.0356 of
      libdeflate's, from 1.0431, 1.0279, 1.0170, 1.0194 and 1.0362.
    - Level 9: x-ray 2.86% smaller, ooffice 2.08%, sao 1.43%, mozilla 1.37% and sum 0.07%. They
      stand at 1.0152, 1.0072, 1.0038, 1.0084 and 1.0212 of libdeflate's, from 1.0452, 1.0285,
      1.0183, 1.0224 and 1.0220.
    - The 39 rows' geometric mean over libdeflate's goes from 0.9998 to 0.9979 at level 6 and
      from 1.0100 to 1.0080 at level 9, and the rows' octets together come out 0.74% and 0.77%
      fewer. No row crosses libdeflate's: 11 rows write more than it at level 6 and 33 at level
      9, as before.
    - 60 of differential-encode's 468 recorded hashes change, all at levels 6 and 9: every hash
      of sum, mozilla, ooffice, osdb, samba, sao and x-ray, and the whole file's of mr and
      reymont.

    What it costs:
    - Speed, on the four rows. Runs
      [38276705433](https://github.com/c4milo/stdx/actions/runs/38276705433) and
      [38276710244](https://github.com/c4milo/stdx/actions/runs/38276710244) paired the change at
      264ff57 with main, on a Neoverse N2 and an EPYC 7763 in both. At level 6 x-ray ran at
      0.900 of main's speed in both N2 jobs, ooffice at 0.926 and 0.925, mozilla at 0.936 and
      sao at 0.937 and 0.936; on the EPYC they ran at 0.896 and 0.888, at 0.961, at 0.958 and
      0.957, and at 0.956 and 0.960. At level 9 x-ray ran at 1.050 and sao at 1.038 in both N2
      jobs, and mozilla at 0.980; on the EPYC x-ray ran at 0.884 and 0.879, sao at 0.956,
      mozilla at 0.970 and 0.975 and ooffice at 0.975 and 0.977.
    - Speed, on rows whose tries the verdict turned off. sum ran at 0.955 and 0.954 at level 6
      and at 0.978 and 0.976 at level 9 on the N2, and at 0.984 at level 9 on the EPYC: its one
      try covers 38% of its 38 KiB. osdb ran at 0.988 at level 6 in both N2 jobs. The owner
      ruled both in on 2026-10-12, beside the four.
    - Against libdeflate. Four rows that ran above it run under it: at level 6 mozilla, at 0.96
      from 1.03, and sum, at 0.97 from 1.02, on the N2, and sao, at 0.996 and 0.992 from 1.030
      and 1.042, on the EPYC; and at level 9 x-ray on the EPYC, at 0.92 to 0.93 from 1.05. At
      level 6 x-ray stands at 0.85 of libdeflate's speed on the N2 and at 0.84 on the EPYC, from
      0.94 to 0.95. At level 9 on the N2 it gains, to 0.89 from 0.84. At level 6 the 39 rows'
      median reads 1.073 in both N2 jobs, from 1.066 and 1.075, and 0.987 in both EPYC jobs,
      from 0.991 and 0.999; 24 and 25 rows stand at or above libdeflate on the N2 where 27 and
      26 did, and 18 on the EPYC where 19 did.
    - Level 1, and every row that never triggers the matches, run main's loops. No row of
      level 1 moved in both jobs on either CPU, and no other row of levels 6 and 9 ran slower in
      both.
    - Output. Four rows come out larger than main's, by the blocks that tried the matches and
      did not keep them: osdb by 0.06% at level 6 and 0.07% at level 9, mr by 0.03% and 0.09%,
      reymont by 0.008% and 0.003%, and samba by 0.001% and 0.006%. reymont is one of the nine
      text files: two of its blocks triggered the matches at level 6, and one at level 9.
    - sum keeps its 3.6% over libdeflate's at level 6. Its one try ended at its verdict, and
      the matches in every block took 0.19% off it.
    - State: 33,344 octets more at levels 6 and 9, in every encoder of those levels, whether its
      input has costly literals or not.
    - The unit tests' recorded output for the seeded input grows by 8 octets at level 6 and by 4
      at level 9, to 45,810 and 45,743.
    - On the M1, which publishes no number (entry 10), over each whole row the four rows retire
      1.16, 1.10, 1.09 and 1.06 of main's instructions at level 6, x-ray first, and 1.07, 1.04,
      1.03 and 1.03 at level 9. The check against main the owner asks for read 0.997 of main's
      speed at the median of the 39 rows at level 6, with sao at 0.956, ooffice and mozilla at
      0.958, sum at 0.962, x-ray at 0.975 and osdb at 0.980; 1.000 at the median at level 9,
      with mozilla at 0.984; and 0.999 at level 1. A copy of main's binary against main's own
      read fields.c at 0.907 and cp.html at 0.935 at level 6 in the same hour, on a laptop under
      other work.

    The alternatives refused. On the runners at level 6, as x-ray's, ooffice's, sao's and
    mozilla's speed over main's in both jobs of a pair, in the order they were built:
    - Every position of such a block searching as in any other block, short chains read whole,
      and the table's match taken where the search found none (b47c88b, runs
      [38260231175](https://github.com/c4milo/stdx/actions/runs/38260231175) and
      [38260235287](https://github.com/c4milo/stdx/actions/runs/38260235287)): 0.69, 0.78, 0.77
      and 0.87 on a Neoverse N2, and 0.72 to 0.75, 0.83, 0.83 to 0.84 and 0.90 on an EPYC 7763.
      Its gzip members stood at 1.0071, 1.0030, 1.0000 and 1.0059 of libdeflate's, where the
      rule's stand at 1.0136, 1.0060, 1.0022 and 1.0067.
    - One candidate of the chain read after a literal, behind a branch on whether the chain
      names one in reach (07fb2e3, runs
      [38260506298](https://github.com/c4milo/stdx/actions/runs/38260506298) and
      [38260510185](https://github.com/c4milo/stdx/actions/runs/38260510185)): 0.79 to 0.80, 0.84
      to 0.85, 0.83 to 0.84 and 0.90 on the N2, and x-ray at 0.76 on an EPYC 9V45 and at 0.81
      on an EPYC 7763. Data that does not repeat answers that branch either way. Read on no
      branch (3ff278b, runs
      [38262565419](https://github.com/c4milo/stdx/actions/runs/38262565419) and
      [38262569382](https://github.com/c4milo/stdx/actions/runs/38262569382)), the same steps
      ran at 0.89, 0.92, 0.93 to 0.94 and 0.93 on the N2: the rule's steps.
    - The search of those steps by a call at level 6, as level 9's is (9238170, run
      [38268833686](https://github.com/c4milo/stdx/actions/runs/38268833686), one job a CPU,
      against the rule's steps): 0.945, 0.908, 0.945 and 0.939 of their speed on the N2, and
      0.997, 0.974, 0.989 and 1.001 on a Xeon 8573C.
    - A table of 13 bits, 16 KiB (75d7c48, run
      [38268837381](https://github.com/c4milo/stdx/actions/runs/38268837381), the same way):
      1.023, 1.020, 1.021 and 1.009 on the N2, and 0.996, 1.007, 1.002 and 1.003 on an EPYC
      7763, for an x-ray 0.49% larger than the rule's, an ooffice 0.16%, a sao 0.10% and a
      mozilla 0.07%. The owner ruled the 32 KiB in.
    - The table's entry of the next position prefetched (3217a71, run
      [38268841381](https://github.com/c4milo/stdx/actions/runs/38268841381), the same way):
      1.005, 0.999, 1.008 and 0.997 on the N2, and 1.004, 0.987, 0.998 and 0.988 on an EPYC
      9V74.

    And on the M1, at level 6, as octets against main's and instructions an octet over main's,
    both exact:
    - The matches in every block, entry 42's trial built again: x-ray 3.47% smaller, ooffice
      2.60%, sao 1.91% and mozilla 1.90%, but mr 1.34% larger and dickens 0.39%, and 1.16 of
      main's instructions on osdb, 1.09 on mr and 1.07 on dickens. With the table kept and no
      match taken: 1.13, 1.05 and 1.04.
    - A price for each match in place of the verdict: a match taken only where the last
      block's codes price it 1, 2 or 3 bits under its literals left mr 1.29%, 1.05% and 0.48%
      larger, and took x-ray's gain down to 3.26%, 2.48% and 1.59%. On mr each of the trial's
      3-octet matches cost 15.4 bits where its literals cost 20.5 under its block's code, and
      the stream came out 1.34% larger: a parse that takes many such matches makes the literals
      left rare, and so costly, which makes the next block's matches look cheaper still. Entry 42
      found the same of E.coli's short matches. libdeflate's own mr holds 26% of its matches at
      3 octets, and is 1.2% larger than main's.
    - The table's candidate asked first, and its 3-octet match taken with no read of the chain:
      ooffice 0.04% larger than main's and sao 1.15%, where the rule takes 2.11% and 1.40% off.
    - Two, three and four links of the chain read in place of one: x-ray 3.29%, 3.41% and
      3.44% smaller at 1.21, 1.29 and 1.36 of main's instructions, where one link gave 2.86%
      at 1.13 on the same build. The plain short-chain read behind the verdict: x-ray 3.45%
      smaller, ooffice 2.40%, sao 1.63% and mozilla 1.35%, at 1.26, 1.16, 1.16 and 1.08, where
      the rule's steps retire 1.16, 1.10, 1.09 and 1.06. The walks of hash collisions that the
      rule's steps skip are what pays for the table.
    - A reach of 255 or 1,023 octets: x-ray 1.18% and 1.16% smaller. Of 4,095: 2.51%. Of 16,383
      and of 32,506, a search's own: 2.97% and 2.93%, ooffice 2.17% and 2.23%, where 8,191
      gives 2.86% and 2.09% on that build.
    - A table of 12 bits: x-ray 1.65% smaller, and of 13 bits 2.39%.
    - A wait that grows four or eight times: sao 0.78% and 0.76% smaller in place of 1.40%.
      With a longest wait of 255 block ends beside it: sao as on main.

51. **A pinned count of the safety check sites in each SIMD kernel.** Proposed on 2026-10-24,
    after the owner asked what stdx can learn from the Goose language, and ruled the same day:
    "Build the zero-check guard". Goose finds that a scalar bounds check costs almost nothing,
    but a check inside a vector loop can stop the loop from staying vector. Goose has a
    "checkfree" contract: the build fails when a check survives in a function that names it.

    What an audit of the ReleaseSafe objects found, on main (f4c20dd):
    - No SIMD kernel of decision 21 is free of checks. The counts go from 1 site, XXH64 on AVX-512,
      to 55, the decoder's `copy_rest` on AVX2.
    - Decision 35's unchecked encoder loop still reaches 29 sites, against 36 for the checked
      kernel: the choice turns off the checks of claim J11's loop alone.
    - With Zig's checks off, DEFLATE's level 1 ran at 1.029 of its checked speed on the N2
      (decision 49). The checks are not where the time goes, so the audit removes none.

    The rule:
    - `zig build checkfree-check` builds each variant object ReleaseSafe for Linux on x86-64 and
      aarch64, as assembly. pepegrillo's `checkfree` engine (decision 7), which
      `tools/checkfree.zig` configures, counts for each exported kernel the calls and branches to
      a panic function in the functions the kernel reaches. A call to
      `reachedUnreachable` is an assertion of decision 17, and the count leaves it out.
    - Each count must equal the one `tools/checkfree_sites.zig` pins, and each pin must name a
      kernel the objects export. So a change that adds a check to a kernel fails the build, and
      so does a change that removes one, until the table follows it in the same commit.
    - The count is a property of Zig's and LLVM's output for a fixed target, so every host gives
      the same counts. A change of Zig's version may move them; the table follows it.
    - `tools/ci.sh` runs the step. `zig build test` checks the configuration, and not the step,
      which compiles nine objects. pepegrillo's tests cover the engine.

    The alternatives refused:
    - Zero sites in each kernel, as Goose asks: no kernel has zero today, and removing them is a
      speed change that needs its own measurement.
    - Checks inside a loop alone: the tool would have to find loops in the assembly, where a loop
      is only a backward branch and inlined loops overlap. A count of sites needs no such guess.
    - The DEFLATE encoder's and decoder's loops: they are generic functions inside the library
      module, with no object of their own, and decision 49 measures their checks' cost already.

    The panic handler of decision 21's amendment of 2026-11-22 moved eight counts: LLVM merges
    more of a kernel's calls to the cheaper panic functions, and one call can serve several checks.
    No kernel's source changed. `tools/checkfree_sites.zig` pins the new counts.

52. **Level 6 compares its lazy matches by bits, as libdeflate's level 6 does.** Proposed on
    2026-10-25 and ruled the same day: the owner chose "Plain walk + lazy rule" for a prototype,
    and "Prepare it to land" for this part of it. It amends decision 36 at level 6 alone.

    What a black-box study of libdeflate's level 6 streams found (2026-10-25, the owner's "Study
    libdeflate's parse"). It read the 31 corpus files' streams alone, and never the source.
    - One model gives libdeflate's level 6 symbols exactly on all 31 files, 10,076,646 symbols.
      Its lazy step drops a waiting match (L1, d1) for the next position's (L2, d2) when L2 is
      at least L1 and `4*L2 - bsr(d2)` passes `4*L1 - bsr(d1)` by more than 2.
    - stdx's distance penalty of decision 36 drops a waiting match for an equal one a penalty
      step nearer, and for one an octet shorter three steps nearer. Priced by substitution, those
      choices cost stdx 0.19% of dickens's output and 0.14% of mr's.
    - libdeflate reads 1.12 to 1.20 times stdx's links an octet on text. It does not search less.

    The rule: at level 6 (`lazy_by_bits`), `keeps_waiting` keeps the waiting match unless the
    next one is at least as long and its `bits_score`, `lazy_length_weight` (4) an octet less its
    distance's bit length, passes the waiting one's by more than `lazy_bits_margin` (2). Level 9,
    and the costly blocks of decision 50 at level 6, keep decision 36's penalty.

    What it gives, at 14fb929 against main (43256da) in runs
    [40204845133](https://github.com/c4milo/stdx/actions/runs/40204845133) and
    [40204847410](https://github.com/c4milo/stdx/actions/runs/40204847410), each job on one VM:
    - Output, counted on the M1, which writes the runners' octets: 23 rows smaller than main's,
      the text files by 0.08% to 0.34%. 9 rows larger: json-1m by 0.35%, ptt5 by 0.28%, json-16k
      by 0.26%, nci by 0.15%, and 5 by 0.11% or less. Over libdeflate's at the geometric mean
      0.9979 becomes 0.9976, and the same 10 rows stay larger.
    - Neoverse N2, both jobs: the median 1.006 and 1.011 of main's speed. 10 rows faster, dickens
      1.014/1.016, reymont 1.017/1.020, plrabn12 1.018/1.015, mr 1.013/1.014; E.coli 0.972/0.975.
    - x86-64, a Xeon 8573C and an EPYC 7763: the median 1.021 and 1.040. 21 rows faster in both,
      dickens 1.036/1.042, mr 1.039/1.047, plrabn12 1.048/1.042, json-1m 1.025/1.042; E.coli
      0.932/0.986. On the EPYC 7763, level 6 over libdeflate goes from 1.022 to 1.072 at the
      median, and 14 rows trail it, where 16 and 17 did on 2026-10-17.
    - The M1, 5 runs a row and 9 for the rows that read slower: the median 1.002 of main's speed,
      E.coli 0.966 and 0.969. E.coli's instructions an octet rise 3.0%, and the median row's 0.3%.
    - Levels 1 and 9 do not move.

    The alternatives refused:
    - The rest of the prototype: a plain chain walk of 64 links and 32 on the lazy step in place
      of the tail chains (decision 48), with and without a 16-bit hash. The study's model of the
      branches ranked it first. Built, it wrote 0.06% to 0.3% more than this rule alone on text,
      retired 13% to 18% more instructions and ran 5% to 8% slower on the M1.
    - The rule in the costly blocks too (57a470c, runs 40193002779 and 40193005912): x-ray retired
      4.3% more instructions and ran at 0.989 of main's speed on the M1, and ooffice wrote 0.08%
      more. Both trail libdeflate.
    - Decision 36's penalty in the blocks of cheap literals, to spare E.coli: its instructions
      rose 2.2% in place of 2.8%, at the same output.

53. **An assembly loop for the DEFLATE encoder's level 6.** Proposed on 2026-10-25, after the owner
    chose "Draft the assembly entry" the same day, and ruled the same day: "Approve, aarch64
    first". The owner's bar: no level may write more or run
    slower than libdeflate, on any row (decision 48's entry). The owner asks for assembly once the
    Zig compiler gives no more gains, as decision 29 records for the decoder. This entry gives the
    evidence, the rule and its checks.

    **Where level 6 stands, on main (5fd03aa).** Runs
    [40204845133](https://github.com/c4milo/stdx/actions/runs/40204845133) and
    [40204847410](https://github.com/c4milo/stdx/actions/runs/40204847410), decision 52's pairs:
    - Neoverse N2: stdx at 1.103 of libdeflate's speed at the median, 11 rows slower in each job.
      x-ray 0.870, mr 0.908, ooffice 0.924, and the slower text rows 0.986 to 0.995.
    - Xeon 8573C: 0.928 at the median, 29 rows slower. mr 0.780, reymont 0.801, text 0.83 to 0.86.
    - EPYC 7763: 1.072 at the median, 14 rows slower. mr 0.912, ooffice 0.935, text 0.95 to 0.99.
    - Output: 0.9976 of libdeflate's at the geometric mean, 10 rows larger.

    **Why Zig stops here.**
    - Callgrind on aarch64, the first 2 MiB, instructions an octet: dickens 101.0 against
      libdeflate's 87.5, mr 105.5 against 87.3, x-ray 107.1 against 81.2. On dickens the tail walk
      takes 35.0, the lazy loop 31.9, the writer and the symbol appends 16.2, and Zig's assertions
      6.6. On mr the tail walk's link loop alone takes about 21, 6 instructions a link.
    - The tail walk reads a link at 13 instructions, where main's walk took 18 and 19 before
      decision 46. The cheaper Zig form, a countdown of the links left (2026-09-30), ran text 2% to
      3% slower on the N2 in both jobs of a pair, and was not landed.
    - Three cuts on 2026-10-25 moved x-ray by 0.5% at most: the reach's edge once a position
      (worse, 108.0), three literals in a writer pass (106.5, kept on a branch), and no room test in
      the writer (no change).
    - A plain walk in place of the tail chains cut the branch misses 23% to 33% on the N2, but added
      16% to 42% instructions: 0.89 of main's speed on the N2 and 0.83 on two EPYCs (runs
      40213997169 and 40213999245).
    - With Zig's checks off (decision 49), level 6 runs at 1.05 of its checked speed on the N2, 1.02
      on the Xeon and 0.99 on the EPYC 7763, in the same pairs. Unchecked, the N2 leaves 3 rows
      below libdeflate (mr 0.951, x-ray 0.919); the Xeon still leaves 27, text at 0.81 to 0.87.

    **What the counters say.** On the N2 (bench-profile's encoder section, fb53a7d), stdx takes
    about libdeflate's cycles on text with 1.05 to 1.17 times its instructions and twice its branch
    misses (dickens 1,351 a KiB against 697), at a higher count of instructions a cycle. mr, x-ray
    and ooffice lose on instructions, 1.21 to 1.29 times libdeflate's. The x86-64 runners expose no
    counters, so the Xeon's gap is measured in time alone.

    **The rule.**
    - It amends decision 16 for one loop: level 6's lazy loop over the positions with the whole
      lookahead ahead, outside the blocks of decision 42's cheap literals and decision 50's costly
      literals (`advance_lazy` in `encoder_match.zig` with its inline search, `best_by_tail` in
      `encoder_match_walk_tail.zig`, and the short chain's read). That loop may run as hand-written
      assembly, aarch64 first, then x86-64. The assembly reads and writes memory by address,
      inside the bounds its Zig caller computes. The Zig loop stays as the reference and the
      fallback.
    - The loop does what the Zig loop does, in the same order of effect: at each position it
      inserts the position, skips the search where the short chain misses, walks the chain and
      the tails' chains under the same budgets and moves, decides by decision 52's compare, adds
      the symbol and its counts to the block, and inserts the positions a taken match covers. It
      calls no function.
    - Its caller computes, once a call, the end of the positions and the block's room, as
      `advance_lazy` and the rounds of decision 44 do. Before each position the loop returns when
      the position has reached the end or the block is full, one compare each. The Zig code takes
      the rest: the last positions (`step_lazy`), a full block, a slide, and the cheap and costly
      blocks.
    - Its loads read only the window below `filled` and its padding, the heads, the chain, and the
      length code table. Its stores write only the heads, the chain, the block's symbols below its
      room, and the two count arrays.
    - `advance_lazy` calls it where a comptime test holds: an `aarch64` target, or `x86_64` once
      that loop stays, a `builtin.zig_backend` of `stage2_llvm`, and level 6, as decision 29's loop
      tests. On `x86_64` a runtime test of the CPU's vendor follows (decision 54). Elsewhere, and
      at level 9, it runs the Zig loop. So `zig build test-self-hosted` runs
      the Zig loop.
    - Decision 17 holds: no assertion per position inside the assembly. Its caller asserts the
      bounds at the call's entry, and at its exit that the position moved forward and lies below
      the end plus `match_len_max`, and that the count is within the block's room.
    - The template takes every limit, offset and code number from `constants.zig` and the types'
      layouts, and comptime asserts pin each one: `Symbol`'s fields, `hash_bits`, the level's
      budgets and `tail_move_candidates_min`, `tail_skips_max`, `nice_len`, `lazy_len`,
      `lazy_length_weight`, `lazy_bits_margin`, `match_len_taken_min`, `match_len_max` and
      `first_length_symbol`. Each loop stops at a named bound, and the text cites RFC 1951 §3.2.5
      where it finds a code.

    **The checks.**
    - A test runs the Zig loop and the assembly on two copies of one matcher and one block and
      requires every octet of the copies equal: the window, `filled`, `position`, the waiting
      match, `heads`, `chain`, `symbols`, `symbol_count`, the counts and `input_len`. Its seeded
      states reach each exit and branch: a full block, a match that ends past the end, a short
      chain that misses and one that holds, a cut lazy search, a tail move taken and refused, a
      skip run of `tail_skips_max`, a match at `nice_len` and at `lazy_len`, ties under decision
      52's margin, candidates at the reach and one past it, and the covered inserts.
    - A fuzz test runs both loops on states it draws and requires the same octets.
    - differential-encode requires its recorded hashes, with decision 49's choice on and off, in
      its ReleaseSafe and Debug builds.
    - Mutations break each compare of the assembly. Each commit reports them `CAUGHT` or `NOT
      CAUGHT`.
    - Each commit runs `zig build test-self-hosted` and `zig build test-avx512`.

    **The measurement that admits it.** Under decision 20, each pair runs the change after main in
    one job.
    - The aarch64 loop stays only if dickens and mr run faster on the N2 in both jobs of a pair,
      past the larger of 2% and the row's spread, and no row at any level runs slower past the
      larger of its spread and 1% in both jobs, unless decision 20's placement amendments exempt
      it.
    - The x86-64 loop stays only under the same rule on the x86-64 runners, with the Xeon 8573C's
      rows reported apart. Decision 54 amends this: the loop ran AMD's EPYC 7763 slower, so it
      runs on Intel CPUs alone.
    - A loop that does not stay is deleted with its tests, and this entry records its pairs.
    - Before the owner rules on a loop, the M1 times it against main row by row.

    **What the aarch64 loop gave.** At be101d8 against main (5fd03aa), runs
    [40261381739](https://github.com/c4milo/stdx/actions/runs/40261381739) and
    [40261383705](https://github.com/c4milo/stdx/actions/runs/40261383705), each job on one VM:
    - Neoverse N2, both jobs: level 6 at 1.064 and 1.068 of main's speed at the median; 36 rows
      faster in both jobs, dickens 1.067/1.069, mr 1.067/1.067, osdb 1.069/1.066; none slower.
      Over libdeflate, 1.091 and 1.076 become 1.161 and 1.158, and the rows below it go from 11
      to 3: x-ray 0.871, ooffice 0.926 and mr 0.967.
    - EPYC 7763, which runs the Zig loop: no row moved. Levels 1 and 9 did not move.
    - Output: every row's octets are main's, on the M1 and in differential-encode.
    - The M1, 5 runs a row at a load near 10, beside a copy of main against main that read 4 rows
      slower past 1%: 1.052 at the median, no row slower past 1%, the slowest 0.995; 0.883 of
      main's instructions at the median, dickens 0.834 and mr 0.865 in a pass of 9 runs.
    - The first form, d8b15e2, read the short chain on four branches. On the N2 it ran at 1.075
      and 1.073 (runs 40232666759 and 40232668288), but the M1 ran shuffled dickens at 0.973 and
      0.969, osdb at 0.970 and 0.975 and sao at 0.981 and 0.985, at 0.79 to 0.97 of main's
      instructions. Zig's aarch64 form, one branch for the nearest candidate and one after the
      rest, ran those rows at 1.074, 1.049 and 1.011 of main's speed.
    So the loop stays under the rule above.

    **What it was to give.** The estimate before the loop, kept for the record.
    - On the N2, Zig without its checks reaches 1.15 of libdeflate at the median and leaves 3 rows
      below. Assembly that holds the loop's state in registers should reach at least that: mr and
      x-ray from about 0.9 toward 1.0, text past 1.03.
    - On the Xeon, the checks are not the gap: unchecked, text stays at 0.81 to 0.87. The x86-64
      loop may not close it, and the kill rule decides.

    **What it does not do.**
    - It changes no output.
    - It leaves the cheap and costly blocks in Zig: x-ray and ooffice run most of their positions in
      the costly loop, which this entry does not cover. Decision 59 takes the costly loop on aarch64.
    - It leaves level 9, the writer and the block's plan in Zig.

    **What it risks.** A wrong bound in the assembly reads or writes outside the encoder's state,
    with no panic, in every build. The equality test, the fuzz test, differential-encode and the
    mutations stand against it.

    **The entries it touches.**
    - Decision 16: a row in its table of fast paths for this loop.
    - Decision 17: the assertions at the call's entry and exit only.
    - Decision 29: a second assembly loop under the same guards, and level 1's unruled draft of
      2026-10-21 a third, which this entry does not depend on.
    - Decision 49: the assembly runs in both choices, as decision 29's loop does.

54. **Level 6 takes its x86-64 assembly loop on Intel CPUs alone.** Proposed on 2026-10-26, after
    the owner chose "Draft vendor choice" the same day, and ruled the same day: "Approve". It
    amends decision 53, whose x86-64 loop stays only where it runs no row slower, and decision 21,
    whose `codec.Features` it extends.

    **What the x86-64 loop gave.** Decision 53's x86-64 loop writes the Zig loop's symbols on
    every input, and cuts about a fifth of level 6's instructions: dickens's first 2 MiB retires
    94.8 an octet against main's 116.8, under callgrind's x86-64 count. Six forms were paired
    against main, each job running main first (perf-deflate-169 to 175):
    - Xeon 8573C, one job, the second form (run
      [40245672510](https://github.com/c4milo/stdx/actions/runs/40245672510)): level 6 at 1.038 of
      main's speed at the median, 35 rows faster past their spread, none slower; over libdeflate,
      0.929 became 0.970.
    - Xeon 6973P-C, one job, the sixth form (run
      [40325450647](https://github.com/c4milo/stdx/actions/runs/40325450647), a VM whose control
      spread from 0.86 to 1.13): 1.030 at the median, 7 rows faster past their spread, none slower.
    - EPYC 7763, ten jobs over five forms: 0.981 to 0.992 at the median, 14 to 31 rows slower in
      each job, shuffled dickens and cp.html at about 0.95 in most.
    - EPYC 9V74 and 9V45, five jobs over four forms: 0.993 to 1.018 at the median, with fewer
      rows slower than on the EPYC 7763.
    - The forms held the symbol count in a register, then the waiting match, rolled the match's
      compare, read the short chain without a branch and skipped the compare after an empty
      search. None changed the EPYC 7763's loss by more than its spread.

    **The rule.**
    - `codec.Features` gains `lazy_loop_fast`: on x86-64, CPUID leaf 0 names the vendor
      "GenuineIntel". It chooses a path rather than naming an instruction, as `vpmullq_fast` does.
      `Features.target()` never sets it, since no build target names a vendor; `Features.none()`
      leaves it false.
    - The encoder keeps the flag from `init` in its field `assembly`, which exists only where
      decision 53's x86-64 loop is built: level 6 on x86-64 by LLVM. `advance` tests it once a
      call. Where it holds, `Matcher.advance_assembly` runs the rounds of decision 44 with the
      assembly; elsewhere `advance` runs them as main does.
    - The rounds with the assembly are their own comptime instance, and so is the `step_lazy` they
      call. So the Zig loop that other CPUs run compiles to main's code: an object of
      bench-deflate on x86-64 pairs each `advance_positions` instance of main's with an identical
      body.
    - Every other rule of decision 53 holds: the same octets, the Zig loop as the reference, the
      equality tests and the fuzz test, which call the assembly directly whatever the flag, and
      the mutations. A test of the encoder requires the same octets with the flag on and off.
    - A test requires detection to set the flag from leaf 0's vendor registers alone: true for
      "GenuineIntel", false for "AuthenticAMD" and any other.

    **The measurement that admits it.** Under decision 20, on runners that draw Intel CPUs (the
    `intel-pair` workflow of a perf branch, which never reaches main): dickens and mr faster past
    the larger of 2% and the row's spread in both jobs of two Intel pairs, and no row slower in
    both. On the AMD runners every row must run as main's does, since they run the Zig loop: no
    row slower past its spread in both jobs of a pair.

    **What it gave.** At 7992b26 against main (1c08360), each job running main first. The library
    code is the code that lands.
    - Intel, run [40359653754](https://github.com/c4milo/stdx/actions/runs/40359653754) of the
      `intel-pair` workflow, which ran the same code: two Xeon 8370C jobs at 1.046 and 1.046 of
      main's speed at level 6, 33 and 34 rows faster past their spread, none slower. dickens ran
      at 1.06 and mr at 1.05 in both. Over libdeflate, 0.933 and 0.931 became 0.975 and 0.982.
      Two Xeon 6973P-C jobs ran on VMs whose control spread from 0.82 to 1.16. There, levels 1
      and 9, which run main's code, read 0.92 to 1.00; no row read slower in both jobs.
    - Intel, the earlier forms with the same assembly (runs 40333267397 and 40344701178): 1.039
      on a Xeon 8573C, 1.045, 1.045 and 1.046 on three Xeon 8370C jobs, 1.051 on a Xeon 6973P-C.
    - AMD, runs [40356831116](https://github.com/c4milo/stdx/actions/runs/40356831116) and
      [40356838255](https://github.com/c4milo/stdx/actions/runs/40356838255), each run twice:
      two EPYC 7763 jobs, an EPYC 9V74 and an EPYC 9V45. Level 6 read 0.998 to 1.008 at the
      median. No row read slower in all four jobs. x-ray read slower in both jobs of the first
      pair, 0.927 and 0.989, and css-1kx1024 in both jobs of the second, 0.980 and 0.974.
    - Those rows move on identical code. An object of bench-deflate built for x86-64 pairs every
      `advance_positions` instance with main's body, and `Encoder`'s fields keep their offsets.
      The setup in the encoder's `init` stores the flag once a stream. On the N2, whose code is
      main's by the same proof, the second runs read the 1 KiB rows 0.89 to 0.97 at all three
      levels. Decision 20's placement amendment exempts them.
    - Output: every row's octets are main's, and differential-encode passes with main's hashes
      in its ReleaseSafe and Debug builds for x86-64 under Rosetta, which reports GenuineIntel.
    - The M1 runs code identical to main's by object, so it was not timed.

    **What it risks.** A vendor is not a microarchitecture: an Intel core that runs the loop
    slower would take it. The three Intel models drawn, Ice Lake, Emerald Rapids and Granite
    Rapids, all gained; older Intel cores were not measured.

    The alternatives refused:
    - Dropping the loop: Intel's level 6 stays at 0.93 of libdeflate on the runners.
    - Another form for Zen 3: six forms moved its median between 0.981 and 0.992, and no cause was
      found.
    - A flag per microarchitecture, from CPUID's family and model: a table to keep, for CPUs the
      runners never draw.
    - The flag in the matcher, tested in `advance_lazy`: the first form. It changed the compiled
      Zig loop, and the EPYC 7763 ran cp.html and osdb 1% to 2% slower.

55. **An assembly loop for the DEFLATE encoder's level 1, on libdeflate's parse.** Ruled by the
    owner on 2026-10-26: "Approve, aarch64 first", after the owner chose level 1's output as the
    next gap the same day. Drafted on 2026-10-21 as decision 51, whose number decision 51 now
    holds; the draft is kept in the records of the work. The owner paused the work on 2026-10-26:
    "Pause, record it".

    **The form it runs on.** Main's level 1 writes 1.059 of libdeflate's output at the geometric
    mean of the 39 rows. The parity form writes 0.9986, and no row larger. It takes libdeflate's
    level 1 parse, as a black-box study of its streams found it: 2^15 heads of two positions, the
    multiplier `0x1e35a7bd`, a reach of 32,767, and blocks that end at 8,192 pairs or 65,535 octets
    of input. On 2026-10-20 the owner ruled that a smaller output lands only once level 1 is no
    slower than libdeflate on each row. The parity form runs level 1 at 0.87 of libdeflate's speed
    on the N2 and at 0.86 to 0.90 on x86-64, at the median.

    **The rule.** It amends decision 16 for one loop, `advance_greedy`, which may run as
    hand-written assembly, aarch64 first, then x86-64, under decision 53's rules: the Zig loop as
    the reference and the fallback, the same symbols on every input, the bounds computed by the Zig
    caller and asserted at the call's entry and exit, and every number from `constants.zig`. A loop
    stays only if dickens and webster gain past the larger of 2% and their spread in both jobs of a
    pair against the parity form, and no row slows in both at any level.

    **What the loops gave.** Runs on the branch `perf-deflate-177` and on, each job running the
    parity form first. Every stream equals the parity form's on all 39 corpus files.
    - aarch64 (runs 40417841176 and 40417844204): level 1 at 1.086 and 1.085 of the parity form on
      the N2, 34 rows faster in both jobs, none slower, dickens 1.11 and webster 1.10. Over
      libdeflate, 0.874 became 0.965 at the median. Callgrind: dickens 40.75 instructions an octet
      became 36.15, against libdeflate's 36.61. So the loop stays under the rule.
    - Two further aarch64 forms each moved level 1 by 2% at most and slowed other rows in both
      jobs: the next position's head loaded before a literal's branch (runs 40424597586 and
      40424600187), and the match end's octets and head loaded at the pair (runs 40431279300 and
      40431281902).
    - x86-64 (runs 40439097352, 40439100187 and Intel run 40439232116): 1.030 and 1.018 on two
      EPYCs, 1.007 to 1.041 on four Xeons. dickens gained 1.8% in one EPYC job, webster did not
      gain in both, and x-ray ran slower in both EPYC jobs, 0.984 and 0.959. So the loop does not
      stay. Callgrind: dickens 47.24 became 44.42, against libdeflate's 37.49; the block writer
      takes 14.5 of them on x86-64 and 10.4 on aarch64.

    **Why it waits.** With the aarch64 loop, level 1 runs at 0.94 to 0.96 of libdeflate on the N2,
    with 25 to 30 rows below it: grammar.lsp 0.81, nci 0.83, json-1m and kennedy.xls 0.86. x86-64
    stays at 0.87 to 0.92, with its worst rows near 0.70. The parity form meets the bar on no
    runner, so neither it nor the loop lands. Main's level 1 stays.

    **What the parity form needs to land, besides the bar.** It moved state and limits, each a
    ruling of its own: level 1's state from 163 KiB to 400 KiB and levels 6 and 9's to 430 KiB, as
    `Block` holds 49,152 symbols at every level; 15 hash bits and two positions a head at level 1;
    every covered position inserted; and decision 44's checks at level 1. Its first form gave
    levels 6 and 9 the 49,152-symbol cap too, which changed their octets; a cap kept per block
    restores them.

56. **Each codec offers its decoder as a `std.Io.Reader` and its encoder as a `std.Io.Writer`.**
    Ruled by the owner on 2026-10-26, for
    [issue 21](https://github.com/c4milo/stdx/issues/21). It amends decision 2, which refused the two
    interfaces, and invariant 2.

    A server that reads a body through a `std.Io.Reader` and writes one through a `std.Io.Writer`
    asked for adapters, and the owner ruled that they belong in stdx. The streaming call of decision
    11 stays the codecs' API. An adapter is a second door to the same call:
    - `codec.IoReader` puts a decoder behind `std.Io.Reader`. `deflate`, `zlib`, `gzip`, `zstd`
      and `brotli` each export an `IoReader`. `zstd` and `brotli` also export `HttpIoReader`, with
      the window of decision 12.
    - `codec.IoWriter` puts an encoder behind `std.Io.Writer`. `deflate`, `zlib` and `gzip` each
      export an `IoWriter`. The `zstd` and `brotli` encoders get one when design §8 steps 13 and 14
      write them.
    - The caller places each adapter, with the decoder or the encoder inside it. The adapter's own
      buffer is a slice the caller gives to `init`, and may be empty.

    How an adapter behaves where its source or its destination fails:
    - A source that fails with `error.ReadFailed` fails the read the same way, and the decoder keeps
      its state. The next read goes on after the source holds more octets.
    - A read fails with `error.EndOfStream` only after the source did and the decoder reported
      `done`. A source that ends inside a stream stops the reader with `error.Truncated`.
    - A refusal fails the read with `error.ReadFailed`, and the reader's `failure` field names it.
      `Truncated`, `TrailingOctets` and every decoder error are such refusals.
    - After `done`, the `gzip` and `zstd` readers decode the next member or frame (RFC 1952 §2.2,
      RFC 8878 §3.1). The `deflate`, `zlib` and `brotli` readers refuse more octets as
      `error.TrailingOctets`, because their coded octets hold one stream.
    - A destination that fails with `error.WriteFailed` fails the write, the flush or `finish` the
      same way, and the encoder keeps its state. The caller calls again when the destination has
      room.
    - `flush` passes `Flush.flush` to the encoder, and `finish` passes `Flush.finish`. Each then
      flushes the destination.

    What it costs. The adapter adds one vtable call for each call of the decoder or the encoder.
    The decoder writes into the caller's writer's buffer, and the encoder into the destination's
    buffer, so neither adds a copy. A small buffer adds calls: each call of the interface makes at
    most one call of the codec, so its work stays bounded by the octets it takes and writes.

    What the rules allow. `tools/lint/io.zig` allows three chains under `std.Io`, each only whole:
    `std.Io.Reader`, `std.Io.Writer` and `std.Io.Limit`. They move octets between buffers through
    vtables the caller supplies, and reach no host of their own. `std.Io.File`, `std.Io.net` and
    every chain past the three names stay refused. `tools/lint/rfc_citation.zig` reads
    `ReadFailed`, `EndOfStream` and `WriteFailed` as operational errors, as it reads `Truncated`
    and `NoSpaceLeft`.

    The alternatives refused:
    - A module of its own for the adapters, which imports every codec, with the lint exception
      limited to its directory. The owner chose the adapters in each codec's module.
    - Adapters in the consumer: each consumer writes the same code again, and gets the failure
      cases wrong in its own way.
    - Keeping decision 2 as it stood, which leaves every consumer to write the loop of design §4.

57. **The Zstandard encoder's frames, blocks and tables.** The owner ruled on 2026-10-27 that the
    encoder of design §8 step 13 lands with its speed below libzstd's, recorded in the step's
    entry, and that its speed work follows. The choices below are the step's own, and the owner
    may review them.

    **The frame.**
    - A frame whose first block is its last is single-segment and states Frame_Content_Size (RFC
      8878 §3.1.1.1.1.2). Its Window_Size is then its content's size, so a decoder of a small body
      needs no larger window than the body.
    - Any other frame states its window in Window_Descriptor: 2^19 octets at level 1 and 2^21 at
      level 3 (decision 12). It leaves Frame_Content_Size out, as a streaming encoder does not know
      it.
    - Content_Checksum is the caller's choice, `EncoderOptions.checksum`, and off by default, as
      libzstd's library leaves it off.
    - Every offset is smaller than Window_Size, as RFC 8878 §3.1.1.4 asks, although stdx's decoder
      accepts one equal to it (decision 22).

    **The blocks.** The encoder ends a block of 128 KiB only once input past it arrives. A flush
    ends a block at the input's end, and a finish ends the last block. So the place a block ends
    depends on the input and its flush points alone, never on the way the caller split its calls
    (invariant 5). A block of one octet repeated goes out as an RLE_Block. A block whose sections
    do not fit one octet less than its own length goes out as a Raw_Block. A block that does not go
    out compressed puts back the Repeated_Offsets and the sequence tables its parse moved, as RFC
    8878 §3.1.1.5 and §3.1.1.3.2.1 read them only from compressed blocks.

    **The tables.** `init` clears the match finder's tables: 256 KiB at level 1 and 768 KiB at
    level 3. A table position of 0 names no candidate, so a frame's first octet never starts a
    match. The clear keeps every candidate a function of the input alone (invariant 4). For a
    small body, it costs more than the body's encoding.

    **The entropy stages.**
    - A literals section is raw, RLE or Huffman-coded, whichever is smallest. A Huffman-coded one
      takes one stream below 256 literals and four from 256 on. The code is Huffman's tree, its
      leaves brought up to 11 bits and its Kraft sum made whole again. Its weights go out
      FSE-compressed or directly, whichever is shorter.
    - Each sequence code takes RLE_Mode when one code occurs. Otherwise it takes the cheapest of
      the default table, the last compressed block's table, and a table of its own counts with
      its description.
    - An FSE table gives every symbol that occurs a probability of 1 at least. It uses no "less
      than 1" probability (RFC 8878 §4.1.1).

    The alternatives refused:
    - Frame_Content_Size in every frame: a streaming encoder learns the size only at the end.
    - A table that the encoder clears only as far as a frame reaches: a table's old positions
      would come from an earlier frame or from memory the caller never wrote, and the output would
      depend on them.
    - Content_Checksum on by default: 4 octets more in every frame, which a body under TLS does
      not need.

    Left for the speed and ratio work, not refused: Treeless_Literals_Block, "less than 1"
    probabilities, a table sized to a small body, and a clear that costs less than the whole
    table.

58. **Level 9 chooses its symbols by their price in bits.** Proposed on 2026-10-26, after the owner
    chose level 9's output as the next gap the same day. Ruled the same day: "Approve, model first",
    then "Two rounds, search twice". Stopped on 2026-10-27 by the owner: "Stop, record it". Main's
    level 9 stays. The owner's bar: no level may write more or run slower than libdeflate, on any
    row (decision 48's entry).

    **Where level 9 stands, on main (b78cfbc).** It writes 1.008 of libdeflate's level 9 output at
    the geometric mean of the 39 rows, 32 rows larger: kennedy.xls 1.104, css-1m 1.028, sum 1.021,
    x-ray 1.015, the text rows 1.007 to 1.013. It runs at 1.44 to 1.96 times libdeflate's speed.

    **What libdeflate's level 9 does, read from its streams alone** (decision 9). stdx's level 9
    barely improves on its level 6: dickens writes 2.650 times smaller at both, and x-ray writes
    the same octets at both. Against stdx's level 9, libdeflate's takes more literals and fewer
    matches (dickens 1.036 million literals against 0.835 million), nearer distances at an equal
    length (kennedy.xls 53,024 matches 5 to 16 octets back against 28,555), matches of 3 octets,
    and far fewer blocks (5 against 53 on kennedy.xls). These are the marks of a parse priced in
    bits. Decision 72 corrects that reading: libdeflate's source shows its level 9 tries a second
    position after a match, and no price in bits.

    **The model** (`pricedmodel.zig` in the records: real codes limited to 15 bits, real headers,
    the cheapest of dynamic, fixed and stored blocks). A parse of least price over runs of 8,192
    positions, priced by the block's codes so far, writes 0.9826 of libdeflate's output, 6 rows
    larger. Prices from the fixed code at a stream's start trap DNA: E.coli takes 55,394 literals
    and 585,000 short matches against libdeflate's 1.89 million literals. Prices of the first run's
    literals from its own octets, and a second round priced by the first, give 0.9738 of
    libdeflate and 0.9664 of main, with html-1k one octet over.

    **The prototype** (branch `perf-deflate-181`, c94c00d and e9bf5eb). Level 9 parses each run
    twice. Between the rounds it restores the heads, the chain links whose slots the run took, and
    its 3-octet table, so the second search reads what the first read.
    - Size: 0.9749 of libdeflate's level 9 output and 0.9675 of main's, two rows larger than
      libdeflate (E.coli 1.0062, json-1k 1.0048). Levels 1 and 6 keep main's octets.
    - Speed: 0.063 of main's level 9 speed on the N2 and the EPYC 7763, nci and xml at 0.02 (runs
      40482273758 and 40482277265). After three cuts (16 links, a match of 32 taken whole, one
      relax a length code), callgrind counts 1,063 instructions an octet on dickens against
      main's 151, 514 on nci against 73, and 653 on xml against 70. About 260 on dickens would
      run at libdeflate's speed. The cost spreads over the relaxes, the walk and each position's
      upkeep, twice.

    **Why it stops.** One round halves the cost, still about twice the budget, and leaves four rows
    above libdeflate. A cache of the first round's matches costs about 256 KiB of state. Neither
    reaches the bar on speed without a search far cheaper than level 9's walk.

    What a later try needs: the model and the prototype hold the size; the open part is a search
    of all lengths at every position at the cost of main's level 9 lazy search.

59. **Level 6's costly blocks run their lazy loop in assembly too.** Proposed on 2026-10-27, after
    the owner chose level 6's rows on the N2 and AMD as the next gap and "Draft the dear loop
    entry" the same day, and ruled the same day: "Approve, aarch64 first". It amends decision 53, which named the costly blocks of decision 50 as
    outside its loop. The owner's bar: no level may write more or run slower than libdeflate, on
    any row (decision 48's entry).

    **Where level 6 stands.** On the N2 at main 5a7ebcc's code, level 6 runs below libdeflate on 4
    rows: x-ray 0.865, ooffice 0.919, mr 0.961 and mozilla 0.998 (runs 40356831116 and
    40356838255, second attempts). x-ray and ooffice spend most of their positions in costly blocks.

    **Where the instructions go.** Callgrind on aarch64, level 6, the first 2 MiB, instructions an
    octet, at origin/main 5aa7845:

    | Row | stdx | libdeflate | The costly loop | The writer |
    |---|---|---|---|---|
    | x-ray | 107.0 | 81.2 | about 81 | 16.8 |
    | ooffice | 99.5 | 80.2 | about 78 | 11.9 |
    | mr | 90.6 | 87.3 | under 4 | 8.0 |

    mr runs decision 53's loop, at 72.6, and stands at libdeflate's count. Its gap is the
    mispredicts of decision 58's study, not this loop. The costly loop holds x-ray's and ooffice's.

    **What decision 53's loop gave the plain blocks.** 11% to 17% fewer instructions an octet, and
    level 6 at 1.064 to 1.068 of main's speed on the N2.

    **The rule.**
    - Decision 53's rule, its checks and its measurement hold, for one more loop: `advance_lazy` in
      `encoder_match_costly.zig`, with `find`, `decide`, `take_waiting`, the 3-octet table's insert,
      probe and tally, and the tail walk inline. aarch64 first. The Zig loop stays the reference.
    - The loop does what the Zig loop does, in the same order of effect: each position joins its
      chain and the table; it searches where the chain's nearest candidate or the table's holds its
      4 octets, after a match of 4 or more shorter than `lazy_len`, and not after one of `lazy_len`;
      after a literal with no match it takes the table's 3-octet match; the lazy step keeps decision
      36's score; a taken match's covered positions join both; a 3-octet match is counted for the
      table's verdict.
    - It reuses decision 53's text for the walk, the compare and the symbol's stores, and adds the
      table's insert and probe, the score, and the tally. The template takes every limit from
      `constants.zig`, comptime asserts pin each, and each loop stops at a named bound.
    - `advance_lazy` in `encoder_match_costly.zig` calls it where decision 53's guard holds: level 6,
      an aarch64 target built by LLVM. x86-64 waits for its own ruling, under decision 54's
      vendor rule.

    **The checks.** As decision 53's: an equality test of both loops on copies of one matcher, one
    block and one table, over seeded windows and stopped streams, each exit and branch reached, the
    table's every state; a fuzz test; differential-encode's hashes in ReleaseSafe and Debug; the
    mutations of each compare; `test-self-hosted` and `test-avx512`.

    **The measurement that admits it.** Under decision 20, pairs against main on the N2: x-ray and
    ooffice faster past the larger of 2% and their spread in both jobs, and no row at any level
    slower past the larger of its spread and 1% in both jobs, unless decision 20's placement
    amendments exempt it. The M1 times it row by row before the owner rules on landing.

    **What the aarch64 loop gave.** At 5bf1eae against main (5aa7845), runs
    [40502111438](https://github.com/c4milo/stdx/actions/runs/40502111438) and
    [40502114668](https://github.com/c4milo/stdx/actions/runs/40502114668), each job on one VM:
    - Neoverse N2, both jobs: x-ray 1.122 and 1.133 of main's speed at level 6, ooffice 1.074
      and 1.077, 15 rows faster in both jobs and none slower at any level. Over libdeflate, level
      6 leaves 3 rows below it where 4 were: mr 0.969, x-ray 0.976 and ooffice 0.992.
    - The x86-64 jobs, two on an EPYC 9V74, run the Zig loop: no row moved in both.
    - Callgrind, instructions an octet: x-ray 107.0 became 97.05, ooffice 99.5 became 90.52.
    - Output: every row's octets are main's; differential-encode passes with main's hashes.
    - The M1, 5 runs a row at a load near 6, beside a copy of main against main whose rows read
      0.976 to 1.028: 1.005 at the median, x-ray 1.101 and ooffice 1.075 at 0.91 and 0.90 of
      main's instructions. One row read slower past 1%, cp.html at 0.976 at equal instructions,
      within the copy's spread.
    So the loop stays under the rule above.

    **What it risks.** As decision 53's: a wrong bound reads or writes outside the encoder's state
    with no panic. The equality test, the fuzz test, differential-encode and the mutations stand
    against it.

60. **The Zstandard encoder begins a frame with `start`, its tables tagged by frame.** Ruled by
    the owner on 2026-10-27, who chose it as the first of the encoder's speed work (decision 57).
    Drafted as decisions 58 and 59, whose numbers decisions 58 and 59 now hold.

    `init` clears the match finder's tables, 256 KiB at level 1 and 768 KiB at level 3, which
    costs more than a small body's encoding. `start` begins the next frame of an encoder `init`
    started, and clears nothing:
    - A table entry holds a window position in its low window_log + 1 bits, as the window and a
      block hold fewer octets than twice the window. The bits above it, 9 at the largest window,
      hold the tag of the frame that stored it.
    - `init` clears the tables and sets the tag to 1. `start` adds 1 to the tag, and clears the
      tables again when the tag passes its bits: once in 512 frames at the largest window.
    - An entry is the frame's base, its tag shifted above every position, plus the position. Tags
      only grow between clears, so an earlier frame's entries lie below the base. One range check
      then finds a candidate: an entry from base + max(low, 1) to below base + position. `find`
      computes both ends once a position, and the entry it stores is the second end.
    - An entry of an earlier frame names no candidate, as a cleared one does. So a frame begun
      with `start` writes the octets of one begun with `init` (invariants 4 and 5).
      `differential-zstd-encode` encodes every file again from the same state with `start`, and
      requires the same octets.
    - A slide moves this frame's positions down, and empties the ones that slid out and every
      earlier frame's, eight entries a step with a vector select. Its subtraction wraps: a checked
      one kept a branch on every entry, which mispredicts on tables that mix both kinds of entry.
      That form ran nci 0.59 to 0.78 of main's speed at level 3.

    Paired against main on the runners (run
    [40535059200](https://github.com/c4milo/stdx/actions/runs/40535059200), reports
    `bench/results/2026-10-27-zstd-encoder-start-*.md`), stdx's encoder over main's:

    | CPU | Level | Median | 1 KiB bodies | Slowest row |
    |---|---|---|---|---|
    | Neoverse N2 | 1 | 1.01 | 1.65 to 1.88 | 0.979, ptt5 |
    | Neoverse N2 | 3 | 1.03 | 2.97 to 3.71 | 0.961, shuffled dickens-1m |
    | EPYC 9V74 | 1 | 0.99 | 1.54 to 1.77 | 0.967, sao |
    | EPYC 9V74 | 3 | 1.01 | 2.62 to 3.28 | 0.974, html-1m |

    About 15 rows per CPU read 0.96 to 0.99, past their spreads. The owner ruled on 2026-10-27
    that it lands with them.

    `start` is a programmer's promise that `init` ran on this state before; on memory `init` never
    cleared, an entry's tag could be anything. The benchmark keeps each encoder across frames, as
    a server keeps one per connection or thread: stdx's state with `start`, and libzstd's context.

    The alternatives refused:
    - Clearing only the part of each table a frame used: a frame of a few octets still touches
      entries across the whole table, by its hash.
    - Tables sized to the first block's length: the hash's width would depend on how the input
      arrived, and a stream would need one table size for its whole frame.

61. **The `json` module maps a Zig value to a text and a text to a Zig value.** Ruled by the owner
    on 2026-11-05, on https://github.com/c4milo/stdx/issues/22. A server encodes a response body
    from a value and decodes a request body into a type its route names. Each such caller needs
    the same mapping, with the rules stdx already keeps. It amends entry 27, whose API held tokens
    alone.
    - The layer lies in `json` and imports nothing new, so the module graph does not change. It
      drives the token `Encoder` and `Decoder`, so every check of entry 27 applies to its texts.
    - The types are comptime-known: a struct, an optional, a bool, an unsigned or a signed integer
      of at most 64 bits, `Decimal` for a fraction, an enum, `[]const u8` for a string, and an
      array `[N]T` or a slice of these. An enum goes out as its tag's name. A float, a pointer
      other than a slice, a union and a recursive type are compile errors, as entry 27 keeps
      floating point out.

    **Streaming, as the owner chose.** `ValueEncoder(T)` and `ValueDecoder(T)` are structs the
    caller places, each started by `init(framing, features)`.
    - `encode(value, output)` writes as much of the text as fits and returns `codec.Progress`.
      After `needs_space`, the next call passes the same value at the same address with more room.
    - `decode(input, storage, piece, result)` fills `result` from as much of the text as the input
      holds. A string's octets go into `storage`, and the field holds a slice of it. The caller
      passes the same storage and result to each call. A number's text waits at the storage's end
      until the number ends.
    - Each keeps a cursor: one frame a level, as many levels as the type's depth, which the type
      fixes at comptime. No loop runs past the type's depth or the text's tokens.
    - `encode_value` and `decode_value` are the whole-buffer helpers, built on the two calls. They
      fail with `error.NoSpaceLeft` and `error.Truncated`.

    **Decoding refuses, as the owner chose.** Each refusal is an error of its own, so a caller can
    tell which rule a text broke:
    - a member whose name no field has, as `error.UnknownField`;
    - a member whose field an earlier member filled, as `error.DuplicateField`;
    - an object that ends without a field that has no default and is not optional, as
      `error.MissingField`. A missing optional field becomes null;
    - a token the type does not take there, as `error.TypeMismatch`;
    - an integer outside its type's range, or a number with an exponent or more fraction digits
      than `Decimal` holds, as `error.NumberOutOfRange`;
    - an array with more or fewer values than `[N]T` holds, as `error.ArrayLength`;
    - a string that names no tag of an enum, as `error.UnknownEnumName`.

    A text deeper than the type is a type mismatch, so the type's depth bounds the cursor.

    **Containers, as the owner chose.** Decoding takes `[]const u8` as a slice of the storage and
    `[N]T` filled whole. A slice of any other type is a compile error there: its elements would
    need storage the caller sizes. Encoding takes slices of every type above.

    The alternatives refused:
    - Whole-buffer calls alone: a response larger than its buffer would need a larger buffer.
    - Skipping a member the type does not name: a server would accept a text it does not read.
    - Decoding through `std.json`: it takes an allocator, which entry 2 refuses.

    **Amended on 2026-12-20 by entry 98.** `ValueEncoder(T).init(options, features)` and
    `encode_value` take a `ValueEncoderOptions`: the framing, the whitespace, and whether a
    member with a null optional is written. `ValueDecoder(T).init(framing, features)` stays.

62. **The brotli encoder: levels 1 and 5, against Google's qualities 1 and 5.** Ruled by the owner
    on 2026-11-05, starting design §8 step 14 (https://github.com/c4milo/stdx/issues/8), who asked
    that it be faster than the alternatives. It amends entry 12's brotli rows, which this step was
    to settle.

    **The bar.** Level 1 rivals Google's quality 1, and level 5 its quality 5. On every corpus row,
    on each runner of entry 20, a level must be at least as fast as its rival and write no more
    octets. Both levels land together.

    **The targets,** measured before any code (run
    [42043602442](https://github.com/c4milo/stdx/actions/runs/42043602442), `bench-brotli`'s
    encoding section). Google's speed in MB/s of input, and its ratio:

    | Setting | N2, median | EPYC 7763, median | Ratio, median | 1 KiB bodies, N2 |
    |---|---|---|---|---|
    | Quality 1, WBITS 18 | 256 | 245 | 2.988 | 97 to 137 |
    | Quality 1, WBITS 22 | 228 | 227 | 3.052 | 97 to 137 |
    | Quality 5, WBITS 22 | 48 | 45 | 3.702 | 28 to 42 |

    **The windows and the memory,** entry 12's rows: WBITS 18 at level 1, about 0.6 MiB, and WBITS
    22 at level 5, about 8 MiB. A smaller comptime window serves a caller with small messages, as
    the Zstandard encoder's does.

    **The match finder:** the Zstandard encoder's hash tables (entries 57 and 60), copied into
    `codec` for brotli. The owner first chose to move them there for both encoders; `codec` is
    already an import of both, so the module graph does not change. The move ran fewer instructions
    on every row, but its pairs against main did not show it free:
    - Four N2 rows ran about 1% slower in two runs (42063435348, 42070030703). Starting the hot
      functions on 64-octet lines, as entry 44 does for DEFLATE, evened them (42084102835).
    - Then an EPYC 7763 ran ten level-1 rows 3% to 9% slower (42088708457), at a median of 1.010.

    The owner ruled on 2026-11-05 that the Zstandard encoder keeps its own finder, unchanged, and
    that `codec`'s copy serves brotli alone. The owner ruled the same for DEFLATE's prefix code builder:
    brotli's codes are canonical codes of at most 15 bits, as DEFLATE's are, so the builder moves
    into `codec` too, and a DEFLATE pair proves that move.

    **Level 1,** as the owner chose: each meta-block holds one literal prefix code, one
    insert-and-copy code and one distance code (RFC 7932 §9.2), with no context modeling and no
    block switches. Its distances try the last distance first, as RFC 7932 §4 codes it.

    **Level 5:** hash chains with a lazy step, block switches, and literal context modeling (RFC
    7932 §7), a context map that joins the contexts whose literals code alike. Its forms are measured
    against quality 5 one at a time, and a form stays only where the pair shows it.

    **The API,** as the other encoders': `brotli.Encoder(.{ .level = 1 })` with `init`, `start`,
    `encode`, `encode_all` and `encoded_len_max`, and `brotli.IoWriter`, which
    https://github.com/c4milo/stdx/issues/21 asks for.

    **The checks,** as step 9's: every stream decodes to its input through Google's decoder and
    stdx's; the same octets under every split and flush, and recorded hashes (invariant 5);
    `encoded_len_max` holds; speed and ratio against Google on every row; mutations.

    The alternatives refused:
    - Level 1 at WBITS 22: quality 1 gains 2% of ratio there for 11% of its speed, on the N2.
    - A second copy of the match finder in `brotli`: two copies to tune and test.
    - Two literal trees at level 1: context modeling belongs to level 5's budget.

64. **The public API follows TigerStyle first, then the idioms of Zig's standard library.** Ruled
    by the owner on 2026-11-07, on an audit of every Zig project's public API. A Zig programmer
    must not find stdx's API strange. Each change below is one the audit found, and the owner
    approved each:
    - The `deflate`, `zlib` and `gzip` decoders take their calls as methods, as `zstd`, `brotli`
      and every encoder do. `codec.IoReader` takes the decoder's type, its error set and an
      `AfterDone`, so `codec.DecoderCalls` goes.
    - `json.TextWriter.Error` and `json.TextReader.Error` name the sets their calls return, and
      `zlib` and `gzip` export `EncoderOptions`, which their encoders take.
    - `json.ValueEncodeError` goes, since `json.EncodeError` is the same set. `json.Item` moves to
      `json.TextReader.Item`, beside `json.Encoder.Item`.
    - The `json` encoder's and decoder's internal calls, and `platform`'s `answer` and `both`,
      become free functions in files the roots do not export. The encoder's `close` becomes
      `close_token`, since it holds the octets that end a token and ends nothing.
    - `codec.Reader.read_octet` and `read_int` become `take_octet` and `take_int`, beside `take`,
      as `std.Io.Reader` names its calls.
    - `deflate.Options` becomes `deflate.DecodePaths`, since `zstd.DecoderOptions` sets a window.

    **Test helpers, as the owner chose.** `codec.testing` holds `split` and `io_parts`, and
    `deflate.testing` holds `Stream`, `Lookups` and `decode_counting`, as `std.testing` holds what
    std's tests use. stdx's own tests, tools and benchmarks reach them, and no part of the API
    does.

    The alternatives refused:
    - A test module of its own, made with `b.createModule`. It cannot reach deflate's private
      calls, so `decode_counting` cannot move into it, and it adds an edge to design §3.
    - A namespace that a build option exports only in this build's private graphs. It adds a
      build-options import to each module, an edge to design §3.

65. **stdx numbers its releases by SemVer 2.0.0, and 0.1.0 is the first.** Ruled by the owner on
    2026-11-08, as drafted. The owner ruled on 2026-11-07 and 2026-11-08 when 0.1.0 comes: when main
    holds the brotli encoder of design §8 step 14 and the encoder adapters of [issue
    21](https://github.com/c4milo/stdx/issues/21). Step 15 does not hold the release back. Until
    0.1.0, a dependent pins stdx by hash alone. This entry states what a number promises. The owner
    ruled on 2026-11-15 that 0.1.0 goes on, as main then held both.
    - **The number.** A release is `MAJOR.MINOR.PATCH`, as SemVer 2.0.0 defines it.
      `build.zig.zon`'s `.version` holds it, and the tag names a commit of main whose `.version`
      holds it. For 0.1.0 that is the README's update after the number, as the owner ruled on
      2026-11-15.
    - **Before 1.0.0.** SemVer's item 4 lets a 0.y.z release change anything. stdx narrows that
      rule, so a dependent can read the number:
      - MINOR goes up when a dependent can see the change. A public name is added, removed or
        renamed, or a call's parameters or error set change. A state size constant grows, or the
        minimum Zig version changes. Or an encoder's output differs by one octet or more.
      - PATCH goes up for every other change: a fix that keeps every public name and every
        encoder's output, a faster path, a test or a document.
    - **Encoder output counts.** Decision 5 says a cache or a content hash over encoded output stays
      valid across releases of the same version. A PATCH release keeps that promise, so it changes
      no octet of any encoder's output. `tools/differential/encode_hashes.zig`,
      `zstd_encode_hashes.zig` and `brotli_encode_hashes.zig` prove it: a release whose hashes
      changed is a MINOR release.
    - **The public API.** It is each module root's exported names, with their parameters, error
      sets and size constants. The `testing` namespaces of decision 64 are not part of it, and any
      release may change them.
    - **The tag.** An annotated tag `vMAJOR.MINOR.PATCH` on a commit of main, with the subject
      "stdx MAJOR.MINOR.PATCH: " and what the release adds. It goes on after `tools/ci.sh` passes on
      that commit on the Linux runners of decision 26 and on the owner's Mac. A GitHub release lists the changes since
      the previous tag, the MINOR ones first, with a table of the old and new names where names
      moved.
    - **1.0.0.** The owner rules when the API is stable. This entry does not set a date.

    - Amended by the owner on 2026-11-26 (entry 85): the commit that numbers a release adds
      `docs/releases/<tag>.md`, the release's notes. The bench workflow opens the tag's GitHub
      release with those notes as soon as the tag is pushed, and later adds a section that counts
      the rows of each chart that changed since the previous release.
    - Amended by the owner on 2026-12-08: the macOS run of `tools/ci.sh` for 0.9.0 went on the
      owner's laptop, an M1 Pro with macOS 26.6.2. In CI run 48097931038, no hosted macOS runner
      took the job for hours, and GitHub cancelled it once for lack of capacity. The owner asked:
      "Can you just use my laptop for that macOS run?" There, 36 checks passed at 341436e, the Lean
      proofs, the matcher model and differential regex included. The check of instructions
      skipped, as on each macOS host. The tag then went on, and its message states the laptop run.
      The hosted macOS job passed later, at 20:51 UTC. The owner's request named the run of 0.9.0
      alone. A dependent cannot tell from a hash whether a move breaks its
      code or changes its stored output.
    - 1.0.0 first. Decision 64 changed the API on 2026-11-07, and the encoders still change their
      output as their levels improve. A 1.0.0 would promise what stdx cannot keep yet.
    - A number from the date, as 2026.11.0. It says when, not what changed, so a dependent cannot
      see a change that breaks its code.
    - SemVer's item 4 as it stands. It lets a PATCH release change an encoder's output, which
      breaks a dependent's cache with no sign in the number.

67. **The baselines' source may be read for its methods; none of it is copied.** Ruled by the owner
    on 2026-11-08, who asked to read Google's brotli encoder to see why quality 5 was faster than
    level 5, and widened the change to every baseline. It amends CLAUDE.md's non-negotiable 5 and
    the method's step 2, which pepegrillo's `docs/performance.md` holds.

    **Why.** Level 5 ran at 0.75 of quality 5's speed on the N2 and 0.65 on the EPYC 7763 after
    decision 66's five parts. Profiles by function name had shown where quality 5's time went, but
    not the choices behind it. Its source showed six methods level 5 lacked; the first one taken,
    the dictionary searched only where the window has no match, cut level 5's instructions on
    alice29.txt by 11%.

    **The rule.** The source of zlib, zlib-ng, libdeflate, Wuffs, libzstd, Google's brotli,
    simdjson, yyjson and simdutf may be read. No code, table, constant or comment of theirs goes into
    stdx. A method learned from one is written again from the RFC and stdx's own measures, and its
    design entry names the baseline it came from. The RFCs stay the specification: a baseline's
    behavior is never a reason for stdx's where an RFC says otherwise.

    The alternatives refused:
    - Read Google's brotli encoder alone: the owner chose every baseline.
    - Keep the clean-room rule, and study the baselines by their binaries and streams alone: that is
      what stopped at 0.75.

68. **A `base64` module: RFC 4648's base 64, an encoder and a decoder.** Ruled by the owner on
    2026-11-09. A dependent's profile showed `std.base64`, a scalar loop of one octet a step, at 8%
    of its JSON encode and 8% of its decode, where every octet string goes out as base 64. The
    owner ruled that a fast codec belongs in stdx.
    - **Where.** A module of its own, `base64`, exported by name, which imports `codec` alone
      (design §3). No other module imports it.
    - **The encoder.** Base 64 of RFC 4648 §4, or its URL and filename safe alphabet of §5, with the
      pad characters or without them (§3.2). It streams, holding the one or two octets of a group
      not yet whole. A `flush` writes the whole groups only, as a shorter group ends a text (§4).
    - **The decoder.** It takes either alphabet in one pass and says which one a text used.
      `DecoderOptions` can narrow it to one alphabet, and require or refuse the pad characters.
      `Decoder.decoded_len` gives the octets of a text from its length and its pad characters, so a
      caller sizes its room first.
    - **What it refuses, as the owner chose.** A text that mixes the two alphabets. Any octet in
      neither, whitespace included, as §3.3 requires when the referring specification says
      nothing. And a final quantum whose unused bits are not zero, which §3.5 lets a decoder
      refuse, so each octet string has one text that decodes to it, as `std.base64` holds. Each
      cause has its own error value.

    The alternatives refused:
    - The codec inside `codec`, beside the reader and the writer: `codec` holds the contract every
      codec shares, not a format.
    - A base 64 token in `json` alone: other formats carry base 64 too. A token can come later, as
      an edge from `json` to `base64`, with a ruling of its own.
    - Whitespace skipped, as MIME's base 64 does: §3.3 lets only the referring specification ask
      for it.
    - Pad bits that are not zero taken by default: two texts would decode to the same octets. The
      amendment below lets a caller ask for them.

    **The bar, as the owner set it.** The dependent competes with Rust's connect-rust and with Go's
    protobuf, so `bench-base64` times Rust's `base64` crate, which connect-rust's Buffa uses, and
    Go's encoding/base64, which Go's protojson uses. The crate was 0.22.1, Buffa's pin, for the
    numbers below, and is 0.23.1 since 2026-11-10, when the owner asked for each baseline's latest
    release; in one job (run [42766051209](https://github.com/c4milo/stdx/actions/runs/42766051209))
    0.23.1 ran at 0.990 to 1.056 of 0.22.1, so the numbers below stand. stdx must beat the faster of the two at each size. Zig's std.base64 stays a column for
    reference.

    **Measured, 2026-11-09.** `bench-base64` at f517567, three jobs on each runner (runs
    [42635445234](https://github.com/c4milo/stdx/actions/runs/42635445234),
    [42635449399](https://github.com/c4milo/stdx/actions/runs/42635449399) and
    [42635453153](https://github.com/c4milo/stdx/actions/runs/42635453153)), stdx over Rust's crate,
    the faster of the two baselines in every row:

    | CPU | Encode, 1 KiB to 1 MiB | Decode, 1 KiB to 1 MiB | Encode, 60 octets | Decode, 60 octets |
    |---|---|---|---|---|
    | Neoverse N2 | 1.12 to 1.19 | 1.45 to 1.69 | 0.79 to 0.80 | 0.80 to 0.81 |
    | Xeon Platinum 8370C | 2.23 to 2.85 | 2.84 to 4.29 | 0.94 | 0.80 |
    | Xeon Platinum 8573C | 1.93 to 2.21 | 2.90 to 3.92 | 1.04 | 0.94 |
    | EPYC 9V74 | 3.32 to 4.23 | 3.27 to 5.20 | 1.26 | 0.84 |

    The 60-octet rows lose on most CPUs: a call's fixed cost, about 1,244 instructions for one
    encode and one decode on aarch64, weighs most there. The owner landed the module with them
    open, in [issue 24](https://github.com/c4milo/stdx/issues/24).

    **Amended on 2026-11-14: pad bits that are not zero, taken where a caller asks.** The
    dependent asked for it. protobuf's conformance suite, at v37.0-rc1, requires the JSON text
    "-_" to decode to the octet 0xfb, in its case BytesFieldBase64Url. protobuf's own parsers read
    such a final quantum and drop its set bits. The owner ruled an opt-in option, and the default
    stays as above.
    - `DecoderOptions.pad_bits` is `.refuse` by default. With `.drop`, a final quantum of two or
      three letters decodes with its unused bits cleared, as RFC 4648 §3.5 lets a decoder do.
      Every other refusal stays.
    - The test is on the path that ends a text, in `form_tail`, so no loop over whole quanta reads
      the option.
    - The checks: base64_test.zig requires `.drop` to agree with the default on every final
      quantum of two or three letters, in both alphabets, and the fuzzer requires it on each input.
      Where the default takes a text, both give the same octets. Where it refuses one for another
      cause, both give the same error. Where it refuses the pad bits, `.drop`'s octets encode back
      to the text in every letter but the final quantum's last. The commit lists the mutations.
    - The option's cost. A dependent measured `.drop` at 18 instructions more a field on x86-64,
      on canonical texts, and kept its own fallback. A decode of 128 octets took 1,165
      instructions with `.drop` and 1,154 with the default on aarch64, and 1,623 and 1,620 on
      x86-64-v2 (callgrind, ReleaseSafe). `Decoder.init` was a call, so it read the caller's
      options from memory. As an `inline fn` it takes options known at compile time as
      constants. `.drop` then took 1,151 instructions and 1,616, and the default kept 1,154 and
      1,620.

    **Amended on 2026-11-16: the decoder keeps its options as whole octets.** The dependent
    counted `.drop` again at its own call site, on v0.1.1 in ReleaseFast. It took 9 to 12
    instructions a text more than `.refuse`, on x86-64-v2 and aarch64.
    - The cause. Zig 0.16 stores a field of fewer bits than an octet as an integer of that width,
      but loads it as an octet. LLVM forwards no such store to a load. `Accept` and `Padding` took
      two bits, and `PadBits` and the flag for the AVX2 kernels one bit each.
    - With `.refuse`, every value that `init` stores is zero. LLVM merges the stores into one fill
      of zeros, which it forwards, so the options become constants. With `.drop`, the decode read
      `accept`, `padding` and `pad_bits` back from memory and tested each.
    - The change. The three enums take a `u8` tag, and the decoder keeps its kernels as an enum
      of one octet. A comptime assert in decoder.zig holds each of the four at eight bits.
    - The cost after the change, from callgrind over a probe of the dependent's call: one text of
      128 octets, 172 letters with one pad character, `Features.target()`. Instructions a decode,
      `.refuse` then `.drop`:

      | Build | aarch64, before | aarch64, after | x86-64-v2, before | x86-64-v2, after |
      |---|---|---|---|---|
      | ReleaseFast, call inlined | 934, 950 | 934, 933 | 1,406, 1,407 | 1,403, 1,395 |
      | ReleaseFast, call kept | 948, 941 | 948, 944 | 1,432, 1,426 | 1,434, 1,430 |
      | ReleaseSafe, call inlined | 1,166, 1,163 | 1,164, 1,163 | 1,617, 1,613 | 1,619, 1,615 |

      Where the call is inlined in ReleaseFast, the dependent's build, `.drop` now costs less than
      `.refuse`. Every other cell moves by 4 instructions or fewer.

69. **One token a call takes the shortest path the module has.** Ruled by the owner on 2026-11-09
    and 2026-11-10. A dependent that writes and reads its JSON a value at a time spent 70% to 80%
    of its encoding, and about 40% of its decoding, inside `TextWriter`'s and `TextReader`'s calls.
    The owner reopened the `json` module's speed for these calls alone; the stop of 2026-10-11
    holds for the rest.

    **What a call cost.** callgrind on aarch64, ReleaseSafe, over a record of 25 tokens: one token
    through `TextWriter.write` took 389 instructions, and one in a batch took 83. A record through
    `TextReader.next` took 8,796, and about 2,100 in a batch. The streaming call pays for a reader,
    a writer, its progress and the checks of both, at every token.
    - **Claim J15, the encoder.** `Encoder.encode` takes a whole token through the step of claim
      J11's loop, decision 16's row for the encoder's token loop, when no token is open. It took
      209 instructions a token. Each method of `TextWriter` (`name`, `string`, `unsigned` and the
      others) takes the step for its own kind, which the method fixes at compile time, and writes
      at the text's end with no slice and no progress to read back: 120 instructions a token.
    - **`TextReader.next`.** It takes claim J8's straight line itself, and reads the reader's
      input and writes its storage with no pass through `Decoder.decode`. For a token the line
      leaves, `next` takes the streaming call with the line off: a second try reads the same
      octets in the same state and leaves them again. Those are the claims `decode_batch` gives
      its own fallback, so a program that calls both links one copy of the checked path.
    - **A text's start.** `next_text` takes the octets before a text's first token where they
      need no verdict: a sequence's record separators, and the look that shows no byte order mark
      starts the text. The first token then takes the line too, and a record takes 4,516
      instructions. A start the checked path must rule on stays as it is: a sequence's text with
      no separator, an octet that may start a mark, and an input with no octet for the text.
      Without this, a text paid the streaming call twice, at its start and at its end: a text of
      one string of 16 octets took 821 instructions against 793 before the decision, and takes
      452 with it.
    - **What stays.** A token the step or the line leaves takes the streaming call, as before: an
      escape past the room, a storage too short, the text's end, a start that needs a verdict,
      and every refusal, which the checked path names. A batch runs the code it ran.
    - **Non-negotiable 3.** The helpers are built on the streaming call and on the steps that call
      takes. The streaming call is built on neither helper, so the rule's direction holds.
    - **The checks.** `encoder_fast_test.zig` holds J15 to the checked path in lockstep, whole and
      under seeded splits: progress, octets, error and state after every call.
      `text_writer_test.zig` and `text_reader_test.zig` hold each method and `next` to the checked
      path the same way, with rooms and storages that cut tokens, in a text and across a
      sequence's texts, with starts of both kinds. The commits list the mutations.
    - **The measure.** bench-json times a token a call through the methods and through `next`,
      beside one token a call and the batches, and bench-profile counts them.

    **The bar, as the owner set it.** The dependent competes with a Rust library that writes and
    reads JSON with serde_json, and with Go's protobuf. So bench-json times serde_json and Go's
    encoding/json/jsontext, Go's reader and writer of JSON tokens, beside its other baselines, and
    sets the methods' rows and `next`'s rows beside every baseline in tables of their own.
    serde_json was 1.0.154 for the numbers below, and is 1.0.157 since 2026-12-09, when the owner
    asked for each baseline's latest release (entry 27). cargo and go build the two, as decision
    68's baselines; a host without one reports it as not built. serde_json walks a text with a
    visitor and builds no document, and takes each number as a value, which is its only form. Go's
    jsontext allows a name that repeats, which no other candidate checks for.

    **What the runners measured.** Two pairs on each hosted runner held the series and its base in
    one job (runs 42850737740 and 42850753063). The base was the series' programs with main's
    `src/encoding/json`. The N2 ran both jobs, and the x86-64 jobs drew an AMD EPYC 9V74 and an EPYC 7763.
    Each figure below is the series' speed over the base's.
    - `TextWriter`'s methods: 29 rows faster in both jobs on each runner, and none slower. CLDR's
      texts ran at 2.84 and 2.83 on the N2, and at 2.44 and 2.54 on x86-64. qlog's records ran at
      2.81 and 2.80, and at 2.44 and 2.59.
    - `Encoder.encode`, one token a call: 27 rows faster in both jobs on each runner, and none
      slower. CLDR ran at 2.14 and 2.12 on the N2, and at 1.83 and 1.82 on x86-64.
    - `TextReader.next`: 11 rows faster in both jobs on the N2 and 9 on x86-64, and none slower.
      CLDR ran at 1.79 in both jobs on the N2, and at 1.92 and 1.89 on x86-64. qlog ran at 1.75,
      and at 1.93 and 1.92.
    - Decoding one token a call: 4 rows faster in both jobs on the N2 and 7 on x86-64. On the N2,
      mozilla as hex ran at 0.975 and 0.990. The decoder's source did not change. On main,
      `next` called `Decoder.decode`, so the bench program kept `Decoder.step` out of line for two
      callers. The series' `next` does not call it, and LLVM inlines `step` into the one-token
      loop. A program that calls `Decoder.decode` alone builds to the same code at both commits.
      The owner ruled the row placement on 2026-11-10, neither a loss nor a gain.
    - bench-profile on the N2 (run 42850767353): a token through `next` took 194.4 instructions
      on CLDR and 205.1 on qlog, from 293.2 and 310.3. Through the methods it took 151.5 and
      142.5, from 452.8 and 431.8. The batches ran the same instructions.
    - Against the bar: the methods ran ahead of serde_json and Go's jsontext in every row on each
      runner, CLDR at 1.70 to 1.90 times serde_json's speed. `next` ran ahead of Go in every row
      but 2 to 4 strings. It trailed serde_json on qlog, at 0.67 and 0.69 on the N2 and 0.86 on
      x86-64, on CLDR on the N2 alone, at 0.96, and on 17 strings on each runner. Those strings
      hold escapes or non-ASCII octets, which take the checked path.
    - Rows slower in both jobs, each a batch row whose functions are identical apart from their
      addresses at both commits, which decision 20 counts as placement: on the N2, qlog decoded
      at 0.985 and 0.982, and three strings encoded at 0.955 to 0.989. On x86-64, one string
      decoded at 0.982 and 0.961, and one encoded at 0.972 and 0.988.

    What is left, in the order the owner set on 2026-11-10: short copies in `codec.Writer`, then
    `next`'s strings with an escape or a non-ASCII octet, then `TextReader` strings given with no
    copy, which changes its API.

    **One item's step.** Added on 2026-11-10, at the owner's request. A dependent's profile put a
    brace or a bracket at 2.3 ns and 56% of encoding a tree of objects. Each method took its token
    through `take`, the batch's loop: the loop around one item, and a write-back that read the
    item's kind again at run time. `take_one` takes one item whose kind the method fixes at
    compile time: that kind's step, with the write-back's kind and number folded away.
    - bench-profile on the N2 (run 42920501977): a token through the methods took 103.2
      instructions on CLDR and 101.7 on qlog, from 151.5 and 142.5, and 23.4 and 22.9 cycles,
      from 33.5 and 32.8. One token a call and the batches took the instructions they took.
    - The pairs (runs 42920479918 and 42920490921) ran the methods' token rows at 1.43 to 1.44
      of main's speed on the N2, and 1.53 to 1.59 on x86-64. No row of the methods fell. sao and
      js-1m as hex decoded at 0.976 to 0.984 in both N2 jobs, on decoder functions identical at
      both commits, which decision 20 counts as placement.
    - Against the baselines, the methods ran 2.1 to 2.8 times serde_json's speed and 3.0 to 3.7
      times Go's jsontext, ahead of yyjson on both token rows, and at 0.84 to 0.97 of simdjson.
    - Refused: one function that builds the loop for `take` and `take_one` both. It returned the
      loop by value, and a batch took 5.4% more instructions on the tree (callgrind, aarch64).

    Cost: each method holds a copy of its kind's step. In an aarch64 object, ReleaseSafe, after
    the one item's step, `begin_object` is 316 octets, `unsigned` 1,060, `name` 1,272 and `string`
    2,280, from 492, 3,668, 8,752 and 8,752 through `take`. A program links the methods it calls.

    The alternatives refused:
    - A batch of one item from each method: 244 instructions a token. The batch's own entry and
      exit cost more than the token.
    - `Decoder.decode` through claim J10's loop with one slot: 8,694 instructions a record against
      8,796. The loop's first and last steps cost about 85 instructions a call, and its second
      call site made LLVM stop inlining it into the batch, which then ran 5% more instructions.
    - A claim for `TextReader.next`'s line: `next` takes no claims. The lockstep test holds it to
      the checked path.

70. **The checked writer copies a short run with no call.** Ruled by the owner on 2026-11-09, as
    the lever named C1, started on 2026-11-10, and its form ruled the same day. `Writer.write_all`
    and `write_partial` copy with `@memcpy`, whose length is known only at run time, so each copy
    is a call of `memcpy`. Claim J8's straight line wrote each name, string and number that way,
    the json module's checked path each octet an escape stands for, and base64 each quantum and
    each held octet.
    - `write_all_short` and `write_partial_short` are `write_all` and `write_partial` for octets
      that are most often short: up to 16 octets copy inline, in two moves of 8 or 4 octets that
      overlap and stay inside both, and below 4 octets the first, the last and the middle one. A
      longer copy takes `@memcpy`. The json module and base64 write through them, but for the
      runs of a string between its escapes, which keep `write_all`. Every other codec keeps
      `write_all` and `write_partial`, and builds to the same functions as before, on aarch64 and
      x86-64.
    - `Writer.write_first(window, len)` writes the first `len` octets of `window`. Where the
      window and the room both hold `write_first_move_len` octets, 16, and `len` is no more, it
      moves 16 in one load and one store. The octets past `len` land in room the writer does not
      count as written, which decision 11 leaves to the call, and the next write goes over them.
      Claim J8's line passes it the window it scanned, so the token's octets are its first.
    - `writer.zig`'s tests hold the copy and `write_first` to a plain copy at every length up to
      past 16, and with windows and rooms shorter than a move. The commit lists the mutations.

    **What the runners measured.** bench-profile on the N2 (run 42924395454): a token through
    `TextReader.next` took 179.1 instructions on CLDR and 192.0 on qlog, from 194.4 and 205.1,
    and a token through `Decoder.decode` 223.0 and 235.2, from 239.0 and 250.2. A string with
    escapes took 9.0% fewer instructions one token a call on dickens, and 9.5% fewer on json-1m.
    The decoder's batches ran the same instructions. The encoder's took 81.8 a token on CLDR and
    82.8 on qlog, from 81.5 and 82.5: its checked path writes through the short copy too.
    - The json pairs (runs 42916652088 and 42916663927, the runs' code and this commit's alike):
      `TextReader.next` ran 21 rows faster in both jobs on the N2 and 11 on x86-64, an AMD EPYC
      9V74 and 7763. CLDR through `next` ran at 1.076 and 1.066 on the N2, and 1.116 and 1.128 on
      x86-64.
    - base64's pairs (runs 42889295451 and 42889307788, on code alike apart from the copy's
      name): stdx's 60-octet rows ran 4% to 15% faster, its checked path 19% to 74%.
    - Rows slower in both jobs, each placement under decision 20 (amended 2026-10-03): the
      functions that differ take under 1% of the row's instructions. On the N2, css-1m as a
      string and html-1m as hex decoded in batches at 0.977 to 0.981, on the batches' same
      instructions. xml and js-1m as hex, through `next` and one token a call, ran at 0.969 to
      0.986: a hex text of 256 KiB took 623,253.7 instructions through `next`, from 623,231.7. On
      x86-64, webster as hex one token a call and fields.c and js-1m as hex encoded ran at 0.970
      to 0.988, and a hex text encoded took 426,376.7 instructions on the N2, from 426,373.7. The
      x86-64 runners give no counters, so those counts are aarch64's.

    The alternatives refused:
    - The inline copy inside `write_all` and `write_partial`, for every codec: DEFLATE ran as
      before, and the Zstandard encoder on x86-64 lost ground to libzstd in the same job. Its
      speed over libzstd's moved by a median of 0.977, 0.993 and 0.995 in three jobs (runs
      42889268368, 42898534421 and 42898546832), and below 0.99 in all three on four rows:
      alice29.txt, cp.html and grammar.lsp at level 3, and css-1m at level 1. cp.html fell to
      0.936 in one. The fourth job, on an AMD EPYC 9V45, ran every candidate 5% faster in its
      second phase. The owner ruled on 2026-11-10 to keep Zstandard's code as it was.
    - The inline copy for the runs of a string between its escapes too: on an Intel Xeon 8573C,
      with the baselines steady, 10 of 19 strings through `next` ran below 0.99 of main's speed,
      asyoulik.txt at 0.942 (run 42879980007), and plrabn12.txt fell to 0.974 and 0.980 in both
      jobs of a pair on x86-64 (runs 42908578129 and 42908590279). With `write_all` for the runs,
      the strings through `next` ran at a median of 1.077 and 1.076 on the N2, and 1.058 and
      1.052 on an AMD EPYC 9V74 and 7763, none below 1.00 (runs 42916652088 and 42916663927).
    - `write_first` alone, with `write_all` as it was: the token rows took the same instructions,
      and the strings with escapes gained nothing (runs 42876018467 and 42876033910).
    - The inline copy alone: the strings took the same instructions, and decoding one token a
      call took 4% to 6% more cycles than with `write_first` on the N2 (runs 42871744268 and
      42879992370).
    - The same 16-octet move in the checked path's runs of a string: callgrind counted 0.8% more
      instructions on prose with escapes, whose runs between escapes are longer than 16.
    - The window taken again from the reader after the scan, so it stays live across no call:
      more instructions at every length.
    - A second move of 32 octets in `write_first`: 42 fewer instructions a record, and 16 more on
      every longer string.
    - A count from a probe program alone: callgrind put the inline copy at 4.8 instructions more a
      token of qlog's shape, where the bench program on the N2 took 13.6 fewer a token of qlog.
      The probe has one caller, and LLVM inlined the copy another way. The runner's counters
      decide.

71. **Claim J8's line takes a string with escapes through J10's walk.** Ruled by the owner on
    2026-11-10, as the lever after decision 70. Claim J8's straight line scans a name's or a
    string's plain run. A run that stopped at an escape or a non-ASCII octet went to the checked
    path, an octet at a time. Through `TextReader.next`, a string of prose then ran at about a
    fifth of a batch's speed, and 17 string rows trailed serde_json.
    - Claim J16: at that stop, the line hands the token's content to `copy_blocks`, the walk that
      claim J10's loop takes such a string with (decoder_loop_copy.zig). The walk takes the
      escapes and the UTF-8, and writes into the output's room as decision 16 lets J10's loop.
      Where it does not take the string whole, the checked path takes it and names every refusal.
      A batch turns J8's line off, so its code is unchanged.
    - bench-profile on the N2 (run 42951744892): a string through `next` took a batch's
      instructions. dickens took 404,040, from 2,503,705, beside 403,846 in a batch, and json-1m
      4,799,855, from 56,816,486. CLDR took 177.7 a token, from 179.1, and qlog 194.5, from 192.0.
    - The pairs (runs 42951727476 and 42951736432): `next` ran 20 rows faster in both jobs on the
      N2 and 18 on x86-64, an AMD EPYC 9V74 and 7763, and none slower. Its string rows ran at a
      median of 5.06 times main's speed on the N2 and 5.5 to 5.8 on x86-64, up to 15.9.
    - Against the baselines, `next` ran ahead of serde_json on every string row, by 1.37 at the
      least on the N2 and 1.69 on x86-64. It ran ahead on CLDR too, at 1.06 to 1.07 on the N2 and
      1.39 to 1.40 on x86-64. It trails serde_json on qlog's records alone, at 0.73 on the N2 and
      0.91 to 0.92 on x86-64. It ran ahead of Go's jsontext on every row.
    - Rows slower in both jobs: osdb as hex decoded in batches on the N2, at 0.988 and 0.983,
      and lcet10.txt as hex encoded on x86-64, at 0.950 to 0.977. Each runs functions identical
      at both commits on aarch64 and x86-64, which decision 20 counts as placement.
    - One token a call through `Decoder.decode` gains nothing on a text that is one string. Its
      first token takes the checked path, which takes the text's start; `TextReader.next_text`
      takes the start itself (decision 69).
    - The checks: decoder_fast_test.zig and text_reader_test.zig hold J8's line, J16 with it, to
      the checked path in lockstep, over strings with escapes, `\u` pairs and UTF-8, whole, under
      seeded splits and under seeded corruptions. The commit lists the mutations.

    The alternatives refused:
    - The walk out of line, behind a call: the line kept its reader and writer in memory, and a
      record through `next` took 4,758 instructions, from 4,294 (callgrind, aarch64).

72. **Level 9 holds a match for a second position, as libdeflate's level 9 does.** Proposed on
    2026-11-09 after a reading of libdeflate's source (decision 67), which the owner chose with
    "Read libdeflate, report", then "Level 9: second position" and "Approve as drafted". Ruled
    on 2026-11-10 and 2026-11-11 through four choices: "Cut the cost, pair again", "Fix the rows
    that hold nothing", "Cut the gate's cost, pair again" and "Restore main's step, pair again".
    It amends decision 36 at level 9, and corrects decision 58's reading of libdeflate.

    **What the reading found.** libdeflate 1.26's level 9 is its level 6's lazy parse with a
    deeper search, and with a second look-ahead position. It takes a match at once only at 258
    octets. Once a match holds against the next position's match, the parse searches the
    position after that too, with a quarter of the links. It drops the waiting match when that
    position's match is at least as long and scores more than 6 past it, at 4 an octet less the
    distance's bit length.
    - A model written from the reading gave libdeflate's level 9 symbols exactly on 9 files,
      whole or their first 300 KiB: 951,064 symbols.
    - Without the second position, the model's symbols cost what stdx's level 9 symbols cost:
      1.169 and 1.167 of libdeflate's on kennedy.xls, 1.0064 and 1.0068 on dickens.

    **The rule.** At level 9 (`Level.second`, `encoder_match_second.zig`):
    - In a block whose gate lets it, a match the lazy step keeps over the next position's is held
      (`score.holds`), when the block has room for two symbols before its limit. The lazy step
      there compares by bits, as level 6 does (decision 52).
    - At the second position the search walks the chain of the 4 octets a winner must end with,
      the held match's length on, `second_candidates_max` links (16). That position's match wins
      when it is at least as long and its bits score passes the held one's by more than
      `lazy_second_bits_margin` (6). The two positions before it become literals.
    - The gate (`score.Gate`): a stream's first block holds no match, so a short stream writes
      what it wrote before. A block stops its holds once its first `second_check_holds` (1,024)
      held matches, or `second_retry_check_holds` (128) after a block that failed, won fewer
      than one in `second_win_divisor` (32). The next blocks then hold none for 1, 2, 4 and up to
      `second_wait_max` (64) blocks.
    - Blocks of 3-octet matches (decision 50) hold no match and keep decision 36's score; they
      decide a match held before them.
    - Every round that holds no match, and starts with none held, runs the loop of
      `encoder_match.zig` unchanged. In bench-deflate every instance of that loop's function has
      main's instructions on x86-64 and aarch64. So does every function of levels 1 and 6, but
      for the nop fill in level 6's two aarch64 assembly wrappers.

    **What it gives**, at 699e425 against main 57a7040, in runs
    [42958819190](https://github.com/c4milo/stdx/actions/runs/42958819190) and
    [42958821780](https://github.com/c4milo/stdx/actions/runs/42958821780):
    - Output: level 9 writes 1.0021 of libdeflate's level 9 output at the geometric mean of the
      39 rows, from 1.0080, and 29 rows larger, from 32. kennedy.xls 1.1037 becomes 1.0023,
      css-1m 1.0277 becomes 1.0070, dickens 1.0094 becomes 1.0034. Levels 1 and 6 keep their
      octets.
    - Speed on the Neoverse N2, both jobs: level 9's median row runs at 0.966 of main's speed.
      The 9 text rows run at 0.767 to 0.855, kennedy.xls at 0.805, mr at 0.908, css-1m at 0.878.
      Over libdeflate's level 9, the median row goes from 1.74 to 1.50.
    - On the N2 no row falls below libdeflate's speed. The 4 rows below it on main lose 0.9% at
      most: shuffled dickens-1m, x-ray, osdb and xargs.1.
    - Speed on x86-64, an EPYC 9V45 and an EPYC 9V74: the median row at 0.974 and 0.988, the
      text rows at 0.777 to 0.881. Over libdeflate the median goes from 1.66 to 1.49 and from
      1.96 to 1.67. No row falls below libdeflate's speed. The 3 rows below it on main on the
      9V45 lose 1.5% at most, and the 9V74 has none.
    - Levels 1 and 6: no row slower in both jobs on either runner.
    - The M1, 39 rows against main with main and the change in turn: the text rows at 0.800 to
      0.867. The rows near libdeflate's speed run at 0.940 to 1.054, inside the 0.917 to 1.057
      that a copy of main gives against main.

    **The forms refused.** The instruction counts are exact counts on the M1.
    - The draft's form, a hold at every match, with a quarter of level 9's links for the second
      position: 1.0004 of libdeflate's output, at 1.21 of main's instructions. The rows below
      libdeflate's speed ran more: shuffled dickens-1m 1.13, osdb 1.21, x-ray 1.22.
    - Holds in blocks of 3-octet matches: x-ray ran 19% more instructions for 0.02% of output.
    - A second search that starts on the position's own chain, as level 9's search does
      (decision 46): about 190 instructions a held match, at 8 links too. A filter by the held
      length there made kennedy.xls run 3 times main's instructions.
    - The first design, 34b652c, in runs 42771614049 and 42771617548. A stream's first block
      held matches too, and the gate judged a block only at its end, after 64 held matches. It
      wrote 1.0008 of libdeflate's output, but xargs.1 fell to 0.84 and 0.89 of libdeflate's
      speed.
    - A stop after 256 held matches: css-1m wrote 0.7% more.
    - Shared loop code with hooks for the held matches (cc940be, e41e578, 502b750, 9698872): the
      loop's compiled form changed, and rows that held nothing ran 1% to 5% slower. A build
      with the same code that held no match (cc72416, runs 42932646712 and 42932650198) lost
      1.6% and 1.8% on shuffled dickens-1m on two EPYC 7763.

    **What it does not do.**
    - It takes no more 3-octet matches: x-ray, sum, E.coli and mozilla stay larger than
      libdeflate's, as libdeflate takes them from a stream's first block.
    - It does not change how blocks end. stdx writes more blocks than libdeflate, 201 against 40
      on dickens, and the 9 text rows write 1.0009 to 1.0037 of libdeflate's output, from 1.0071
      to 1.0132.

73. **`TextWriter` writes a base 64 value.** Ruled by the owner on 2026-11-10, with the edge from
    `json` to `base64` that decision 68 left to a ruling of its own. A dependent wrote each base 64
    value as a string, through a buffer of 60 letters the base 64 encoder filled. `TextWriter`
    took each buffer as a piece of the string, and each piece went through the checked path's
    scan for octets to escape.
    - `TextWriter.base64(octets)` writes a string of RFC 4648 §4's letters, in the standard
      alphabet, its last quantum padded. The text holds an ordinary string: a reader decodes its
      letters with the base64 module's decoder.
    - Where the output has room for the whole string, a step of claim J11's loop writes it: a
      string's separators and quotation marks, and between them the letters of the base64
      module's `encode_all` (encoder_loop_base64.zig). It leaves the state the checked path leaves
      after a string of these letters.
    - Where the room is short, the method writes the letters of 45 octets at a time as the pieces
      of one string through the checked path. It writes what that path writes for the string,
      and stops where it stops, with `error.NoSpaceLeft`.
    - The encoder gains no token and no state, so its batches and one token a call build as
      before. The base 64 encoder takes AVX2 where the JSON encoder's level does, and both decide
      it alike.
    - The graph: `json` imports `base64` (design §3), and `tools/lint/module_graph.zig` pins the
      edge.
    - callgrind on aarch64, ReleaseSafe, an object of one member whose value is base 64: 45
      octets took 619 instructions through `TextWriter.base64`, against 806 through the buffer.
      300 octets took 1,235 against 6,689, and 3,000 took 7,448 against 60,269: 2.5 instructions
      an octet against 20.1. A record with no base 64 took the instructions it took before,
      through the methods, one token a call and a batch.
    - The checks: text_writer_test.zig writes RFC 4648 §10's vectors. It holds the method to the
      checked path writing a string of the same letters, in both framings, at a text's start, as
      a member and as an array's elements, in every room up to the whole text. The commit lists
      the mutations.

    The alternatives refused:
    - A token kind, `Token.base64`, on every path of the encoder, with a base 64 encoder in the
      state for the token's pieces. The state grew from 192 octets to 232. On a record with no
      base 64 in it, one token a call took 2% more instructions, and 7.5% with the token's step in
      the loop's switch over every kind.
    - A `TextWriter` call that lends a slice of its output inside a string: `TextWriter` would then
      check every octet the caller wrote. The owner ruled for base 64.
    - The URL and filename safe alphabet, or no padding, as options: no dependent asks for them.
      They can come with a ruling of their own.

74. **`TextReader` leaves a token's octets in its input where the text holds them as they are.**
    Ruled by the owner on 2026-11-09, with the change to `TextReader.Item` it makes, as the lever
    after decision 73. `TextReader.next` copied every name, string and number into the caller's
    storage, though its input holds most of them octet for octet.
    - Claim J8's line takes a slice from `TextReader`. For a name, a string or a number whose
      octets it changes none of, it gives the slice of the input that holds them, and writes
      nothing. Where claim J16's walk changed some, it gives the octets the walk wrote into the
      storage. `Decoder.decode` and `decode_batch` give no slice, so their code is as before.
    - `TextReader.Item`'s octets lie in the input or in the storage, and stay there until the
      next call, as before. A token longer than the storage is still `error.NoSpaceLeft`,
      wherever its octets lie: the change moves where they lie, and nothing else.
    - A `TextReader` stays a plain value. A copy reads on from where the original stood, and the
      original reads on after it as if the copy had never read. A dependent reads ahead with such
      a copy, and text_reader_test.zig holds both to the same tokens.
    - callgrind on aarch64: a read of a qlog record took 4,142 instructions, from 4,536; of 16
      strings of 60 octets, 4,736, from 5,319; of one string of 4,000 octets, 4,683, from 5,715.
    - bench-profile on the N2 (run 42974769027): `next` took 163.0 instructions a token on CLDR,
      from 177.7, and 179.3 on qlog, from 194.5. A hex string of dickens took 148,020 cycles,
      from 189,330. A string with escapes took 11 to 13 instructions more, of 404,040 and more.
    - The pairs (runs 42974751335 and 42974760619): `next` ran 39 rows faster in both jobs on the
      N2 and 42 on x86-64, an AMD EPYC 9V74 and 7763. Its token rows ran 1.06 to 1.07 times
      main's speed on the N2, and 1.09 to 1.17 on x86-64. Its hex rows ran at a median of 1.22 to
      1.23 on the N2, and 2.04 to 2.05 on x86-64. On x86-64, `next` now runs at a batch's speed:
      a median of 1.00 of it over the rows, from 0.50 to 0.55.
    - Against the baselines, `next` trails serde_json on qlog alone, at 0.78 to 0.81 on the N2,
      from 0.73. On x86-64 it runs level with serde_json there, at 0.997 to 1.012, from 0.91 to
      0.93. It runs ahead of serde_json on CLDR and on every string row, and of Go's jsontext on
      every row.
    - Rows slower in both jobs, which decision 20 counts as placement:
      - alice29.txt as a string through `next` on the N2, at 0.973 and 0.970. On that row the
        batch fell as far, at 0.973 and 0.976, and the baselines did not move. The batch runs
        functions identical at both commits.
      - On the N2, qlog encoded in a batch. On x86-64, three hex rows decoded in a batch, one
        encoded in a batch, and one encoded through the methods. Each of these candidates runs
        functions identical at both commits, on aarch64 and on x86-64.
    - The checks: decoder_fast_test.zig holds the line in place to the line that writes, token
      for token, over the texts, seeded corruptions and short outputs. text_reader_test.zig holds
      each token's octets to the input, among the octets its call consumed, or to the storage's
      start. The commit lists the mutations.

    The alternatives refused:
    - Octets in place through `Decoder.decode`: its caller reads `written` octets of its output
      (decision 11), so they stay there.
    - No storage bound for octets that stay in the input: a plain string longer than the storage
      would read, and the same string with one escape would not.
    - A claim for the slice: `next` takes no claims (decision 69), and the pairs measure it
      against main.

75. **Every baseline library is built for the architecture's baseline CPU.** Ruled by the owner on
    2026-11-11, during the brotli encoder's work on x86-64 (design §8 step 14). The benchmarks
    built stdx, libdeflate and zlib-ng for the architecture's baseline CPU (decision 21). They
    built zlib, Wuffs, libzstd, Google's brotli and the json module's C and C++ baselines for the
    build host's CPU. No decision ruled the difference, and on x86-64 it favoured the baselines.
    - The rule: every library a benchmark links beside stdx is built ReleaseFast for the
      architecture's baseline CPU, as its own build system builds it by default. A library that
      picks its SIMD code at run time picks it as before. A caller that ships one binary for every
      CPU of an architecture runs each library so.
    - On x86-64 the target of the json baselines adds LLVM's `evex512`, which names no
      instruction. Without it Clang does not compile the AVX-512 kernels of simdjson and simdutf.
      The Rust and Go baselines (decision 69) were already built so.
    - The measurement: each library built both ways in one job, the baseline build's speed over
      the host build's at the median of the rows, with stdx's own columns at 1.00 as the control.

      | Library | x86-64 | Neoverse N2 |
      |---|---|---|
      | Google's brotli, quality 5 encoder | 0.949 on an EPYC 7763, 0.990 on an EPYC 9V74 | 0.988 |
      | Google's brotli, decoder | 1.000 on an EPYC 9V45 | 1.007 |
      | libzstd | 0.981 decoding, 0.980 encoding, on an EPYC 7763 | 1.014, 1.011 |
      | zlib, gzip decoding | 1.000 on an EPYC 7763 | 0.894 |
      | Wuffs, gzip decoding | 0.885 on an EPYC 7763 | 0.876 |
      | zlib, CRC-32 of 1 MiB | 0.98 on an EPYC 9V45 | 0.19 |
      | Wuffs, CRC-32 of 64 octets and of 1 MiB | 0.02 and 1.00 on an EPYC 9V45 | 0.45 and 0.19 |
      | simdjson, yyjson, simdutf and std.json | 0.987 to 1.011 on an EPYC 9V74 | 0.990 to 1.007 |

      Runs [43049011582](https://github.com/c4milo/stdx/actions/runs/43049011582) and
      [43082967305](https://github.com/c4milo/stdx/actions/runs/43082967305) for the brotli
      encoder, [43074477963](https://github.com/c4milo/stdx/actions/runs/43074477963) for its
      decoder, [43074464648](https://github.com/c4milo/stdx/actions/runs/43074464648) for
      libzstd, [43074450958](https://github.com/c4milo/stdx/actions/runs/43074450958) for gzip and
      [43074492419](https://github.com/c4milo/stdx/actions/runs/43074492419) for the checksums,
      and [43090090627](https://github.com/c4milo/stdx/actions/runs/43090090627) for the json
      baselines, whose reports GitHub failed to store and its log holds.
    - Quality 5's gain from the host's CPU is `lzcnt` where it makes its commands: 4.7 ns an octet
      at baseline and 2.4 with the host's instructions, on plrabn12.txt on an EPYC 7763.
    - zlib and Wuffs lose most, for two causes. A baseline aarch64 build has no CRC-32
      instruction, and zlib and Wuffs take it from the build's CPU alone, with no run-time check.
      On x86-64 a baseline Wuffs asks CPUID each time a decoder or a hasher starts, and CPUID
      takes about a microsecond on a virtual machine. The owner ruled a note under each table that
      times them, and `oracle.build_note` prints it there.
    - libdeflate and zlib-ng were built so before, and stay the fastest baselines of the DEFLATE
      family and the checksums. No claim of stdx against them changes.
    - A report published before 2026-11-11 compares stdx with oracles built for the host. A ratio
      quoted from one says so, or is measured again.

    The alternatives refused:
    - Both builds in each report, the host's in a second column: more columns in the DEFLATE and
      checksum tables, for a build no caller ships.
    - The host's build for zlib and Wuffs alone, which have no run-time path for these
      instructions: two rules where one serves, and a baseline faster than its shipped build.
    - The host's build for every baseline: stdx would then race builds that use instructions its
      own build may not, and would need run-time variants with `lzcnt` and BMI to match them.

76. **`TextReader.next` hands out tokens that claim J10's loop took ahead, in place.** Ruled by
    the owner on 2026-11-11, after a profile of qlog's records through `next`. There `next` took
    179 instructions and 42 cycles a token on the N2, against serde_json's 145 and 33 and a
    batch's 90 and 27. Each token paid for the grammar's state in memory and the checked reader's
    tests, and each text's end took the checked path.
    - `TextReader` holds a queue of `reader_queue_len` items, 64. When it is empty, `next` fills
      it through claim J10's loop, then hands out one item a call. A token the loop leaves takes
      claim J8's line, then the checked path, as before. `next` holds the queue's path alone, so a
      caller's loop takes it inline, and the rest is a function of its own.
    - The loop runs in place: `take_in_place`, with `Claims.decoder_loop_in_place`, `TextReader`'s
      choice and not a claim. Each slot is the token's `Item`, its octets in the input, built with
      no branch on the kind. The loop stops at a name or a string that is not plain ASCII, which
      claim J16's walk writes into the storage. The storage still bounds every token, so
      `error.NoSpaceLeft` comes where it came. A batch's `take` keeps the code it had.
    - Only octets in the input wait in the queue, so a copy that reads ahead stays safe: the
      storage holds only the octets of the token a call hands out.
    - `TextReader.decoder` and `consumed_len` now stand past the queue's last token between a
      text's tokens. The lockstep test compares them at each text's end and at each error, where
      the queue is empty, and each token's kind, octets and error as before.
    - The owner's two rulings: `TextReader` grows by the queue, 1.5 KiB. `TextReader.init` runs with
      runtime safety off, which skips a safe build's 0xaa fill of the queue's `undefined` octets: a
      memset call of about 1,700 instructions a reader (callgrind, aarch64). `init` checks nothing
      else.
    - callgrind on aarch64: a qlog record through `next` took 3,593 instructions, from 6,718. On
      x86-64, under emulation, bench-json's `next` took 113.1 instructions a CLDR token, from
      166.4.
    - bench-profile on the N2 (run 43144950644): `next` took 99.4 instructions and 29.3 cycles a
      qlog token, from 179.3 and 42.5, against serde_json's 144.5 and 32.1. On CLDR it took 96.1
      and 30.7, from 163.0 and 37.3. Its branch misses on CLDR rose to 0.164 a token, from 0.069;
      the batch's loop misses 0.121 there.
    - The pairs (runs 43133562714, 43133571491 and 43133580925): on the N2, qlog through `next` ran
      1.42 times main's speed and CLDR 1.22, in each job. On x86-64, qlog ran 1.17 to 1.29 times
      main's speed. CLDR ran 1.01 on an AMD EPYC 9V74, 0.97 on a 7763 and 0.94 on a 9V45, one job
      each, and 1.12 on an Intel Xeon 8573C (run 43127476217, the form before long strings).
    - Against serde_json, `next` now runs ahead on every row in every job, by 1.09 at the least. On
      qlog it runs at 1.09 to 1.12 on the N2 and 1.18 to 1.27 on x86-64.
    - No row of `next` ran slower in every job. Rows slower in every job, each a candidate whose
      functions are identical at both commits on aarch64 and x86-64, which decision 20 counts as
      placement. On the N2, http/css-1m encoded in a batch and through the methods. On x86-64,
      silesia/webster as hex decoded in a batch, and http/json-1m encoded through the methods.
    - The checks: decoder_loop_place_test.zig holds the loop in place to the checked path over the
      loop's texts, seeded corruptions and rooms of 0 to 8, 20, 40 and 2,048 octets. It requires
      the loop into the output to take no token past where the loop in place stopped but a name
      or a string. text_reader_test.zig holds `next` to the checked path as above, and a copy that
      reads ahead. The commit lists the mutations.
    - Amended by the owner on 2026-11-12, after three draws of the x86-64 runner's CPU priced CLDR
      through `next` (runs 43274251342, 43279406110 and 43285796952). Each job measured the base
      (9e5d87d) and the forms on one machine, over CLDR's texts and qlog's records alone, in
      three rounds, from a branch that never landed. The ratios below are of the base's speed.
      - On an AMD EPYC 9V45, the queue loses on CLDR: 0.909 to 0.938 in six jobs. A null build
        holds the queue behind a test that never holds. It ran at 0.995 and 0.973 there, so
        decision 20 does not count the row as placement. qlog gains there, at 1.13 to 1.20.
      - On an AMD EPYC 7763, CLDR ran at 0.978 to 0.997 in 13 jobs, and the null build at 0.947 to
        0.955 in seven. Decision 20 counts that row as placement.
      - CLDR gains on the other CPUs drawn: 1.015 to 1.019 on an AMD EPYC 9V74 in four jobs, and
        1.12 to 1.13 on an Intel Xeon 8573C, 6975P-C and 8370C in five.
      - The likely cause on the 9V45: a caller branches on each token's kind up to 64 tokens after
        the loop branched on it, so the predictor meets one sequence of kinds twice. On the N2,
        CLDR's branch misses rose to 0.164 a token, from 0.069, and qlog's fell to 0.011, from
        0.071 (run 43144950644). The x86-64 runners expose no counters.
      - The ruling: the queue keeps 64 items, and the 9V45's CLDR row is a loss on record.

    The alternatives refused:
    - A shorter queue (runs 43279406110 and 43285796952). With 8 items, CLDR held on the 9V45, at
      1.01 to 1.02 of the base's speed in four jobs, but ran at 0.948 to 0.959 on the 7763 in six.
      qlog's gain fell to 1.14 to 1.15 on the 7763, from 1.28 to 1.29, and to 1.30 on the N2, from
      1.43. On the N2, `next` then only ties serde_json on qlog, at 1.00 to 1.01. With 16 and with
      32 items, CLDR lost on the 9V45 too, at 0.95 to 0.96 and 0.91 to 0.92. A refill costs about
      146 instructions beside its tokens (callgrind, aarch64), and a short queue pays them more
      often.
    - Slots that count octets, from which `next` built each item: a slice, two bounds checks and a
      switch on the kind. CLDR ran 0.92 to 0.94 of main's speed on an AMD EPYC 9V74 and 7763 (runs
      43100828178 and 43100839327).
    - A queue whose octets lie in the storage, as a batch writes them: a copy that reads ahead
      would write over octets the original has yet to hand out.
    - 16 slots, with `init` checked: `next` trailed serde_json on qlog on the N2, at 0.94 to 0.97
      (runs 43109546543 and 43109559604).
    - UTF-8 strings in place, inside the walk: qlog's records took 294 instructions more each
      (callgrind, aarch64), and 0.8% of CLDR's strings are not ASCII.
    - Small cuts inside claim J8's line: about 20 to 25 instructions a token, too few to pass
      serde_json on the N2.

77. **A `TextWriter` method writes back only the position and the depth.** Ruled by the owner on
    2026-11-12, after a profile of a dependent's encode shapes through `TextWriter`'s methods. A
    tree of 341 small objects took 75.8 instructions a token, and a message of 50 nested levels
    88.0 (callgrind, aarch64). The method's step paid for its assertions, the frame, the containers
    bit, the wrapper, and six fields of state written back after every token.
    - After one item, `Loop.write_back_of` now writes the encoder's position and depth, and its
      part where the item ends the text. `Encoder.open` sets `kind`, `ends_text` and `number` at a
      token's start, and the checked path reads them only inside a token, so no later call reads
      what the method leaves there. The base 64 step writes back the same way.
    - encoder_fast_test.zig's `expect_same_state`, which the lockstep tests share, compares
      `kind`, `ends_text` and `number` only where a token is in progress, and every other field
      as before.
    - callgrind on aarch64, through the methods: the tree took 73,208 instructions, from 77,642,
      and the nested message 29,587, from 30,989. A batch took what it took.
    - bench-profile on the N2 (run 43215850776): through the methods, CLDR took 100.4 instructions
      and 22.7 cycles a token, from 103.2 and 23.2; qlog 99.5 and 21.8, from 101.7 and 22.9.
    - The pairs (runs 43215825470 and 43215838205): through the methods, CLDR ran 1.02 to 1.03
      times main's speed on the N2 and qlog 1.05. On x86-64, CLDR ran 1.03 on an AMD EPYC 9V74 and
      1.09 on a 9V45, and qlog 1.01 and 1.05. No row of the methods ran slower in both jobs. Two
      rows of a batch's decoding did: silesia/samba as hex on the N2, at 0.971 and 0.986, and
      silesia/x-ray as hex on x86-64, at 0.968 and 0.867. Every candidate but the methods runs
      functions identical at both commits on aarch64 and x86-64, which decision 20 counts as
      placement.
    - The checks: the lockstep tests of `TextWriter`'s methods against the checked path, as
      before. The commit lists the mutations.

    What the profile found:
    - A writer written only for the test, with the methods' contract (the grammar's order
      asserted, the depth limit refused, the containers bit, separators, output bounds), took
      75,933 instructions on the tree against `TextWriter`'s 77,642. A brace costs what that
      contract and a call cost, whatever shape the state takes. On the nested message it took
      22,710 against 30,988, a gain spread thin over the steps of names, strings and numbers.

    The alternatives refused:
    - Each method's step compiled for each framing, chosen by one test: the tree took 9.8% fewer
      instructions, but the nested message 0.5% more, CLDR ran 0.986 of main's speed on an Intel
      Xeon 6973P-C, and every method's step was compiled twice (runs 43215787282 and
      43215800478).
    - A state for the methods alone, packed in one word: the test writer above showed no state
      would bring a brace near the twofold gain first estimated.
    - A call for a name known at compile time: a name's escape scan was 2.5% of the nested
      message.

78. **`TextWriter` writes a member's name and its value in one call.** Ruled by the owner on
    2026-11-12, after decision 77's profile. A test writer there showed that a token costs what
    the methods' contract and a call cost, so the way left to fewer instructions was fewer calls.
    - `TextWriter` gains a `member_*` twin of each value method, eleven in all:
      `member_begin_object`, `member_begin_array`, `member_string`, `member_hex`, `member_base64`,
      `member_number`, `member_unsigned`, `member_signed`, `member_decimal`, `member_boolean` and
      `member_null`. Each takes the name's octets as `name` takes them, and then what the value's
      method takes. Each is a plain function, as the value's method is.
    - One step of claim J11's loop writes both (encoder_loop_member.zig): the name's step and the
      value's in one loop, with one write-back. After a name the grammar's position is known, so
      the compiler folds the value's test for a separator. Where either does not go whole, the
      step changes nothing, and the checked path takes the name and then the value, and names
      every refusal.
    - What a member saves depends on the caller. Where its calls stay out of line, as at a caller
      with many call sites, a member saves a call and the second step's setup and write-back:
      about 63 instructions. Where the compiler takes each method inline, as it does in
      bench-json's driver, a member saves the setup and the write-back alone: 13 to 19.
    - callgrind on aarch64, a dependent's shapes with each call out of line: a message of 50
      nested levels took 22,462 instructions, from 31,910 through `name` and the value's method,
      and a tree of 341 small objects 66,480, from 75,488. A batch of the message's items took
      28,391.
    - bench-json's methods candidate now writes each member through its `member_*` method, as a
      caller that knows its members does. callgrind on aarch64: CLDR took 93.1 instructions a
      token, from 100.1, and qlog 94.2, from 99.4. bench-profile on the N2 (run 43301240988)
      agrees: 93.4 and 21.2 cycles a token on CLDR, from 100.4 and 22.9, and 94.2 and 22.2 on
      qlog, from 99.5 and 22.0.
    - The pairs (runs 43301207778 and 43301225829), through the methods: CLDR ran 1.07 times
      main's speed on the N2, and 1.11 on an AMD EPYC 9V74 and a 7763. qlog ran level on the N2,
      at 1.00, and 1.15 and 1.13 on x86-64. Against simdjson, the methods on CLDR now run at 1.08
      on the N2, from 1.01, and at 0.95 and 1.02 on x86-64, from 0.84 and 0.91.
    - Rows slower in both jobs through the methods: http/json-1m as a string on the N2, at 0.972
      and 0.973, silesia/webster as hex there, at 0.987 and 0.983, and silesia/mozilla as hex on
      x86-64, at 0.985 and 0.925. Each is a text of one token, and a batch and one token a call
      fell as far on each row in the same jobs. Their functions are identical at both commits on
      aarch64 and x86-64, which decision 20 counts as placement.
    - Cost: each method holds the name's step and its value's. In an aarch64 object, ReleaseSafe,
      they are 1,308 octets (`member_null`) to 2,212 (`member_string`), beside `name`'s 1,256 and
      `string`'s 2,288. A program links the methods it calls.
    - The checks: text_writer_member_test.zig holds each method to the checked path's name and
      value, in every room, over a record with a member of every kind, base 64 values, the depth
      limit, refusals and seeded lists. It requires the step to take each member whole, and to
      change nothing where the room is one octet short. The commit lists the mutations.

    The alternatives refused:
    - One `member(name, token, octets)` for every kind, inline, its kind folded where the call
      names it: a smaller surface, but an inline generic beside plain methods.
    - Twins for the commonest kinds alone: a caller would write a name and its value apart for
      the others.

79. **`TextReader` hands out the tokens its queue holds in one call.** Ruled by the owner on
    2026-11-12, from the rows still below simdjson and yyjson at d6f5d48
    ([issue 17](https://github.com/c4milo/stdx/issues/17#issuecomment-6841084711)). With many
    tokens a call, the decoder ran at 1.00 to 1.21 of both baselines on CLDR's texts and qlog's
    records on the N2, an AMD EPYC 9V74 and a 7763. Through `TextReader.next` it ran at 0.79 to
    0.95 of them on those x86-64 CPUs, and at 0.92 of yyjson on CLDR on the N2.
    - What `next` costs past a batch is the handing out. bench-profile on the N2 (run
      43301240988): a CLDR token took 96.1 instructions and 30.6 cycles through `next`, and 74.2
      and 25.5 in a batch. In a caller's loop on aarch64 a `next` is 29 to 31 instructions: two
      assertions, the queue's two counts read from the reader, one of them written back, a bounds
      check, the item's octets, and the caller's switch. The count that one call writes the next
      call reads, so each token waits on a store and a load.
    - `next_items` returns `Error!?[]const Item`: all the tokens the queue holds, one at least, or
      null at the text's end, as `next` returns null there. A caller writes `while (try
      reader.next_items()) |items|` and a loop over `items`, 13 to 15 instructions a token on
      aarch64. The slice lies in the reader, and it stays until the next call, as an item's octets
      in the storage do.
    - A token the queue's loop leaves (decision 76) is handed out alone. The queue is empty then,
      so its first place holds the token, and the queue counts it as handed out: its octets may
      lie in the storage, and a copy of the reader must never hand it out again.
    - `next` stays, and the two calls may take turns: `next_items` hands out what `next` left.
    - Each call holds a copy of claim J10's loop in place and of the loop's two helpers. A
      comptime `Holder` names the copy, and the loop reads no value of it. With one copy for both
      calls, the compiler left the helpers out of line in a program that makes both calls. Each
      call then paid for a long string and for a refill what a program with one call does not.
    - `next_items` has a text of its own for a token the loop leaves, `left`, which repeats the
      end of `next`'s out-of-line part. Where `next` took that function too, the compiler gave
      `next`'s part other code.
    - So `next`'s code is main's. In bench-json's program, 834 of main's 841 functions on aarch64
      and 1,699 of its 1,708 on x86-64 have an instance with the same body. The others build and
      print the report, and no timed candidate reaches them. `next`'s out-of-line part is 3,545
      instructions on aarch64 at both commits, and `next_items`' is 3,558.
    - callgrind on aarch64, with no vector path, a program a call, each loop out of line. CLDR's
      34 texts took 17,226,873 instructions through `next_items` and 18,819,668 through `next`:
      14.6 fewer a token. A text of one string took 5 more through `next_items`: 571 against 566
      at 100 octets, and 2,645 against 2,640 at 2,048. `next` took the same counts at main and at
      this commit.

    **What the runners measured.** A probe came first, at 308faec on a branch: the call with an
    empty slice for a text's end, and bench-json's reader loop over it in place of `next`. Each
    job ran main (39b6cf9) first. Each figure is the probe's speed over main's `next`.
    - The pairs (runs 43348518545 and 43348522361): CLDR ran at 1.080 and 1.081 on the N2, and
      qlog at 1.082 and 1.063. On x86-64, CLDR ran at 1.203 on an AMD EPYC 9V74 and a 9V45, and
      qlog at 1.223 and 1.177.
    - bench-profile on the N2 (run 43348526005): a CLDR token took 80.7 instructions and 28.3
      cycles, from 96.1 and 30.7, and a qlog token 84.2 and 27.6, from 99.4 and 29.4.
    - Against the baselines on the N2, CLDR came level with yyjson, at 0.995 and 0.998 from
      0.923, and qlog passed simdjson, at 1.025 from 0.946 and 0.962. On the 9V45, CLDR stayed at
      0.742 of simdjson and 0.917 of yyjson, since a batch runs below both there.
    - In the 9V74 job's report of the probe, simdjson and yyjson ran CLDR and qlog at 0.60 to
      0.75 of their own speed in that job's report of main, on code no commit changed. That
      report's ratios against them are no evidence.
    - Four hex rows of 1 KiB texts fell on the N2: http/js-1k at 0.870 and 0.860, http/css-1k at
      0.897 and 0.883, http/html-1k at 0.968 and 0.868, and http/json-1k at 0.963 and 0.869. Each
      text is one string, which takes 5 instructions more by the count above. In the form that
      landed they did not fall, as the next list shows.

    The form that landed ran next, at ffd8215, in two pairs whose jobs ran main (f494022) first
    (runs 43362896179 and 43362898828). A report of ffd8215 holds `next_items` beside `next`, so
    each figure below is `next_items`' speed over `next`'s in one report.
    - CLDR ran at 1.082 and 1.079 on the N2, at 1.137 on an Intel Xeon 8573C and at 1.190 on an
      AMD EPYC 9V74. qlog ran at 1.076 and 1.084 on the N2, and at 1.131 and 1.216 on x86-64.
    - No row ran below 0.98 in any of the four jobs. The four hex rows of 1 KiB texts ran at 0.991
      to 1.015 on the N2 and at 0.987 to 1.019 on x86-64, so the probe's fall was its placement.
    - Against the baselines through `next_items`: on the N2, CLDR ran at 1.087 and 1.108 of
      simdjson and at 0.993 and 1.005 of yyjson. On the 9V74, CLDR ran at 0.937 of simdjson and
      1.044 of yyjson, and qlog at 1.101 and 1.029. On the Xeon, CLDR ran at 0.841 of simdjson,
      where a batch runs at 0.873, and qlog at 0.909 of simdjson and 0.990 of yyjson.
    - bench-profile on the N2 (run 43362901192): a CLDR token took 80.8 instructions and 28.4
      cycles through `next_items`, and 96.1 and 30.6 through `next`. A qlog token took 84.2 and
      27.3, and 99.4 and 29.4.
    - Main's candidates against main: through `next`, no row moved in both jobs on the N2. Rows
      of other candidates moved in both jobs there: reymont as a string encoded at 0.959 to 0.979,
      bible.txt at 0.990, and http/css-1m as hex decoded one token a call at 0.973 and 0.960. On
      x86-64, with one job a CPU, a batch decoded CLDR at 0.949 on the Xeon and 0.917 on the 9V74,
      and qlog at 0.945 and 0.957, and the encoder's string rows fell as far as 0.76 on the Xeon.
      Each function those candidates reach has the same body at both commits, as above, which
      decision 20 counts as placement.

    The checks: text_reader_items_test.zig reads each input through `next` and through
    `next_items`, with a reader and a storage each. It requires the same tokens, the same error,
    the same texts and the same octets consumed, over the reader's texts and sequences, 1,500
    seeded corruptions, storages of 0 to 8, 20, 40 and 1,024 octets, and every input the fuzzer
    draws. It requires each token's octets where decisions 74 and 76 place them, a turn of each
    call after the other, and a copy that reads on after a token the loop left. The commit lists
    the mutations.

    The alternatives refused:
    - An empty slice at a text's end: one type less to unwrap, but a caller tests a length where
      `next` gives null.
    - Cuts inside `next`, not built: its assertions and its bounds check are 9 of its 29 to 31
      instructions, and the store and the load a token stay.
    - The loop inline by name in `refill`, in place of a copy for each call: `next`'s out-of-line
      part came to 3,617 instructions on aarch64, from 3,545, and its code was no longer main's.

80. **The decoder's walk takes plain ASCII 64 octets a pass on AVX2, after one block of 32.**
    Ruled by the owner on 2026-11-13, as a probe, from the table at ffd8215
    ([issue 17](https://github.com/c4milo/stdx/issues/17#issuecomment-6852289034)). On 2026-11-14
    the owner ruled that the decoder's walk alone takes it. silesia/reymont as a string decoded at
    0.69 to 0.76 of simdjson's speed on AMD Zen 4 and Zen 5. It decoded at 0.87 to 0.90 on both
    Xeons drawn. It reopens decision 39's refused "The walk at the wider widths too" for this one
    loop, as decision 47 did for the UTF-8 blocks.
    - Why reymont. In bench-json's string, the walk restarts 26,582 times, once after each escape,
      about as often as on silesia/nci (26,533). reymont's runs between escapes vary more: the
      count of 16-octet blocks before a stop has 2.50 bits of entropy, against 1.64 for nci. nci's
      count matches the run before 89% of the time, and reymont's 22%.
    - On an EPYC 9V45, simdjson built without its AVX-512 kernel ran reymont at 0.56 to 0.61 of its
      own speed (draw of 2026-10-10). stdx then ran at 1.07 to 1.09 of it. So the lead was
      simdjson's 64 octets a block.
    - The loop. One block of 32 is stored as it is and classified into a word of 32 lanes. Past
      it, each pass loads two blocks of 32 and stores them. It classifies both into one word of 64
      lanes: one test and one branch for 64 octets. Where fewer octets of input or room are left,
      the 16-octet loop takes the rest.
    - The first block. With the passes alone, text of short runs decoded slower than main on a
      Xeon 6975P-C and an EPYC 7763 (runs 43464690664, 43464704827). nci ran at 0.84 to 0.86,
      canterbury/asyoulik.txt at 0.85 to 0.90, and http/css-1m at 0.89. The null build moved none
      of those rows as far (43464717657, 43464730913). With the first block, a run that ends in
      its first 32 octets pays one load and one test.
    - A first block of 16 was drawn twice, on a Xeon 8573C (43483791171, 43483803369). It decoded
      nci at 0.92, asyoulik.txt at 0.89 to 0.90, and canterbury-large/E.coli at 0.89 to 0.96. No
      job drew both first blocks on one CPU.
    - The decoder alone. The passes gave the encoder's walks nothing on reymont: 0.97 to 1.02 of
      main. They wrote http/js-1m at 0.79 to 0.95 on an EPYC 9V74 (43487612295, 43616673315,
      43616687779). `Walk.take_to_stop` names the passes at compile time. The encoder's walks
      pass false and compile to main's instructions.
    - The passes return an enum. With an optional, LLVM read the result from constants in memory
      and took a jump table at each stop, in every walk.

    What it gave, a batch's decode over main's, in nine runs whose jobs ran main first:
    - EPYC 9V74, four jobs (43487612295, 43616673315, 43616687779, 43625746162): reymont 1.82 to
      1.87, bible.txt 1.74 to 1.77, http/html-1m 1.25 to 1.26, world192.txt 1.22 to 1.23,
      http/js-1m 1.18 to 1.19.
    - EPYC 7763, three jobs (43487600712, 43625761107, 43625768273): reymont 1.18 to 1.19,
      bible.txt 1.45 to 1.46, html-1m 1.26 to 1.29, js-1m 1.18, silesia/dickens 1.14,
      silesia/webster 1.11 to 1.12.
    - Xeon 6975P-C, two jobs (43616680590, 43625753773): reymont 1.14 to 1.16, html-1m 1.18 to
      1.21, js-1m 1.10 to 1.11, bible.txt 1.10.
    - `TextReader.next` moved as a batch did on each string row, since it takes the same walk.
    - reymont leaves every table's list of losses to the baselines on the three CPUs. Over
      simdjson, it decodes at 1.34 to 1.37 on the 9V74, from 0.73 to 0.74. It decodes at 1.03 to
      1.04 on the 6975P, from 0.90, and at 1.49 to 1.51 on the 7763, from 1.27.

    What it costs, the rows below main in every job of a CPU:
    - 9V74: asyoulik.txt 0.87 to 0.88, css-1m 0.88 to 0.89, plrabn12.txt and dickens 0.92 to 0.93,
      json-1m 0.93 to 0.97, alice29.txt 0.94, nci 0.95, samba 0.97. The null build's one job there
      put those rows at 0.97 to 1.01 (43625781498).
    - 7763: asyoulik.txt 0.94 to 0.98 and nci 0.97 to 0.98. The null build put them at 0.93 to 0.94
      and 0.98 (43616695085, 43625788040).
    - 6975P-C: asyoulik.txt 0.90, lcet10.txt 0.91 to 0.92, dickens 0.92 to 0.93, samba and json-1m
      0.94 to 0.95, css-1m 0.95 to 0.96, alice29.txt and nci 0.96 to 0.97. The null build's one job
      put them at 0.97 to 1.06, and css-1m at 0.91 (43616701751).
    - On the 6975P the hex rows moved both ways in a batch, 0.76 to 1.36. Through
      `TextReader.next`, which takes the same walk, they stayed at 0.97 to 1.01.
    - Each row that falls against main still leads every baseline. In the decoder-only form's four
      jobs, the least lead is samba's over simdjson on the 6975P: 1.06.
    - The null build's job on an EPYC 9V45 put the string rows at 0.91 to 0.96, and bible.txt at
      1.08, on code that never runs (43625774871). So it says nothing about placement. No job drew
      the 32-octet form on a 9V45 or a Xeon 8573C.
    - On aarch64 the bench program's 845 functions are main's, each at its offset in its 64-octet
      line. Only the decoder's walk in the AVX2 variant object names the passes. Every other
      target, every x86-64 CPU without AVX2 and every encoder walk keep the 16-octet loop.

    The checks: string_walk_ascii_test.zig requires the 16-octet and the 32-octet walks to give the
    same octets and stops. It tries a stop at every lane of three passes, and inputs and rooms
    around a pass's edge. It tries seeded runs between escapes, and a run of 257 passes. A test in
    string_walk.zig requires the first block to move past all its octets where none ends the run.
    The commit lists the mutations.

    The alternatives refused:
    - The passes alone: the text rows above.
    - A first block of 16: its 8573C rows above.
    - The passes in the encoder's walks: no gain on reymont, and js-1m fell.
    - An optional result: a jump table at each stop.

81. **bench-json times a dependent's two message shapes, and serde_json writing them from Rust
    types.** Ruled by the owner on 2026-11-14 ("Short strings first", then "Add a Buffa-shaped
    baseline" and "Land them"). On a Neoverse N2, a dependent's JSON encode trailed Buffa's on
    objects of short string members, at 0.89 of its speed, with 12% to 17% of its cycles stalled
    in the back end. Its samples put the cycles in `TextWriter`'s token step.
    - The workloads. "messages: 11 string members" holds 4,000 objects of 11 short string
      members. "messages: 50 nested objects" holds 400 objects nested 50 deep, each with a label,
      a value and a child. bench-json and its profile take both, and `TextWriter`'s methods write a
      member's name and its value in one `member_*` call.
    - The typed table. bench-json's serde_json baseline writes from tokens, a cost a typed caller
      does not pay. Buffa serializes Rust types. So a last table, "Messages against serde_json's
      typed code", times `TextWriter`'s methods beside serde_json writing the same messages
      from Rust structs. It uses `serialize_struct` and one `serialize_field` a field, as serde's
      derive generates. Both must write the same octets.
    - What it showed (runs 43654495501, 43654501495). On the N2, the methods wrote the strings
      shape at 1.55 to 1.60 times typed serde_json's speed, and the deep shape at 1.56 to 1.62. On a
      Xeon 6975P-C they wrote them at 1.59 to 1.60 and 1.71 to 1.74. Against the token baseline,
      the methods ran at 2.82 to 2.98 times serde_json on the strings shape and 2.35 to 2.78 on
      the deep one. So stdx's share of a message costs less than Buffa's whole serialization.
    - The rows are new in the loss lists: through `TextWriter`'s methods, the deep shape ran at
      0.90 to 0.91 of simdjson on the 6975P.
    - A probe of the suspected cause: each method loaded `output.len` and `len` as one load pair,
      where the method before stored `len` alone. With `len` read alone, the methods' rows moved
      1.4% to 2.3% on the N2 (runs 43648394226, 43648402113), not past the spread in both jobs, and
      the N2's counters moved no more (43648383354, 43648388947). It does not land.
    - The pairs against main (43657147834, 43657154259): on aarch64, 839 of the bench program's
      845 functions are main's, 569 of them at another offset in their 64-octet line. The six
      others are the harness's, and no library function is among them. So a row that moved in both
      jobs, such as samba as a string one token a call on the N2 at 0.91, moved with placement.

82. **`TextWriter` writes an empty object or array in one call.** Ruled by the owner on
    2026-11-15 ("Price the tree", "empty_object alone", then "Keep them"). It reopens the owner's
    ruling of 2026-11-11 that braces stay. A dependent's tree message is 341 objects, of which 256
    are empty, and it encoded at 0.48 of Buffa's speed. In bench-json's typed table (decision 81),
    `TextWriter`'s methods wrote the tree at 0.84 to 0.96 of serde_json's typed code on the
    Neoverse N2, and at 0.90 to 0.93 on an EPYC 9V74 (runs 43667096477, 43667102743).
    - The workload. "messages: a tree of 341 objects" holds 300 trees of depth five, node `i`'s
      children at 4i+1 to 4i+4. serde_json's typed code leaves an empty repeated field out, as
      serde's derive does for a field marked `skip_serializing_if`.
    - Why a call less. A method call took about 70 instructions on the tree, nearly all of it the
      token's contract: the grammar's place, the depth limit, the separators, the room and the
      write-back. With claim J11's runtime safety checks off, the tree took 3% to 4% fewer
      instructions on aarch64, so the checks are not the cost. The number of calls is.
    - The calls. `empty_object` and `empty_array` write `{}` or `[]` as one value, at any place a
      value goes (RFC 8259 §4, §5). The token loop's step writes the two octets as the literal path
      writes `null`, and opens no container, so it writes no bit of the container stack. Past the
      output's room or at the depth limit, the checked path writes the opening and its end, so a
      refusal or `error.NoSpaceLeft` is the one the two calls give.
    - The price on aarch64 (callgrind, ReleaseSafe): the tree took 46,382 instructions an encode,
      from 59,503 through `begin_object` and `end_object`.
    - bench-json's methods candidate writes each empty container in one call, as a caller that
      knows it is empty writes it.

    What it gave, against the tree's commit before it (runs 43678680847, 43678686331):
    - Through `TextWriter`'s methods, the tree wrote at 1.26 to 1.29 of its speed on the N2, and
      at 1.39 to 1.41 on an EPYC 9V74 and a 7763.
    - Against serde_json's typed code, the tree wrote at 1.14 to 1.18 of its speed on the N2, at
      1.16 on the 9V74 and at 1.24 on the 7763.
    - On the N2, CLDR's texts through the methods wrote at 1.03 to 1.04, and qlog's records at
      1.02, in both jobs. On x86-64 no other row moved past its spread in both jobs.
    - On aarch64, 852 of the bench program's 853 functions are the base's, and the one other is
      the bench's methods loop. So silesia/reymont as a string through the methods, at 0.96 to 0.98
      on the N2, moved with that loop's placement.
    - The first pairs (43674612420, 43674617437) had the methods loop test every token for an
      empty container. CLDR and qlog then wrote at 0.95 to 0.99 of the base on the N2 and a Xeon
      6975P-C, with every library function the base's. Only an opening's arm now reads the next
      token.

    The checks: text_writer_empty_test.zig writes each text through the methods, each empty
    container in one call, and through the checked path, in both framings and in every room. After
    each call it requires the same octets, the same error and the same state, the container stack
    compared below the depth. It runs fixed texts, a container at the depth limit, 300 seeded
    texts and every text the fuzzer draws.

    The alternatives refused:
    - Each method's step compiled for each framing, chosen by one test: 5% fewer instructions on
      the tree, but the deep shape wrote at 0.96 of its speed on the N2 in both jobs, and the
      strings shape at 0.97 to 0.98 on x86-64 (runs 43668082750, 43668089875).
    - The step's runtime safety checks off for `TextWriter`: 3% to 4% on the tree, against decision
      17.
    - No new call, the tree at the speed above: the owner kept the calls.

83. **stdx is licensed under the Apache License, Version 2.0.** Ruled by the owner on 2026-11-19,
    after a pass over the README found that stdx had no license, in the tree or in its history.
    Without one, nobody may use or copy it.
    - `LICENSE` holds the license's text as the Apache Software Foundation publishes it,
      unmodified: 201 lines, with the SHA-256
      `c71d239df91726fc519c6eb72d318ec65820627232b2f796219e87dcf35d0ab4`.
    - `build.zig.zon` lists `LICENSE` in `.paths`, so each copy of the package carries it. Section
      4 of the license requires a copy with each redistribution.
    - The README names the license.
    - The oracles, the baselines and the corpora keep their own licenses. stdx fetches them for
      `tools/` and `bench/` and never ships them (decision 8).

    The alternatives refused:
    - The MIT license, which Zig and most Zig packages use, and which grants no express patent
      license.
    - Both licenses, at the dependent's choice.
    - No license.

84. **Line coverage, counted by pepegrillo's engine, is the README's badge.** Ruled by the owner on
    2026-11-20, who asked for a coverage badge from pepegrillo's tool.
    - `zig build coverage` builds every module's unit tests in Debug with LLVM and runs them under
      kcov 43, through pepegrillo's coverage engine (`tools/coverage.zig`). It prints the share of
      each module's lines that its tests run, and the total.
    - Zig compiles only the functions that code references, so a function that no test references
      has no line to count. The share is of the lines the tests compile.
    - The `coverage` job of `.github/workflows/main.yml` builds kcov from its release, pinned by
      SHA-256, and runs the step on `ubuntu-26.04`. On main, it writes the total as a shields.io
      endpoint to the orphan `badges` branch, which the README's badge reads.
    - That job alone may write to the repository, and only its badge step holds the token.
    - It is a report, not a check: no share fails the build, so it stays out of `tools/ci.sh`. It
      counts the x86-64 paths alone; the aarch64 paths run in the tests of the aarch64 runner.

    The alternatives refused:
    - A fixed number in the README, which drifts from the code after each change.
    - A floor that fails the build, before the first totals show where one belongs.

85. **The README's charts of stdx's speed, drawn from committed reports.** Ruled by the owner on
    2026-11-19, who asked for charts in the README, as the sibling repositories have.
    - `tools/charts.py` draws one SVG for each benchmark and architecture under `docs/images/`, from
      the reports `bench/charts.txt` names. The owner chose Python over a Zig program. `--check`,
      which `tools/ci.sh` runs, fails when a committed chart differs from what its reports draw.
    - The charts cover DEFLATE, Zstandard and brotli, JSON, and the checksums with base 64. The
      first draw from the first runs on Ubuntu 26.04, at main's commit 0dd2e97.
    - A bar is stdx's speed in multiples of the baseline the panel's title names, in the same row
      of the same job (entry 20). The bar panels of a chart share one logarithmic axis, from 0.25
      to 4 at most, and a bar past an edge ends in an arrow.
    - Each other library keeps one figure and one color across a chart: stdx blue, the baseline at
      1 black, the others a triangle, a square and a down triangle. Each legend names each
      library's version, from its report.
    - A row is level when its ratio lies inside the noise: the two cells' spread combined, or half
      the range of the jobs, and never less than 0.5%. Each title counts the rows ahead, level and
      behind. A row marked † repeats a file the branch predictor learns (entry 45).
    - A checksum's bar is the path the report names as the one the CPU runs, since a caller gets
      that path.
    - An encoder's panel is its speed-size frontier: each library's levels, their speed against
      the baseline's middle level and their ratio. The title names each stdx level that another
      library's point beats in both.
    - Several jobs on one CPU model draw their median, with a line from the lowest job to the
      highest.
    - The regex chart, added on 2026-11-21 with entry 86's benchmark, is drawn by
      `tools/charts_wide.py`, and `tools/charts_wide_test.py` tests its rules. Two reviews of its
      method, by a software engineer and by a data scientist, found that it misstated results. A
      review by a staff data scientist found more on 2026-11-22, and the owner ruled the same day
      to fix them. The chart draws by these rules, for this chart alone:
      - It draws one CPU model: the model that most of its reports name, and on a tie the model
        of the first report. It refuses a report that names no model, and a model of fewer than
        5 jobs. Each other model's median stands as a small diamond, and the notes name each row
        that falls on the other side of 1 there.
      - A row's bar is the median of the jobs' ratios of stdx over Rust's crate, and a dot
        stands for each job, so two groups of jobs show as two groups of dots.
      - A row's whisker is an interval of that median: the jobs' k-th lowest to k-th highest
        ratio, with k the largest that holds the median at 95% confidence by the sign test.
      - A row is ahead or behind where its interval lies above or below 1, level where it holds 1
        and lies inside 5% of 1, and unclear where it holds 1 and reaches past 5%. A difference
        inside 5% is one the chart calls too small to matter, and each count still says how many
        of its rows ahead or behind lie inside 5%.
      - The axis is stdx over Rust's crate alone: logarithmic, with ticks at powers of 2. The
        other libraries stand in columns of numbers at the right, with a dash where a library
        has no speed.
      - A count names rows and patterns, since one pattern on two texts is two rows. A geometric
        mean says that it is over these rows. The compile panel's rows are shorter, and its title
        names what each library times.
      - The notes print the most that stdx differed from itself timed again in one job.
      - A row ahead or behind whose interval lies inside 5% of 1 is drawn lighter, in its bar and
        in its mark in the column of numbers, and a shaded band marks 5% of 1 on each panel. The
        owner ruled it on 2026-11-23, after a staff data scientist's review found such rows in the
        color of rows far past 5%: about a fifth of each chart's rows. The verdicts stay as above.
      - A `\|` in a cell stays in the cell.
      - The chart stands in the README's regex section, by the owner's ruling of 2026-11-22: the N2's
        chart, and the x86-64 chart in a details block that names its CPU model.
      - Each image of a chart in the README and in `docs/benchmarks.md` takes the chart's title as
        its alt text, and `docs/benchmarks.md` lists the verdicts of each panel. `tools/charts.py`
        writes both, and `--check` fails where a page differs (2026-11-23). A review found the
        README's own counts, written by hand from the range of the jobs, at odds with its charts:
        24 of rebar's searches ahead in the text, and 25 on the chart. Each alt text held about
        2,200 characters, which a screen reader reads whole.
      - The held-out set of entry 86 draws on a chart of its own, `regex-rebar`, by the same rules,
        with Go's column alone at the right: the owner asked on 2026-11-22 to chart rebar's
        results, and a reader keeps the tuned rows and the held-out rows apart. From design §8
        part 22n, stdx is tuned on both sets, and the chart's notes say so (entry 86).
      - rebar's other benchmarks draw on a chart of their own, `regex-rebar-others`, by the same
        rules, a panel for each folder of rebar's definitions. By the owner's ruling of 2026-11-23,
        which asked for a chart that is fair and objective, it is the README's regex chart: no work
        on stdx has measured its rows (entry 86). The two charts of tuned rows move to
        `docs/benchmarks.md`. One change was made for one of its rows: the bytes mode, judged on an
        answer and on no speed, and the README says so beside the chart (2026-11-24). The owner
        then ruled to tune stdx on the set, so the README also says which runs came before that
        work, and that later runs show tuned rows (entry 86).
      - Entry 88 moves each chart from the README to the README of its module's folder, with
        what this entry and entry 86 require beside it, by the owner's ruling of 2026-11-25.

      What the rules before did, which these replace:
      - The whisker ran from the lowest job to the highest. That range widens as jobs are added,
        so more jobs gave more rows called level.
      - A band of at least 5% around 1, and the measure of stdx against itself, called level a
        row of ten jobs that were each 3.6% to 4.4% behind. They also called level a row of two
        groups of jobs, at 0.71 to 0.73 and 0.92 to 0.95, both behind.
      - The band came from stdx timed against itself in one job, which agreed to 0.1%, where two
        jobs on one model differed by 30%. The variance between jobs is what a verdict needs.
      - One axis of 2^22 held every library, so a loss of 15% to Rust's crate took a few pixels.

      The alternatives refused:
      - A bootstrap interval, whose draws need a seed for `--check` to repeat byte for byte, and
        which says no more than the sign test at 5 to 10 jobs.
      - The lowest and highest job as the interval, for the reason above.
      - Patterns that nobody tuned against, in this change. They change the benchmark, so they
        are a step of their own: https://github.com/c4milo/stdx/issues/44.
      - The margin in the verdict, which the review of 2026-11-23 proposed: a row ahead or behind
        only where its whole interval lies past 5% of 1. It calls level a row of ten jobs each
        3.6% to 4.4% behind, the case that the rules of 2026-11-22 replaced. The owner kept the
        verdicts, and chose the band and the lighter bar.

    - Amended by the owner on 2026-11-26: each release draws the charts again, and marks what
      changed since the previous release. The owner asked for a branch `charts`, as connect-zig
      keeps, and for marks that show whether stdx became faster or slower at each release.
      - The bench workflow runs on each release tag, and when a person names a tag in its
        `release` input. It runs each benchmark on both runners: one job for each codec, and 18
        for the regular expressions, as `bench/charts.txt` names (`tools/bench_release.py`).
      - Once every job passed, `tools/charts_release.py` draws each chart. Then
        `tools/charts_release.sh` attaches the charts, a page and an archive of the reports to the
        release. It writes the same files as the one commit of the branch `charts`, and adds a
        section of counts to the release's notes. With `release`, the `reports` input names an
        earlier run for that tag. No job measures, and the charts are drawn again from that run's
        reports with the tools of the workflow's commit: a failure of the drawing costs minutes,
        and not the 48 jobs again.
      - A previous release with no archive, as `v0.3.0` is, may still compare. A run made before
        2026-11-27 measured the previous release first in each job, on the same machine, as
        `base-report.md`. A base report stands in for the archive when it names the previous
        release's commit, and the notes and the page say that the same jobs measured it.
      - Each chart compares with the same chart drawn from the previous release's archive of
        reports, as connect-zig compares its charts. Two runs on different CPU models do not
        compare: such a chart marks nothing and says so. The arm64 runner gives a Neoverse N2 to
        each job, and the x86-64 runner gives one of several models.
      - A row's change is its ratio at the release over its ratio at the previous release: the
        median of the jobs for the regex charts. A row is faster or slower when the change is 5%
        or more and passes the noise of both releases: the spread of a row's cells, or the half
        width of its interval (`tools/chart_change.py`).
      - A faster row's name ends with a green ▲ and the change, and a slower row's with a red ▼. A
        dashed line marks the row's ratio at the previous release. A change of two times or more,
        either way, is a multiple, as ▲27,000×, and a smaller one a percentage, as ▲20%: a search
        that reads only a text's end can run thousands of times as fast as one that reads all of
        it.
      - Each page on main shows each chart from the branch, with an alt text that names the chart
        and the runner, and no page on main gives a count (`tools/chart_docs.py`). The branch's
        `benchmarks.md` lists each panel's verdicts, and the release's notes list the rows that
        changed. This replaces the rule of 2026-11-23 that each alt text holds the chart's title,
        and the lists of `docs/benchmarks.md`.
      - A release's reports stay with the release and on the branch, not under `bench/results/`.
        `docs/images/` and the committed charts go.

      The alternatives refused:
      - The previous release measured again in each job, which the owner chose first the same
        day. It marks every chart, x86-64 included, at twice the runner time. The owner then chose
        connect-zig's way.
      - Values of a file of their own, as connect-zig keeps. The archive of reports holds the
        same numbers, and the next release draws the previous chart from it.
      - A pull request to main after each release, with the new counts. It keeps the counts on
        main, and costs a merge for each release.
      - 6 or 10 regex jobs. The x86-64 chart needs 5 jobs on one model, and the runners split the
        jobs over models.

    - Amended by the owner on 2026-12-03: the `utf8` module's README shows a chart of its own,
      `utf8`, as the README of each other module with a benchmark shows one. The owner asked for
      it after the charts of run 46995678762, which entry 38 records.
      - It draws the section "UTF-8 validation against simdutf" of bench-json's reports: `is_valid`
        at the width the runner's features pick, in multiples of simdutf's `validate_utf8`, a row
        for each file.
      - The release's json job writes that section, so the chart costs no job. The json chart
        leaves the section out.
      - `bench/charts.txt` names the chart, and `tools/charts.py` draws it as a panel of files.
        `tools/chart_docs.py` requires its images in the module's README and in
        `docs/benchmarks.md`.

    - Amended by the owner on 2026-12-04: each chart names the version and the commit it
      measured, on the image itself. A reader could not tell which release a chart measured. The
      subtitle named the run and the commit, and no version. colibri, connect-zig and paila use the
      same form.
      - The first line under each title is `stdx <version>, commit <commit>`, as
        `stdx v0.6.0, commit 0dd2e97`, in the subtitle's font. A run past a tag names the tag and
        the count of commits after it, as `stdx v0.6.0+4, commit 1a2b3c4`. The line of the runs no
        longer names the commit, so the commit shows once.
      - The version comes from the measured checkout, not from the drawer's. `bench/run.sh` writes
        a row `Version` into each report's table of fields, from `bench/version.sh`:
        `git describe --tags --match 'v[0-9]*'` with `-<n>-g<hash>` written as `+<n>`, or
        `unknown` when no tag is in the history.
      - `tools/charts.py` and `tools/charts_wide.py` read it. The jobs of a chart must name one
        commit and one version. A report from before this amendment names none, and the chart takes
        the release that `tools/charts_release.py` draws. A chart exits when it has no version, or
        when the reports' version is not that release.
      - `tools/charts_version_test.py` checks the line, the refusals and `bench/version.sh`.
        `tools/ci.sh` runs it.

      The alternative set aside:
      - The version in the title. The titles already carry each chart's subject and runner, and
        the four projects put the version in one place.

    - Amended by the owner on 2026-12-07: a margin of 5% on each chart of `tools/charts.py`. A
      review of the charts by a data scientist found that a chart of one job called a row ahead
      or behind past 0.5%. One job's spread does not hold the variance between jobs and between
      CPU models, so two jobs on one model could give two verdicts. The owner ruled through the
      question prompt, and chose the recommended answer:
      - A row is level when its ratio lies inside 5% of 1, from 1/1.05 to 1.05, or inside the
        noise where the noise is wider. A row is ahead or behind only past both.
      - Each chart states the margin in its legend. The regex chart keeps its own rule above.
      - The alternative refused: the noise alone, as before.

    The alternatives refused:
    - A Zig program, which the owner judged too large for the task.
    - One axis for each panel, which makes two panels of one chart look alike at different scales.
    - The fastest checksum path, which a caller may never run.

86. **A `regex` module: regular expressions matched in time linear in the text, in memory the
    caller gives.** The owner asked for it on 2026-11-21: a safe and efficient engine in the manner
    of Google's RE2, built on what the papers say makes one fast and safe. Proposed the same day,
    with the module's first step built (design §8 step 22). The owner ruled on three of its
    questions the same day, and "What the owner ruled" holds them. The parts under "What waits on
    the owner" are not settled. It amends entries 1, 6 and 13, as entry 27 did for `json`.

    **Why an engine of this kind.** A backtracking matcher tries one alternative at a time, and
    some patterns make it try a number of paths exponential in the text.
    - Davis, Coghlan, Servant and Lee (ESEC/FSE 2018) found a pattern with super-linear matches in
      13,018 of 375,652 npm modules, 3%, and in 705 of 72,750 PyPI modules. About three in four of
      those patterns were quadratic and not exponential, so a matcher must be linear, not only
      sub-exponential.
    - Staicu and Pradel (USENIX Security 2018) reached 339 of 2,846 live web sites through such
      patterns, with inputs the size of an HTTP header.
    - Cloudflare lost 27 minutes of service on 2 July 2019 to one pattern on PCRE, and Stack
      Overflow 34 minutes on 20 July 2016 to one pattern over 20,000 spaces. Both post-mortems
      name the backtracking.
    - Thompson (CACM 1968) holds every alternative at once and takes each character one time: a
      program of m instructions costs at most m steps a character. Cox's three articles (2007,
      2009, 2010) describe RE2, which is built on that bound and refuses the syntax that breaks it.

    **Where.** A module of its own, `regex`, exported by name. It imports `codec`, for the checked
    reader a pattern is read through and the classes of a refusal, and `utf8`, for a pattern's
    characters (design §3). No module imports it. Every non-negotiable holds: no heap, no I/O, no
    clock, and a call that takes its text in pieces.

    **UTF-8 in one place.** A module of its own, `utf8`, holds RFC 3629 for `json` and `regex`
    both, by the owner's ruling of 2026-11-21. It imports nothing, as `checksum` does.
    - It holds the validator that entry 28 proved, as `utf8.Validator`, with `character_len`,
      `encoded_len`, `encode` and `encoded`, each as `json` had it, and UTF-8's constants. `json`
      takes its UTF-8 constants from it and keeps their names.
    - `decode` is new: the code point of one character that the caller checked. `regex` reads a
      pattern through `character_len` and `decode`, where it had a decoder of its own.
    - `regex` keeps what only it needs, in `utf8_ranges.zig`: a range of scalar values cut into
      sequences of octet ranges.
    - `json`'s kernels of the variant objects check UTF-8 too, so `build/variants.zig` gives each
      such object the module, built for the object's own target.
    - A commit scope holds letters and hyphens, so the module has no scope, as `base64` has none.
    - Refused: the code in `codec`, which every codec imports and no codec needs it; and an edge
      from `regex` to `json`, which makes a matcher depend on a JSON decoder.

    **Unicode's tables, built on 2026-11-22 by the owner's ruling of that day (design §8 step 22,
    part 22e).** A module of its own, `unicode`, holds Unicode 17.0.0's general categories,
    scripts and simple case folding. Go 1.27.4's regexp holds the same version.
    - `tools/unicode/unicode_tables.zig` writes `src/unicode/unicode_tables.zig` from four files of
      the Unicode Character Database, which `tools/unicode/ucd/` holds unmodified, and `zig build
      test` fails when the file differs from what they give. The file is committed, as brotli's
      tables are, so a dependent's build runs no tool. The lint's file-length and magic-numbers
      rules leave it out by its basename.
    - `property(name)` gives the ranges of a General_Category value, LC, a group of one letter, a
      Script, or Any, ASCII or Assigned (UTS #18 RL1.2 and §1.2.5). A value has every name
      PropertyValueAliases.txt gives it, and a Script its long name alone.
    - A name compares by UAX44-LM3 (UAX #44 §5.9.3), with two narrowings that Go's regexp makes
      too. The space is the one whitespace that does not count. An `is` before a name counts, as
      UTS #18 §1.2.4 allows.
    - `simple_fold` gives the next code point of an orbit: the code points that fold to one code
      point under CaseFolding.txt's statuses C and S (UTS #18 RL1.5). `images` gives the next code
      points of a range's code points as ranges, for a caller that folds a class.
    - `unicode` names `utf8` as `unicode.utf8`, as Zig's `std.unicode` holds UTF-8 and Go's
      `unicode/utf8` sits under `unicode`. That adds one edge, `unicode` to `utf8`, and `utf8`
      stays a module of its own.
    - The alternatives refused: the tables in `utf8`, which `json` imports and needs none of; the
      data files parsed at comptime, which costs each dependent's build a parse of 600 KB of text;
      and the groups of one letter joined at each call, which takes storage from the caller for
      ranges the tables can hold.
    - `regex` takes the tables, by the owner's rulings of the same day:
      - `\p{name}`, `\P{name}`, `\pL` with one letter, and `\p{^name}`, as RE2 writes them, in a
        class and out, for every name `property` takes. A `\p` that names nothing is
        `InvalidProperty`, which replaces `UnsupportedProperty`.
      - `(?i)` folds by the orbits past ASCII too, and `UnsupportedCaseFolding` is gone. Each item
        of a class is folded before it is negated, and the class's `^` negates the folded items,
        as Go's regexp folds a class, so `(?i)[\W]` holds no `k`. `(?i)k` matches the Kelvin
        sign, and `(?i)s` matches `ſ`, as in Go.
      - `class_ranges_max` is 2,048. The parser keeps one set, and builds each class in it. An
        item is added, folded and negated at the set's end, so no item takes a second set.
      - The set's storage is the pass's: none for a pattern with no `[` and no `\`, 64 ranges for
        another, and 2,048 when a class does not fit in 64, which reads the pattern again.
        ReleaseSafe writes each octet of a set it declares, so a set of 16 KiB in each pass made
        a compile half as fast (design §8 part 22e, its compile cost).
      - `ScalarRange` is `unicode.Range`, so a class takes a property's ranges as they are.
      - The alternatives refused: 1,024 ranges, which leave little room past the 831 of
        `[\p{L}\p{M}\p{N}\p{Pc}]`; and a slice of ranges the caller gives in `Options`, which adds
        a public name.
      - A class compiles each UTF-8 sequence of each range as an alternative of its own, so `\pL`
        takes 7,350 instructions. RE2 and Rust's regex share the sequences' common suffixes,
        which is a claim of its own (https://github.com/c4milo/stdx/issues/43).

    **The syntax.** RFC 9485 §3's grammar, the IETF's interoperable regular expression, with these
    forms of RE2's syntax beside it. Each refusal cites the section that does not hold the pattern.
    - Added: the anchors `^`, `$`, `\A` and `\z`; `\b` and `\B`; capture groups and `(?:...)`; a
      `?` after a quantifier, which makes it lazy; the flags `i`, `m`, `s` and `U`, as `(?i)` and
      `(?i:...)`, with `-` to clear; `\d`, `\s`, `\w` and their negations, ASCII alone as RE2's
      are; `\xHH`, `\x{H...}` with any count of digits, `\a`, `\f`, `\v`, and a `\` before any
      ASCII punctuation.
    - Added by the owner's ruling of 2026-11-21, each as RE2 reads it:
      - A class named inside a bracket expression, `[[:alpha:]]`, and its negation,
        `[[:^alpha:]]`. The names are RE2's fourteen, and each holds ASCII characters alone.
      - A `]` that comes first in a class, or first after the `^` of a negated one. It stands
        for itself: `[]a]` holds `]` and `a`.
      - A `-` in a class that starts no range. It stands for itself: `[a-b-c]` holds `a`, `b`,
        `c` and `-`, and `[\d-z]` holds the digits, `-` and `z`.
      - An octal escape: `\0` with at most two octal digits after it, or a digit from 1 to 7
        with one or two octal digits after it. A digit from 1 to 9 with no octal digit after it
        is a backreference.
    - Refused as unsupported: a backreference and a lookaround, which no automaton of a fixed
      size matches.
    - Named groups, built on 2026-11-22 (design §8 step 22, part 22c): RE2's `(?P<name>re)` and
      `(?<name>re)`, each a group as `(re)` is. A name holds letters, digits and `_`, as Go's
      regexp takes it, and at most `group_name_len_max` octets. A pattern names at most
      `group_names_max` groups, and no two alike. `compile` copies the names into
      `Options.names`, storage the caller owns, and `Program.group_index` gives a name's group.
      With no storage, `compile` checks the names and keeps none. `(?P=name)` is a backreference,
      and stays refused.
      - The alternatives refused: names that point into the pattern, which would make a program
        live as long as its pattern; and a table of names in `Program`, some 9 KiB in every
        program for names that few patterns hold.
    - Refused as RFC 9485 §3 refuses them, where RE2 takes them: a `]` or a `}` with no `\`
      before it and nothing to close, a `{` that starts no quantifier, and a `[` inside a class
      that starts no named class. Each can be taken later with no change to a pattern that
      compiles today.
    - A second quantifier is refused, as RFC 9485 §3 refuses it. Go's regexp refuses it too.
    - A `.` is any scalar value but a line feed, as in RE2. RFC 9485 §5.3 maps its own `.` to
      `[^\n\r]`, so a caller that holds an I-Regexp writes that class.
    - A form of RE2's that RE2's own tests hold and stdx refuses: `\C`, one octet of any value,
      which Go's regexp refuses too.

    **What a match is.** The match a backtracking matcher finds first, RE2's leftmost-first: it
    starts at the first octet where any match starts, and among the matches there it is the one
    the pattern's order prefers. A text is octets. A pattern's scalar values match their UTF-8
    (RFC 3629), and an octet that is not UTF-8 matches nothing. No match starts before a
    continuation octet, so no match cuts a scalar value in two. RE2 itself reports an empty match
    between the octets of one scalar value; Go's regexp and Rust's regex do not, and stdx follows
    them.

    **Bytes, by the owner's rulings of 2026-11-24.** `Options.encoding` takes `.bytes` beside
    `.utf8`, which stays the default. A program of `.bytes` reads bytes with no Unicode, as Rust's
    regex crate does with Unicode off.
    - The pattern stays UTF-8, and a character past U+007F in it matches its UTF-8.
    - `.`, a class and an escape such as `\xE9` each take one byte, UTF-8 or not. So `.` takes
      any byte but a line feed, and `[^a]` any byte but `a`.
    - A byte past 0x7F has no case and no class. `(?i)` folds ASCII alone, so `k` takes `K`
      and no Kelvin sign, and `\xE9` takes no 0xC9.
    - Refused, as `error.UnsupportedUnicode`: an escape past `\xFF`, which names no byte; `\p`
      and `\P`; and a character past U+007F in a class, which is more than one byte.
    - A match may start before any byte. `Program.encoding` holds the encoding, and each engine
      reads where a match may start from it.
    - The reason: the owner ruled it a gap that no mode of stdx took a byte that is not UTF-8.
      rebar's harness also runs Rust's crate in its mode with no Unicode, and RE2 in its Latin-1,
      wherever a benchmark leaves `unicode` off: 189 of the 238. Without a mode of its own, stdx
      ran UTF-8 there, and differed on `unicode/compile/match-every-line-ascii`, where `.` must
      take a byte that is not UTF-8.
    - The alternatives refused:
      - RE2's Latin-1, which reads each byte of the pattern and the text as the character
        U+0000 to U+00FF of its value. It gives a byte past 0x7F the case and the classes of a
        Latin-1 letter: `(?i)\xE9` takes 0xC9, and `\pL` takes 0xE9. Text today is UTF-8 with
        stray bytes, rarely Latin-1, and there a UTF-8 letter in a pattern reads as two
        Latin-1 characters. rebar records one count for RE2's Latin-1 and Rust's mode on each
        benchmark that leaves `unicode` off, so the choice changes no count it holds stdx to.
      - Rust's `(?-u)`, a flag that a pattern sets from inside, which RE2's syntax does not hold.
      - `\C` in UTF-8, which would cut a scalar value in two.

    **The program.** `compile` reads a pattern into instructions in storage the caller gives.
    - It is Thompson's automaton in Pike's instruction form: a range of octets, a split with a
      preferred branch, a save of a capture slot, an assertion, and `match`.
    - A scalar value past U+007F is a sequence of octet ranges, as RE2 compiles it, so one
      program runs on octets and no matcher decodes UTF-8.
    - A node of a class is one `ranges` instruction, by the owner's ruling of 2026-11-23: it
      takes an octet that one of the `range` instructions after it takes, in ascending order and
      apart, and goes on from that range. A matcher, the DFAs, one-pass and the backtracker keep
      one thread at the node, where a split of each range kept one thread for each range: `[^ ]`
      held ten. Each engine finds the range by `program.step`, which reads the first
      `ranges_scan_len`, 4, ranges in order and halves the rest. Rust's crate keeps such a node as
      one state with its ranges, a sparse state of its NFA, and reads them in order.
      - A run of like octets lands in one of the first ranges, so the core predicts the branch
        and reads the next instruction before the range's ends are read. Halving makes each read
        wait on the one before: one-pass's run took 17 ns an octet of `[^;]+`, whose node holds
        10 ranges, with four reads in a chain (design §8 part 22n).
      - The forward automaton of a class of many ranges (`syntax_atom_utf8.zig`) writes each
        node this way: two sequences that share the octets before a node take apart octets there.
      - A class of two sequences or more whose first ranges stand apart is one node, each range
        going on to the rest of its sequence (`syntax_atom_ranges.zig`): `[^ ]`, `.`, `[A-Za-z_]`,
        and in bytes `[^u-z]`. Two single octets keep their split, which claim R2 reads as a
        letter in either case, as `(?i)a` writes it.
        - Amended by the owner's ruling of 2026-11-25 (design §8 part 22q). The node held three
          sequences or more, so a class of two kept two threads. On rebar's
          `huge-ascii-nosuffixlit`, whose DFAs give up, the matcher ran at 3.3 MB/s and Rust's
          crate at 11. With one thread for each `[^u-z]` it runs at 6.4 to 6.8 MB/s.
        - The wider form, every pair a node with claim R2 reading a node of two single octets,
          lost: it changes claim R2's code and its rule for no row that needs it.
      - Read back, sequences that end in continuation octets overlap: `[D0][80-8F]` and
        `[D1][80-BF]` both start from `80-8F`. Such a node keeps its ranges joined by splits, as
        Rust's crate keeps it by default (regex-automata 0.4.19, `Config::shrink`). Cut into apart
        pieces whose shared targets are joined, the reverse automaton of `\p{L}` took 8,765
        instructions or more where its ranges joined by splits take 1,771, and `\p{L}{8,13}` took too
        many for its reverse DFA to start.
    - The parser builds no tree and never recurses. It keeps one frame for each open group, and
      a range quantifier copies its operand's block.
    - A loop over an operand that matches the empty string is built as `(x+)?`, the rewrite RE2
      and Go's regexp make, so an empty pass ends the loop as a backtracking matcher ends it.
    - A program holds a reverse half too, which a `Searcher` reads to find where a match starts.
    - `compile_comptime` compiles a pattern the build knows: the storage is the program's own
      length, and a pattern `compile` refuses is a compile error.

    **The matcher.** `Matcher` is Pike's simulation: the threads that can still match, in the
    order a backtracking matcher would try them, each with its capture slots. It takes the text
    in pieces and keeps offsets from the text's start, so it serves a stream of any length in
    memory that depends on the program alone. It reports a match at the octet that decides it. It
    is the module's reference, as a codec's checked path is (entry 16).

    **The searcher.** `Searcher` takes a text that is all in one slice, and answers as the matcher
    answers, by the order of work Cox (2010) describes for RE2.
    - A lazy DFA over the forward program reads the text once and gives the match's end. Each
      state is the matcher's list at one position, built the first time a search reaches it.
    - A lazy DFA over the reverse program reads back from that end and gives the match's start.
      Where every match starts at the text's start, as `^` makes it, a match found from `from`
      starts there, so no reverse scan runs (added 2026-11-23, design §8 part 22n). Rust's crate
      runs no reverse DFA for an anchored search either.
    - The matcher then runs from that start, for a caller that asks for the capture groups.
    - Each DFA keeps its states in a cache of a fixed size. A full cache forgets every state and
      goes on. A cache that fills again within 10 octets a state gives up, and the search runs on
      the matcher: RE2's rule, which Rust's regex keeps too. No search fails for lack of memory.
    - A state's record keeps its seeds, the instructions its threads go on from, in order. Each
      seed is kept as its difference from the one before it, in octets of seven bits
      (`dfa_record.zig`, added 2026-11-23, design §8 part 22n). Rust's crate packs its states
      the same way (regex-automata 0.4.19, `util/determinize/state.rs`).
      - The rows take the cache's region from its start, and the records take it from its end.
        So a pattern whose states hold long records keeps fewer states, and one of short records
        keeps more. Read back, a state of `\p{L}{8,13}` holds hundreds of seeds.
      - With a word a seed, the reverse DFA of rebar's `letters-ru` cleared its cache again and
        again, and the row ran at 14 MB/s. Packed, its reverse records take 133 words a state
        where they took 439, and the row runs at 417 to 446 MB/s, where Rust's crate runs at 407.
      - A lookup packs the seeds into the DFA's lists of threads and of its stack, which hold
        nothing the lookup reads, so it takes no memory of its own.
    - A DFA builds a state with six lists: two sets, each a list of its members and a list that
      finds a member by its instruction, the threads and the stack. Only nodes join them, and a
      `ranges` node holds about five ranges after it. So the two lists that find a member take a
      word for each instruction of the DFA's program, and the other four a word for each node
      (amended 2026-11-23, design §8 part 22n). The compiler counts each program's nodes as it
      writes them (`Program.forward_nodes`). With a word an instruction in each list, the
      reverse DFA of `\p{L}{28,33}` did not start in its third of the cache.
      - Amended by the owner's ruling of 2026-11-25 (design §8 part 22q): the two lists that
        find a member are found by the member's node number, so all six take a word for each
        node (`dfa_node_set.zig`). `compile` writes each node's number in its half of the
        program, from 0, in a new field, `Instruction.node`, so an instruction takes 16 bytes
        where it took 12, and the next release is a MINOR one (decision 65).
      - On rebar's `overlapping-words`, the read-back program of each `\p{L}` holds 1,768
        instructions and 1,222 nodes. The two DFAs' least took about 1.17 million words, more
        than the default cache's 1,048,576, so the reverse DFA did not start, and the matcher
        found the groups of every line. They now take about 870,000 words, and both start.
      - Two other homes for the number lost. A table in the program's storage would have asked a
        caller for about a third more instructions of storage. Writing the nodes first, and a
        `ranges` node's members after them all, would have changed eight readers of a node's
        members and the Lean model's programs.
    - A searcher gives each DFA its least first, and divides the rest of its cache two parts to
      one, the forward DFA's two (the owner's ruling of 2026-11-23, design §8 part 22n). RE2
      divides its memory two parts to one from its start. Rust's crate gives each DFA a cache of
      its own, of 2 MiB. Divided from its start, a third of 4 MiB held the reverse DFA of
      `\p{L}{35,40}` and not of `\p{L}{37,42}`, and both ran on the matcher.
      - Where the two leasts do not fit, no division starts both DFAs. A search needs both, and
        `is_match` runs the forward DFA alone, so the forward DFA takes the whole cache.
      - Amended by the owner's ruling of 2026-11-26 (design §8 part 22q): each DFA takes one half
        of the rest. Two parts to one left the reverse DFA of `overlapping-words/russian` room
        for about 370 of the 475 states it builds, while its forward DFA builds 29. It cleared
        its cache and gave up, and the matcher found every match. Over the 80 rows of rebar
        whose texts the measurement had, no other DFA cleared under either division. An 8 MiB
        cache under two parts to one lost the ruling: it also held all 475 states, but each
        searcher of the default took 4 MiB more.
      - Reversed by the owner's ruling of 2026-11-26, after the paired runs: two parts to one
        again, with `cache_words_default` at 8 MiB. In two halves of 4 MiB, the forward DFA of
        `wild/url/search` did not hold the 4,257 states it builds under `(?i)`, and the row ran at
        0.20 to 0.23 of its speed. The 80 rows held neither its pattern nor its text. Under 8 MiB
        both rows hold their states under either division, and `10-bounded-repeat/context` runs
        fastest under two parts to one.
      - Amended by the owner's ruling of 2026-11-25 (design §8 part 22q): the two DFAs take one
        set of lists, as long as the larger half of the program needs, and each DFA's least is
        then its cache alone (`dfa_init.zig`). A search runs one DFA at a time, and each build
        of a state clears the lists it reads. On `overlapping-words`, lists of their own took
        868,058 words of the default cache's 1,048,576. One set takes 696,817, and the two
        caches get the other 171,241. Where the lists and the two leasts do not fit, the forward
        DFA takes the whole cache with lists of its own.
    - The 256 octets are grouped into classes that every instruction treats alike, so a row of a
      DFA's table has one entry a class.
    - A scan takes octets in a loop of its own while each entry is a plain row. Once a match
      ended, a second loop takes them while each entry is a row, with the match flag or none
      (`dfa_run.zig`, added 2026-11-23, design §8 part 22n). Where the second loop stops, the
      scan keeps the run's last match: where it ends, or read back, where it starts. Where the
      entry that stopped the loop is dead, the scan ends there, with no turn of its own loop.
      - Where the scan left its loop at each such entry, rebar's `.*.*=.*` took about 40
        instructions an octet after its `=`: claim R7's pair turn, and a call for each two
        octets. It takes 11 now.
      - In a word past U+007F, a match ends before every second octet. Where the second loop
        took flagged rows alone, it took one octet of each letter, and the scan left its loop
        at the next (amended 2026-11-23).
      - The second loop takes at most `dfa_run_plain_rows_max`, three, plain rows one after
        another: the continuation octets of one UTF-8 sequence. A longer run of them, such as
        `.*` after a match, goes back to the scan's loop and to claim R7, which takes two octets
        for one read. Where the second loop took them all, rebar's `14-quadratic` lost a third of
        its speed (amended 2026-11-23).
    - Claim R1: a forward DFA that waits for a match to start goes to the next octet that can
      start one (design §8 step 22, part 22c). The state that waits takes every other octet and
      stays where it is, so the scan reads no table entry for them.
      - The DFA learns the octets that can start a match once, from that state's own answers.
        Where 3 ranges hold them, a step judges 16 octets with vector compares. Otherwise, and
        for the first 8 octets after a visit, a step judges one octet by a table of 256 answers.
      - A turn judges 4 steps, 64 octets, and takes one branch, as claim R2's search does
        (added 2026-11-25, design §8 part 22q). A set of one or two ranges judges those alone. A
        step finds its first lane as claim R2's search does, by PMOVMSKB on x86-64 and SHRN on
        NEON (`lane_places.zig`). Before, each step of 16 octets took a branch, judged 3 ranges
        and found its lane by a reduce.
      - The DFA reads its table from the octet it stopped at, so the answer is the one it gives
        with no skip. A skip reads each octet it passes once, so a search stays linear in the
        text.
      - A program with an assertion has one such state for each kind of octet behind it, and
        the reverse DFA starts where a match ends. Neither skips.
      - A visit to the state that waits costs a branch. Where the octets that can start a match
        are close, as the letters of `[a-z]+ing` are in prose, the branch costs more than the
        octets it passes save. The DFA counts both. After 256 visits that passed under 8 octets
        a visit, the skip rests for 64 KiB of scans and is then tried again, since the parts of
        a text differ. Each trial that fails after another doubles the rest, up to 16 times.
        The counts change the work alone, and never an answer.
      - `SearcherOptions.claims`, a `SearcherClaims`, holds `start_skip`, which turns the claim
        off. `bench-regex` times that searcher as `stdx, no skip`, beside the claim on, in one
        run.
    - Claim R2: where every match starts with a literal of two octets or more, R1's skip goes to
      the next place of that literal. Where the pattern is that literal and nothing else, the
      searcher reads no DFA: each place of the literal is a match (design §8 step 22, part 22c).
      Since 2026-11-23, `Matches.next` takes such a pattern's next place from the literal
      itself, where it went through `Searcher.find` (design §8 part 22n).
      - Amended on 2026-11-26 (design §8 part 22q): where the variant object searches a literal
        of two octets or more, with more than `near_len` octets left, one call finds the next
        `literal_places_max` places, 8, none inside another. `Matches` keeps them and gives
        one a call. A call for each place cost the time of a call where memchr's costs a branch:
        `The` over sherlock.txt took 18% less time.
      - Amended by the owner's ruling of 2026-11-26 (design §8 part 22q): `Matches.count` of such a
        pattern counts its places in one pass, `literal_find_count.zig`, with no return from the
        search for each. It takes the search's blocks and compares, and a candidate that holds
        the literal whole past the last place counted is a place. Every target runs it, in the
        variant object where the features name AVX2.
      - `Literal.of` reads the literal from the forward program: the instructions from the entry
        that each take one octet, through saves, up to `literal_len_max`, 32 octets.
      - `Literal.find` compares the literal's octets at two offsets, `first_at` and `last_at`,
        at their distance, 16 octets a step and 4 steps a block, as Muła (2016) describes for
        the first and the last. It compares the whole literal only where both stand. A place
        costs at most 32 octets compared, and each step moves on, so a search stays linear in the
        text.
      - Rust's regex crate does the same with memchr's memmem, which the owner's ruling of
        2026-11-21 let this entry read for its method. memmem picks the two octets that its
        table of octet frequencies ranks rarest. stdx keeps no table. Since 2026-11-23,
        `Literal.prepare` takes the two offsets whose octets rank rarest by their kind, as claim
        R5's sets do (`literal_rank.zig`, below). So `Шерлок Холмс` compares the continuation
        octets of `Ш` and `с`, where the first octet, 0xD0, starts half of Cyrillic's letters.
      - A third offset, added 2026-11-26 (design §8 part 22q): once `literal_third_misses`
        blocks of one search held candidates and no place, the search compares the octet at
        `third_at` too, on each block with a candidate. `third_at` is the literal's last octet,
        else its first, else the one after `first_at`. rebar's `literal-never-match-tricksy`
        searches `fooYbarZquux` in copies of `fooYbarZquuf`, and its last octet cuts the
        search's instructions by 86%. `aeaeaeaeae` takes the octets `ae`, which its text holds
        181 times where it holds `a` and the `e` nine octets on 13,509 times. A search that
        finds the literal soon keeps two offsets, and pays a test at each miss alone.
      - A literal of one octet that folds at no place, added 2026-11-26 (design §8 part 22q):
        `Literal.find` compares one vector of the octet a step over the first `octet_near_len`
        octets from where it starts, 256 since the layers' cut, a line of text. Its last step
        ends where they end, and then it goes on as before.
        The two offsets' search set up its vectors and both of its kernels for each call: on
        lines of 29 octets, claim R14's search from `@` took about 175 instructions in it.
      - A place of the literal may fold: `(?i)` compiles an ASCII letter as a split between two
        instructions that take one octet each, the two octets differing in `case_bit`, 0x20, and
        leading to one instruction. The literal keeps the lower case and a bit in
        `Literal.folds`, and each compare ORs 0x20 into the text's octet at that place:
        `x | 0x20` equals the lower case for the two octets and for no other. SSE2 and NEON do it
        with one instruction a vector, and a literal whose first and last places fold takes a
        loop of its own. Rust's crate searches such a literal with Teddy, which needs PSHUFB or
        TBL.
      - R2 runs only with R1, and `SearcherClaims.literal` turns it off. `bench-regex`'s
        `stdx, no skip` turns off both.
      - On x86-64, a caller whose `codec.Features` name AVX2 gets the search of 32 lanes,
        `avx2_lanes`, which Rust's crate picks at run time too. `Searcher.init` takes the
        features in its `SearcherOptions`, as entry 30 rules for json's types: one way to start
        each type, and each caller adds the argument. The search is `literal_find.zig`'s, built
        a second time in the module's variant object of decision 21, and its blocks keep their
        octets.
      - NEON has no instruction that gathers one bit a lane, which x86-64's PMOVMSKB does. Since
        2026-11-23, a block that holds a candidate takes each step's places on aarch64 by SHRN,
        which narrows each lane of 16 bits by four bits and gives four bits a place in one
        instruction (`lane_places.zig`, design §8 part 22n). Each step's places are then a word
        of their own; x86-64 keeps one mask a block. A candidate's compare reads the literal a
        word of 8 octets at a time, the last word ending where the literal does
        (`literal_compare.zig`).
      - Since 2026-11-23, `Searcher.is_match` searches for the literal before it starts the
        forward DFA. A text where the literal does not stand holds no match, and needs no scan.
        Otherwise the scan starts at the literal's first place. A grep calls `is_match` once a
        line, and most lines hold no literal. Claim R5's sets take the same path.
      - Claim R5 searches for one of several literals.
    - Claim R3: where a program holds an assertion, and every match starts with a literal of two
      octets or more after the assertions at its start, as in `\bPharaoh\b`, the forward scan
      goes to the next place of that literal (design §8 step 22, part 22c).
      - R1's skip needs one state that waits for a match whatever octet stands behind it. A
        program with an assertion has one such state for each context, so R1 is off for it. R3
        starts the DFA at each place of the literal, in the start state of the octet behind it.
        No match starts before a place, so the answer is the one the DFA gives with no skip.
      - For such a program `Literal.of` walks through the assertions. A pattern with an
        assertion is never its literal, so its searcher always reads its DFA.
      - `Dfa.build` marks with `dfa_skip_flag` each entry that leads to a state with no thread,
        from which a match may still start. Under `Kind.first` no such entry follows a match,
        and `build` asserts it. At such an entry the scan goes on to the literal's next place.
        Its loop tests one bound an octet, as the plain loop does.
      - Rust's crate runs its prefilter inside its lazy DFA the same way, and starts again after
        a look-behind assertion. R3 runs only with R1 and R2, so `stdx, no skip` turns it off too.
      - A program with more than one way to start takes R3 where each way starts with the same
        literal, as `(?m)^Sherlock Holmes|Sherlock Holmes$` does (amended 2026-11-25, design §8
        part 22q). `literal_common.zig` walks the ways a level at a time: a level holds the
        instructions that take a byte at one place, one for each way. The place holds the byte
        that each of them takes, or a letter in either case.
        - The walk runs where the program holds an assertion and the walk of one instruction
          after another reads less than `literal_prefix_len_min` bytes. A program with no
          assertion has claim R5's set of literals for its ways, which skips with R1's state.
        - A level holds `literal_ways_max` instructions at most, and the walk reads
          `literal_ways_free_max` instructions at most for a place. Both bound what
          `Searcher.init` pays for a pattern that the walk does not serve.
        - rebar's `imported/sherlock/line-boundary-sherlock-holmes` ran at 1/26 of Rust's crate
          on the N2 before it. Its DFA read every byte.
        - Refused: a set of literals for such a program, one for each way. Claim R3 starts the
          DFA at a place in the state of the byte behind it, which one literal gives and a set
          would give for each of its literals. The common literal serves the rows of rebar.
    - Claim R4: where no literal starts every match, every match ends with a literal, and no
      part of a match before that literal takes its first octet, the searcher goes to the
      literal's next place. The reverse DFA reads back from the place's end to the least start of
      a match that ends there (design §8 step 22, part 22c).
      - `Literal.suffix_of` reads the literal from the reverse program. `dfa_suffix.suffix_of`
        walks every instruction the reverse program reaches after it, and refuses the literal
        where one takes its first octet. The walk reads each instruction once.
      - Under that rule a match holds the octet only in its literal. So the first place at or
        after a match's start ends the match, and the least start found from the places in turn
        is the match's start. Every match from that start ends at the place's end, so the
        search needs no forward scan.
      - Each reverse scan stops at the place before its own, whose first octet no instruction
        it reads there takes. So a search reads each octet a bounded number of times.
      - Rust's crate runs the same search under a wider rule, which lets a match go on past the
        place, and then runs its forward DFA from the start. It also guards against a reverse
        scan that reads back past the place before. stdx's rule makes that guard needless.
      - R4 does not run where every match starts at the text's start, or where a literal starts
        every match. It runs only with R1, so `stdx, no skip` turns it off, and
        `SearcherClaims.suffix` turns it off alone.
      - **Amended 2026-11-24 (design §8 part 22q): two more rules take a literal.** The rule
        above refuses `[a-z]shing` and `\w+\s+Holmes`, whose part before the literal takes the
        literal's first byte. rebar's other benchmarks hold six such rows, at 1/33 to 1/7 of
        Rust's crate on the N2. The search itself does not change.
        - The second rule: the part before the literal takes one count of bytes, at most
          `suffix_before_len_max`, 8. A later place then has a later start, and a match from a
          start has one length. A reverse scan from a place that starts no match reads the
          literal and those bytes at most, which is why the count has a limit.
          `dfa_length.from` walks the part one byte a level, with every byte at once, to the
          level past the limit. It stops at `length_steps_per_instruction` steps, 8, for each
          instruction, since a level may hold most of the part's instructions.
        - The third rule: the part before the literal ends with one byte or more of a set, the
          separator. It holds no byte of the set before them, and the literal holds none. In
          `\w+\s+Holmes` the separator is the bytes of `\s`.
          - A place that ends a match has a byte of the separator before it. A match that ends
            at a later place and starts before that match would hold that byte, and the
            literal after it, in its part before the separator, which holds no such byte. So
            the first place that gives a start gives the match that a forward search finds
            first.
          - From one start a match ends at one place, by the same argument, so the search needs
            no forward scan.
          - A reverse scan reads back to the separator before its own and no further, and the
            scans of two places read no byte in common. So the search stays linear in the text.
        - `dfa_suffix.separated` reads the third rule from the reverse program. The separator is
          the set of the bytes that the program takes first after the literal. A first walk
          refuses a range that holds bytes on both sides of the set. A second walk starts at the
          targets of the ranges outside the set, and refuses a range of the set.
        - A separator of one byte stands in the literal: `[ab]+ +x` ends with the literal ` x`.
          `Literal.suffix_of` gives the literal's first run of one byte, and the instruction
          that takes it. The third rule is then tried from there too, for the literal past the
          run.
        - Where the forward DFA goes to a set of literals (claim R5), the first rule alone takes
          a suffix, as before this amendment. A search for a few literals of two bytes or more
          finds fewer places than a search for a suffix that the rest of a match may hold.
        - The second rule and the third take a literal of `literal_prefix_len_min` bytes or
          more, 2, as claim R2 does. Under them the rest of a match may hold the literal's
          bytes, so a text holds many places of a literal of one byte, and each place costs a
          scan. The first paired run of the rules put rebar's `imported/rsc/not-literal`, `.y`
          over 51 bytes, at 0.68 of its base on the N2 and at 0.65 on an EPYC 9V74: the search
          went to each `y`, where the forward DFA read the text once. The same limit holds for
          claim R14's literal under these two rules.
        - `init` judges the first rule, as before this amendment. The second rule and the third
          wait until the searcher's searches were given enough text (the claims that wait,
          below).
        - A search under the second rule or the third keeps the account of claim R14 (below),
          and the claim rests or is dropped where it loses. rebar's
          `imported/rsc/reallyreallyhard0-32`, `\w+\s+Holmes` over 47 bytes with one place,
          ran at 0.75 to 0.83 of its base without it. A search under the first rule keeps
          none, as before this amendment.
        - Rust's crate proves like rules on its syntax tree: a part of one length, a class at an
          edge of the part that the rest of the part and the literal hold no byte of, and a part
          that cannot hold every byte of the literal (regex-automata, `meta/prefix.rs`, read at
          its main branch on 2026-11-24). It then runs its forward DFA from the start, and stops
          a reverse scan at the place before. stdx's rules make both needless.
        - Not built: Rust's rule for a separator at the part's start, which serves
          `\s[a-zA-Z]{0,12}ing\s`. Claim R14 takes a literal in a match's middle.
    - Claim R5: where every match starts with one of several literals, and no one literal starts
      every match, R1's skip goes to the next place of one of them, as in
      `Abraham|Isaac|Jacob|Joseph` (design §8 step 22, parts 22c and 22n).
      - `LiteralSet.of` reads each path from the forward program's entry, one octet a round
        (`literal_set_paths.zig`, amended 2026-11-22). A path passes saves and jumps, and takes
        the octet of an instruction that takes one octet alone. A split forks it in two, the
        preferred branch first, while it holds fewer than `literal_fork_len_max`, 8, octets. A
        path ends at `match`, at an assertion and at an instruction that takes more than one
        octet. A round that would hold more than `literal_set_max` paths is not taken. The set
        keeps each path's octets up to the shortest one's length, at least
        `literal_prefix_len_min`, 2. So `(?i)Sherlock` is 40 literals of five octets, a case form
        of `sherl` or of `ſher` each.
      - `literal_set_max` is 64 by the owner's ruling of 2026-11-22, as many as Rust's crate
        gives Teddy. It was 8, so `(?i)Sherlock`, whose `s` has three case forms, held no set.
      - `literal_fork_len_max` is 8 by the owner's ruling of 2026-11-23: four letters of a script
        of two octets a letter, such as Cyrillic. At 4, `(?i)Шерлок Холмс` held two letters and
        ran at about 5,250 MB/s, and at 8 at about 8,000. An ASCII word under `(?i)` reaches
        `literal_set_max` first.
      - `LiteralSet.find` compares each literal's octets at two offsets, `first_at` and
        `last_at`, 16 octets a step and 4 steps a block, ORs the compares, and compares the
        literals whole where a pair stands. It needs SSE2 or NEON alone, and takes AVX2's 32
        lanes as R2 does. Past `literal_compare_max` literals, 8, it takes Teddy's tables one
        offset at a time.
      - From `teddy_count_min` literals, 4, a target with a lookup of nibbles takes Teddy, from
        Hyperscan (Wang and others, NSDI 2019), as Rust's crate does (`literal_teddy.zig`):
        aarch64's own build with NEON's TBL, x86-64's AVX2 object with VPSHUFB, and its SSSE3
        object with PSHUFB, for a CPU with SSSE3 and no AVX2. The baseline of x86-64, SSE2, has
        no lookup, and keeps the compares, as Rust's Teddy needs SSSE3 too.
      - Teddy puts the literals in `teddy_buckets` buckets, 8, one bit of an octet each. Four
        tables of 16 entries give the buckets' bits by the low and the high nibble of the
        literals' octets at the two offsets. A step costs four lookups whatever the count, where
        the compares cost two for each literal. A bucket of one literal gives that literal's
        places exactly. A bucket of several also gives places where one literal's nibble stands
        beside another's, and the whole compare refuses them.
      - A text that holds fewer places than a block of 64, such as a line, takes one block of
        copies of its octets, zero past its end, and clears the places from its end on
        (`literal_teddy.find_short`, added 2026-11-23, design §8 part 22n). Before, it took
        Teddy's tables one offset at a time, about 20 instructions an octet, and rebar's quick
        AWS key search over 890,906 lines ran at half of Rust's speed. On aarch64, since
        2026-11-23, a text of 16 octets or more is read in place: a step it holds whole by one
        load, and the step it ends in from its last 16 octets, moved down by TBL, which writes
        zero for an index past its table. The copies cost two calls of `memcpy` and 128 octets of
        zeros, and the loads after them read what the copies stored.
      - The two offsets (`literal_set_fingerprint.zig` and `literal_rank.zig`, added 2026-11-22).
        stdx holds no table of how often each octet stands in a text, so it ranks an octet by
        its kind. In a set whose octets are mostly past ASCII, a UTF-8 continuation octet is the
        rarest, and a lead octet the commonest: 0xD0 and 0xD1 start every Cyrillic letter. In
        any other set, every octet past ASCII is the rarest. A capital, a digit or a mark is
        rarer than a lowercase letter or a space. An offset takes the worst rank of its octets,
        and the set takes the two offsets of the least sum, the widest apart where sums tie. So
        an English set keeps its first and last octets, and `(?i)Шерлок` takes the
        continuations of `Ш` and `л`.
      - The buckets. Literals whose octets at the two offsets share their low nibbles share a
        bucket, as the case forms of a word do. The bucket's tables then take those forms' octets
        and few others. Where more than 8 pairs of low nibbles stand, the pairs in their order
        share the buckets evenly. Rust's crate puts literals whose first octets share their low
        nibbles in one bucket too.
      - A whole compare reads each literal's first 8 octets as one word, `heads`, so each
        literal of a bucket costs one compare of words. Before, a call of `std.mem.eql` for each
        of 16 literals cost 640 instructions a candidate.
      - A table of `literal_set_slots`, 128, slots finds the literals of a candidate's head
        (amended 2026-11-23, design §8 part 22n). A slot holds a literal's place, at a hash of
        its head, Knuth's product by 2^64 over the golden ratio, or the next empty slot past it.
        The table is at most half full, so a lookup takes about one probe. Before, a candidate
        compared each literal of each bucket its bits name: `(?i)Sherlock`'s 40 literals of five
        lowercase octets met a candidate every 400 octets, at about 200 instructions each.
      - Teddy's bits still name the buckets of a candidate, and an assertion holds that the
        literal the table finds is in one of them.
      - The alternative refused: Hyperscan's tables of the first three octets. On a Xeon they
        took six lookups a step and ran at about 12.6 GB/s whatever the set, under the compares'
        16.6 for three absent literals. They passed every place of `the` to the whole compare,
        and ran `thou|thee` at 0.71 of the compares' speed, where the first and last octets ran
        it at 0.97.
      - Where every path ends at `match`, `LiteralSet.exact` holds, and the searcher runs no DFA,
        as claim R2 does for one literal. A match is the first place where a literal stands
        whole, and there the first literal of the set that does: the set keeps the alternation's
        order, so this is RE2's leftmost-first match.
      - A set calls the AVX2 object from its first octet. `Literal.find` searches one block inline
        first, but a set's 16-lane compares cost more than the call.
      - R5 runs only with R1, so `stdx, no skip` turns it off, and `SearcherClaims.literal_set`
        turns it off alone.
    - Claim R6: where the forward program is one-pass, `Searcher.captures` follows one thread
      from the match's start in place of the matcher's threads (design §8 step 22, part 22c).
      - A program is one-pass where, from each instruction a thread can wait at, no two
        instructions its paths reach take the same octet, and no path reaches `match` beside one
        that reaches an instruction that takes an octet. A path through an assertion of the
        text's end takes no octet after it. `one_pass.check` judges it at the first `captures`,
        which alone reads it, for a program of at most `one_pass_instructions_max`, 1,024,
        instructions, with each other assertion taken to hold.
      - Then each position holds one thread. `one_pass.find` follows its paths as
        `Matcher.follow` does, and writes the matcher's slots, so `Matcher.group` reads them. A
        seed whose paths form one line of saves, jumps and assertions takes no list.
      - A choice is a node, or a split of two nodes, as a class of two ranges compiles. A split
        whose preferred branch is a choice that takes the octet goes on from it, as the matcher
        tries that branch first. A split whose branch is a choice that refuses the octet goes on
        from its other branch. So the loop of `x+` and `x*` takes no list, and while its choice
        leads back to the split, a tight loop reads the octets with no read that waits on the
        octet before (added 2026-11-23, design §8 part 22n).
      - A split whose other branch is a choice that takes the octet takes the list: the preferred
        branch's paths may reach the same node through a save, as `(a*)*b` does.
      - Where every match starts at the text's start, a match starts at `from` or nowhere, so
        `captures` runs no DFA. Elsewhere the DFAs find the match's start, as before.
      - RE2 and Rust's crate keep a one-pass DFA for this case, a table of transitions with the
        slots each one writes. stdx keeps the same table since 2026-11-23, after the owner
        answered that it is "probably a small memory buffer" (`one_pass_table.zig`, design §8
        part 22n). A row for each seed, the program's entry and each range's target, and a
        column for each class of octets and for the text's end. An entry holds the next seed's
        row and a mask of the slots its path saves, or says the thread matches or ends.
      - The table takes the matcher's two tables of slots, 2·m·k words, which a one-pass search
        does not read, so it takes no memory of its own. The matcher's own search and the
        backtracker write them, and the next one-pass search builds the table again. A program
        of more than 32 slots, or whose rows do not fit, keeps the walk above.
      - A search fills an entry the first time it reads it, by the paths `follow` takes. An
        entry whose paths meet an assertion holds for the contexts behind and ahead of the
        position it was filled at, and keeps them. A search that reads it at other contexts fills
        it again, and the loop of a row does not repeat it.
      - `SearcherClaims.one_pass` turns it off. `bench-regex`'s `stdx, no skip` keeps it on.
    - Claim R7: a forward scan with no skip takes two octets for one read of the cache, where the
      program has at most `pair_classes_max`, 32, classes (design §8 step 22, part 22c).
      - A plain scan's reads form a chain: each read gives the row of the next. On a core whose
        loads take four or five cycles, the chain bounds the scan, as it bounds Rust's crate's.
        A row of pairs, one entry for each pair of classes, halves it. Multi-stride automata do
        the same in hardware (Brodie, Taylor and Cytron, ISCA 2006; Becchi and Crowley, ANCS
        2008).
      - An entry holds the pair row of the state two octets on, so the loop keeps one add and
        one read a turn. A pair whose step meets a match or a dead state holds `pair_single`,
        and the scan takes its two octets by the table, one at a time, so the claim changes no
        answer. A run of matches then takes the loop of matches (amended 2026-11-23).
      - The cache gives a pair row to its first `pair_states_max`, 64, states, in at most a
        quarter of its memory, so a pattern of many states keeps three quarters of them. A
        cache that clears while a pair is built keeps no entry for it.
      - `SearcherClaims.pairs` turns it off. `bench-regex`'s `stdx, no skip` keeps it on.
    - Claim R8, added 2026-11-22 (design §8 part 22n): where the DFAs found a match's span and
      the program is not one-pass, `Searcher.captures` follows one path at a time from the span's
      start, in the order of preference, in place of the matcher's threads (`backtrack.zig`).
      - A bit for each pair of an instruction and an offset of the span says the pair was
        visited, so each pair costs one visit: at most m·(s + 1) visits for a span of s octets.
        A path writes a slot only at a save, and its stack restores the slot where it fails. The
        first path that reaches `match` is the matcher's match, which ends at the span's end, so
        no path takes an octet past it.
      - The bits and the stack take the matcher's two tables of slots, 2·m·k words, which only
        the matcher's own search and claim R6's table write. Where the span's bits or the stack
        do not fit, the matcher finds the groups. A path does not push an alternative whose saves and jumps lead
        to a range that does not take the octet there, or to an assertion that does not hold, so
        the alternatives of a class leave no entry behind an octet a path took. Where a split's
        other branch is a node, as in a lazy loop, a path does not follow a preferred branch that
        fails at once either: the node's path goes on with no entry (added 2026-11-23).
      - RE2's BitState and Rust's crate's `BoundedBacktracker` search the same way (Cox,
        "Regular Expression Matching in the Wild", 2010). Both give the bitmap memory of its own.
      - A bound on the bits, ruled by the owner on 2026-11-25 (design §8 part 22q): a span whose
        bits pass `backtrack_bits_words_max`, 32,768 words, goes to the matcher. The bound is
        256 KiB, the capacity Rust's crate gives its bounded backtracker by default, as recalled
        and not read from a source. On `overlapping-words`, whose program holds 148,000
        instructions, a span of up to about 13 octets fits under it, and the row runs as before.
        4,096 words, RE2's BitState bitmap as recalled, lost the ruling: a probe found that row's
        groups at 6.6 to 7.1 MB/s with every span sent to the matcher.
      - Amended on 2026-11-26 (design §8 part 22q): a bit is kept for each pair of a node and an
        offset, and found by the node's number, `Instruction.node`. A path steps from node to
        node, and no range of a `ranges` node is a step. The forward program of
        `overlapping-words` holds 127,815 instructions and 28,540 nodes, so a span of up to 72
        octets now fits under the bound, where 15 did.
      - A wider form, built and refused on 2026-11-25 (design §8 part 22q): where the reverse
        DFA did not start, the forward DFA's end and the backtracker from the search's start, each
        start in order with the bits kept. On rebar's `overlapping-words/english` it ran at 1.05
        to 1.19 MB/s, and the matcher at 1.25 to 1.53. One `\p{L}` takes 1,345 forward
        instructions, so a search cleared about 165 KB of bits. The owner ruled for smaller
        programs of a class in its place.
    - Claim R9, added 2026-11-23 (design §8 part 22n): a forward scan goes past the octets over
      which its state stays where it is, `skip_lanes` octets a step (`dfa_stay.zig`).
      - Each search of rebar's `.*[^A-Z]|[A-Z]` reads to the text's end in a state that stays
        over capitals, and each search of `.*.*=.*` reads to the next equals sign in one state.
        `Dfa.build` marks an entry that leads back to its own state with `dfa_skip_flag`, so the
        scan's loops leave there. The skip reads the next `skip_scalar_run` octets against the
        table, then judges `skip_lanes` octets a step against the ranges of the octets whose
        entry is another, as claim R1 judges. An entry not yet built counts as another, so the
        scan's answer is the one it gives with no skip.
      - RE# (Varatalu, Veanes and Ernits, POPL 2025) skips from each state of its DFA the same
        way. Rust's crate skips from a state of its full DFA that at most three octets leave
        (regex-automata 0.4.19, `dfa/accel.rs`), and its lazy DFA skips from none. 230 octets
        leave the state over capitals.
      - A run of a few octets costs more to skip than to read. A state takes the flag only while
        it holds one of `stay_records`, 8, records, and a new state takes no record from a state
        still in trial. After `skip_trial_visits` visits, a state whose visits passed fewer than
        `stay_octets_per_visit_min`, 32, octets each on average loses the flag, and claim R7
        builds its pair row again. A cache that clears forgets every record.
      - The flag shares its bit with claim R3's, which marks the entries into a state with no
        thread. A DFA of claim R3 takes no claim R9.
      - `Claims.stays` turns it off. `bench-regex`'s `stdx, no skip` keeps it on.
    - Claim R10, added 2026-11-23 (design §8 part 22n): `Matches.count` counts the matches that
      `next` would give from each one's end alone. A searcher with no claim of a literal finds
      the end by its forward DFA, and reads no match back to its start.
      - A search starts at the last match's end, so a match that ends there is the empty match
        that touches the one before. Go's regexp leaves it out, so the count searches again one
        octet on, as `next` does.
      - Rust's crate counts the same way: `find_iter(..).count()` finds each match's end alone
        (regex 1.13.2, `Matches::count`), and rebar's runner counts its `count` model so.
      - The forward DFA alone finds the end, so a count takes it where the reverse DFA did not
        start. A DFA that `init` refused has an empty table, and each scan asserts a table.
      - `Claims.count_ends` turns it off.
    - Claim R11, added 2026-11-24 (design §8 part 22q): where every match starts at the text's
      start, the forward DFA is anchored. It starts a match at the scan's first byte, waits for
      no match after it, and stops at the first byte that no thread takes.
      - `searcher_edge.starts_at_text_start` reads it from the forward program, which asserts
        the text's start before it takes a byte or splits.
      - An anchored scan waits for no match. So it takes no skip of claim R1, no literal of
        claims R2, R3 and R5, and no stay of claim R9.
      - Before, the DFA waited for a match at every place, though `^` holds at one. Claim R3
        went to each place of the literal after the `^`. `^a{2,5}$` over 10,000 `a` read the
        literal `aa` at each byte, at 45 MB/s on the N2: rebar's `opt/fixed-length/go33484-1`,
        1/24,500 of Rust's crate.
      - Rust's crate runs such a pattern anchored, and refuses a search that starts past the
        text's start (regex-automata, `RegexInfo::is_impossible`, read at its main branch on
        2026-11-24).
      - `Claims.text_start` turns it off.
    - Claim R12, added 2026-11-24 (design §8 part 22q): where every match ends at the text's
      end, and not every match starts at its start, the searcher reads back from the text's end
      with the reverse DFA, and scans no text forward.
      - `searcher_edge.ends_at_text_end` reads it from the reverse program. That program reads a
        match backward, so it asserts that no byte stands behind it before it takes a byte or
        splits. `a$|b$` splits first, and the searcher does not take it.
      - The reverse DFA gives the least start of a match that ends at the text's end. No match
        ends elsewhere, so that is the start of the match a forward search finds first.
      - The scan stops where no thread is left, so its cost is the bytes a match's end may
        hold, and not the text. `\w$` over 1 MiB of `*` reads two bytes. Before, the forward
        DFA read every byte: rebar's `opt/reverse-anchored/word-end` ran at 1/3,700 of Rust's
        crate on the N2, and `imported/rsc/easy1-1mb` at 1/21,000.
      - The claim comes before claim R4. `[ab]+x$` has a literal that R4 takes, and R4 would
        read back from each `x` of the text.
      - The worst case is a pattern whose reverse threads live over the whole text, such as
        `(?s)x.*$`. The reverse DFA then reads the text once, one byte a read, where the
        forward scan went to the first `x` by claim R1 and past the rest by claim R9. The cost
        stays linear in the text. Rust's crate takes the same search for every such pattern.
      - A pattern that also starts at the text's start keeps its forward scan, which claim R11
        anchors, as Rust's crate keeps it.
      - Rust's crate calls this search reverse anchored (regex-automata, `ReverseAnchored`,
        read the same day; Gallant's article describes it).
      - `Claims.text_end` turns it off. `Matches.count` takes `find` under it, as under R4.
    - Claim R13, added 2026-11-24 (design §8 part 22q): where every match starts at the text's
      start and ends at its end, a match is the whole text. A text shorter than the pattern's
      least match, or longer than its greatest, holds none, and the searcher reads none of it.
      - `dfa_length.of` gives the lengths by one pass over the forward program, depth first. A
        node's lengths are those of the nodes it goes to, and one byte more where it takes a
        byte. An assertion passes whatever stands around it, so the lengths bound every match's.
        The pass computes each node once, so it takes a step for each instruction. A program
        with a loop has no greatest length, and the pass stops at the loop: such a pattern has
        no lengths.
        - A walk by levels came before it, one byte a level, within
          `length_steps_per_instruction` steps, 8, for each instruction. A scalar value takes
          one to four bytes of UTF-8, so a level of `^.{12}$` holds the nodes of each value that
          may end there, and the walk passed its budget. rebar's `opt/fixed-length/go33484-3`
          is `^.{249}$` as UTF-8: its searcher kept no lengths, and the row stood at 1/46 of
          Rust's crate on the N2 at `b2d008c` (design §8 part 22q).
        - The pass keeps a node's two lengths in the DFA's two lists that find a set's member,
          and the nodes it is still at on the DFA's stack, so it needs no memory.
      - A searcher keeps the least length and the greatest less the least, and one compare
        refuses a text: a length under the least wraps past every span. A searcher with no such
        lengths holds a span that no length passes.
      - `^.{249}$` over 1,000 bytes read 250 of them before: rebar's
        `opt/fixed-length/go33484-3`, 1/62 of Rust's crate on the N2.
      - Rust's crate keeps the least and the greatest length of each pattern from its parser,
        and refuses a text by them before any engine runs (`RegexInfo::is_impossible`). It
        refuses a text under the least length for every pattern. stdx refuses one only where a
        match is the whole text: rebar's `opt/fixed-length/too-small-ascii` shows the gap.
      - The walk waits until the searcher's searches were given enough text (the claims that
        wait, below). Two forms came before it, and each cost a row:
        - A walk at `Searcher.init`. The paired runs at `7e24857` put a pattern compiled and
          made ready at 0.69 to 0.95 of the base on five tuned patterns: the walk cost `init`
          up to 750 ns.
        - A tally in the parser, which kept each fragment's lengths as it built it. It cost
          every compile some 280 instructions, for the patterns with no `^` too, and the paired
          runs at `e18f017` put a literal compiled and made ready at 0.92 to 0.94 of the base
          on the N2.
      - The walk by levels stays for claim R4's second rule, on the part before a literal,
        where it stops at the level past `suffix_before_len_max` (`dfa_length.from`).
      - `Claims.length` turns it off.
      - The least length of every pattern, ruled by the owner on 2026-11-25 (design §8 part
        22q). It takes back the second form refused above, a count in the parser, for the least
        length alone.
        - Each fragment keeps the fewest bytes a match of it takes, in 16 bits. A sum stops at
          the top of the range, an assertion counts none, and a class of UTF-8 counts one byte.
          `compile` gives the whole pattern's count as `Program.len_min`, a new public field, so
          the next release is a MINOR one (decision 65).
        - A searcher refuses a text with fewer bytes after the search's start, before a DFA reads
          any of it. A claim that waits counts the text first, and a claim with an account pays
          the search to it first. Rust's crate refuses such a text for every pattern.
        - `spec/lean/Stdx/Regex/RulesLength.lean` decides the count from a program by levels, and
          proves that no match takes fewer bytes. The seeded check holds each count to it.
        - Over 12 patterns of bench-regex, a compile took 82 fewer to 731 more instructions,
          and a literal 109 more: the refused form took some 280. A search of rebar's
          `opt/fixed-length/too-small-ascii` took 245 fewer of its 364.
        - The walk that waits, given to each pattern with a least length past a loop, lost. It
          costs no compile, but it refuses a short text only after the searches were given the
          text that the claims wait for. To leave short texts as they are lost too.
    - Claim R14, added 2026-11-24 (design §8 part 22q): where every match holds a literal in its
      middle, after a part that one of claim R4's rules holds for, the searcher goes to the
      literal's places, as it goes to `@` for `\w+@\w+`.
      - At a place, the reverse DFA reads back through the part of the program before the
        literal, to the least start of that part. The forward DFA then reads from that start,
        anchored there, and gives the match's end. The first place whose two scans find a match
        gives the search's answer.
      - `dfa_inner.inner_of` reads the literal from the reverse program. A literal's first
        instruction takes one byte, and every path from the program's entry to `match` passes
        it: a walk that leaves it out reaches no `match`. The program takes a byte before the
        literal and a byte after it, so a literal that starts or ends every match stays with
        claims R2 and R4.
        - Of several such literals the longest is taken, and of those the one whose part before
          it cannot hold its first byte. A text that the pattern fits holds fewer places of such
          a literal. `[ab]{8}a[ab]*x[ab]+` holds `a` and `x`, and the search goes to `x`.
        - The walks try the `inner_candidates_max` longest literals, 8, from the longest, and
          go no further than the first that holds. A literal of many bytes gives a shorter
          literal at each of its bytes, so a count of tries in the program's order met a long
          literal's shortest parts first. The first test of a literal is the walk that every
          match passes it: it refuses the bytes of a class of scalar values, which a program
          may hold thousands of.
      - Claim R4's three rules keep the answer, for the same reasons. One start has one place,
        and a later place has a later start. A forward scan from a start is the whole pattern's,
        so it finds the match the matcher prefers from there. Where it finds none, no match
        holds the literal at that place: a match from a later start with the same place would
        give a match from this start too.
      - A reverse scan stops as claim R4's does. A forward scan that finds no match may read far
        past its place, as `[^:]*` does in `[ab]+x[^:]*:` over a text with no `:`. Where the
        next place stands before the byte that scan stopped at, the search leaves the places,
        and the forward DFA and the reverse DFA find the match as they do with no claim. So a
        search reads each byte a bounded number of times.
      - The two scans start in a second start state of each DFA (`dfa_second.zig`). Its record
        holds `second_bit`: the state takes the program at the DFA's second entry, and no match
        starts after it. The reverse DFA's second entry is the part before the literal, and the
        forward DFA's is its own entry. Every other state of such a scan is a state of the
        DFA's own cache, so the claim takes no memory, and the division of the cache that the
        owner ruled on 2026-11-23 stands.
      - The claim runs where no other claim finds the matches: no literal or set starts every
        match, no literal of claim R4 ends it, and neither `^` nor `$` holds it.
      - **A searcher keeps an account of the claim, and rests it or drops it where it loses**
        (`searcher_account.Account`). A pattern does not say which text it meets. With a space
        as its literal, `[A-Z][a-z]+ [A-Z][a-z]+` ran at 0.13 of its base on the N2 over
        bible.txt, whose spaces stand 5.5 bytes apart. A place cost 38 ns there, where the
        plain scan took 0.93 ns a byte. With `@` as its literal, `\w+@\w+` ran 34 times faster.
        - The account is in bytes of a plain scan. A search that answers gains the bytes of
          text it covered. It pays `account_place_bytes`, 64, for its start and for each
          place, and the bytes of each forward scan that found no match. A search that leaves
          its places to the plain search gains nothing, since that search reads the text
          again.
        - The start has a price because a claim's search costs some 85 instructions more than
          the plain one, with a place or with none. A grep of lines of 60 bytes with the
          pattern of a date, whose literal is `/`, ran at 0.68 to 0.85 of its base while a
          search with no place paid nothing.
        - Amended on 2026-11-26 (design §8 part 22q): where the literal is one octet and the
          text holds no place of it, `is_match` answers before it calls a scan, and the search
          pays nothing for its start. It costs less than the plain search: on `email`'s lines,
          292 instructions against 529.
        - Amended again by the owner's ruling of 2026-11-26 (design §8 part 22q): claim R14's
          search pays nothing for its start, with a place or with none. After the layers' cut
          its start costs less than the plain search's. Under the charge, a search with no place
          lost 35 bytes on a line of 29. So the account dropped the claim on three patterns of
          longer literals, where the claim took 5% to 12% fewer instructions. Claim R4's
          search still pays for its start, which no probe measured.
        - Amended a third time by the owner's ruling of 2026-11-26 (design §8 part 22q). A
          search pays `account_miss_bytes`, 24, for each candidate of its literal that held no
          place, and claim R4's search pays nothing for its start too. With no charge for the
          start, the account kept claim R14 where a literal's octets stand often, and there it
          lost 15% to 24%. Its search compared 2.2 candidates a line in vain, and the account
          saw none of that cost. Claim R2's search counts nothing, and compiles as before.
        - In `is_match`, a search at rest goes straight to the plain scan, and the whole text
          counts toward the rest. At 24 a miss, a claim whose misses stand together in parts of
          a text rests often, and its calls at rest cost 8% over the plain scan.
        - `[a-z]+ +the` still keeps claim R4 and loses 7%. On lines a place costs more than
          `account_place_bytes`, about 470 instructions by a fit, and no charge for a miss sees
          it.
        - A trial starts with a credit of `account_credit_bytes`, 2^12. A search that has lost
          more than the account holds leaves its places, and the claim rests while the plain
          search covers `account_rest_bytes`, 2^16. Then it tries again. Each trial that loses
          after another doubles the rest, up to `account_rest_doublings_max` times, 4. A trial
          that earns the account's bound, `account_balance_max`, makes the next rest the first
          one's.
        - A trial that loses after the longest rest drops the claim for the searcher's life,
          and the searcher takes the search it had before. By then the claim lost six trials
          over 2 MiB of text. At rest a claim's search still pays its calls, 8% of a search
          of 51 bytes.
        - Claim R1's skip rests the same way (`skip_rest_octets`). It tries again for ever,
          since a scan asks for it where it starts, at no cost to a scan with no skip.
        - Rust's crate ranks each byte by how often texts hold it, and takes no literal of a
          byte that ranks high. stdx holds no such table (decision 67): the account reads the
          text itself, and judges a literal of any length by it.
        - Claim R4's second and third rules keep the same account, and one searcher holds one
          of the two claims.
        - Refused: a literal of two bytes or more alone, which loses `\w+@\w+`.
        - Refused: a claim dropped at its first loss. A text whose places stand close together
          in one part alone would then lose the claim for all of it.
      - rebar's other benchmarks hold eleven such rows at 1/42 to 0.59 of Rust's crate on the
        N2: `\w+@\w+`, two patterns of an address, `\w+\s+Holmes\s+\w+` alone and between two
        `\b`, and two patterns of a URI.
        A probe in a cloud container, which is no judge, took `\w+@\w+` over 64 kB of words
        from 896 MB/s to 31,179 MB/s.
      - Rust's crate calls this search reverse inner (regex-automata, `ReverseInner`, read at
        its main branch on 2026-11-24; Gallant's article describes it). It compiles the part
        before the literal as a program of its own, and gives up the places as stdx does.
    - **The claims that wait**, added 2026-11-24 (design §8 part 22q). Claim R4's second and
      third rules, claim R13 and claim R14 judge a pattern by walks of its program. `init`
      makes none of them (`searcher_claim.zig`).
      - A searcher judges them once its searches were given `claim_text_per_instruction`
        bytes of text, 64, for each instruction of the reverse program. The walks took 13 to
        123 ns an instruction in a cloud container, where a plain scan takes about 1 ns a
        byte. So a searcher makes them once, after a scan that cost it about half as much or
        more. Until then the plain search answers, with the same answers.
      - A search counts the text from where it starts to the text's end, and not the part it
        covered. `(?:A+){100}|` matches the empty string at each byte of 99 `A`, and reads
        them all to do it: its searches covered no byte, and the searcher never judged. While
        a claim waits a count finds each match whole, so rebar's `slow/quadratic-regex-1x` ran
        at 0.59 to 0.72 of its base.
      - At `init` the walks made a pattern ready at 0.16 to 0.85 of the speed before, in every
        job of the paired runs at `e18f017`. rebar's `10-bounded-repeat/compile-context` ran at
        0.16, `unicode/compile/fifty-letters` at 0.45, and `[a-z]+ing` at 0.6. A searcher that
        reads a short text, or none, never pays for them now.
      - A searcher reads one flag for every claim of that file, `by_claim`: claims R4, R12,
        R13 and R14, and a claim that waits. A search with the flag takes that file's search,
        one call out of line. A searcher with no such claim keeps the search it had before
        these claims, and a searcher that judged and holds none gets it back.
      - `find` and `captures` keep a match's two offsets beside an `Outcome`, and never in an
        optional that two ways to the answer share. Such an answer came back through memory,
        stored as two words and read as one, and rows of many short matches ran at 0.74 to
        0.98 of their base (design §8 part 22q).
      - Refused: a limit on the program's length. It leaves the walks' cost on every program
        under it.
      - Refused: a judgment at the first search. A caller with one short text pays it in full.
      - Hyperscan (Wang and others, NSDI 2019) finds such literals by a dominator analysis of
        the pattern's graph, and runs its automata only near a literal's place. The walk that
        leaves an instruction out is that analysis for one instruction.
      - Not built: a set of literals in a match's middle, as in `([A-Za-z]awyer|[A-Za-z]inn)\s`;
        a literal that one branch of an alternation holds; and a literal with a letter of two
        cases.
      - `Claims.inner` turns it off. `Matches.count` takes `find` under it.
    - The window (amended 2026-11-25, design §8 part 22q): where every match holds a literal at
      most `window_lead_max` bytes after its start, and no claim from R2 to R5 or R14 holds, the
      forward DFA's state that waits goes to that many bytes before the literal's next place.
      From there claim R1's skip goes to the next byte that can start a match
      (`dfa_window.zig`).
      - No match starts more than the bound before the first place of the literal, so the scan
        from there gives the answer from the scan's start. Every byte from there on goes through
        the DFA, so the part of a match before the literal may hold the literal's bytes, which
        each rule of claims R4 and R14 refuses.
      - `dfa_inner.window_of` takes claim R14's candidates: an instruction of the reverse
        program that every match passes, and the literal it reads. The length walk of claim
        R4's second rule bounds the part before the literal, with paths that reach no `match`
        counted too. Of several, the longest literal, and of those the smaller bound.
      - A scan keeps the next place it found while it has not passed it, so a text whose
        places stand close together pays one search for each place.
      - It is judged with claim R14, once the searches were given enough text, and only where
        R14 took no literal. `Claims.window` turns it off. A new field of `SearcherClaims`
        changes the public API, so the next release is a MINOR one (decision 65).
      - rebar's `imported/sherlock/ing-suffix-limited-space` and `imported/leipzig/ing-whitespace`
        ran at 1/3.5 and 1/2.8 of Rust's crate on the N2 before it. Their DFA read every byte,
        since the part before `ing` may hold `i`.
      - This is the filter of a regular expression by a factor that every match holds: find the
        factor, and read a window around it. Navarro and Raffinot describe it in "Flexible
        Pattern Matching in Strings" (Cambridge University Press, 2002), and GNU grep runs its
        DFA on the lines that hold the string its `dfamust` finds.
      - Over a set of literals, one for each way (the owner's ruling of 2026-11-25): where no one
        literal holds, and the ways from one split of the reverse program each take a literal
        from their first instruction, `dfa_window_set.window_set_of` reads them. Every match must pass one
        of those instructions, and the part before each literal must take at most
        `window_lead_max` bytes. Claim R5's `LiteralSet` then finds the next place of any of
        them, from the first bytes of each, as many as the shortest literal holds. At most
        `window_ways_max` ways. A way whose literal holds a place that folds gives no set. The
        set stands in the forward DFA's `literals`, which claim R5 leaves empty wherever the
        window takes a set, so a `Searcher` holds no second `LiteralSet`.
        rebar's `imported/leipzig/awyer-inn`, `([A-Za-z]awyer|[A-Za-z]inn)\s`, ran at 0.18 of
        Rust's crate on the N2 before it. This entry refused the set first, since one cut served
        the rows it was built for, and the owner's ruling admits it.
      - Refused: a bound past `window_lead_max`. A text of places that stand close together
        costs each byte up to that many reads of the state that waits.
    - `Searcher.captures` gives a match's groups as `SearcherGroups`: the slots the search wrote,
      read in place, which hold until the searcher's next search (amended 2026-11-23, design §8
      part 22n). It copied each group into the caller's `?Span` values before. rebar's lexer row
      has 89 groups, unset but for one or two in each match, and the copy cost it 15% of its
      instructions. Rust's crate writes its slots into the caller's `CaptureLocations` and reads
      a span from them where asked. No program called `captures` yet, so the change broke none.
      - A program of no group but the whole match takes the DFAs' span, and runs neither.
      - `SearcherClaims.backtrack` turns it off. `bench-regex`'s `stdx, no skip` keeps it on.

    - A pattern that is an alternation of more than `literal_set_max` literals and nothing else,
      each alone or in `(?:` and `)`, compiles as a trie (`literal_trie.zig`, added 2026-11-22,
      design §8 part 22n). rebar's dictionary, 2,663 words, wrote one alternative a word, and
      each state of a DFA visited every word: stdx ran it at 1/15,000 of Rust's crate, which
      takes such a pattern as a set of literals for Aho-Corasick.
      - The literals are sorted in the storage past the program and taken by Daciuk's
        construction, as a class is: common starts are taken once and equal nodes written once.
      - The forward program keeps the leftmost-first rule. Two literals that match at one place
        meet in the node where the shorter ends. A branch's answers are its literals that no
        earlier literal under it starts. The node's end goes after the branches whose answers
        come before its literal, and before the others. A node with a branch whose answers stand
        on both sides of its end has no order, and the parser compiles the pattern, as it does
        any other pattern. The reverse program keeps the longest match, so no order binds it.
      - Claim R15, added 2026-11-25 (design §8 part 22q): where its DFAs cannot answer, a trie's
        search is Aho and Corasick's, in the cache's words. rebar's
        `dictionary/search/english-10`, 43,029 words, ran at 1/145 of Rust's crate on the N2. Its
        reverse DFA did not start in the default cache, so each search ran the matcher, at about
        1 MB/s.
        - The DFAs cannot answer where one did not start, or once they gave up for good. The
          first such search builds the automaton, at most once. It takes the DFAs' words, so it
          turns both DFAs off for good. A count, which reads the forward DFA alone, builds none.
        - A first walk of the program writes nothing: it checks that the program is a trie's and
          counts its nodes. A build that the words do not hold is refused before it writes a word,
          so the DFAs still answer.
        - The automaton is the trie of the program's literals, one node for each start of a
          literal, in breadth-first order, so a node's children stand together. A node keeps its
          octet, its children, its depth, its fail node, and the longest literal that ends its
          text, with that literal's rank.
        - A rank is a literal's place in the order the program prefers. A walk of the trie
          takes each node's branches and its end in the program's order, and counts the ends.
        - The first nodes take a full row of next nodes, one for each class of octet, as many as
          the cache's words hold after the nodes. Any other node finds its child in a list, and
          goes to its fail node where no child takes the octet.
        - A node's text starts at the search's offset less the node's depth. The search goes on
          while that start is at or before the start of the best match found. Of two literals
          at one start, the lower rank wins.
        - It applies where the forward program past its saves holds splits, jumps, ranges of one
          octet and `match` alone, each node goes on by an octet once, no literal passes 255
          bytes, and the nodes and a row for the root fit the cache's words. Otherwise the matcher
          reads the text, as before. `SearcherClaims.automaton` turns it off. It is a new public
          field, so the next release is a MINOR one (decision 65).
        - Refused: a larger default cache, which the owner ruled (`cache_words_default`); a full
          row for every node, 55 MB for the dictionary; and Teddy past `literal_set_max`
          literals, whose buckets would each hold thousands of literals.
        - Sources: Aho and Corasick, "Efficient string matching: an aid to bibliographic
          search", Communications of the ACM 18(6), 1975; and Rust's aho-corasick 1.1.5, read
          for its methods by the owner's ruling of 2026-11-21: a full row for the nodes near the
          root, and a list for the others.

    **What bounds a search.**
    - Time: at most m steps an octet for the matcher, with m the program's instructions, and one
      table read an octet for a DFA whose states fit its cache. A thread copies its slots as it
      moves, so a search that keeps k slots costs O(m·k·n) over n octets. Barrière and
      Pit-Claudel (PLDI 2024) show the same factor in RE2's and Rust's simulations. A search for
      the match alone keeps 2 slots, and the capture groups cost only over the match.
    - The m is the pattern after its range quantifiers are copied. Turoňová and others (USENIX
      Security 2022) made RE2 take 228 s and Rust's regex 96.7 s over 50 MB with
      `Oid=[^\x0D\x0A]{1000}`: a count of 1,000 is 1,000 instructions, and a DFA of such a
      pattern has more states than any cache. RFC 9485 §8 lets an implementation limit a count
      and the nesting of counts. `repeat_max` holds each count and each product of nested counts
      at 1,000, RE2's and Go's limit, and the caller's storage bounds the program.
    - Memory: the storage, the matcher's memory and the cache are the caller's, each of a size
      the caller chose. Nothing grows.
    - The parser's stack: `depth_max` frames, in its own stack frame. Go's regexp took a stack
      overflow from two megabytes of nested parentheses (CVE-2022-24921).
    - Every match in turn can cost the square of the text. A pattern such as `a|a.*z` over a text
      of `a` alone makes each search read to the text's end. Rust's regex documents the same
      bound, and Go's issue 11181 was closed as unavoidable under these semantics.

    **The limits.** In `regex.constants`, each with its reason: `repeat_max`, 1,000; `depth_max`,
    96 open groups; `class_ranges_max`, 2,048 ranges a class; `groups_max`, 4,096 capture groups;
    `instructions_max`, 2^24; `dfa_states_min`, 20; `dfa_octets_per_state_min`, 10;
    `dfa_give_ups_max`, 8; `cache_words_default`, 2^20 words; `dfa_slots_first`, 64, the slots
    of a cache's hash table that `init` and a clear write before the table doubles; and
    `dfa_run_plain_rows_max`, 3, the plain rows one after another that a run of matches takes.
    Claim R2's: `literal_len_max`,
    32; `literal_prefix_len_min`, 2; `literal_steps`, 4; `literal_wide_steps`, 8; `case_bit`, 0x20;
    and `avx2_lanes`, 32. Claim R5's: `literal_set_max`, 64; `literal_set_count_min`, 2;
    `literal_fork_len_max`, 8; `literal_compare_max`, 8; `teddy_count_min`, 4;
    `teddy_buckets`, 8; and `literal_set_slots`, 128. Claim R6's: `one_pass_instructions_max`,
    1,024. The program's: `ranges_scan_len`, 4. Claim R7's: `pair_classes_max`, 32; `pair_states_max`, 64; and `pair_memory_parts`,
    4. Claim R1's: `skip_lanes`, 16; `skip_steps`, 4;
    `skip_ranges_max`, 3; `skip_scalar_run`, 8; `skip_trial_visits`, 256;
    `skip_octets_per_visit_min`, 8; `skip_rest_octets`, 2^16; and `skip_rest_doublings_max`, 4.
    Claim R9's: `stay_records`, 8; and `stay_octets_per_visit_min`, 32. Claim R4's:
    `suffix_before_len_max`, 8; and `length_steps_per_instruction`, 8. Claim R14's:
    `inner_candidates_max`, 8. The account's, for claim R14 and for claim R4's second and
    third rules: `account_place_bytes`, 64; `account_credit_bytes`, 2^12;
    `account_balance_max`, 2^13; `account_rest_bytes`, 2^16; and
    `account_rest_doublings_max`, 4. The claims that wait: `claim_text_per_instruction`, 64.

    **The checks.** Design §8 step 22 holds what each printed, and the mutations.
    - Each form of the syntax has a table of patterns, texts and the groups they must give, and
      each refusal has its patterns.
    - Every answer must be the same when the text arrives in the pieces a seed draws.
    - `Searcher` must give what `Matcher` gives from every offset of every text, with room for
      thousands of states, with the least cache, and with none, for the tables and for patterns
      a seed generates. Bhuiyan and others (2024) warn that an engine with more than one
      implementation needs its corner cases studied, and this comparison is that study.
    - The fuzzer gives any octets as a pattern and as a text, under the same comparisons.

    **Proved in Lean, as entry 28 proves `json`'s machines.** `spec/lean/Stdx/Regex/Utf8.lean`
    holds the `utf8` module's encoder and `utf8_ranges.zig`'s range splitter as definitions, in
    Lean's core alone.
    - `encode_char` and `char_encode`: the encoder writes exactly the sequences that RFC 3629
      §4's syntax derives, which `Stdx.Utf8.Char` already transcribes.
    - `sequences_iff`: for every range up to U+10FFFF, octets fall in one of the split's
      sequences exactly when they are the UTF-8 of a scalar value of the range. So a class of a
      program takes each of its scalar values, no surrogate, and no other octets.
    - The proof is of the Lean definitions. `Vectors.lean` writes their sequences for the 630
      ranges between 35 scalar values where an encoding changes, and a Zig test requires
      `utf8_ranges.Splitter` to give the same sequences in the same order.
    - Added 2026-11-24 (design §8 part 22r): the searcher's claims, each as a function over three
      scans and a theorem that the function gives the matcher's answer.
      - `Stdx/Regex/Search.lean` says what the matcher answers from an offset, with no program
        in it: the least start of a match, and the end the pattern's order prefers there. It
        states what `Literal.find`, the reverse scan and the forward scan must give.
      - `Stdx/Regex/Suffix.lean` holds claim R4's loop. `bySuffix_answer`: the loop gives the
        matcher's answer where every match ends with the literal and a byte of the literal
        stands in no part of a match before it. `one_end`: the loop needs no forward scan.
        `starts_after_place`: a reverse scan reads no start at or before the place before its
        own.
      - `Stdx/Regex/Program.lean` holds the instructions and a program's paths over a text.
        `Stdx/Regex/SuffixRule.lean` holds `suffix_rule`: claim R4's two preconditions follow
        from what `Literal.walk` and `dfa_suffix.before_takes` find in the reverse program.
      - `Stdx/Regex/Required.lean` holds the wider search, which scans forward from the start it
        finds. `byRequired_answer` needs `NoEarlier`: a match that ends before another match
        starts at or before it, or the other's start has a match that ends there too.
        `needs_no_earlier` gives the text `1xabab` under `(?:[a-z]|[0-9][a-z]ab)ab`, where the
        search without that precondition gives the match from 1 and the matcher the match
        from 0. Four rules give `NoEarlier`: R4's rule for any byte of the literal, one length
        for every match, a separator class that ends the part before the literal, and one that
        starts it. `byGuarded_answer`: a reverse scan that may give up changes no answer.
      - `Suffix.lean` also holds `Rising`: a match that ends before another match starts
        before it. Under it claim R4's loop needs no forward scan (`bySuffix_rising`). Claim
        R4's rule, one length for every match, and a separator that ends the part before the
        literal each give it. The separator's rule reads the literal's first byte alone.
      - `Stdx/Regex/Inner.lean` holds claim R14's loop, `byInner`, and `byInner_answer`. Its
        precondition is a rule for the part before the literal alone, and the part after it
        may take any count of bytes.
      - `Stdx/Regex/Edges.lean` holds claims R11, R12 and R13: `atStart_answer`,
        `fromEnd_answer`, `excluded_answer`, and `excludes_iff` for the one compare.
      - `Stdx/Regex/Prefix.lean` holds the skip of claims R2, R3 and R5 to a literal that
        starts every match, and `gap_of_byte`: claim R4's first rule holds for any byte of
        the literal. `Stdx/Regex/Count.lean` holds claim R10: `count_eq`.
      - `Stdx/Regex/Window.lean` proves the window's search, `answer_from_window`, from
        `Within`: every match holds the literal at most the bound after its start.
        `Stdx/Regex/RulesWindow.lean` decides it from a program: `windowOn`, with
        `window_program`. `Stdx/Regex/RulesWindowSet.lean` decides it for a set: `windowSetOn`,
        with `windowSet_program`, from `passesAnyOn`, which shows that every match passes one
        of several instructions. The script runs each for each window that a searcher took.
      - `Stdx/Regex/RulesPrefix.lean` decides from a program that every match starts with a
        literal, for a program with any count of ways to start: `leadsOn`, with
        `leads_program`. The script runs it for each literal that a searcher's forward DFA
        goes to, so the choice of claims R2 and R3 is held for every text.
      - `Stdx/Regex/Closure.lean` and `Stdx/Regex/Matcher.lean` hold the matcher for a search
        from one start (design §8 part 22h). `closure_value`: one `visited` set for all the
        seeds of a position changes no first value among its threads. `run_eq`: the matcher
        gives the end that a backtracking matcher finds first, where that matcher tries each
        thread to the end of the text before the next and reads an instruction once at a
        position. The model holds no capture slot.
      - `Stdx/Regex/MatcherPaths.lean` holds that backtracking matcher to the program's paths
        (`backtrack_sound`, `backtrack_complete`), and `textOf` gives a program's matches as
        `Search.lean` asks for them. `Stdx/Regex/MatcherSearch.lean` holds the search from any
        offset: `search_answer`, the matcher's end is the end of the search's answer.
      - `Stdx/Regex/Dfa.lean` holds the forward DFA's states and `Dfa.build`. `scan_answer`:
        the forward scan gives the end of the search's answer. `Stdx/Regex/Reverse.lean`
        holds the reverse DFA's scan: `scanBack_some`, `scanBack_least` and `scanBack_none`,
        the least start of a match that ends at an offset. Those three take as given that
        the reverse program takes each match read backward, and nothing else.
      - `answerOf_isAnswer` gives the search's answer as a function, and
        `src/regex/matcher_vectors.txt` holds its values for 272 programs and 9,749 searches.
        A Zig test requires `Matcher.find` to give each one, and
        `tools/matcher_model_check.sh` makes the same check on the programs a new seed draws.
      - The same script holds `Matcher.find` and `Searcher.find`, with every claim and with
        none, new and after a long read, and with a small cache, to the proved answer on the
        programs that `compile` gives the patterns a seed draws, over texts of up to 1,024
        bytes. `isAnswer_of_isAnswerOf` proves each answer of a long text from two passes. `Stdx/Regex/Hypotheses.lean` holds two functions that decide the theorems' two
        hypotheses, each with its proof: `isExact` for a program, and `reversesOn` for a
        program's two halves on one text. The script runs both on each program and text.
      - `Stdx/Regex/Searcher.lean` joins the claims to the DFAs, with no scan taken as given.
        `byDfa_answer`: the forward DFA's scan and then the reverse DFA's give the matcher's
        answer. `bySuffix_program`, `byRequired_program`, `bySkip_program`, `atStart_program`
        and `fromEnd_program` are claim R4, the wider search, the skip of claims R2, R3 and
        R5 to one literal, and claims R11 and R12, over a program's own scans. They take a
        rule of where a match starts, which a third function decides for one text.
      - `Stdx/Regex/Rules.lean` decides claim R4's first rule from a program: `apartOn`,
        with `apart_program`. `RulesWide.lean` and `RulesSeparator.lean` decide the second
        rule and the third: `wideOn`, with `wide_program`. The script runs them for each
        literal that a searcher took by a rule, so the choice is held for every text, and
        not for the drawn one alone.
      - `Stdx/Regex/SearcherInner.lean` gives claim R14's scans for a program: `innerOf`,
        whose reverse scan starts where the reverse program stands after the literal.
        `RulesInner.lean` decides the claim's rule: `innerOn`, with `inner_program`. Every
        match passes the instruction that takes the literal's last byte, and one of claim
        R4's three rules holds for the part of a match before the literal. The script runs
        `innerOn` for each literal that a searcher took for claim R14.
      - A literal is a list of places in these files, and a place that folds holds a letter's
        two cases, as `Literal.walk` reads a letter of `(?i)`. Each rule reads both: the
        first rule holds where the part before takes neither case of the first place, and
        the third where neither is a separator.
    - Not proved: the parser, the builder, a DFA's table and the claims that change how it
      reads its bytes, and the Zig code of `Literal.find`. `Stdx/Regex/Captures.lean` holds
      the matcher with the slots of each thread, and proves that its match ends where the
      proved matcher's does. No theorem says which path wrote the slots, and none holds
      claim R6's one thread or claim R8's backtracker: the script holds the groups of all
      three to the model's on each program and text it draws. Three
      things hold by a proved check for each program and text a run draws, and by no proof
      for the builder: a node's ranges stand apart, the reverse program takes each match
      read backward, and a match that starts before a continuation byte is empty. For a
      program with a claim's literal, the check also holds that no match starts there.
      Claims R10 and R13 are proved over scans taken as given, and not yet over a program's.
      Claim R14's proof has no guard that leaves the literal's places after a forward scan
      read far: the guard changes a search's cost and no answer. Design §8 parts 22h and 22r
      name their order.

    **What the hosted runners measured, 2026-11-21.** `bench-regex` ran at `22f6bba` in five jobs
    on the Neoverse N2 and in three on the AMD EPYC 7763 (design §8 step 22, part 22l, names
    the runs). Each number is stdx's rate over another library's in one job, as the median of
    the jobs, the N2 first. The README's two charts draw them.
    - A search for a literal: 1/11 to 0.68 of Rust's crate, and 1/22 to 0.19. Rust's crate
      searches for the literal's octets with vectors before its automaton runs. stdx skips to
      an octet that can start a match, which is claim R1, and has no search for a whole
      literal yet (part 22c). Against Go's regexp the same rows stand from 0.19 to 113, and
      from 0.12 to 85: Go is ahead where a pattern starts with one literal.
    - A search that starts with a class: 0.95 to 2.62 of Rust's crate, and 1.01 to 2.01.
    - A pattern that validates a short text: 0.88 to 1.07, and 0.93 to 1.04.
    - The CPU model decides some rows. Three more jobs drew a Xeon 6973P-C, a Xeon 6975P-C and
      an EPYC 9V74, and the chart draws one model (entry 85). The EPYC 7763 is the best of the
      four for stdx on the six rows of short texts, and the worst on 21 of all 47 rows. On the
      other three a short text stands at 0.76 to 1.00 of Rust's crate, and three class rows
      that the EPYC 7763 puts at 1.01 to 1.03 stand at 0.92 to 1.07. The same binary ran on
      each. A review found this, and the README states the range over every model.
    - The capture groups of a short text: 0.22, and 0.19. stdx runs the matcher for them, and
      part 22d holds what would replace it.
    - `[a-q][^u-z]{13}x`, the worst row: 1/2630 of Rust's crate, and 1/2111. The pattern's DFA
      has more states than `cache_words_default` holds, so stdx runs the matcher, at 1.5 MB/s.
      Go's regexp runs at 7 times that, and mvzr at 10 to 11 times.
    - A pattern with `\b`, where claim R1 is off: 1/26, and 1/44.
    - A compile: 1.06 to 30 times Rust's crate, and 0.76 to 26 times. Go's regexp compiles
      faster than stdx on 14 of 23 patterns, and on 16, by the chart's rule. mvzr compiles
      faster on each of 21, and zig-regex on 18 and on 21.
    - Go's regexp, mvzr and zig-regex stand behind stdx on every search that starts with a
      class and on every short text that each of them answers as Go's regexp does.
    - The code follows pepegrillo's performance method as its `e94a349` holds it: the matcher
      is the reference that steps once an octet, the searcher takes the common shapes, and the
      two are held together on every short text over five letters (its step 3). The matcher's
      flags are still `bool`, which Zig 0.16 stores narrower than an octet; the first profile
      decides them.

    **The alternatives refused.**
    - A backtracking matcher that remembers the states it visited (Davis, Servant and Lee, IEEE
      S&P 2021): it is linear in time, and takes memory that grows with the text, so it cannot
      take a stream. RE2 keeps one for texts whose table fits 32 kB. It may come as a claim for
      short texts.
    - Derivatives, as .NET's NonBacktracking engine (Moseley and others, PLDI 2023) and RE#
      (Varatalu, Veanes and Ernits, POPL 2025) use them. RE# reports the best times of the
      engines it compares. A derivative is a term built and interned on demand, which needs an
      arena that grows; .NET falls back to a simulation past 10,000 states, and RE# has no
      fallback and no capture groups. A later experiment, with a fixed arena.
    - Tagged DFAs (Laurikari, SPIRE 2000; Trofimovich, 2017), which carry capture offsets in
      registers. Trofimovich reports that counted repetition blows them up, and they are built
      before the search and not during it.
    - One DFA built whole: its states can be exponential in the pattern, which no fixed memory
      holds.
    - A bit-parallel simulation (Baeza-Yates and Gonnet, CACM 1992; Navarro and Raffinot, 2004),
      which Hyperscan (Wang and others, NSDI 2019) runs for automata of at most 512 states. It
      serves small programs only. A later claim.
    - POSIX's leftmost-longest groups: Borsotti and Trofimovich (2021) give O(n·m²·t) for them,
      and report that RE2's method for them is not correct.
    - A parser that builds a tree, or recurses: it needs memory that grows with the pattern, and
      a stack the pattern chooses.

    **What the owner ruled, 2026-11-21.**
    - The engine takes no name of its own. It is the `regex` module, as each module of stdx is
      named for what it holds. A second name was weighed and refused: it would stand in prose
      alone, where the code says `regex`.
    - `bench-regex` compares the module with popular libraries in Rust, Zig and Go, under entry
      8. Built (design §8 step 22, part 22l). The baselines:
      - Rust's `regex` crate 1.13.2, the crate Rust programs use, by its `bytes::Regex`.
      - Go's regexp, of Go 1.27.4.
      - zig-regex 0.1.3 and mvzr 0.3.9, the two libraries in Zig that build with Zig 0.16, each
        at a commit `build.zig.zon` pins.
      - RE2 itself is no baseline: the owner named three languages, and its answers are held
        through its logs. It may join later.
      - Each pattern spells its classes out and holds no `\d` or `\w`, which Rust's crate
        reads as Unicode's and the others as ASCII's. No haystack holds an octet that is not
        UTF-8, where the engines differ by design.
      - A candidate's answer is held to Go's regexp's before it is timed. zig-regex's search
        does not pass a line feed, so it takes a haystack one line at a time, and it takes
        texts that three of the validation patterns refuse. mvzr has no `(?i)` and no groups.
        Each such cell says `refused`, `differs` or `none`.
      - Two reviews of the first reports and of the chart, on 2026-11-21, changed the method.
        The owner asked for a review by a second reader.
        - A search's answer is the count of the matches and the sum of each match's start and
          end. A count alone let Rust's crate run a search that finds each match's end only,
          where the others found both ends: up to 1.3 times less work in the reviewer's
          measure.
        - A batch of short texts is the texts one after another and the offset where each
          ends, made before the clock starts. With a line feed after each text, each
          candidate paid its own price to find it, from 0.98 to 1.23 of its call.
        - A validation has 65,536 texts, each made anew, and the seed chooses which are
          valid. The first 1,024 texts, valid and not in turn, were an input a branch
          predictor learns, the fault entry 45 names.
        - A last column times stdx again, as the first column does, last in each round.
          stdx over that column shows how far one code path differs from itself, and the
          chart takes each panel's band from it.
        - The compile table gives Rust's crate the form of a pattern that it searches with.
        - The searches are in three groups, and a count never mixes them: a literal to find, a
          class to start with, and the other shapes. The rows that joined: two patterns with
          an assertion, where claim R1 is off; `[a-q][^u-z]{13}x`, whose DFA has more states
          than the cache holds, so stdx runs the matcher; a class past ASCII over a text
          that the benchmark makes in four scripts; and three patterns over a second text.
          No constant of claim R1 was chosen with the second text or the text in four
          scripts. A pattern with `\b` goes to Rust's crate as `(?-u:\b)`, the ASCII word
          boundary that the others read.
        - Each round times the candidates in another order: it starts one candidate later than
          the round before, and `stdx, again` stays last (`timing.time_rotated`, added
          2026-11-23). In one order, each candidate took the same place and ran after the same
          candidate in every round, so an effect of the place stayed with the candidate. A
          rotation moves each candidate's place. It keeps which candidate runs after which,
          except at the start of a round.
        - What the reviews asked for and the benchmark does not do: no row shows a pattern that
          stdx refuses, such as `\p{L}`; and no row shows a pattern that takes a backtracking
          matcher a time exponential in the text, where a candidate could run for hours.
      - The held-out set, by the owner's ruling of 2026-11-22 on a staff data scientist's
        review. Every pattern above was written for this benchmark, by the work that tuned stdx,
        and several claims were judged on those rows. So a count over them can say more about the
        choice than the engine.
        - The set is every benchmark of rebar's curated set, at commit 463d00f, whose engines
          name Go's regexp or RE2: 41 of its 55. The rule names no row by what stdx does on it,
          and `bench/regex/rebar_cases.py` writes `bench/regex/regex_rebar.zig` by it.
        - Each benchmark runs under rebar's own model, pattern and haystack: count,
          count-spans, count-captures, grep, grep-captures or compile. Every candidate's answer
          is held to the count rebar's definition gives Go's regexp.
        - Under the count model, rebar's runner asks Rust's crate for `find_iter(..).count()`,
          which finds each match's end alone. stdx's side calls `Matches.count`, which counts the
          same way (claim R10, added 2026-11-23). Go's regexp has no such call.
        - Rust's crate takes rebar's `unicode` and `case-insensitive` options and the NFA size
          limit of rebar's harness. stdx and Go's regexp take `(?i)`, as rebar gives Go.
        - zig-regex and mvzr are not timed on it. The tables above time them at a hundredth to
          a four-thousandth of stdx's speed, and the set's haystacks hold up to 32 MB.
        - No claim is judged on a held-out row, and no constant is chosen with one. The report
          counts the set apart from the tuned rows, and a chart of its own draws it (entry 85).
        - Design §8 part 22n works on the rows where the set found stdx behind, so from part 22n
          the set is held out no longer (2026-11-23). Part 22n counted the instructions of all 41
          rows, in all 13 of rebar's groups, and changed stdx by what they showed:
          - Claim R9 came from the rows of `14-quadratic` and `06-cloud-flare-redos`, and its
            `stay_octets_per_visit_min` from `10-bounded-repeat/capitals`.
          - Claim R10 came from the rows of the `count` model.
          - The owner ruled `cache_words_default` after the DFAs of `03-date` and
            `10-bounded-repeat` did not start.
          - The set's counts now say what the tuned rows' counts say: how stdx runs on patterns
            that its tuning saw. The names `--held-out`, `regex_held_out.zig` and `regex-rebar`
            stay.
        - rebar's author also wrote Rust's crate, and rebar's `BIAS.md` says its curated set may
          favor that crate. Until part 22n, the set took away the bias toward stdx, and it can
          hold one toward the baseline. A row stdx loses on it is no less a loss for that.
        - `tools/corpus/fetch.sh` fetches the set's 15 files from rebar's commit with
          `-Doracles`, about 45 MB, each pinned by SHA-256.
      - rebar's other benchmarks, by the owner's ruling of 2026-11-23, who asked for a chart that is
        fair and objective. The set of the tables above was written for this benchmark, and stdx
        was tuned on it and on rebar's curated set.
        - The set is every benchmark of rebar's definitions at commit 463d00f, outside its curated
          set and its tests, whose engines name Go's regexp or RE2 and whose model the benchmark
          runs: 197 of them. The rule leaves out `regex-redux`, a program of its own with no
          pattern. No work on stdx had measured one of them.
        - No change to stdx is judged on these rows, and no constant is chosen with one. If a
          change is ever made for one of them, this entry names it, and the README says from then
          on that the set is tuned.
          - One change was made for one of them: bytes, above, for the answer of
            `unicode/compile/match-every-line-ascii`. It was judged on that answer and on no
            speed. stdx now runs each benchmark of both sets that leaves `unicode` off in bytes,
            as Rust's crate runs it, so the change alters the programs of most rows. The README
            says so beside the set's chart.
          - **The owner ruled on 2026-11-24 to tune stdx on this set too.** The runs at
            `1df5f9f` put stdx behind Rust's crate on 90 of its 181 searches on the N2, the
            worst at 1/24,500. Asked whether to tune the whole set, or to seal half of it by a
            rule first, the owner answered: "Tune it". From design §8 part 22q, changes are
            judged on these rows, and claims R11, R12 and R13 are the first. So the set no
            longer shows how stdx runs on patterns that its tuning did not see, and the README
            says so beside the chart. The runs at `1df5f9f` are the last that came before any
            such change. No untuned set is left.
        - rebar's README says that these benchmarks mostly serve to make Rust's regex crate faster,
          and its `BIAS.md` says that they may favor that crate. So the set can lean toward the
          baseline, and not toward stdx.
        - Each candidate must give the count rebar's definition gives its engine, as rebar
          checks its own: Go's regexp's, Rust's crate's, and RE2's for stdx, whose syntax and
          reading of invalid UTF-8 are RE2's. Of the 238, two give the three engines different counts.
          On `unicode/compile/match-every-line`, Go's regexp reads invalid UTF-8 as U+FFFD and
          counts 4, where the others count 3. On `unicode/codepoints/letters-one`, each count
          follows the engine's release of Unicode's tables. rebar records 1244 for Go and 1250
          for RE2, and Go 1.27.4 and stdx, on Unicode 17.0.0, give 1333. So that row times Rust's
          crate alone.
        - The haystacks take rebar's `trim` and `append`, and the patterns its `prepend` and
          `append`, in the order of rebar's `FORMAT.md`. `bench/regex/rebar_cases.py` writes both
          sets into `regex_rebar.zig`, and `tools/corpus/fetch.sh` fetches 25 more files from the
          same commit, about 120 MB, each pinned by SHA-256.
        - The alternatives refused: rebar's patterns on the corpora stdx already pins, which
          change rebar's tasks; and the 34 benchmarks of the count, span and compile models
          alone, which leave out the 7 of grep and captures, where stdx trails Rust's crate on
          the tuned rows.
    - The owner asked whether the oracle check can run in a couple of seconds, whether the
      engine can use vectors, and whether a cache can help.
      - The check ran 2 min 13 s because it started a new searcher for each case, so no DFA
        state served a second text. The lazy DFA's cache is the engine's cache, and the check
        now keeps it for a pattern's texts: 22 s on four cores. Its work is 47 s of one core,
        so a few seconds need more cores, and it starts a thread for each (part 22b).
      - Vectors: claim R1, above.
    - RE2's forms that RFC 9485 §3 refuses. stdx takes the named classes, the `]` that comes
      first, the `-` that starts no range and the octal escapes, each as RE2 reads it. Built
      (design §8 step 22, part 22g). `\C` stays refused: it takes one octet of any value, so a
      match could cut a scalar value in two.
    - RFC 3629's UTF-8 goes to a module of its own, `utf8`, which `json` and `regex` import.
      Built (design §8 step 22, part 22k). "UTF-8 in one place" above says what it holds.
    - The oracle and RE2's own tests go in the tree, both, as `zig build differential-regex
      -Doracles`. Built (design §8 step 22, part 22b).
      - Go's regexp is the oracle over generated patterns. It holds RE2's syntax and its
        leftmost-first matches, and Go is already a ruled toolchain (entries 68 and 69). go
        builds it as a c-archive from `tools/oracle/go_regexp/`, by the release its go.mod
        names, as it builds the Go baselines of `bench/`. The release is Go 1.27.4, the latest
        stable one on 2026-11-21, which the owner asked for.
      - RE2's `make log` writes what RE2 answers on its search tests and its exhaustive tests,
        and Go's repository keeps both logs. `tools/corpus/fetch.sh` fetches them at the tag of
        the same release, `go1.27.4`, and `build/oracle_regex.zig` pins each by SHA-256. The
        two files are the same octets at `go1.24.7`, where they were first read.
      - A difference passes only by an entry of `tools/oracle/verdicts_regex.zig`. The entries
        are stdx's refusal of `(?i)` past ASCII, of `\C` and of `\p`, and RE2's match between
        the octets of one scalar value, where Go's regexp must give stdx's answer. Go's own
        tests of these logs leave such cases out.
      - Each log's count of equal answers is pinned, so a refusal that an entry allows cannot
        grow unseen.
      - Go's regexp reads an octet that is not UTF-8 as U+FFFD, where RE2 and stdx match no such
        octet. So the generated texts are UTF-8, and the tables of `matcher_test.zig` hold the
        other texts.
      - Each line of a log also holds RE2's leftmost-longest answers, which stdx has no call
        for.
      - Before the check was in the tree, two runs outside it gave 2,300,000 generated cases to
        Go 1.24.7's regexp. stdx refused 223,731 for `(?i)` past ASCII, and all but 7 of the
        other 2,076,269 gave Go's groups. The 7 were one fault of that release's parser. Where
        two alternatives started with the same letter, one of them under `(?i)`, it took the
        letter out of both and kept one rule for its case: it read `A(?i)b|a` as
        `A(?i:B|(?:))` and found no match in `a`. Go 1.27.4 reads it as `A(?i:B)|(?i:A)`, and
        the check has no entry for the fault.
    - The check over a whole buffer moves from `json` into `utf8`, with the CPU's features: the
      owner's ruling of 2026-12-01. `json.is_utf8` was the only call that checked a whole slice.
      So a program that checked text it did not write as JSON called the JSON module, and split
      short texts from long ones itself. Built (design §8 step 36):
      - `utf8.is_valid(octets, features)` checks at the widest level the features allow. The
        variant objects of AVX2 and AVX-512 move into `utf8` (entries 21 and 39).
      - The block check that `valid_by` and json's string walk share moves with it. The owner
        chose one namespace for a vector loop: `utf8.block` holds `Form`, `has_lookup`,
        `error_lanes` and `error_octets`, and `utf8.cut_character_len` sits beside it.
      - `json` keeps its own `lookup` and `loaded` for its escapes, as `regex` keeps its own.
      - `utf8` imports `platform` for `CpuFeatures`. The ruling adds that edge to the module
        graph. `utf8` needs no `codec`.
      - The owner named the call `is_valid`: `utf8.is_utf8` repeats the module's name.
      - `is_valid` makes the split by length that such a program made itself: a slice shorter
        than 32 octets is checked by words and octets (design §8 step 37).
      - `utf8.character_count` counts the characters of a slice that is UTF-8 whole, or gives
        null. The owner named it, as the module names one character's octets `character_len`.

    **Amended on 2026-12-30: the place of an error in the pattern.** The owner asked for it. A program that takes
    patterns from its users must show a user where a pattern is wrong, and the error alone does not say. Built
    (design §8 step 84):
    - `Options.diagnostics` takes a pointer to a `Diagnostics` that the caller owns. `compile` writes
      `Diagnostics.offset` there: the bytes of the pattern before the part that is wrong. With null, the default,
      it writes nothing, so a call written before this change compiles and gives the same answer.
    - The offset is where a part starts, and not where the parser stopped. A class with no `]` stops the parser at the
      pattern's end, and a user looks for the `[`. The comment of `Diagnostics` says what the part is for each error.
    - `toml.Parser.failure` and `xml.Parser.position` give a place in the same way: the error names the cause, and
      an object that the caller owns holds the place. `compile` is a function with no such object, so an option names one.
    - A byte offset and no line or column. A pattern is most often one line, and a caller that shows columns must choose
      what one column is.
    - The parser holds the offset, and reads no part of the pattern twice to find it. The one exception is a pattern that is
      not UTF-8, which it reads again after the error.
    - The alternatives refused:
      - A union of a program and a failure as the result. Each call would change, and `try` would no longer pass the
        error on.
      - A second function that finds the place of an error. It parses again, and it could disagree with `compile`.
      - An offset in `Program`. A pattern that `compile` refuses has no program.

    **Amended on 2026-12-30: the work of a matcher, in every build.** The owner asked for it. A program that runs
    patterns that it does not trust must limit what a search costs. The bound of invariant 18 is known before the
    search, but `\p{L}` has 300 nodes and most texts reach few of them. For a text of digits, its bound is
    about 300 times the work. Built (design §8 step 85):
    - `Matcher.work` counts one unit for each byte taken, one for each thread that a byte is given to, and one for each
      instruction that a thread tries. It is the count of invariant 18, which a test build kept, with the bytes added. A byte
      that no thread waits for still costs a step, and a count without it would charge nothing for such a text.
    - Under `Captures.groups`, each position also adds one unit for each 8 slots that a thread keeps, for each thread and
      for one more. A thread copies the slots of every group. With 1,000 groups and no such count, one unit took over 100
      times as long as with none. A search for the span or for no slot adds nothing.
    - The count depends on the program, the options and the text alone (non-negotiable 4). It is the same however the text
      is split. A clock gives a new number on each run.
    - `start` does not reset it. A caller reads it before and after the calls that it charges, and takes the
      difference. A reset would lose the work of a search that ended before the caller read it.
    - The count leaves out `init`, which clears `8 * Program.forward_len` bytes. A caller can call `init` once for many texts.
    - The caller stops the search. It chooses how many bytes to give to one call, and reads the work after it. So the
      matcher takes no limit and has no new status. The work of one call is at most the bound for its bytes.
    - It does not cover `Searcher`. The DFAs, the literal searches, the one-pass table and the backtracker each do work of
      another kind, and a count in each of their loops would make them slower. A caller that must charge exact work uses `Matcher`.
    - The count costs time. In three paired runs of `bench-regex`, the matcher alone took at the median from 4.3% less to
      5.5% more time for a search of 1 MiB on x86-64, and from 1.3% less to 1.4% more on aarch64. The slowest row took
      7.9% more. The faster paths of a `Searcher` do not count, and a search that falls back to the matcher does.
      Step 85 has the table. The owner asked for the count in every build. Without it, a program can charge only the bound.
    - The alternatives refused:
      - A count of the distinct instructions of each position, which `SparseSet` holds at no cost. It would not show a
        matcher that tries one instruction again and again, which is what invariant 18 forbids.
      - A comptime option that turns the count on. Each caller would then compile a matcher of its own, and the build that
        the benchmarks measure would not be the one that counts.
      - A limit in `Options`. The search would need one more status, and a test in the loop over the bytes.

    **Amended on 2026-12-30: a limit on the work of `compile`.** The owner asked for the work of a compile or for a limit on
    it. Neither the length of a pattern nor its program says how long `compile` takes. `(?:\pL\pL\pL){0}` 250 times is
    4,000 bytes. Its forward program has 253 instructions, and `compile` writes over a million for it. Built (design §8 step 86):
    - `Options.work_max` is the most work of a call, with no limit by default. `compile` checks it as it works, and
      stops with `error.WorkTooLarge`.
    - `Diagnostics.work` gives the work of a call, also of one that failed. So a caller can limit a compile and charge
      its user for it too. The limit alone would leave a caller with the bound to charge, as invariant 18 did for a search.
    - The unit is one byte read, one instruction written, or one range that a class goes through. The comment of
      `Diagnostics.work` has the list.
    - The limit holds inside a class too. `(?i)[\p{Any}\p{Any}...]` folds thousands of characters for each item and keeps one
      range, so `class_ranges_max` does not bound it.
    - `WorkTooLarge` is an operational error, as `NoSpaceLeft` is: the pattern is right, and a caller that allows more can
      compile it. It is an error of its own, since a caller that got `NoSpaceLeft` would try again with more storage.
    - The set of errors grows, so a program whose `switch` names each error of `regex.Error` must add one. Entry 65 makes that
      a MINOR release while stdx is before 1.0.
    - The count costs time, with a limit or without one. In three paired runs of `bench-regex`, a compile of the benchmark's
      23 patterns took from 5.4% to 6.6% more time at the median on x86-64, and no more on aarch64. Step 86 has the table.
    - The alternatives refused:
      - The work alone, given after the call. It does not stop a slow compile.
      - A limit on the length of a pattern. In a forward program, `\pL` is 3 bytes and 6,308 units, and a literal of 3 bytes is 9
        units.
      - A limit on instructions written, with no other unit. A class of 100 items of `\p{Any}` under `(?i)` takes over
        60,000 units and writes under 100 instructions.
      - A named limit in `constants.zig`. No value fits a program that compiles its own patterns and one that compiles
        its users'.

    **What waits on the owner.**
    - `cache_words_default`: 2^19 words, 4 MiB, by the owner's ruling of 2026-11-22. Rust's
      regex crate lets each of a pattern's two lazy DFAs take 2 MiB. At the 512 kB of 2^16 words,
      the DFAs of rebar's date and bounded-repeat patterns did not start, and the held-out set
      ran them on the matcher alone, at 1/314 and 1/8 of Rust's speed (design §8 part 22n). stdx
      takes the memory up front, where Rust's crate grows to it, so a caller with many patterns
      names a smaller size.
      - 2^20 words, 8 MiB, by the owner's ruling of 2026-11-26 (design §8 part 22q). At 4 MiB the
        reverse DFA of `overlapping-words/russian` and the forward DFA of `wild/url/search` did
        not both fit under either division, and the DFAs of `\p{L}{256}` did not start.
    - **owner** Non-negotiable 3 asks that a whole-buffer helper be built on the streaming call.
      `Searcher` is not: a reverse scan needs the whole text. It is held to the streaming call by
      checks instead, as a fast path is held to its checked path (entry 16).
    - The owner ruled on 2026-11-21 that Rust's regex crate may be read for its methods, as
      entry 67 allows for a baseline: regex 1.13.2, regex-automata 0.4.19, regex-syntax 0.8.12,
      memchr 2.8.3 and aho-corasick 1.1.5. No code, table or comment of theirs goes into stdx.
      What a method does is written again in stdx's words, with its source named.
    - Unicode's tables, generated from a pinned copy of the Unicode Character Database, for
      `\p{...}` and for `(?i)` past ASCII, which the owner ruled on 2026-11-22 (above). With them
      the module takes RFC 9485 §3's `\p{...}`.
    - **owner** The values of `depth_max` and `groups_max`, which no source fixes. The owner
      ruled `class_ranges_max`, `cache_words_default` and `literal_set_max` on 2026-11-22.

    **The sources.** Each was read for this entry on 2026-11-21, the papers at the address shown.
    - K. Thompson, "Regular Expression Search Algorithm", CACM 11(6), 1968.
    - R. Cox, "Regular Expression Matching Can Be Simple And Fast" (2007), "Regular Expression
      Matching: the Virtual Machine Approach" (2009) and "Regular Expression Matching in the
      Wild" (2010), `https://swtch.com/~rsc/regexp/`.
    - J. Davis, C. Coghlan, F. Servant, D. Lee, "The Impact of Regular Expression Denial of
      Service (ReDoS) in Practice", ESEC/FSE 2018, DOI 10.1145/3236024.3236027.
    - C.-A. Staicu, M. Pradel, "Freezing the Web", USENIX Security 2018.
    - J. Davis, F. Servant, D. Lee, "Using Selective Memoization to Defeat Regular Expression
      Denial of Service (ReDoS)", IEEE S&P 2021.
    - L. Turoňová, L. Holík, I. Homoliak, O. Lengál, M. Veanes, T. Vojnar, "Counting in Regexes
      Considered Harmful", USENIX Security 2022.
    - A. Barrière, C. Pit-Claudel, "Linear Matching of JavaScript Regular Expressions", PLDI
      2024, `https://arxiv.org/abs/2311.17620`.
    - D. Moseley and others, "Derivative Based Nonbacktracking Real-World Regex Matching with
      Backtracking Semantics", PLDI 2023.
    - I. Varatalu, M. Veanes, J.-P. Ernits, "RE#: High Performance Derivative-Based Regex
      Matching with Intersection, Complement, and Restricted Lookarounds", POPL 2025,
      `https://arxiv.org/abs/2407.20479`.
    - V. Laurikari, "NFAs with Tagged Transitions", SPIRE 2000; U. Trofimovich, "Tagged
      Deterministic Finite Automata with Lookahead", 2017, `https://arxiv.org/abs/1907.08837`;
      A. Borsotti, U. Trofimovich, "Efficient POSIX Submatch Extraction on NFA", 2021.
    - R. Baeza-Yates, G. Gonnet, "A New Approach to Text Searching", CACM 35(10), 1992; G.
      Navarro, M. Raffinot, "New Techniques for Regular Expression Searching", Algorithmica
      41(2), 2004.
    - X. Wang and others, "Hyperscan: A Fast Multi-pattern Regex Matcher for Modern CPUs", NSDI
      2019.
    - J. Daciuk, S. Mihov, B. Watson, R. Watson, "Incremental Construction of Minimal Acyclic
      Finite-State Automata", Computational Linguistics 26(1), 2000: the method by which
      `syntax_atom_utf8.zig` writes a class of many ranges, added 2026-11-22 (design §8 part
      22n). regex-automata 0.4.19's `Utf8Compiler` applies it to UTF-8, under the owner's ruling
      of 2026-11-21 above.
    - M. Bhuiyan and others, "SoK: A Literature and Engineering Review of Regular Expression
      Denial of Service (ReDoS)", `https://arxiv.org/abs/2406.11618`.
    - A. Gallant, "Regex engine internals as a library", 2023,
      `https://burntsushi.net/regex-internals/`.
    - Cloudflare, "Details of the Cloudflare outage on July 2, 2019"; Stack Exchange, "Outage
      Postmortem - July 20, 2016".
    - RE2's README and `re2.h`, Go's `regexp/syntax` documents and its issues 51112 and 11181,
      and the documents of Rust's `regex` crate, for the limits each names.

87. **Cryptography is chapulin's, and every library reaches chapulin through stdx.** Ruled by the
    owner on 2026-11-22, in two answers: all crypto in stdx comes from chapulin, and none of the
    owner's Zig libraries names chapulin directly, only through stdx.
    - Hashing is split in two, as Zig splits `std.hash` from `std.crypto`. The owner ruled the
      split the same day.
      - chapulin holds every cryptographic hash and MAC: SHA-1, SHA-256, SHA-384, SHA-512, SHA-3,
        SHAKE, HMAC, HKDF and PBKDF2. Its own TLS, QUIC, ML-KEM and ML-DSA need them, and its
        proofs cover them. `stdx.crypto` exports them, and stdx writes none of its own.
      - stdx holds the checksums and the hashes of hash tables, in Zig, under `stdx.hash`:
        CRC-32, Adler-32 and XXH64, which gzip, zlib and Zstandard carry in their formats (RFC
        1952 §8, RFC 1950 §9, RFC 8878 §3.1.1). chapulin needs none of them. A codec that needed
        chapulin would make each program that reads gzip compile chapulin's C.
      - A new hash is chapulin's when an adversary must not forge it or find two inputs that give
        one value, as a keyed hash such as SipHash guards a hash table. It is stdx's when it finds
        damage by accident or spreads keys over a table's buckets.
    - `stdx.crypto` is chapulin's Zig module. stdx pins chapulin by commit and hash as a lazy
      dependency, and builds its objects only for a dependent that opts in with a build option. A
      dependent that does not opt in fetches no chapulin and compiles no C.
    - colibri, cocuyo, stompy and connect-zig move to `stdx.crypto`. One pin and one build request,
      in stdx, give a program one chapulin object of each transport, which chapulin requires.
      This reverses colibri's decision 94, under which colibri pins and compiles chapulin itself.
    - chapulin is the owner's own library, written to its own rules, so non-negotiable 5 does not
      bind it. It is the library's first dependency, beside none.
    - The tools keep Zig's own SHA-256 for the pins of the differential checks. They never ship.
    - Amended on 2026-11-25, on the owner's word that stdx alone asks chapulin, and that
      `stdx.crypto` holds most of chapulin's public API (design §8 step 23):
      - stdx asks once for chapulin's module of `TRANSPORT=nonblocking` (chapulin's decision 245),
        with the options colibri asked for. chapulin compiles the TCP object and the QUIC object
        apart, so each has its own types. `stdx.crypto.tls` holds the TCP object's sessions and
        types in one namespace, and `stdx.crypto.quic` the QUIC object's, as the owner chose:
        `tls.Client`, where chapulin names it `tcp.tcp.Client`. `jws`, `dnssec`, `scram` and
        `Cpu` stand beside them.
      - A dependent passes `.crypto = true`, and `.crypto_keylog = true` for tests that read a
        capture. stdx's own build passes the first.
      - chapulin's module defines `ch_assert_fail`, and the module `crypto` references it, so a
        program that names `stdx.crypto` keeps the hook beside chapulin's objects. A program
        replaces it with `chapulinAssertFail` in its root file.
      - chapulin leaves the `denied-words` list: it is the library's dependency, not a consumer.
    - Amended again on 2026-11-25, on the owner's word that crypto as a whole is set up once,
      with the CPU's features and a random source (design §8 step 24):
      - A program calls `stdx.crypto.init` once, when it starts. It passes the answers of its one
        `stdx.platform.probe()`, its statement of its threads' timing as `Timing`, which has no
        default, and a cryptographically secure `std.Random`. The `Context` it gets holds the
        CPU as `tls.Cpu` and as `quic.Cpu`, and the random source.
      - `init` sets a bit that states timing only under `.data_independent`, and only where the
        probe answers `yes`. It states the hash instructions' timing on arm64 alone, and a core
        without FEAT_DIT states none. It sets `avx2`, `vaes` and `sve2` where the probe answers
        `yes` on the architecture chapulin defines each for.
      - The module `crypto` imports `platform` for `platform.Cpu`.
      - The owner asked which shape is safest. A value is: stdx keeps no process-wide mutable
        state (non-negotiable 8), so no call runs before the value exists, no two threads race to
        set it, a process that forks holds no random state it did not choose, and a test passes a
        value of its own. A global that `init` sets was refused for each of those.
    - Amended a third time on 2026-11-25: chapulin's hashes, HMAC and HKDF are calls of their own
      (design §8 step 26). The owner ruled a new chapulin axis, `HASH=on`, with a stream and one
      call over a whole input, SHA-2, HMAC, HKDF, SHA-3 and SHAKE, and no SHA-1. chapulin's
      decision 246 adds it, and stdx pins chapulin at that commit.
      - stdx asks for `HASH=on` beside `SCRAM=on`, on a host target alone, and `stdx.crypto.hash`
        names chapulin's `tcp.hash`. The QUIC object holds none of the calls.
      - Each call takes `Context.cpu`, so it runs each hash on the instructions that the program's
        probe and statement of timing allow, as a session would.
      - `scram` keeps its own SHA-256 and HMAC-SHA-256, which take no CPU value.
    - Amended a fourth time on 2026-11-25, after colibri's move to `stdx.crypto` found two gaps:
      - With `.crypto = true`, every program that imports stdx links chapulin's objects. A program
        that named no `stdx.crypto` lacked `ch_assert_fail` and failed to link. The root `stdx`
        now references the module `crypto` in such a build, so every program keeps the hook.
      - Zig gives each file to one module of a compile, so one image holds one stdx. A test image
        over the stdx of `crypto_keylog` builds its own copy of each module above stdx, as
        colibri's key-log images do. `src/crypto/README.md` says so.
    - Amended a fifth time on 2026-11-25, with entry 40: `init` takes the program's
      `platform.CpuFeatures` as `.features`, the value its codecs take, in place of `probe`'s
      `Cpu`. AES's bit needs the carry-less multiply of its own architecture beside `aes`: `pmull`
      on arm64 and `pclmul` on x86-64. On arm64 a core whose features hold no FEAT_DIT states no
      timing, where `probe`'s `not_known` stated it before.
    - Amended a sixth time on 2026-11-26, on the owner's word that `CpuFeatures` is the one CPU
      API a program names, that stdx maps it to chapulin's description of the CPU, that crypto is
      set up once, and that stdx adds no type for it (design §8 step 28):
      - `init(features, random)` takes the program's one `CpuFeatures.detect()` and its random
        source, and returns a `Context` that holds those two alone. `Options`, `Timing` and the
        `Context` fields `cpu` and `quic_cpu` are gone. No namespace names chapulin's `Cpu` or
        `cpu_bits`.
      - Each call that runs chapulin's code takes the `Context`: the `hash` calls and streams,
        `jws.sign`, `tls.init_from_pem`, and `tls.client_options` and `tls.server_options`,
        which set chapulin's `cpu` and `random` fields. `quic` has the same three calls.
        `jws.sign` draws chapulin's 32 bytes of noise from the context's random source, and
        wipes them before it returns.
      - stdx maps the features to chapulin's description at each call. The statement of timing
        comes from what exists, with no field for it:
        - arm64: stdx reads the calling thread's PSTATE.DIT where `dit` holds, so the statement
          covers the thread that runs the call.
        - x86-64: stdx states it always, as Go and BoringSSL do. No program can read DOITM. The
          owner chose this over an x86-64 without AES-GCM and the fast multiplies.
        - Any other architecture: no statement.
      - The `cpu-probe` rule lets library code read the thread's mode, and still refuses its set
        (entry 40 as amended a third time).
      - The alternatives refused:
        - A field of `CpuFeatures`, or a `Timing` the program passes. Each is a new structure,
          and the owner refused new structures.
        - A `Context` that holds chapulin's `Cpu`, made once at `init`. A program would name
          chapulin's type through it. On arm64 the statement would describe the thread that
          called `init`, and not the thread that runs the call.
        - No statement on x86-64. Every x86-64 session would run ChaCha20 alone, and the slow
          multiply.
    - Amended a seventh time on 2026-11-26: stdx's map applies chapulin's rule for an Arm Neoverse
      N2 (design §8 step 30). The owner ruled on 2026-11-19 that the rule applies once a chapulin
      release splits the SHA-3 bit. chapulin's decision 244 split it, and stdx's pin holds it.
      - On arm64 under the statement, the EOR3 bit follows `sha3`. It states EOR3 alone, which
        AES-GCM's passes run.
      - The SHA-3 bit follows `sha3` too, but not on a core whose `midr` names implementer 0x41
        and part 0xd49. That core runs Keccak 1.8 times slower on its SHA-3 instructions
        (chapulin's decision 240), so Keccak runs in general registers there, and AES-GCM keeps
        EOR3.
      - A `CpuFeatures` that names no core keeps the SHA-3 bit, as stdx's map did before.
    - Amended an eighth time on 2026-11-26: the program's random source. The owner noted that
      `std.Random` is not cryptographic as such. It is an interface over any generator, so `init`
      accepts `std.Random.DefaultPrng` as readily as a CSPRNG, and stdx cannot tell them apart.
      - The owner chose that a program wraps `io.randomSecure` in a `std.Random` that halts when a
        draw fails. `src/crypto/README.md` and `tools/consumer/crypto.zig` show it.
      - `io.randomSecure` is thread-safe, keeps no state that a fork copies, and has no fallback.
        The consumer's `std.Random.DefaultCsprng` before it had neither of the first two, and a
        `Context` that threads share raced on its state.
      - Each draw is a syscall, which the program owns. stdx's API is unchanged.
      - The alternatives refused:
        - `io.random`, with no syscall a draw. Zig falls back to "a less secure mechanism" when
          its seed from `randomSecure` fails.
        - `init` that takes the program's `std.Io` and draws itself. Non-negotiable 1 and the io
          rule forbid `std.Io` in `src/`.
    - Amended a ninth time on 2026-11-26: stdx owns the options of chapulin's sessions, and the
      sessions too (design §8 step 31). chapulin's options carry `cpu` and `random`, so a program
      could set chapulin's description of the CPU by hand. The owner ruled that stdx owns the
      options, and then that stdx wraps the sessions, because a session's own `init` takes
      chapulin's options, and an anonymous literal reaches its `cpu` field.
      - `tls.ClientOptions`, `tls.ServerOptions` and `quic`'s two are stdx's. Each holds every
        field of chapulin's but `cpu` and `random`, with chapulin's type and default. A test fails
        when chapulin adds a field, changes one, or stdx drifts.
      - `tls.Client`, `tls.Server` and `quic`'s two are stdx's types over chapulin's sessions. Each
        `init` takes the `Context` and stdx's options, and fills chapulin's two fields from the
        `Context`. Every other call forwards to chapulin's, and a test fails when chapulin's
        session has a call stdx's lacks.
      - `ServerOptions.check(context)` replaces chapulin's `check`. `tls.client_options` and
        `tls.server_options`, and `quic`'s, are gone.
      - The alternatives refused:
        - stdx's options with stdx's own `init` calls beside chapulin's sessions. A program could
          still call the session's own `init` with chapulin's options.
        - stdx's options made with Zig's reflection, field by field. No field would carry a doc
          comment, and `ServerOptions` would carry no `check`.
    - Amended a tenth time on 2026-11-26: a program calls through the value (design §8 step 33).
      The owner found it odd to call `stdx.crypto` functions that take the value `crypto.init`
      returned, chose methods grouped as the namespaces are, and asked that no call regress.
      - `stdx.crypto.hash` and `stdx.crypto.jws` are struct types, and each is a field of the
        value. A program calls `crypto.hash.sha256(&digest, bytes)` and `crypto.jws.sign(&out, key,
        input)`. The types still name chapulin's constants, options and streams, as
        `stdx.crypto.hash.Sha256`.
      - A call that starts something takes the value, as a call takes an allocator: a session's
        `init`, a stream's `init` and `tls.init_from_pem`.
      - `init` computes chapulin's C value of each description once, under the statement of timing
        and without it. A hash, an HMAC, an HKDF step and a stream's start hand that value to
        chapulin's C call. On arm64 a call reads PSTATE.DIT, one `mrs`, to pick one of the two.
        Other calls take chapulin's description, mapped from the features as before.
      - Measured under callgrind on x86-64, ReleaseSafe for x86-64-v3, with the value read from
        memory at each call. A SHA-256 of "abc" spent 57 instructions outside chapulin's C at
        9dd95be, and spends 22. A description that a session or a signature takes cost 48
        instructions with chapulin's conversion, and costs 38.
      - The alternatives refused:
        - A description stored as chapulin's `Cpu` and copied at each call. It measured 86
          instructions a hash: the copy and chapulin's conversion of 13 fields cost more than the
          map they replaced. The value holds no type of chapulin's.
        - Flat methods, as `crypto.sha256`. They lose the grouping the namespaces give.
        - The functions kept, with the value named `context`. The owner chose methods.
    - Amended an eleventh time on 2026-11-29: stdx pins chapulin v0.11.0, whose TCP sessions read
      and seal in the caller's buffers (design §8 step 35). The owner asked for the bump, and
      colibri bumps stdx after it.
      - `tls.Client(limits)` and `tls.Server(limits)` hold no receive buffer. Each `init` takes the
        handshake buffer as a slice. chapulin wipes it and gives it back when the session
        connects, fails or closes (chapulin's decision 247).
      - `read(input, reply)` opens one record a call where it lies, and returns its plaintext as a
        slice of `input` (chapulin's decision 250). `seal(buf, pt_len, side_buf)` seals the
        plaintext at `buf[plaintext_offset..]` where it lies (chapulin's decision 248).
      - `end`, `fail` and `input_end` write their alert into the caller's buffer. A program calls
        `input_end` when its transport's input ends (chapulin's decision 252).
      - A connected session refuses every call at an address other than its `init`'s (chapulin's
        decision 251). Each call of stdx's session passes the address of its field `session`.
        No call copies the session or returns it by value.
      - A test fails when stdx's session or namespace keeps a name that chapulin's lacks. Zig
        analyzes no declaration that nothing references, so a stale forward would compile.
      - The alternatives refused:
        - A `write` of stdx's own, which copies the plaintext into `buf` and seals it. It adds
          the copy that chapulin's change removes, and a rule that chapulin's calls do not hold.
        - A handshake buffer inside stdx's session. Each connection would keep 20,480 bytes for
          its whole life, where a server can lend one buffer to one handshake at a time.
    - Amended a twelfth time on 2026-12-02: stdx pins chapulin v0.12.0, whose TCP sessions say
      how much one seal takes with its KeyUpdate (design §8 step 41). The owner asked for the
      bump, and colibri bumps stdx after it.
      - Each session forwards `seal_len_max(cap)`: the most plaintext one `seal` seals when its
        records and the KeyUpdate record it writes into `side_buf` take at most `cap` bytes
        together (chapulin's decision 253). `writable_len` counts the records alone.
      - A caller that sends the record in `side_buf` and the records from one buffer asks
        `seal_len_max` after its reads and right before the seal. A record that `read` opens can
        make the session owe a KeyUpdate.
      - The alternative refused: a rule of the caller's own that keeps
        `tls.key_update_record_len` bytes free in each seal. It gives up that room on each seal
        that writes no KeyUpdate, and it repeats a rule that chapulin's seal keeps.
    - Amended a thirteenth time on 2026-12-11: stdx pins chapulin v0.14.0 (design §8 step 59).
      The owner asked for the bump that day, so that colibri's servers refuse a host name longer
      than 253 bytes (chapulin's decision 306).
      - stdx's options and sessions take each name that chapulin's v0.13.0 and v0.14.0 add. Each
        options type holds every field of chapulin's but `cpu` and `random`, and each session
        forwards every call, as the ninth amendment and its tests require.
      - `tls.x509` and `quic.x509` name chapulin's readers of a certificate's fields. They need
        an object built with X509_FIELDS=on, which `build/crypto.zig` does not ask for, so each
        names that in a compile error.
      - The alternative refused: X509_FIELDS=on in stdx's request. No program asks for the
        readers, and each dependent that builds stdx's request would carry them.
    - Amended a fourteenth time on 2026-12-14: stdx pins chapulin v0.15.0 (design §8 step 60).
      The owner asked for the bump that day, after chapulin's release.
      - chapulin's Zig API adds no name, so stdx's options and sessions add none, and the request
        of `build/crypto.zig` does not change.
      - A QUIC session's `seal` and `seal_close` return `error.Invalid` for a packet number that
        is below the next one of its space (chapulin's decision 316). RFC 9000 §12.3 forbids such
        a number, so a caller that keeps the RFC sees no change.
      - stdx's map of the CPU does not change. On x86-64 it sets `avx2` and `vaes` alone of
        chapulin's presence bits. So a session runs none of the forms that chapulin's `avx512`
        bit picks, the eight-way Keccak of ML-DSA-87 among them (chapulin's decision 311).
      - The alternative refused: a count of packet numbers in stdx's session. chapulin holds the
        next number of each space, and a second count would repeat its rule.
    - Amended a fifteenth time on 2026-12-14: stdx sets each x86-64 bit of chapulin's (design §8
      step 61). The owner asked for AVX-512, and chose each point below in the question prompt.
      It replaces the fourteenth amendment's statement that stdx sets `avx2` and `vaes` alone.
      - `avx512`: where the features hold `avx512` and `vaes`. chapulin's bit states AVX-512 F,
        BW and VL, and VAES and VPCLMULQDQ on the 512-bit registers. `avx512` holds the first
        three with DQ, and `vaes` holds the last two.
      - `avx512_ifma`, `bmi2_adx` and `bmi1`: where the features hold `avx512_ifma`, both `bmi2`
        and `adx`, and `bmi1` (entry 40 as amended an eighth time).
      - What a session runs under them, on a CPU that holds each feature:
        - AES-GCM: each seal and open whole on the 512-bit kernel (chapulin's decision 130).
        - ChaCha20 and Poly1305: the 512-bit kernels, and RSA on IFMA's 52-bit products
          (chapulin's decisions 119 to 121 and 226).
        - X25519, P-256 and RSA signing: MULX, ADCX and ADOX (chapulin's decisions 165, 171
          and 183).
        - SHA-3 and SHAKE: ANDN and RORX, and the four-way Keccak on AVX-512 VL (chapulin's
          decisions 217 and 311).
      - The statement of timing does not change: stdx states it for every x86-64 core. It now
        covers MULX's products and IFMA's VPMADD52LUQ and VPMADD52HUQ, which chapulin's multiply
        bit covers (chapulin's decisions 120 and 165). Intel's list of instructions whose time
        does not depend on their data names all three, with ADCX, ADOX, ANDN and RORX. The
        list was read on 2026-12-14, in its revision of 2026-02-23.
      - No switch. A program that does not want a kernel clears the feature in the
        `CpuFeatures` value that it passes to `crypto.init`: `avx512` for the AES-GCM kernel
        and the Keccak form, `avx512_ifma` for the IFMA kernels.
      - What the AES-GCM kernel costs, by chapulin's decision 130, which stdx did not measure
        again. A seal or an open of 16 KiB took 0.36 to 0.68 of the 256-bit path's time on
        four server CPUs. On a Xeon Platinum 8573C the first record after a quiet period took
        1.4 to 4.0 µs, where a later record took about 1.1 µs. An EPYC 9V45 showed no such
        cost.
      - The alternatives refused:
        - The AVX-512 bits alone. A CPU with BMI2 and ADX would keep the 64x64 multiply of
          chapulin's wide files, where chapulin holds a faster form.
        - A field of `Context`, or an argument of `init`, that turns the 512-bit AES-GCM off.
          A program already holds the switch: the value it passes. A second one would name
          chapulin's kernel in stdx's API.
        - `avx512_ifma` set and `avx512` clear by default, for the first record's cost. Most
          records follow another record, and the kernel takes 0.36 to 0.68 of their time.
    - Amended a sixteenth time on 2026-12-25: stdx pins chapulin's main, whose calls outside a
      session take the CPU (design §8 step 72). chapulin's decision 330 gives each of them the
      description that a session takes, so that each hash runs where a session's would.
      - `scram` and `dnssec` become struct types with a field in the value, as the tenth amendment
        made `hash` and `jws`. `jws.verify` becomes a method for the same reason.
      - A call that starts something takes the value: `dnssec.Hash.init` and `init_digest`. So do
        `quic.token_mint` and `quic.token_check`, because `quic` has no field.
      - The alternative refused: the old functions kept, over a description that states nothing.
        They would run the slow paths, and no program would learn of the fast ones.
    - Amended a seventeenth time on 2026-12-25: `xchacha20` and `certificate_request` (design §8
      step 73). The owner ruled that day that chapulin and stdx fill both gaps. Before it, a program
      that encrypted a stored key called `std.crypto`, and none could ask for a certificate.
      - A seal draws its nonce from the value's random source and gives it to the caller. chapulin's
        call takes a nonce. A nonce used twice under one key gives away both messages, and here no
        program can choose one.
      - `certificate_request` draws the bytes of each key and each signature, and wipes them.
      - `key_from_pem` reads a key that has no certificate yet. `tls.init_from_pem` still asks for the
        certificate, so a server cannot skip the check that the two match.
      - stdx asks for `X509_FIELDS=on` too, which the thirteenth amendment refused because no program
        read a certificate's fields. A program that renews a certificate reads its serial number,
        its dates and its authority's key identifier (RFC 9773 §4.1). The TCP object alone holds the
        readers.
      - The alternatives refused:
        - A seal that takes a nonce too. No program needs it, and it is the one way to misuse the
          cipher.
        - The nonce, the ciphertext and the tag in one buffer. That is a file format, which the
          program owns. The eighteenth amendment reverses this.
    - Amended an eighteenth time on 2026-12-26: `cose` (design §8 step 74). The owner ruled that day that
      stored secrets have the form of COSE, the IETF's standard, with ChaCha20-Poly1305 and a new key for
      each secret. Before it, each program chose its own form, and none named the key or the algorithm.
      - The form is a `COSE_Encrypt` (RFC 9052 §5.1) with one recipient. Its algorithms are
        ChaCha20/Poly1305 (RFC 9053 §4.3) and direct+HKDF-SHA-256 (§6.1.2). A salt of 32 random bytes
        gives each secret a key of its own, so a nonce of 12 bytes cannot repeat under one key.
      - stdx writes and reads one order of CBOR's bytes, at places that the length of the message alone
        fixes. So stdx needs no module for CBOR, and no length from the storage is an index. A message
        that another library wrote in another order does not open.
      - HKDF-Expand makes the key ID from the program's key, so a program stores no ID beside its key.
      - `open` takes several keys, so a program reads old secrets while it changes its key. It takes
        pointers, because a copy of a key would outlive its `wipe`.
      - Two limits: 65,519 bytes of secret, which a length of 2 bytes counts with the tag, and 1,024
        bytes of `aad`, which `seal` and `open` copy to the stack.
      - `crypto` does not import `codec`, and `codec`'s reader would add an edge for these few places.
      - chapulin's `chacha20_poly1305` gets no name of its own in stdx. Its nonce has 12 bytes, so a
        program could repeat one. `xchacha20` stays, for a program whose form is not its own to choose.
        The twenty-third amendment reverses this.
      - The alternatives refused:
        - XChaCha20-Poly1305 in COSE. COSE's registry has no number for it (read on 2026-12-26).
        - AES-256-GCM in COSE. It needs AES instructions, and chapulin gives programs no such call. NIST
          approves it, but FIPS 140-3 validates a module, and chapulin has no validation.
        - COSE_Encrypt0, which has no recipient. Its key seals many secrets, and a random nonce of 12
          bytes limits such a key to 2^32 of them.
        - Tink's form (https://developers.google.com/tink/wire-format). It adds 45 bytes and not 90, and
          one company defines it.
        - A form of stdx's own. No other program could read it.
        - age (https://c2sp.org/age). It is for files: a header of about 200 bytes, and no `aad`.
        - A key ID that the program numbers itself. Two keys could get one number by mistake.
    - Amended a nineteenth time on 2026-12-26: `certificate_request.sign_certificate` and
      `certificate_to_pem` (design §8 step 75). Before it, a program that is a private authority for its
      own servers had no call that signs a certificate, and Zig's `std` has none.
      - chapulin writes the certificate and checks the request and the authority (its decision 364). stdx
        draws the serial number and the signature's noise, so no program repeats a serial number by mistake.
      - The call takes one name from the program and ignores the names of the request. A requester that
        could choose its own name could take the name of another server.
      - `certificate_to_pem` is stdx's own. It writes a public text around chapulin's base 64, which
        `crypto` holds already. The module `base64` would add an edge to the graph for one call.
      - The alternatives refused:
        - A module of its own, `stdx.crypto.certificate`. The one input that is not the authority's is the
          request, and both sides use the same key type and the same limits for a name.
        - A certificate for several names, for a client, or for another authority. No program needs one.
        - The options as chapulin's type, which holds the serial number and the noise.
    - Amended a twentieth time on 2026-12-27: stdx pins chapulin's main, whose names use the usual terms.
      Each TCP session's `seal_room` is `seal_len_max`, because its name was chapulin's. The alternative
      refused: the old name kept in stdx, with a meaning that a reader finds in no other library.
      - A client also takes a server that sends more than four certificates, as api.stripe.com does. The
        walk still reads at most three of the first four. No limit and no memory size changes.
    - Amended a twenty-first time on 2026-12-27: `SignCertificateOptions` has a `purpose`, `.server` or
      `.client` (design §8 step 76). Two services that authenticate each other (mutual TLS) need a
      certificate for each side, and the nineteenth amendment refused one for a client because no program
      needed it.
      - The default is `.server`, so a program that signs for servers needs no change.
      - One certificate holds one purpose. The alternative refused: both in one certificate, with which
        a client could also serve under its name.
    - Amended a twenty-second time on 2026-12-28: `certificate_request.sign_root` and `sign_intermediate`
      write an authority's own certificates (design §8 step 77), over the one call of chapulin's decision
      369. The nineteenth amendment took an authority that another program made. A program that replaces
      its authority by itself needs both.
      - Two functions, and not one with optional members: a root has no request and no issuer, and each
        function's options then hold only what it reads.
      - The root's options take no request. Its own key signs, so there is no other key to prove.
      - The program chooses each validity period. `sign_intermediate` refuses a `not_after` past the root's,
        because a path fails once the root ends.
    - Amended a twenty-third time on 2026-12-31: `xwing`, `aes256_gcm` and `chacha20_poly1305` (design §8
      step 87). The owner ruled that day that a program which encrypts a file to several readers uses
      post-quantum keys alone, and takes each part from stdx. The two common formats for such a file are
      SOPS's and age's, and stdx gave neither the ciphers nor the key encapsulation that they name.
      - `xwing` is ML-KEM-768 with X25519 (draft-connolly-cfrg-xwing-kem-10), which HPKE uses in age's
        post-quantum recipients. `generate_key` and `encapsulate` draw their random bytes, and
        `encapsulate` wipes them, so no program can use them twice.
      - `aes256_gcm` draws its nonce of 32 bytes, as `xchacha20` does. It runs on AES instructions alone.
        So `supported` tells whether the CPU and the thread have them, and a call without them is
        `error.Unsupported`, which a program can tell from a wrong input.
      - `chacha20_poly1305` takes a nonce from the caller. This reverses the eighteenth amendment, which
        gave it no name because a program could repeat a nonce. age and HPKE state how to make each
        nonce, so a nonce that stdx drew would give a file that no reader opens.
      - The alternatives refused:
        - age's and SOPS's formats in stdx. Each is a file format, which the program owns.
        - HPKE in stdx. A program writes its key schedule with a few calls of `hash`.
        - X25519 alone as a key encapsulation. Whoever stores a file today can decrypt it once a large
          quantum computer exists.
    - **owner** Still open (https://github.com/c4milo/stdx/issues/42): AEGIS, which stompy's
      checksum runs on through `std.crypto`, and which chapulin does not hold: chapulin adds it, or
      stompy keeps Zig's.

    The alternatives refused:
    - No crypto in stdx, each library pinning chapulin itself. Two pins or two sets of options in
      one program give two objects of one transport, which fail its link.
    - A `stdx.crypto` whose `chapulin` import the program binds, as cocuyo's `cocuyo_quic` takes
      colibri's `quic`. Each library would still name chapulin.
    - The checksums moved into chapulin, which holds cryptography alone.
    - SHA-2, SHA-3 and their kin written again in Zig in stdx, which would split the code that
      chapulin's proofs and constant-time checks cover.

88. **The README is an index, and each module's folder holds its README.** The owner asked for it
    on 2026-11-25, after a README of 2,049 words: it listed what stdx holds three times, and it
    held each module's examples, caveats and charts.
    - `README.md` says what stdx is and what every module keeps. It lists the modules, each with
      a link to its README, and holds the install, one example, and one result for each benchmark.
    - `src/<module>/README.md` holds a module's details: its examples, what it holds, its
      options, its limits and what it refuses. GitHub shows it to a reader of the folder. The
      folder `src/stdx` has none, because the README is that module's page.
    - Every Zig block of each README is an excerpt of `tools/consumer/`, which `zig build
      readme-check` builds and runs. So no README shows code that no longer compiles. The check
      requires the README to link each module's README, and each module that the module `stdx`
      names to have one (`tools/readme_examples.zig`).
    - A size that a README states was measured: `@sizeOf` of the state, in a ReleaseSafe build
      for x86-64 Linux, on 2026-11-25.
    - Each chart stands in the README of its module's folder, with what entries 85 and 86
      require beside it, and the README shows none. Entry 85 put the charts in the README, by
      the owner's rulings of 2026-11-19 and 2026-11-22. The owner ruled the move on 2026-11-25:
      "Move charts out of the root readme and into their respective modules." The README keeps
      one result for each benchmark, the losses among them, and `docs/benchmarks.md` keeps every
      chart. `tools/charts.py` writes each image's alt text in a module's README too.

    - Amended by the owner on 2026-11-26 (entry 85): the README keeps no result of a benchmark,
      and no module's README gives a count. Each module's README shows its chart from the branch
      `charts`, which each release draws again, and links the branch's page of verdicts.
    - Amended by the owner on 2026-12-06: a module's examples can sit beside its README, in
      `src/<module>/examples/`. The owner chose this for `log`, over a file in `tools/consumer/`.
      - `src/log/examples/server.zig` holds the examples as functions and `test` blocks. Each test
        requires the record that the README shows.
      - `tools/consumer/build.zig` builds the tests from stdx's tree, over the module `stdx`, as
        it builds its own program. `readme-check` runs them, and holds the README's blocks to the
        file.
      - No module imports the folder, and `build/modules.zig` names it in no module. The lint
        holds it to the rules of `src/`.
      - The examples of the other modules stay in `tools/consumer/`.

      Cost: each dependent gets the examples, since the package's `.paths` names `src`.

    Cost: a package holds 13 READMEs, 33 KiB of text, since its `.paths` names `src`. A reader
    of the README follows a link to see a chart.

    The alternatives refused:
    - One README, trimmed. A trim of the prose by a third left each module's examples, caveats
      and charts on one page.
    - A page for each module under `docs/`, which a reader of a module's folder does not see.
    - Each root's doc comment alone. GitHub renders no doc comment, and a comment shows no chart.

    **Amended by the owner on 2026-12-07: the animated pictures of a README.** The owner ruled
    through the question prompt.
    - HyperFrames draws each animated picture. On 2026-12-06 the owner answered "Hyperframes, as
      usual", when asked which tool draws the pictures of `log`'s README.
    - Each picture sits in `media/` on the branch `charts`, and main holds no picture.
      `tools/charts_release.sh publish` keeps `media/` of the branch's last commit. The owner
      answered "Release keeps media/". The alternatives refused: a branch of its own, and a
      render in each release.
    - The source of each picture sits on main. A tool in `tools/` writes the picture's scene from
      the bytes that a test of the module's examples requires, and its `--check` runs in
      `tools/ci.sh`. The owner answered "On main, with a check". The alternative refused: the
      source beside the picture on the branch `charts`, with no check.
    - `log` has one picture: a terminal that shows a server's text records in `.ansi256`. The
      owner answered "One terminal GIF". The alternative refused: a picture for each profile.

    **Amended again by the owner on 2026-12-07: more pictures for `log`.** The owner said that
    the README of Charm's logger has more demos of how to structure logs. The owner then ruled
    through the question prompt. These rulings replace the last item above.
    - `log` has a picture for each of these groups. The owner chose each of the four that the
      prompt offered:
      - "Levels and fields": each level, the fields of a record, and a child logger's fields.
      - "The four formats": one record in logfmt, JSON, a JSON text sequence and text.
      - "Each color profile": the same records in each profile. This reverses the refusal above.
      - "Masks and network values": a mask's text and a keyed hash, and a value from the network.
    - Each picture is an animated GIF, which HyperFrames draws. The owner answered "Animated GIF".
      The alternative refused: a still image.
    - Each picture sits in the section of the README that it shows, and the picture of the server
      moves to the top of the page. The owner answered "Each in its section". The alternatives
      refused: a gallery at the top, and the picture of the server kept in its section on colors.

    **Amended by the owner on 2026-12-07: the picture of `std.log`'s messages.** The owner said
    "I didn't get to see the demo of the std.log adapter", and saw a GIF of a scratch program.
    Then the owner ruled through the question prompt.
    - "Messages of std.log" shows a picture of the same five calls of `std.log`: first with the
      `logFn` of Zig, then with the adapter in text. The owner answered "Add both halves". The
      alternatives refused: the adapter's half alone, and no picture.
    - The colors of the `logFn` of Zig stay as its bytes give them. The option that the owner
      chose said that its magenta and its red fail the contrast check of HyperFrames, at 3.2 and
      3.6 to 1.

    **Amended by the owner on 2026-12-07: the output that a README shows.** The owner asked
    whether all the code examples of the READMEs work. `readme-check` held each ```zig block to a
    program, and no step held the 20 ```text blocks of output. Then the owner ruled through the
    question prompt.
    - `readme-check` requires each ```text block to be whole lines of one string of the files of
      the ```zig blocks, as Zig decodes it. The owner answered "Yes, after the push". The
      alternative refused: blocks of output with no check.

    **Amended by the owner on 2026-12-08: a picture of the levels of scopes.** After the ruling on
    `enabled` (entry 91 as amended on 2026-12-08), the owner asked for a demo GIF of "enabling and
    disabling debug logging on specific scopes, in runtime".
    - "A level that changes while the program runs" shows a picture of two scopes of a server,
      `http` and `db`. `debug` turns on for `http`, then for `db` alone, while the program runs.
    - The section gives the code of the scopes, an excerpt of `src/log/examples/server.zig`.
    - Each scope is a logger with its own prefix and its own `LevelCell`. The owner saw the GIF
      and answered "Yes, loggers as scopes" through the question prompt. The alternative refused:
      a level at run time for each scope of `std.log`, through the adapter.
    - The caption of the first `set` says "from any thread". The test of the picture calls `set`
      on the thread that logs, and `zig build log-ring-check` sets a cell from a third thread. The
      owner answered "from any thread". The alternatives refused: "from another thread"; and a
      test that calls each `set` from a thread of its own.

89. **No bit-parallel tier for `regex`: the slow rows it could serve need something else.** Ruled
    by the owner on 2026-11-25, after the measurement of design §8 part 22q. The owner asked for
    the tier, and to stop after its measurement where few slow rows qualified.
    - What the tier serves: a pattern whose compiled forward program holds at most 64 positions,
      the instructions that take a byte, as Glushkov's automaton has one state for each. The
      search holds the set of positions in one word. A byte's class gives a mask, and each step
      takes the positions that the set's members lead to, under the mask. It keeps no cache and
      has no fallback. A search finds a match's end, and the existing reverse scan its start.
    - Its limits: 64 positions, so a class of Unicode that UTF-8 writes as many byte sequences
      seldom fits; a match's span alone, and no capture groups; an assertion as a mask of the
      positions after it.
    - The measurement, on the N2's report of the `bench` run 45611890723: 171 of rebar's 238
      rows fit 64 positions. 59 rows trail Rust's crate, and 46 of them fit. 30 of those 46 go
      to a literal's places, 4 are anchored at both ends on texts of 10,000 bytes or fewer, and
      12 run the lazy DFA, whose cache holds their states.
    - Why it does not pay: a step of the tier reads tables indexed by the set before it, as a
      step of the DFA reads its row. So it costs a byte at least as much as a DFA whose cache
      holds. It wins where the DFA's cache cannot hold the states a text visits. The six rows
      that run under 10 MB/s on the N2, where that is the likely cause, hold more positions: from
      163, `[a-q][^u-z]{80}[x\xE0-\xFF]`, to 76,800. The container showed the cause for one of
      them: the dictionary row ran at about 160 MB/s with a cache four times the default.
    - What the measurement points to instead: a search of a large set of literals, for
      `dictionary/search/english-10` at 1/140 of Rust's crate; the fixed cost of a search of a
      short text; and the skip to a byte that can start a match.

    The alternatives refused:
    - The tier, in four words: 256 positions reach `huge-ascii-nosuffixlit`, 163 positions, at
      0.32 of Rust's crate, and no other row that trails.
    - Hyperscan's decomposition of a pattern into literals and small automata, each in its own
      engine (Wang and others, "Hyperscan: A Fast Multi-pattern Regex Matcher for Modern CPUs",
      NSDI 2019). The claims of decision 86 already go to a pattern's literals first.
    - Brzozowski's derivatives, each derivative a state of a DFA built as a text asks for it
      (Brzozowski, "Derivatives of Regular Expressions", JACM 1964; Owens, Reppy and Turon,
      "Regular-expression derivatives re-examined", JFP 2009). The lazy DFA already builds only
      the states a text visits, and derivatives would bound none of them.

    Sources: Glushkov, "The abstract theory of automata", Russian Mathematical Surveys, 1961;
    Navarro and Raffinot, "Flexible Pattern Matching in Strings" (Cambridge University Press,
    2002), whose chapter on regular expressions simulates Glushkov's automaton with bits; and
    Navarro and Raffinot, "Fast and flexible string matching by combining bit-parallelism and
    suffix automata", ACM Journal of Experimental Algorithmics, 2000, the method BNDM.

90. **Each fuzz seed is written in the form `std.testing.Smith` reads, by a module of its own.**
    Ruled by the owner on 2026-12-01, who chose the module and the place of its lint rule.
    - The fault: every fuzz property of stdx reads its first slice with `smith.slice`. A Smith
      reads a slice as its length, in four bytes, little-endian, and then that many bytes, cut at
      the end of the input. Each of the 32 corpora held plain text. So a Smith read the first four
      bytes of each seed as a length, which for most text passes the end. The property got the
      seed without its first four bytes, and a seed of four bytes or fewer as an empty slice:
      "Wikipedia" ran as "pedia", and gzip's valid stream ran without its magic bytes. `zig build
      test` ran each property over those bytes, and the fuzzer started from them. No seed reached
      its property as written, and no test failed. connect-zig found the same fault in its seeds,
      in its decision 54 as amended.
    - The module `fuzz_input` writes each entry: `slice` and `slices` at compile time,
      `slice_into` for a seed that a test builds as it runs, and `value` for an integer. It imports
      nothing. Each of the eleven modules that hold a fuzz property imports it, and only their
      tests call it. `stdx` does not name it, so a dependent cannot reach it.
    - The lint rule `fuzz-seeds` refuses a corpus entry of plain text. It is stdx's own copy of
      connect-zig's rule, and the canary tree of `build/lint.zig` holds one violation of it.

    The alternatives refused:
    - The writer in `codec.testing`, which holds what stdx's tests share (decision 64). Nine of
      the eleven modules reach `codec`, but `hash` imports nothing and `utf8` imports `platform`
      alone. Each of the two would take an edge to `codec` for its tests alone.
    - `codec.testing` for nine modules, and a copy of the writer in `hash` and in `utf8`: three
      copies of one function, with no change to the graph.
    - The rule in pepegrillo, for connect-zig and stdx both. That takes a pepegrillo change and a
      bump of its pin in each project. The rule can move there later.

    Amended on 2026-12-02: `fuzz-seeds` is pepegrillo's rule, and `tools/lint/fuzz_seeds.zig`
    holds stdx's configuration of it, with the same files and the same finding. connect-zig holds
    the same rule, so the two copies became one.

    Amended by the owner on 2026-12-03: the module's folder is `src/testing/fuzz_input/`, from
    `src/fuzz_input/`. Beside the library's modules, the folder read as library code, and only
    tests call it. `src/testing/` holds the test-only modules, as colibri's `src/testing/` does.
    The module keeps its name, so no import changes. The build and `tools/graph_check.zig` name
    the new root, and `tools/lint/module_graph.zig` names the folder. The rule `module-graph` now
    also requires each module's folder in `build/modules.zig` to be its table's: before, nothing
    held the two together, and a table that kept the old folder passed every check.

    Amended by the owner on 2026-12-04: `stdx` names the module as `stdx.testing.fuzz_input`, as
    `std.testing` holds what Zig's tests share. connect-zig wrote its seeds with a copy of the same
    module, and its tests call this one now, so the two copies became one. Only tests call it, and
    no library code does. The README of its folder shows it, from `tools/consumer/`.
    - The alternative refused: connect-zig makes a module of its own from this file, by its path in
      stdx's package. stdx's names stay as they were, but connect-zig then reads a file that stdx
      does not export, and a move of the folder, as on 2026-12-03, breaks its build at its next pin.

91. **A `log` module: records of a structured log, captured on the hot path and formatted off it.**
    Ruled by the owner on 2026-12-06, who asked for a logger after Charm's `log`, a package for Go.
    The owner ruled each point under **What the owner ruled** that day, through the question
    prompt. It amends entries 1, 2, 4, 6 and 13, as entry 86 did for `regex`, and design §3.

    **Why.** Zig 0.16's `std.log` has four levels, a scope for each message, a filter at compile
    time, and one sink for each program: `std.options.logFn`. A message holds no fields, no time
    and no source location, and the sink writes one text format. A program that wants more writes
    its own `logFn`, with its own copy of the escapes. Entry 27 found that such copies drift.

    The owner's requirement: the library must not slow the application that uses it. A level that
    is off costs nothing. A level that is on cannot cost nothing, so the format and the write move
    off the application's thread. A check holds the cost that stays (**The proof**, below).

    **What it takes from Charm.** This entry reads Charm's README alone, never its source (entry 9).
    It takes:
    - a record of a level, a message and fields, each field a name and a value;
    - a logger that holds a prefix and fields that each of its records repeats, as Charm's `With`
      makes;
    - three formats: text with styles, logfmt and JSON;
    - a struct of styles, with one style for each level and one for each field name.

    It leaves out:
    - `Fatal`, which ends the process. No module of stdx ends a process (entry 2).
    - The package's default logger, and a logger kept in a `context.Context`. Each one is state of
      the process, which entry 6 refuses (invariant 4).
    - The check for a terminal, which is I/O. The caller says whether colors are on.
    - The adapters to Go's `slog` and `log`. In Zig, the equivalent is `std.log`, below.

    **The module.** `log` sits at `src/log/`, with no category, as `regex` does. `stdx` names it
    `stdx.log`, as `std` names `std.log`. It imports `codec`, `json`, `utf8`, `platform` for
    `platform.CpuFeatures` alone, and `fuzz_input` for its tests. No module but `stdx` imports it.
    It reads no clock, makes no syscall, starts no thread and allocates nothing.

    A record takes one of two paths:
    - **Capture and drain.** On the application's thread, a call copies the record's raw values
      into a `Ring` that the caller places. Later, a thread of the program calls `drain`, which
      formats the records and gives them to the program's sink. This is the path for a server.
    - **Direct.** A call formats the record at once into a slice the caller owns, and returns it.
      This is the path for a tool and a test. It uses the same formatter as `drain`.

    ```zig
    const Logger = log.Logger(.{ .format = .logfmt, .level = .info });

    // Once, when the program starts.
    var root: Logger = undefined;
    root.init(null, &.{ .prefix = "api", .features = features });

    // On each worker thread: a ring of its own, and a logger that captures into it.
    var ring_storage: [65536]u8 align(64) = undefined;
    var ring: log.Ring = undefined;
    ring.init(&ring_storage);
    var worker: Logger = undefined;
    try worker.init_with(&root, &ring, .{ .worker = worker_index });

    // On the hot path.
    worker.info(&.{ .time = now }, "served", .{ .status = 200, .path = path });

    // On the program's drain thread, or in its event loop when the loop has no work.
    var records = ring.drain(&buffer);
    while (records.next()) |bytes| sink(bytes);
    ```

    With `now` at 2026-12-06T17:04:05.123Z, `worker_index` 3 and `path` "/a b", the drain gives
    this line and its line feed:

    ```text
    time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path="/a b"
    ```

    - `Logger(config)` is a type for each comptime `Config`: the format, the least severe level the
      binary keeps, and the styles. A call below `Config.level` compiles to nothing, as a
      `std.log` call below `std.options.log_level` does.
    - `init(logger, ring, options)` copies these fields of `Options`, and keeps no pointer to them.
      Each field has a default.
      - `level`: the least severe level that the logger writes at run time.
      - `prefix`, and `colors`, which says whether the styles go out.
      - `value_len_max`, below.
      - `features`: the `platform.CpuFeatures` that pick the vector paths.
    - `ring` is the `?*Ring` that the logger's captures go into. A logger without a ring has the
      direct path alone.
    - `init_with(child, parent, ring, fields)` copies the parent, then encodes the fields once into
      the child's context, an array of `context_len_max` bytes. It fails with
      `error.NoSpaceLeft` when the fields do not fit.
    - `err`, `warn`, `info` and `debug` capture. Each takes a `*const Stamp`, a comptime message
      and a struct of fields, and returns nothing.
    - `format(level, output, stamp, message, fields)` is the direct path. It returns the record, or
      `error.NoSpaceLeft` with no record.
    - `print` does the same as `format` into a `*std.Io.Writer`, as pepegrillo's `docs/api.md`
      §4.9 asks for a stream. It encodes into the writer's free buffer, so a record reaches the
      writer whole or not at all.
    - A `Stamp` holds an optional `Time` and an optional `std.builtin.SourceLocation`, which the
      caller gets from `@src()`. The caller reads its own clock (entry 5). A stamp of `.{}` writes
      neither.
    - A call changes nothing in the logger. Threads can share a logger for the direct path. A
      logger with a ring belongs to one thread, since its ring has one producer.
    - The logger holds nothing to release, so it has no `deinit` (`docs/api.md` §4.3).

    **Capture and drain.**
    - A `Ring` is a queue of one producer and one consumer, in storage that the caller gives to
      `init`. The storage's length is a power of two, and at least `record_len_max` bytes.
    - The producer's index and the consumer's index each sit on a cache line of its own, so the
      two threads write no shared line.
    - A capture writes a header and the raw values. An integer goes in as its bytes, and a string
      as its length and at most `value_len_max` of its bytes. It escapes nothing and formats
      nothing.
    - The header names a comptime layout: the level, the message, the field names, their types and
      their formatter. It also names the logger, so `drain` reads the prefix and the context there.
    - A capture then stores the producer's index with release order. It reads the consumer's index
      only when its own copy of that index shows too little room.
    - When the ring has no room, the capture drops the record and adds one to the ring's `dropped`
      count. A record larger than the ring drops the same way.
    - Before the next record, `drain` writes a record of its own at level `warn` that gives the
      count of dropped records.
    - `drain(buffer)` returns an iterator. Each `next()` formats as many whole records as fit into
      `buffer`, stores the consumer's index, and returns their bytes. So the sink makes one write
      for many records.
    - A record holds a reference to its logger, not a copy of the logger's context. Keep a logger
      alive and unchanged until `drain` takes the logger's last record.
    - The references stay in the ring. No pointer value reaches a record's bytes, so entry 5
      holds.
    - The records of one ring keep their order. The records of two rings have no order but their
      times.

    **What stays on the application's thread.** A capture whose level is on costs:
    - a compare of the level, which a `Config.level` above it removes at compile time;
    - a copy of the header and the values, which the fields and `value_len_max` bound;
    - a store of the producer's index, and a load of the consumer's index when the ring looks full;
    - the caller's read of its clock, when the stamp holds a time.

    The format, the escapes and the sink's write run on the drain's thread. Their CPU time and
    their memory bandwidth move to another core. They do not go away, so a machine with each core
    busy still pays them.

    **Time.** A `Time` holds the milliseconds since 1970-01-01T00:00:00Z, as Unix time counts
    them, with no leap seconds. Each format writes it as a `date-time` of RFC 3339 §5.6, in UTC,
    with three digits of fraction.

    **Field values.** The names and the types of the fields are comptime-known. Each format writes
    a field's name, its separators and its style as one comptime string. A value is one of:
    - a bool, an unsigned or signed integer of at most 64 bits, or a `json.Decimal`;
    - an enum, written as its tag's name, or an error, written as its name;
    - `[]const u8`, written as a string, or `log.Hex`, whose bytes go out as hex digits;
    - an optional of one of these, written as null when it holds no value.

    These are compile errors:
    - a float, which needs an algorithm no RFC gives (entry 27);
    - a pointer other than a slice, since its value would break entry 5;
    - a union or a struct;
    - a field name outside the grammar below, or one of the names a record writes itself: `time`,
      `level`, `prefix`, `msg` and `source`.

    A field of `init_with` and a field of a call can have the same name. The record keeps both, in
    order. RFC 8259 §4 says that names should be unique, not that they must be.

    **Values from the network.** A value can come from a peer, so no value may change the shape of
    its record. Each format writes every value so that:
    - the record holds one line feed, its last byte, so a value cannot add a record (CWE-117);
    - no C0 or C1 control character and no DEL reaches the output raw, so a value cannot send a
      control sequence to a terminal (ECMA-48);
    - a byte outside a UTF-8 character (RFC 3629 §4) changes the value, but does not refuse the
      record. A refusal would let a peer suppress the record of its own request;
    - a string longer than `Options.value_len_max` is cut at a character boundary, and ends with
      `...`. A caller then sizes its buffer from its fields, and no value can push a record out.

    **The formats.** Each record is one line, and ends with a line feed.
    - `.logfmt` writes `name=value` pairs, one space apart, by the grammar below.
    - `.json` writes one JSON text (RFC 8259 §2), an object with one member for each field in
      order, then a line feed. The `json` module's `Encoder` writes it, so both modules share one
      copy of the escapes and the UTF-8 check. A byte outside a UTF-8 character goes out as
      U+FFFD, because a JSON string holds characters alone (RFC 8259 §7).
    - `.json_sequence` writes the same object as one record of RFC 7464 §2.2.
    - `.text` writes the time, the level, the prefix and the message, then the fields as `.logfmt`
      does. The message goes out as it is, and a control character in it is a compile error.
    - With colors on, each style of `.text` is an SGR sequence of ECMA-48, a comptime string that
      the `Config` fixes. With colors off, a record holds no escape byte.

    logfmt has no RFC, so this entry writes its grammar, in the ABNF of RFC 5234. Code that
    applies one of its rules cites "decision 91" where other code cites an RFC section.

    ```abnf
    record     = pair *(SP pair) LF
    pair       = name "=" [value]        ; no value: null
    name       = 1*bare-char
    value      = bare / quoted
    bare       = 1*bare-char
    bare-char  = %x21 / %x23-3C / %x3E-5B / %x5D-7E
                 ; visible ASCII but DQUOTE, "=" and "\"
    quoted     = DQUOTE *(plain / escape) DQUOTE
    plain      = %x20-21 / %x23-5B / %x5D-7E / text-2 / UTF8-3 / UTF8-4
    text-2     = %xC2 %xA0-BF / %xC3-DF UTF8-tail
                 ; UTF8-2 but the C1 controls; UTF8-tail, UTF8-3 and UTF8-4: RFC 3629 §4
    escape     = "\" (DQUOTE / "\" / "n" / "r" / "t" / "x" 2hex)
    hex        = DIGIT / %x61-66         ; lowercase
    ```

    - A value that matches `bare` goes out bare. Each other value goes out quoted, and the empty
      string is `""`.
    - `\x` and two digits write one byte. They write:
      - a C0 control byte that has no shorter escape, and DEL;
      - each byte of a C1 control character;
      - each byte outside a UTF-8 character.
    - A reader turns each escape back into its byte. So logfmt and `.text` keep each byte of a
      value, except the bytes that `value_len_max` cuts.

    **The adapter to `std.log`.** `log.std_log_fn(sink, adapter)` returns a function with the
    signature of `std.options.logFn`. A program sets it in its root's `std_options`. Then the
    messages of each library it links reach `sink` as records.
    - `sink` is a comptime function of the program's, which takes a record. It writes the record,
      and it may lock.
    - `Adapter` holds a `Config`, an `Options`, an optional comptime `clock` and an optional
      `ring`, below. `clock` is a function of the program's that returns a `Time`. Each field has
      a default.
    - The scope goes out as the `scope` field. The message is the text that `std.fmt` makes from
      the format and its arguments.
    - Without a ring, the function encodes into an array of `record_len_max` bytes on its stack,
      and calls `sink`. A record that does not fit goes out cut, with `...` at its end, since
      `logFn` returns no error.
    - `Adapter.ring` is an optional comptime function of the program's, which returns the ring of
      the thread that calls it. The program owns that storage for each thread (invariant 4).
    - With a ring, the function formats the message on the thread of the call. Its arguments can
      point at memory that changes before the drain. It captures the message's text, so only the
      sink's write moves to the drain.
    - `tools/lint/io.zig` then allows `std.log.Level` as a whole chain, as entry 56 allows three
      chains under `std.Io`. Invariant 2 changes the same way.

    **The limits.** Each one is a constant in `log`'s `constants.zig`. The owner accepted each
    value on 2026-12-06.
    - `prefix_len_max`: 32 bytes.
    - `context_len_max`: 512 bytes, the context of `init_with`.
    - `record_len_max`: 4,096 bytes, the adapter's array on the stack, and the least storage of
      a `Ring`.
    - `value_len_max_default`: 1,024 bytes, the default of `Options.value_len_max`.

    A `Logger` then takes about 570 bytes, so `init` writes it in place.

    **Where the speed comes from.** The claims below follow entry 14's form. Each claim stays only
    where a benchmark shows it faster than the noise, on each runner of entry 20 (entry 21).

    | Claim | Cost it removes | Test |
    |---|---|---|
    | L1. Each field's name, separators and style are one comptime string | A write of the name and a check of its bytes, for each field of each record | A/B against names written at run time |
    | L2. `init_with` encodes its fields once, and each record copies their bytes | An encode of each fixed field for each record | A/B against fields encoded for each record |
    | L3. An integer's digits come two at a time from a table | A divide for each digit | A/B against `std.fmt` |
    | L4. A string's run of bytes that need no quote and no escape is found a vector at a time: claim J1's path for JSON, and a twin of it for logfmt | A compare and a branch for each byte | A/B on the corpus's text files as values |
    | L5. A capture copies the raw values and formats nothing | The format, the escapes and the write of each record, on the application's thread | The instructions of a capture against those of `format`, below |

    **The proof, as the owner chose.**
    - stdx adopts pepegrillo's `instructions` tool (entry 7). It counts instructions under
      cachegrind, so a count is the same on a busy runner and on a quiet one.
    - Its cases pin the cost of one capture with 0, 4 and 8 fields, and of one call whose level is
      off at run time. A case that grows past the threshold against the baseline file that stdx
      commits fails the check.
    - A case with its level off at compile time must count the same instructions as the same loop
      with no call.
    - `bench-log` times a loop that decodes the 16 KiB HTTP bodies with gzip, with one record for
      each body. It runs the loop four ways: with no call, with the level off, with captures, and
      with `format`. It gives each way as a ratio of the loop with no call.
    - The `bench` workflow runs `bench-log` on the hosted runners (entry 20).

    The baseline is `std.fmt.bufPrint` of the same line into the same buffer, which is what a
    program's own `logFn` does today. Three Zig loggers of other authors can join as baselines in
    `bench/` (entry 8): karlseguin's log.zig, candrewlee14's zlog and nexlog. Each one is a
    dependency, so CLAUDE.md asks the owner first, and item 11 below holds the ruling.

    **The checks.**
    - An independent parser in the tests, written from the grammar above, reads each `.logfmt` and
      `.text` record back to its fields. Each `.json` record decodes through the `json` decoder
      to the same members.
    - Seeded and fuzzed values of any bytes give records that the parser accepts, each with one
      line feed, its last byte. A new invariant holds this, and both checks prove it.
    - A fixture for each refused type and name must fail to compile, as the fixtures of
      `graph-check` do.
    - A check in `tools/` runs a producer thread and a drain thread over seeded records and seeded
      sizes of the ring. The drain must give each record that did not drop, in order, and the
      exact count of the records that dropped. `src/` starts no thread, so the check lives in
      `tools/`.
    - A mutation proves each check, as CLAUDE.md asks.

    **What else changes.**
    - Design §3 adds `log` and its imports, and `stdx` names it. `tools/lint/module_graph.zig`
      adds the same row, and `graph-check` adds a fixture that shows `deflate` cannot import `log`.
    - `src/log/README.md` holds the module's details, and `README.md` gives it a line, as entry 88
      asks.
    - `docs/specs/` adds ECMA-48, 5th edition, June 1991, unmodified and with its SHA-256, as entry
      18 added xxHash's document. The styles cite its sections.
    - `log` joins the commit scopes in CLAUDE.md.
    - `tools/instructions.zig` holds the cases of **The proof**, and `bench/log/` holds
      `bench-log`. The Linux runners install valgrind for the count. `tools/ci.sh` runs the count.
      The `bench` workflow offers `bench-log`, and runs it on each release tag (entry 85).

    **What the owner ruled.** On 2026-12-06, through the question prompt:
    1. The logger is an encoder in stdx. The alternatives refused are at the end of this entry.
    2. An entry of this file writes logfmt's grammar. The alternative refused: no logfmt, since
       logfmt has no RFC.
    3. A formatter's call has no streaming call under it, which entry 4 asks for. A record must
       reach the sink in one write, so two threads never mix their lines, and `value_len_max`
       bounds each record. The alternative refused: a call that resumes inside a record, which
       gives the sink part of a record.
    4. The message is comptime, where Charm's is a string at run time. The encoder escapes it once,
       when the program builds. Each value from run time goes in a field, where a query can find
       it. The alternative refused: a message from run time, escaped for each record.
    5. A long value is cut, and not refused. The alternative refused, `error.NoSpaceLeft`, lets a
       peer suppress a record with one long value.
    6. The library must not slow the application. So a record takes the capture and the drain,
       and the direct path stays for tools and tests. The alternatives refused:
       - the capture and the drain alone, which make each small tool own a ring and a drain;
       - the direct path alone, which keeps the format and the write on the application's thread.
    7. A full ring drops the record and counts it. The alternatives refused:
       - a capture that waits for room, which lets a slow sink stop the application's thread;
       - a capture that writes over the oldest record, which puts a contended atomic operation
         on the hot path.
    8. The proof is the count of instructions and the benchmark above. The alternative refused: the
       benchmark alone. Its times vary on a busy runner, so it cannot stop a commit.
    9. Version one has no binary format. A binary format needs a layout of its own and a tool that
       decodes it, which a later entry can decide.
    10. The limits above, as proposed.
    11. `std.fmt` is the one baseline for now. A later check finds whether the three Zig loggers
        of other authors build with Zig 0.16. The owner rules on each one before it joins.

    The alternatives refused:
    - A new project that owns the sink, the clock and the check for a terminal. The owner chose
      stdx on 2026-12-06.
    - `std.log` alone, with a `logFn` in each program: no fields, and a copy of the escapes in
      each program.
    - A Zig logger of another author as a dependency. The library imports no package but the
      owner's own chapulin (entry 87), and stdx's rules do not reach code it does not write.
    - Fields as a slice of names and values at run time, as Charm's calls take them. Each record
      would check and escape each name at run time, the cost that claim L1 removes.
    - JSON written by `log` itself: a second copy of the escapes, which entry 27 refused.
    - One ring for all threads. Its producers would contend on one index, on the hot path.
    - A thread in stdx that drains the rings. Entry 2 refuses a thread, and the program knows best
      when it has a core with no work.

    **Amended by the owner on 2026-12-06: ECMA-48 is cited, with no copy.** The owner ruled in a
    session, through the question prompt: "Cite it, no file".
    - `docs/specs/` adds no copy of ECMA-48. Each style cites ECMA-48, 5th edition, June 1991, by
      its URL, <https://ecma-international.org/publications-and-standards/standards/ecma-48/>, and
      by its section.
    - The alternative refused: a copy in `docs/specs/` with its SHA-256, which this entry asked for.

    **Amended by the owner on 2026-12-07: a list of strings.** A slice, a pointer to an array or
    an array of strings is a value of **Field values**. Entry 94, as amended on 2026-12-07, gives
    the ruling and the form of a list in each format.

    **Amended by the owner on 2026-12-07: a demo of the ring under load.** The owner asked for a
    demo that shows users the cost of a record on the hot path under high load. The owner ruled
    through the question prompt, and chose the recommended answer to each question:
    - **Form:** a GIF and a chart. A tool in `bench/log/` runs a producer thread and a drain thread
      under load on a hosted Linux runner, and records a trace. HyperFrames replays the trace: the
      calls each second, the fill of the ring, the drops and the drained records. The chart of
      `bench-log`'s ways goes beside the GIF.
    - **Load:** `bench-log`'s loop first, with one record for each 16 KiB body that gzip decodes.
      Then a burst outruns the drain. The ring fills, records drop, the drain gives their count,
      and the hot path does not wait.
    - **Baselines:** `format` on the hot path, and the default `logFn` of `std.log`, which locks
      stderr and writes each record. Both come with Zig, so neither is a dependency. Item 11's
      `std.fmt` stays a baseline.
    - Each number of the GIF comes from the report of a hosted runner (entries 10 and 20). The GIF
      goes into `media/` of the branch `charts`, as entry 88 as amended on 2026-12-07 asks.
    - The alternatives refused: a chart alone, with no animation; a program that users run on
      their own machines, with no number in the README; a steady load alone, or a burst alone;
      `format` as the one baseline; and the three Zig loggers of other authors, each a new
      dependency.

    **Amended by the owner on 2026-12-07: the switches of the claims, and L4 for logfmt.** Design
    §8 step 48 times each claim off against all on, and `log` had no switch for any claim. The
    owner ruled through the question prompt, and chose the recommended answer to each question:
    - **The switches:** `Config.claims` holds a comptime `Claims`, with each claim on by default,
      as `json.Claims` does. The tests and `bench-log` turn a claim off. `Claims` and
      `Config.claims` are new public names: a MINOR change before 1.0 (entry 65). L2 needs no
      switch: its A/B passes the fields of `init_with` in each call.
    - **L4 for logfmt:** stdx builds the twin of claim J1 for logfmt, with the scalar walk as its
      oracle in the tests and the fuzzer. `bench-log` times it, and it leaves with its code if it
      does not beat the noise on each runner (entry 21).
    - The alternatives refused: options of the build that only `bench-log`'s graph sets, with no
      public name; and L4 judged on the JSON formats alone, with the logfmt twin left for a later
      step.

    **Amended by the owner on 2026-12-07: L3's A/B, and a count of each claim.** The owner ruled
    through the question prompt, and chose the recommended answer to each question:
    - **L3's A/B:** `std.fmt` stays the test of claim L3. Zig 0.16.0's `std.fmt.printInt` also
      takes two digits a step from a table, so the A/B compares two writers of digit pairs, and
      the verdict says so. The alternatives refused: one divide for each digit as L3 off, and both
      as two columns.
    - **A count of each claim:** each set of switches writes the same bytes, so no test catches a
      fault that ignores a switch. `zig build instructions` counts a record with each switch off
      beside the same record with all on. A fault that ignores a switch then moves its case past
      the threshold. The alternative refused: the gap left to `bench-log` alone.
    - **Design §8 step 48 keeps three choices:** the ring check builds with ThreadSanitizer in
      ReleaseSafe for Linux, it fails a round where a record drops while the ring had room, and
      each case of 20 instructions or fewer runs 100,000 rounds.

    **Amended by the owner on 2026-12-07: the burst of the demo.** `bench-log` ends with a trace
    of a steady load, a burst, and the steady load again. Its ring of 1 MiB holds about 6,500
    records. The owner ruled through the question prompt, and chose the recommended answer: a
    burst of 8,192 records with nothing between them. The ring fills, and about a fifth of the
    burst drops. So the GIF shows the fill and the count of drops, and does not suggest that the
    ring loses most records. The alternatives refused: 16,384 records, of which more than half
    drop, and 32,768 records.

    **Amended by the owner on 2026-12-07: the story of the GIF, and the form of the chart.** The
    owner ruled through the question prompt, and chose the recommended answer to each question:
    - **The GIF:** a race in lanes. Four lanes do the same work on one clock: the capture,
      `format`, `format and write` and `std.log`. In the burst, the lane of the capture ends first,
      while its gauge of the ring fills and a counter of drops goes up. Each frame comes from a row
      of the trace in a hosted runner's report. The alternatives refused: the ring as the hero, and
      a timeline of the thread's time.
    - **The chart:** the ns of one record alone, by way. A panel for each architecture holds a bar
      for each way, on a logarithmic axis, with the capture in stdx's color. A lower bar is better.
      `tools/charts.py` draws it, and `bench/charts.txt` draws it on each release. The alternative
      refused: each way's speed as a multiple of that of `std.log`.

    **Amended by the owner on 2026-12-07: the chart after a review.** The owner asked for a review
    of the log chart by a performance engineer and a data scientist. The review found four faults.
    The owner ruled on each through the question prompt, and chose the recommended answer:
    - **Dots on a logarithmic axis, not bars.** A bar on a logarithmic axis starts at the edge of
      the axis, not at 0. So on x86 the capture's bar looked 1/8 of the bar of `std.log`, but the
      capture cost 1/44 of it. A dot with a whisker gives each way's ns at its true place. This
      replaces the bars of the amendment above. The alternatives refused: bars from 0 on a linear
      axis, and bars on a logarithmic axis with a note.
    - **The floor of `level off`.** `level off` writes nothing, but takes about 10 ns: the loop,
      the record and its stamp, which each way pays too. The chart draws a line at `level off`,
      marked as a call that writes nothing. Each way's multiple of the capture is net of that
      floor. The axis keeps the ns as measured. The alternatives refused: the line with the gross
      multiples, and no line.
    - **A way with a buffer.** `format and write` makes one `write` for each record, and on x86
      that call is 81% of its time. A program that logs directly with a buffer makes one `write`
      for many records. So `bench-log` adds a way that formats each record into a buffer of 4 KiB,
      and writes when the buffer is full. The loop, the table of one record alone, the trace and
      the chart each get the way. The alternative refused: the ways as they were, with a note.
    - **A change since the previous release, as a ratio inside one job.** The chart's first rule
      compared the ns of two jobs on two machines, against decision 20. Now the chart marks only
      the capture and `format`, each as its ratio to `std.fmt` in the same job. It compares two
      releases only where their reports name one Zig version, since `std.fmt` changes with Zig.
      The alternatives refused: five jobs on each runner and the ns of each, and no mark.

    **Amended by the owner on 2026-12-07: a lane for the way with a buffer.** The trace now times
    five ways, with the way that writes each 4 KiB. The owner ruled through the question prompt,
    and chose the recommended answer: the GIF's race has five lanes, and the way with a buffer
    gets the fifth. Without it, the race shows a direct logger only with one `write` for each
    record, which the review called a strawman. The alternatives refused: the buffer in the lane
    of `format and write`, and four lanes as ruled.

    **Amended by the owner on 2026-12-07: the scope `.default` of the adapter.** The owner ruled
    through the question prompt, and chose the recommended answer. A message of `std.log` in the
    scope `.default`, as `std.log.info` writes it, goes out with no `scope` field. Each other
    scope goes out as the field `scope`. `std.log.defaultLog` also writes no scope for `.default`.
    The alternative refused: the field `scope=default` in each such record.

    **Amended again by the owner on 2026-12-07: the scope in the prefix.** The owner saw a GIF of
    the adapter beside Zig's `defaultLog`, and said that Zig's output prefixes each line with its
    subsystem, and stdx's does not. Then the owner ruled through the question prompt. These rulings
    replace "The scope goes out as the `scope` field" above, and the last amendment's `scope`
    field.
    - The scope goes in the prefix of each format, and no record holds a field `scope`. The owner
      answered "In the prefix". The alternatives refused: the prefix in text alone, with the field
      in logfmt and JSON, and the field as v0.7.0 writes it.
    - A dot joins the adapter's prefix and the scope, as `app.http`. With no prefix, the scope is
      the prefix. The owner answered "app.http". The alternatives refused: `app/http` and
      `app(http)`.
    - The scope `.default` adds nothing to the prefix, as the last amendment gives it no field.

    **Amended by the owner on 2026-12-07: a capture with a drain, and the drain's CPU time.**
    Design §8 step 48, part 12, names two limits of the log chart. The owner ruled through the
    question prompt that `bench-log` measures both, and chose both recommended answers:
    - **A capture with a drain.** The table of one record alone starts its ring anew after each
      64 records. So a capture writes the same 16 KiB in L1, and no drain thread reads those
      lines. A new table times captures while a drain thread on another core empties the ring.
    - **The drain's CPU time for each record.** The drain thread formats and writes each record.
      The new table gives its CPU time for each record, so the cost to the process shows beside
      the cost to the thread that logs.

    The alternative refused: neither, with the limits as design §8 names them.

    **Amended again by the owner on 2026-12-07: 1,024 records a wake, and the numbers in the
    README.** Run 47972263149 ran the new table on both hosted runners. The drain took 204 to 261
    CPU ns a record, and `format` took 83 to 108 ns. The owner ruled through the question prompt,
    and chose both recommended answers:
    - **1,024 records a wake.** The table adds a burst of 1,024 records, which each wake of the
      drain finds. So it shows how the cost to the process falls as more records share a wake.
      The alternative refused: 64 records a wake alone, with a sentence in the README.
    - **The numbers in the README.** The two reports of a hosted run go under `bench/results/`.
      The log README and the notes of v0.8.0 give the numbers, with the cost to the process. The
      alternatives refused: the numbers in design §8 alone, and no numbers until the next release.
    - **`std.log` beside them.** The owner asked if a capture with its drain makes the log worse
      than `std.log`. In the same jobs, `std.log` took 416 to 648 ns a record, and a capture with
      its drain 201 to 339 ns. The table now gives `std.log`, and a bullet gives the order by the
      cost to the process. The alternatives refused: one sentence only, and no change.

    **Amended by the owner on 2026-12-08: the logger holds its writer.** The owner asked whether
    `logger.format` is idiomatic Zig. In Zig 0.16's std, a method `format` writes its own value to
    a `*std.Io.Writer` for `{f}`, and `std.fmt.bufPrint` writes into a slice. `Config.format`
    names the encoding too. In five Zig loggers and in `std.log`, the logger holds its
    destination, and a call names the level, the message and the fields. The owner ruled through
    the question prompt, and chose each recommended answer:
    - **The destination.** `init` and `init_with` take a ring or a `*std.Io.Writer`. `always`,
      `err`, `warn`, `info` and `debug` write to the one that the logger holds. `format` and
      `print` leave the public API. The alternatives refused: `print` alone, with a fixed writer
      for a slice; `print` and `buf_print`; and `format` as it is.
    - **A record that the writer cannot take.** The call drops the record and counts it, as a
      full ring does. The next record that goes out follows a `dropped` record with the count. So
      the level calls take `*Self`. The alternatives refused: a call that returns the writer's
      error; and a call that loses the record and counts nothing, as `std.log` does.
    - **The flush.** `Options.flush` is `.when_full` by default: the logger flushes the writer
      only to make room for a record, and the program flushes it at its end. `.each_record`
      flushes after each record, as `std.log` does. The owner asked whether a flush after each
      record costs time. It does: in run 47975857652, a `write` for each record took 362 to
      486 ns a record, and a write for each 4 KiB 119 to 142 ns. The ring path does not change.
      The alternatives refused: `.when_full` with no option; and `.each_record` by default.

    The owner then asked why the logger has no single call for a record, and asked about the name
    `log_ways`. The owner ruled the same day, through the question prompt:
    - **The level calls.** Each of `always`, `err`, `warn`, `info` and `debug` is one line that
      calls one function inside the module. `std.log` gives a call for each level, and so do
      nexlog, both zlogs, logly and log.zig. The five calls stay. The alternatives refused: one
      call `log(level, ...)` in their place; and `log(level, ...)` beside them.
    - **bench-log's strategies.** Each value of the enum `Way` is a strategy to log one record:
      no call, a level that is off, a capture, a logger with a writer, `std.fmt` and `std.log`.
      `bench/log/log_ways.zig` becomes `log_strategies.zig`, and `Way` becomes `Strategy`. The
      alternatives refused: `Call`, as in `bench/json/json_calls.zig`; `Candidate`, the word of
      bench-json and bench-regex; and no change.

    The owner then asked for a section on hot paths in the README of `log`, and ruled the same day
    through the question prompt:
    - **A check of the level.** `logger.enabled(level)` returns whether a call at `level` passes
      `Config.level` at compile time, then the level of the logger or of its cell. A program calls
      it before it computes a value that only the record reads. The owner asked why it takes no
      scope. stdx keeps no table of levels by scope, and each logger holds its own level, so the
      logger has the role of a scope. The alternatives refused: a table of levels by scope in
      `Config` or `Options`, as `std.options.log_scope_levels`, with `enabled(level, scope)`; and
      no new call, with the advice to give a field a value that the hot path computes anyway.

92. **Masks in `log` for a field that holds personal data: a fixed mark, or a keyed hash.** Ruled
    by the owner on 2026-12-06, who asked for a deterministic way to mask sensitive data, such as
    PII. The owner ruled each point under **What the owner ruled** that day, through the question
    prompt. It amends entries 87 and 91, and design §3.

    **Why.** A record keeps each byte of a value (entry 91, **Values from the network**). So a
    field with an email address, a name or a card number puts that data in each sink and each copy
    of the log. A program that masks a value at each call writes its own copy of the
    mask. One call that forgets the mask then writes the value.

    **The masks.** `Config.masks` is a comptime list of names, each with a mask. Each mask is
    deterministic: one value gives one text.
    - `.redact` writes the fixed mark `[redacted]` in place of the value. A field with no value
      writes the mark too, so the record does not show whether the field held a value.
    - `.keyed_hash` writes a token in place of the value. The token is HMAC-SHA-256 (RFC 2104,
      FIPS 180-4) of the value under the program's key. The record keeps the first 16 bytes of
      the tag, as 32 lowercase hex digits. RFC 2104 §5 allows a tag of half the hash's length.

    For a `.keyed_hash` field:
    - The same key and the same value give the same token, in each record, process and host. So
      a reader can follow one user across records, and never sees the value.
    - Without the key, a reader cannot test a guess. An unkeyed hash fails here, since a list of
      known email addresses or phone numbers reverses it.
    - The hash reads the bytes that the record would write before its escapes. These are a
      string's bytes, a `Hex`'s bytes, an integer's digits, or the name of a tag or an error.
    - A string longer than `value_len_max` gives its bytes up to the cut, without the cut mark. So
      the direct path and the ring hash the same bytes. Two values that agree up to the cut give
      one token.
    - A field with no value writes null, as other fields do.
    - A new key gives new tokens, so records under two keys do not link. The program owns the key,
      keeps it apart from its logs, and changes it.

    **Which fields.** A name in `Config.masks` masks each field of that name in each record of the
    logger. This holds for the fields of a call and for the fields of `init_with`, which it masks
    once, when it encodes them.
    - A name matches byte for byte. A field named `e_mail` is not `email`, and goes out raw.
    - The message is comptime, and the prefix comes from the program's `Options`, so no mask
      reaches them.
    - These are compile errors:
      - a name outside the grammar of entry 91;
      - a name that a record writes itself;
      - a name that the list holds twice.
    - The adapter to `std.log` formats its message from arguments with no names, so no mask
      reaches its records. A value with personal data goes in a field of a `Logger`.

    **The key.** `Options.keyed_hash` is an optional value: a 32-byte key, and the `hash` value of
    the program's `stdx.crypto` context. `init` copies both, as it copies each field of `Options`.
    RFC 2104 §3 discourages a key shorter than the hash's output, which is 32 bytes for SHA-256.
    - With no key, a `.keyed_hash` field writes the mark of `.redact`. When `hmac` returns an
      error, the field writes the mark too. So a fault never sends a raw value.
    - The logger holds a copy of the key, as each copy of a logger does. It holds nothing to
      release, so it still has no `deinit`.

    **The import of `crypto`.** stdx writes no cryptography of its own (entry 87), so the hash is
    `stdx.crypto.hash.hmac`, chapulin's HMAC.
    - `log` imports `crypto` only in a build that has it, with `.crypto = true`, as the root `stdx`
      does. `build/modules.zig` adds the import and an option that says whether `crypto` is there.
    - In a build without `crypto`, `log` works as before. A `Config` that names `.keyed_hash` is
      then a compile error that names this entry.
    - This amends entry 87, under which no module but `stdx` imports `crypto`. `log` calls
      `hash.hmac` alone.
    - `tools/lint/module_graph.zig` adds the edge as one that a build can leave out, and design §3
      adds `crypto` to the imports of `log`.

    **Where each mask runs.**
    - On the direct path, `format` runs each mask on the caller's thread.
    - With a ring, a capture of a `.redact` field copies no byte of its value, and the drain writes
      the mark. So a redacted field costs less than a raw one.
    - With a ring, a capture of a `.keyed_hash` field copies the value as for any field, and the
      drain computes the HMAC. So the application's thread never pays for SHA-256. The raw value
      sits in the ring until the drain, in the memory of the process that already holds it.

    **The checks.**
    - A test checks each token against `std.crypto`'s HMAC-SHA-256, an oracle independent of
      chapulin. The reader of design §8 step 43 checks UTF-8 with `std.unicode` for the same
      reason.
    - RFC 4231 §4.6, the case whose tag is cut to 128 bits, gives a vector of the cut.
    - The fuzz property masks a field of any bytes. Its pair reads back as the mark, or as the
      oracle's token.
    - A fixture for each refusal above must fail to compile, and so must a `.keyed_hash` in a build
      without `crypto`.
    - `test-log` runs in a build with `crypto` and in a build without it.
    - With the ring, a capture of a `.redact` field has the same length for each value.
    - A mutation proves each check, as CLAUDE.md asks.

    **What the owner ruled.** On 2026-12-06, through the question prompt:
    1. Two masks: `.redact` and `.keyed_hash`. Not chosen: the last bytes of a value, which writes
       part of it, and the length alone.
    2. The keyed hash comes from stdx's `crypto`. The alternative refused: `std.crypto`, a second
       copy of HMAC beside chapulin's.
    3. `Config` names the masked fields: one list holds the policy of the binary, in one place
       that a reviewer reads, and the compiler checks it. The alternatives refused: a wrapper type
       at each call, which a call can forget, and both.
    4. Each mask runs where it costs less. Refused: each mask before the ring, which puts SHA-256
       on the application's thread. Also refused: each mask on the drain, which copies a redacted
       value into the ring.
    5. `log` imports `crypto` in a build that has it. The alternative refused: a type of the
       program's that calls `hmac`. It keeps entry 87, but its API is stranger, and `log` cannot
       check that the function is HMAC.
    6. The reader of design §8 step 43 keeps `std.unicode` as an oracle independent of `utf8`.

    The alternative refused for each point: a mask that finds personal data by a pattern, such as
    a regex for email addresses. It is a guess, it costs time in each record, and it needs `regex`.

    **Amended by the owner on 2026-12-07: a token for each item of a list.** Design §8 step 47,
    part 9, made a list of strings a value (entry 94 as amended that day). That part refused a
    `.keyed_hash` mask on a list in a compile error, since chapulin's HMAC takes one slice in one
    call. The owner then ruled through the question prompt: "A token for each item".
    - Each item of a list takes the token of a string with its bytes. So one email gives one
      token, alone or in a list, and a reader can follow each item across records.
    - Each item takes one HMAC.
    - logfmt and text write the tokens as a list, `[token,token]`. JSON writes an array of strings.
    - With no key, or when HMAC fails for an item, the field writes the mark of `.redact`.

    The alternatives refused:
    - The compile error of part 9. A list with personal data then takes `.redact` alone.
    - One token over one canonical text of the list. A reader then links two records only when
      their lists are equal.

93. **Four features of Charm's `log` that entry 91 left out: its text layout, a time layout, a
    level change at run time, and a record with no level.** Ruled by the owner on 2026-12-06, who
    asked whether `log` has the features and the format of Charm's `log`. The owner ruled each
    point under **What the owner ruled** that day, through the question prompt. It amends entry 91.

    **Why.** A comparison with Charm's README, which is all of Charm that entry 91 reads, found
    four gaps that no rule of stdx refuses:
    - Charm's text writes the level in capitals and the caller before the message.
    - Charm lets a program pick the layout of a record's time.
    - Charm's `SetLevel` changes a logger's level while the program runs.
    - Charm's `Print` writes a record that no level filter removes.

    Each other gap stays refused, for entry 91's reason: `Fatal`, a message from run time, a value
    of any type, a global logger, and a logger in a `context.Context`.

    **The text layout.** `.text` writes the parts of a record in this order, one space apart. A part
    that the record does not hold goes out with no space.
    1. The time, in the layout below.
    2. The level in capitals: `ERROR`, `WARN`, `INFO` or `DEBUG`.
    3. The source location, as `<file:line>`.
    4. The prefix and a colon, as `api:`.
    5. The message, as it is.
    6. The fields, as `.logfmt` writes them.

    With `.date_clock`, a record of `.text` is this line and its line feed:

    ```text
    2026/12/06 17:04:05 INFO <src/main.zig:42> api: served worker=3 status=200
    ```

    The prefix and the file of the source come from run time. So each goes out with the escapes of
    a quoted value of entry 91, without the quotation marks. Neither can then change the shape of a
    record.

    **The time layout.** `Config.time_layout` picks the layout of the time in `.text`. `.logfmt` and
    `.json` keep entry 91's `date-time` in UTC, because programs read them.
    - `.rfc3339`, the default: entry 91's `date-time`, such as `2026-12-06T17:04:05.123Z`.
    - `.date_clock`: the date, and the clock to the second, such as `2026/12/06 17:04:05`. It is
      Charm's default.
    - `.clock`: the clock to the second, such as `17:04:05`.

    `Options.utc_offset_minutes` moves the time of `.text` by a fixed offset that the caller gives.
    Its default is 0.
    - With an offset, `.rfc3339` writes the local time and the offset, such as `+01:00`, in place
      of `Z` (RFC 3339 §5.6).
    - The offset is from −1439 to +1439 minutes, which the `time-numoffset` of RFC 3339 §5.6 can
      write. `init` asserts it.
    - The offset is fixed for each logger. A program that follows daylight saving time makes a new
      logger when its offset changes. stdx reads no time zone database, which is I/O (entry 2).

    **A level change at run time.** A `LevelCell` holds one `Level` as an atomic value, in storage
    that the program owns.
    - `cell.init(level)` starts it, and `cell.set(level)` changes it from any thread.
    - `Options.level_cell` is an optional pointer to a cell. `init` copies the pointer, as it takes
      a ring, and `init_with` copies it to the child. So one `set` reaches the root and each child.
    - With a cell, the cell's level replaces `Options.level`.
    - A call loads the level with relaxed order. On x86_64 and arm64, that is one plain load. A
      record can see the old level for a short time after a `set`.
    - The cell sits on a cache line of its own, so a write near it does not slow the loads.
    - `Config.level` still removes the calls below it when the program builds. A `set` cannot turn
      those calls on.
    - Keep the cell alive while a logger reads it. It holds nothing to release, so it has no
      `deinit`.

    **A record with no level.** `Level.always` is the most severe level, so no filter removes it.
    - `format(.always, ...)` writes a record at that level on the direct path. With a ring,
      `always(stamp, message, fields)` captures one, as `info` does.
    - The record writes no level pair in `.logfmt` and `.json`, and no level word in `.text`, as
      Charm's `Print` writes none.
    - `Config.level = .always` removes each call but `always` from the binary.
    - `Level` then holds five values, so it becomes `enum(u3)`.
    - The adapter to `std.log` maps no level of `std.log` to `always`.

    **The checks.**
    - Vectors for each part of the text layout, with each part that a record can leave out, and
      with escapes in the prefix and the file.
    - Vectors for each time layout, at the first and the last millisecond of entry 91's range, with
      offsets of −1439, 0 and +1439 minutes. The day walk of design §8 step 43 checks
      `.date_clock` as well.
    - A `set` reaches a child that `init_with` made before it. A `set` below `Config.level` turns
      no call on.
    - A record at `always` passes each level of `Config.level`, of `Options.level` and of a cell,
      and holds no level pair.
    - The tool of the ring's check runs a thread that sets the cell while the producer writes.
    - A mutation proves each check, as CLAUDE.md asks.

    **What the owner ruled.** On 2026-12-06, through the question prompt:
    1. The four features above, and Charm's text layout as written above.
    2. Named time layouts and a fixed offset. The alternatives refused: a comptime layout string,
       which needs a grammar of its own and more refusals, and the same layouts in UTC alone.
    3. One `LevelCell` for a tree of loggers. The alternative refused: a level of each logger's
       own, which a program must set in each logger.
    4. `always`, with no level pair. The alternative refused: `level=always`, which a query can
       find, but which Charm's `Print` does not write.

    **Amended by the owner on 2026-12-07: a local time outside the years 0000 to 9999.** The owner
    ruled in a session, through the question prompt: "Write it in UTC".
    - An offset can move the local time of a `Time` near an end of its range out of the years 0000
      to 9999. For example, 0000-01-01T00:00:00.000Z at −1439 minutes falls in year −1.
    - Such a time goes out in UTC, as with an offset of 0, in each layout. `.rfc3339` then writes
      "Z", so the time stays exact, and stays a `date-time` of RFC 3339 §5.6.
    - Only the first and the last 1,439 minutes of the range can go out in UTC.
    - The alternatives refused: a range 1,439 minutes shorter at each end, which changes two named
      limits for each format, and the expanded years of ISO 8601, such as `-0001` and `10000`,
      which RFC 3339 does not write.

94. **`log` writes the bytes of Charm's `log` v2.0.1, which a run of that library recorded.** Ruled
    by the owner on 2026-12-06, who asked that the colors and the format of each record match
    Charm's. The owner ruled each point under **What the owner ruled** that day, through the
    question prompt. It amends entries 91 and 93.

    **How the bytes were found.** Entry 9 forbids reading another implementation's source, and
    Charm's README shows its colors only in pictures. So the bytes come from a run, as a black box:
    - `charm.land/log/v2` v2.0.1, commit 394fd9b15aba, and its modules came from
      proxy.golang.org, which Go's checksum database checked. Go 1.27.4 built them on macOS arm64.
    - A program wrote each kind of record in each format and each color profile, through the API
      that the README and `go doc` give. It read no file of Charm's source.
    - `tools/charm/` keeps the program, and `src/log/testdata/` keeps what it wrote. The tests
      compare each record that stdx can write with those bytes. No check runs Go.

    **The order and the names.** Each format writes a record's own parts in this order: `time`,
    `level`, `caller`, `prefix`, `msg`. The fields of `init_with`, then the fields of the call,
    follow.
    - `caller` replaces entry 91's `source`. Its value is the last directory and the file of
      `@src().file`, then a colon and the line, as `sub/inner.zig:42`. `@src().file` is the path
      from the root of its module, so a file at that root goes out alone, as `main.zig:42`.
    - An empty message writes no `msg`, and a record at `always` writes no `level`.
    - A record that holds none of its own parts and no field is an empty line in logfmt and text,
      and `{}` in JSON.
    - The names that a record writes itself are `time`, `level`, `caller`, `prefix` and `msg`.

    **logfmt.** This grammar replaces entry 91's. A value is bare unless it needs quotes.

    ```abnf
    record     = [pair *(SP pair)] LF
    pair       = name "=" [value]        ; no value: the empty string
    name       = 1*name-char             ; entry 91's bare-char, unchanged
    value      = bare / quoted
    bare       = 1*bare-char
    bare-char  = %x21 / %x23-3C / %x3E-7E / text-2 / UTF8-3 / UTF8-4
                 ; visible ASCII but DQUOTE and "=", and UTF-8 but the C1 controls and U+FFFD
    quoted     = DQUOTE *(plain / escape) DQUOTE
    plain      = %x20-21 / %x23-5B / %x5D-7E / text-2 / UTF8-3 / UTF8-4
                 ; text-2: entry 91's; U+FFFD goes out as an escape
    escape     = "\" (DQUOTE / "\" / "n" / "r" / "t" / "u" 4hex)
    hex        = DIGIT / %x61-66         ; lowercase
    ```

    - The bare value `null` is null, so the string "null" goes out quoted.
    - The empty string goes out as `name=`, with no value.
    - `\u` and four digits write a C0 control that has no shorter escape, DEL, and each C1
      control. A bare value can hold `\`, which a quoted value escapes.
    - `\ufffd` writes U+FFFD, and one `\ufffd` writes each byte outside a UTF-8 character.
    - A reader turns each escape back into its character. So logfmt keeps each value, but each
      byte outside a character, which reads back as U+FFFD.

    **JSON.** The `json` module's `Encoder` writes each record, as entry 91 says.
    - A string escapes what RFC 8259 §7 asks for, with the short escapes `\b`, `\f`, `\n`, `\r`
      and `\t`. It also escapes DEL, the C1 controls, U+2028 and U+2029 as `\u` and four digits.
      The `Encoder` gains an option for these escapes, and `log` sets it.
    - The `Encoder` refuses bytes that are not UTF-8 (RFC 8259 §8.1). So `log` writes one U+FFFD
      for each byte outside a UTF-8 character, and gives the `Encoder` UTF-8 alone.

    **Text.** The layout of entry 93 holds, with these parts of Charm's:
    - The level's word is padded with spaces to five columns: `DEBUG`, `INFO `, `WARN ` and
      `ERROR`. A space then comes before the next part.
    - A value goes out quoted when it is empty, or when it holds one of these. Else it goes out
      bare.
      - a space, DQUOTE or "=";
      - a character that is not printable, or U+FFFD;
      - a byte outside a character.
    - A character is printable when its general category is a letter, a mark, a number, a
      punctuation or a symbol, and so is U+0020. `log` imports `unicode` for the categories, whose
      version, 17.0.0, is Go 1.27's.
    - In quotes, these are the escapes:
      - `\"`, `\a`, `\b`, `\f`, `\n`, `\r`, `\t` and `\v`;
      - `\x` and two digits for another C0 control;
      - `\u` and four digits for DEL, a C1 control and another character that is not printable;
      - `\U` and eight digits for such a character above U+FFFF.
    - A backslash stays as it is, even in quotes, as Charm writes it. So a reader cannot read back
      a text value that holds a backslash. logfmt and JSON read back exactly.
    - U+FFFD goes out as it is, in quotes. Each byte outside a character goes out as `\ufffd`.
    - The prefix and the file of the caller take the same escapes, without the quotation marks.
    - A value that is not a string goes out in a form for people, not in Zig's syntax:
      - null as `null`, not as `<nil>`, which Charm writes for Go's `nil`;
      - an error as its name, such as `OutOfMemory`, not `error.OutOfMemory`;
      - an enum as its tag's name, such as `warn`, not `.warn`;
      - a tag with no name as its integer, such as `9`, not `@enumFromInt(9)`.

    **Colors.** `Options.color_profile` replaces entry 91's `Options.colors`. The program's own
    check of its terminal picks the profile. Its values are those of Charm's `colorprofile`:
    - `.none`, the default: no escape byte.
    - `.ascii`: bold and faint, with no color.
    - `.ansi`: the 16 colors.
    - `.ansi256` and `.true_color`: the 256 colors. Charm writes the same bytes in both.

    The styles of `.text`, as Charm writes them:

    | Part | `.ascii` | `.ansi` | `.ansi256` and `.true_color` |
    |---|---|---|---|
    | `DEBUG` | bold | bold, 94 | bold, 38;5;63 |
    | `INFO` | bold | bold, 92 | bold, 38;5;86 |
    | `WARN` | bold | bold, 92 | bold, 38;5;192 |
    | `ERROR` | bold | bold, 91 | bold, 38;5;204 |
    | The caller | faint | faint | faint |
    | The prefix and its colon | bold and faint | bold and faint | bold and faint |
    | A field's name | faint | faint | faint |
    | The "=" after it | faint | faint | faint |

    - A style writes `ESC [`, then bold as 1, faint as 2 and the color, joined by ";", then `m`.
      After the styled text, `ESC [ m` ends it. The padding of a level's word comes after the end.
    - The time, the message and each value have no style.
    - `Config.styles` keeps entry 91's style for each level and each field name. A color in it is
      one of the 256. The `.ansi` profile turns it into one of the 16, by a table that a run of
      Lip Gloss records the same way.

    **What stays different from Charm.** Each difference below is a rule of stdx that the owner
    kept.
    - No C0 or C1 control and no DEL goes out raw. Charm's logfmt writes C1 raw, and its JSON writes
      C1 and DEL raw. Charm's logfmt escapes DEL, as stdx does.
    - Each record is one line. Charm's text writes a value with a line feed over several lines.
    - Text writes null as `null`, where Charm writes Go's `<nil>`.
    - Each byte outside a character goes out as U+FFFD, also in text, where Charm writes the raw
      byte or nothing.
    - The time of logfmt and JSON stays RFC 3339 in UTC (entry 93). The default of `.text` stays
      `.rfc3339`, and `.date_clock` gives Charm's layout.
    - A long value is cut at `value_len_max` (entry 91), and the message is comptime.
    - A float, a slice and `Fatal` stay refused (entry 91).

    **The checks.**
    - For each case of `src/log/testdata/` that stdx can write, the record equals Charm's bytes,
      or differs only where the list above says. Each difference has its own vector.
    - The reader of design §8 step 43 reads the new grammar, and the fuzz property reads back each
      logfmt record.
    - A vector for each profile and each part of the table above.
    - A mutation proves each check, as CLAUDE.md asks.

    **What the owner ruled.** On 2026-12-06, through the question prompt:
    1. The bytes come from a run of Charm's library. The alternative refused: a read of Charm's
       `styles.go`, an exception to entry 9.
    2. Text, logfmt and JSON each match Charm. The alternative refused: text alone. This changes
       the logfmt of design §8 step 43, which origin holds.
    3. A color profile in `Options`. The alternative refused: the 256 colors alone.
    4. Both safety rules of entry 91 stay. The alternatives refused: raw C1 and DEL, and a value
       over several lines.
    5. U+FFFD for each byte outside a character, as Charm writes it in logfmt and JSON. The
       alternative refused: entry 91's `\x` escapes, which keep each byte.
    6. Entry 93's times stay. The alternative refused: one layout for each format, with Charm's
       layout as the default.
    7. `log` imports `unicode`. The alternative refused: no new edge, and text that writes the
       characters that are not printable raw.
    8. Five color profiles, as Charm's `colorprofile` has. The alternatives refused: four, with no
       `.true_color`, three, and two.
    9. Text writes each value in a form for people, as the list under **Text** gives. The
       alternatives refused: Go's `<nil>`, and Zig's syntax, such as `error.OutOfMemory` and
       `.warn`.

    **Amended by the owner on 2026-12-06: the four colors of Charm's styles, and no run of Lip
    Gloss.** The owner ruled in a session, through the question prompt: "No download".
    - A color in `Config.styles` is one of the four that Charm's styles use: 63, 86, 192 and 204.
      Each other color of the 256 is a compile error, in each profile.
    - The `.ansi` profile writes the code of the 16 colors that Charm's recording shows for each:
      94 for 63, 92 for 86, 92 for 192 and 91 for 204.
    - The alternative refused: a run of Lip Gloss that records the code of the 16 colors for each of
      the 256. That run needs Lip Gloss, which `tools/charm/` does not download now.

    **Amended by the owner on 2026-12-07: no test compares a record with Charm's recordings.** The
    owner said in a session: "No need to do differential testing with charm". The owner then ruled
    through the question prompt: "Remove all of them".
    - The rules of this entry stay as they are. A run of Charm's library found them, and each
      format's own vectors now hold them.
    - `tools/charm/` and `src/log/testdata/` are gone. No test reads Charm's bytes.
    - These checks replace the first check under **The checks**:
      - Each format has its own vectors, and each difference that this entry keeps has a vector.
      - The fuzz property decodes each JSON record. It compares each text record with an oracle,
        which is written from the rules under **Text** alone.
    - The alternatives refused: keep the comparisons of logfmt, JSON and text, and add none for the
      colors; or keep the comparisons of logfmt and JSON alone.

    **Amended by the owner on 2026-12-07: what `Config.styles` holds.** The owner ruled in a
    session, through the question prompt: "Levels and named fields".
    - `Config.styles` holds a style for each of the four levels, and a list of field names, each
      with a style. The style of a name replaces the faint of the table for each field of that
      name. The "=" after it stays faint.
    - The caller, the prefix, a field name that the list does not hold, and "=" keep the styles of
      the table. A program cannot change them.
    - The alternatives refused: a style for each part of the table, and a style for each level
      alone.

    **Amended by the owner on 2026-12-07: a list of strings, and a block of lines in `.text`.** The
    owner said in a session: "Hmm, good but I have also seen Charm's logger printing multiple
    strings, in the mixing ingredients example". The owner then ruled through the question prompt:
    1. "A list, and a block in text". A slice or an array of strings is a value kind of entry 91.
       - JSON writes a list as an array of strings.
       - `.text` writes a list, or a string with line feeds, as lines under the record. Each line
         has a mark, so that no line can look like a record.
       - logfmt and JSON stay one line each. Invariant 22 changes for `.text` alone.
    2. "Brackets in one value". logfmt writes a list as one pair, as
       `ingredients=[flour,butter,"brown sugar"]`. Each item is in logfmt's value syntax, and the
       whole value goes out quoted when an item holds a space.
    3. "Now, as part 9 of step 47". Step 47 holds the formats and the text layout, so the list and
       the block go there, with a new picture in the README. Step 48, the ring, waits.

    This amendment changes these rules:
    - Point 4 above refused a value over several lines. `.text` now writes one for a list and for
      a string with a line feed. The other formats keep each record on one line.
    - **What stays different from Charm** kept a slice refused. A list of strings is now a value,
      and each other slice but a string stays refused, as a float and `Fatal` do.
    - Entry 91's **Field values** adds the list to its kinds.

    The alternatives refused:
    - A list value on one line in each format, with no block and no change to invariant 22.
    - A block in `.text` for a string with line feeds, and no list kind.
    - In logfmt, one pair for each item, as `ingredients=flour ingredients=butter`. Many readers
      keep the last pair of a name alone.
    - In logfmt, an index in each name, as `ingredients.0=flour`. The name grammar must then allow
      the dot and the index.
    - The list and the block after step 49, as a step of their own.

95. **bench-json timed the decoder with stdx built for x86-64-v3 and x86-64-v4, once.** Ruled by the
    owner on 2026-12-08, through the question prompt, after the x86-64 job of v0.9.0 drew an Intel
    Xeon 6975P-C (run [48154273469](https://github.com/c4milo/stdx/actions/runs/48154273469)). It
    amends entry 75 for one table, as entry 34 did for DEFLATE, and the stop of 2026-10-11 on the
    module's speed work for this measurement alone
    ([issue 17](https://github.com/c4milo/stdx/issues/17)).

    **Why.**
    - On the 6975P-C, stdx decoded CLDR's texts, qlog's records and the three message shapes at
      0.520 to 0.902 of simdjson's speed. The corpus files' text as strings ran at 1.018 to 2.690,
      and the hex rows at 2.501 to 3.602.
    - The token loop of claim J10 decodes those five texts nearly alone. The build compiles it once,
      for the architecture's baseline CPU: SSE2's 16 bytes, and no BMI1, BMI2 or AVX.
    - The AVX2 kernels of entries 30 and 80 take a string past its first 32 bytes, a string with
      an escape or a non-ASCII character, and a hex string. In "messages: 11 string members",
      each name and value is plain ASCII of 21 bytes or fewer, so no kernel runs.
    - simdjson picks its whole parser at run time, and on that CPU it takes its AVX-512 kernel.
      On an EPYC 9V45, simdjson without that kernel still decoded CLDR's texts 1.18 times as fast
      as stdx (issue 17), so AVX-512 is not the whole gap.
    - The new table shows what the instructions of a newer CPU give the token loop alone. If they
      close the rows, a variant object for the token loop is the next candidate. If they do not,
      the cause is elsewhere.

    **What it measures.**
    - On an x86-64 host with x86-64-v3's instructions, a program of its own times stdx's decoder
      with every claim on, many tokens a call, beside the baselines, over every workload. On a host
      with x86-64-v4's instructions too, a third program does the same.
    - Each program builds stdx and its module graph for Zig's model of that level, ReleaseSafe. The
      baselines stay as entry 75 builds them, and the `json` module still picks its kernels from
      the CPU's features, as entry 30 says.
    - The token loop's vectors stay at 16 bytes. A level changes the instructions that LLVM may
      use, and not the widths of the module.
    - Each program runs after the one before it, in the same job and on the same core. A row's
      ratio to simdjson in each program is the measure, since simdjson is the same build in all
      three.

    **What it leaves as it was.**
    - Entry 75: every other table builds stdx for the architecture's baseline CPU.
    - Entry 30's widths. No library code changes.

    The alternatives refused:
    - An AVX-512 level for entry 30's kernels first. The rows that lose run none of those kernels.
    - Entry 30's dropped J6, at 64 bytes, first. It is larger work, and this table first shows
      what the instructions alone give.
    - A profile of the token loop on short strings first. On the N2 it runs 96.3 instructions a
      token on "messages: 11 string members" against simdjson's 133.1, at 2.30 instructions a
      cycle against 3.64. The owner picked the measurement first.

    **What the table showed, 2026-12-09.** Four runs at b8037e9:
    [48208838125](https://github.com/c4milo/stdx/actions/runs/48208838125),
    [48208849599](https://github.com/c4milo/stdx/actions/runs/48208849599),
    [48208860962](https://github.com/c4milo/stdx/actions/runs/48208860962) and
    [48208871289](https://github.com/c4milo/stdx/actions/runs/48208871289). Three x86-64 jobs drew
    a Xeon 6975P-C. One drew an EPYC 9V74 whose VM showed no AVX-512, so it ran no x86-64-v4
    program. Each figure is stdx's speed with the level's build over its speed with the baseline
    build, the range of the three Xeon jobs.

    | Row | x86-64-v3 | x86-64-v4 |
    |---|---|---|
    | CLDR supplemental, 34 texts | 1.056 to 1.064 | 0.965 to 0.972 |
    | qlog records, JSON text sequence | 1.046 to 1.065 | 1.002 to 1.008 |
    | messages: 11 string members | 1.003 to 1.011 | 0.929 to 0.933 |
    | messages: 50 nested objects | 1.076 to 1.090 | 0.991 to 1.008 |
    | messages: a tree of 341 objects | 1.122 to 1.133 | 1.099 to 1.112 |
    | The corpus files' text as strings, median | 1.009 to 1.018 | 0.905 to 0.918 |
    | Hex strings, median | 0.985 to 0.993 | 0.879 to 0.882 |

    - The instructions of a newer CPU do not close the rows. "messages: 11 string members" gains
      0.3% to 1.1% with x86-64-v3 and loses 7% with x86-64-v4. stdx / simdjson on it reads 0.519
      to 0.538 with the baseline build, 0.532 to 0.540 with x86-64-v3, and 0.504 to 0.508 with
      x86-64-v4.
    - x86-64-v3 gives the other four texts of short tokens 5% to 13%, and none passes simdjson.
      CLDR's texts come nearest, at 0.97.
    - x86-64-v4 runs slower than x86-64-v3 on every row, and the string and hex rows 8% to 12%
      slower than the baseline build. No measurement names the cause.
    - On the EPYC 9V74, x86-64-v3 ran the five texts of short tokens at 0.979 to 1.224 of the
      baseline build.
    - In run 48208849599, simdjson and yyjson ran up to 57% slower on the texts of short tokens in
      the x86-64-v3 program than in the other two programs, and stdx did not. The ratios to the
      baselines of that one table are left out above. stdx's own speeds there agree with the other
      jobs.

    **Amended by the owner on 2026-12-09: bench-json drops the two programs.** The owner first
    ruled, through the question prompt, that the programs stay. This entry did not cite design §8
    step 18's run [36556972630](https://github.com/c4milo/stdx/actions/runs/36556972630) of
    2026-09-29. That run paired an x86-64-v3 build with the baseline build on an EPYC 7763, and
    ended "bench-json gains no v3 program". Then the owner ruled, through the question prompt, that
    bench-json drops both programs and this entry keeps the results.
    - Two runs on two CPU models now show that the build is not the gap to simdjson.
    - The programs added about 6 minutes to each x86-64 json job: 27 minutes in run 48154273469,
      and 31 to 33 in the four runs above.
    - Commit b8037e9 holds the programs, for a later measurement that needs them.

    The next step is a profile of the token loop on short strings: on the N2 it runs 2.30
    instructions a cycle on "messages: 11 string members", against simdjson's 3.64.

96. **CRC-32C in `hash`, by the CRC instructions of aarch64 and of SSE4.2.** Ruled by the owner on
    2026-12-16, who asked for it and chose two points through the question prompt. It argues
    CRC-32C into version one, which entry 13 left out. It amends entry 21 with a level of x86-64
    with SSE4.2, and entry 40 with the field `sse4_2`.

    **Why.**
    - CRC-32C is the check of an iSCSI digest (RFC 7143 §13.1), of an SCTP packet (RFC 9260 §6.8)
      and of a record of Postgres's write-ahead log.
    - A dependent checks each record of that log with std's `std.hash.crc.Crc32Iscsi`. In a
      profile of a read-only load, one thread spent about 90% of its time there.
    - On the M1 Pro, std's CRC ran at 350 to 372 MB/s over 64 MiB, and one chain of CRC32CX at
      7,248 to 8,050 MB/s.

    **What it is.**
    - `hash.crc32c(path, crc, bytes)` gives the CRC-32C after the bytes, from the CRC-32C of the
      bytes before them, as `crc32` does. `hash.Crc32c` is the state of a CRC-32C fed in pieces,
      in the shape of std's `Crc32Iscsi`: `init(path)`, `update(bytes)` and `final()`.
    - `Crc32cPath` has three paths:
      - `table`: slice-by-8 tables, on every target;
      - `armv8`: CRC32CX and CRC32CB, from the aarch64 object with CRC32 and PMULL;
      - `sse4_2`: CRC32 on 8 bytes and on 1 byte, from the object of SSE4.2's level.
    - `fastest` takes `sse4_2`, then `armv8`, then `table`, from the features that the caller
      passes (entry 21).
    - The two paths of instructions run three chains at once. An input takes blocks of three
      regions of 1 KiB, then blocks of three regions of 64 bytes, then one chain for the rest.
    - The registers of a block's chains combine by a multiplication by x^(8n) mod P, from
      comptime tables, as step 4's CRC-32 path combines its chains.
    - An input shorter than one block of 64-byte regions goes to one chain before the blocks
      load the addresses of their tables.
    - `crc32_table.zig` builds the slice-by-8 tables of each polynomial, CRC-32's and CRC-32C's,
      with one function.
    - RFC 9260 and RFC 7143 join `docs/rfcs/`. RFC 9260 Appendix A's sample code joins
      `tools/oracle/rfc_samples.c`. differential-checksum holds every path to it from 0, and to
      std's CRC from a seeded start.

    **What the owner chose, 2026-12-16, through the question prompt.**
    - The path at run time, as entry 21 rules. The request first asked for a choice at comptime
      from the target's features.
    - RFC 9260 and RFC 7143 as the specification. stdx then held no RFC that defines CRC-32C.

    The alternatives refused:
    - A choice at comptime from the target's features alone. Entry 21 refused it: a generic
      x86-64 binary would get the table path.
    - One chain. On the M1 Pro, three chains ran 1.9 to 2.8 times as fast from 1 KiB (design §8
      step 62).
    - Regions of 2 KiB or 8 KiB in the long blocks, and of 128 or 256 bytes in the short blocks.
      Each ran slower on the M1 Pro.
    - SSE4.2 added to the level of PCLMULQDQ. A CPU with SSE4.2 and no PCLMULQDQ would get the
      table path.

    **What it leaves out.** Folding by carry-less multiplication beside the chains, as CRC-32's
    `pmull` path does. On the M1 Pro, from 16 KiB, that path ran CRC-32 at 41 to 44 GB/s, and the
    `armv8` path ran CRC-32C at 20 to 22 GB/s. v0.12.0's runners gave the same room: CRC-32's
    folding ran 2.1 to 2.2 times as fast as `sse4_2` on the EPYC 9V74, and 1.5 to 1.7 times as
    fast as `armv8` on the Neoverse-N2 (design §8 step 62). It is open work.

97. **The `utf8` module's checks, proved against `Validator` by sapo under CBMC.** Ruled by the
    owner on 2026-12-17, who asked for a model checker for Zig, as Kani is for Rust, with proofs
    of one stdx module as its acceptance. The owner chose through the question prompt to publish
    sapo and to add it here as a lazy package, as pepegrillo is (entry 7).

    **Why.** Entry 28 proves `Validator` against RFC 3629 §4 in Lean, and the vector files tie the
    Lean machine to the Zig one. No proof ties `is_valid`'s faster paths to `Validator`: the fuzz
    test and the unit tests take samples. A model checker takes each input up to a bound.

    **What it is.**
    - `tools/proofs/utf8_proofs.zig` holds six proofs. sapo compiles them to C with Zig's C
      backend, and CBMC checks each one for every value of its inputs.
    - `encode` then `decode` gives each code point back, and `decode` then `encode` gives each
      character back. So UTF-8 has one form for each code point that it can hold.
    - `is_valid` with no CPU features judges each slice as `Validator` does: each slice of any
      length up to 12 bytes, and each slice of 16 bytes, through `valid_short`; each slice of 32
      and of 35 bytes, through `valid` at 16 lanes and its tail.
    - Each safety check that a proof reaches is a property too: an index out of bounds, an
      overflow, and each assertion of the module.
    - `zig build verify` runs them. On the M1 Pro, the six took 1 min 55 s.
    - Each of six mutations of the module failed a proof: a rule of the block check, the reach of
      a first byte, the surrogate rule of `valid_short` and of `Validator`, the mask of `encode`,
      and the tail's step back over a cut character.

    **What it leaves out.**
    - Longer slices. The solver's time grows about eight times for each 8 bytes. `valid_short` at
      31 bytes, and `valid` at 64 bytes, a whole group, gave no result in 10 minutes.
    - The 32 and 64 lanes of the x86-64 variant objects, and the lookup on aarch64. Their VPSHUFB
      and TBL are inline assembly, which sapo does not model.
    - CI. `tools/ci.sh` runs the step where cbmc is on the path, and no runner installs CBMC yet.

    The alternatives refused:
    - The proofs in `src/unicode/utf8/`, where they could reach `valid_by`. A file in `src/` that
      imports sapo breaks the module graph, and the paths `valid_by` adds are the assembly above.
    - A Lean model of the vector code. It costs a transcription of each lane operation, and the
      transcription is not the code that runs.
    - Every input up to N bytes as a test. There are 2^(8N) of them.

    **Amended on 2026-12-17: the proofs move into `utf8`, and the proof at 32 lanes is dropped.**
    The owner chose both through the question prompt. sapo's decision 18 lets a file hold proofs
    of its private functions in `pub const proofs`.
    - `src/unicode/utf8/utf8_proofs.zig` holds the six proofs, and `utf8.zig` names it as
      `pub const proofs`. The proofs call `valid_short` and `valid`, the two paths that `is_valid`
      takes with no CPU features. The tests of `valid_level.zig` pin which path it takes.
    - The first refusal above was wrong. The module-graph lint reads `build/modules.zig`, not the
      imports of each file. The move adds no edge to the graph, and invariant 14 holds.
    - `build/proofs.zig` roots a module of its own at `utf8.zig`, and gives `platform` and `sapo`
      to it alone. The library's `utf8` gets no package.
    - Zig analyzes a declaration of the file only where code uses it. Code in another build that
      uses a proof fails to compile, since that build has no module `sapo`.
    - A seventh proof held `valid_by` at 32 lanes, by the compares, to `Validator` at 35 bytes. On
      the M1 Pro it gave no result in 18 minutes, and CBMC held more than 2.8 GB. The owner ruled
      to drop it.
    - sapo now stops a run of CBMC that holds more than 4096 MiB. The runs of all its drivers at
      once hold at most half of the machine's memory (sapo's decisions 19 and 20).
    - On the M1 Pro, under a load average of about 7, `zig build verify` took about 1 minute. The
      longest proof took 38 s, and the largest peak was 1,188 MiB, for `valid_short` at 16 bytes.

    **Amended on 2026-12-21: two proofs more, at 48 and 64 bytes.** The owner chose them through
    the question prompt, with decision 39's amendment of the same day.
    - `valid` now ends with one block over its last 16 bytes, in place of `Validator` over the
      bytes after the last block. On the M1 Pro, the two proofs of `valid` took 3.4 s and 3.9 s, from
      27 s and 37 s on the same day, and held at most 157 MiB, from 395 MiB.
    - The eight proofs took 54 s under a load average of about 4.5. The six took 65 s before.
    - `proof_valid_three_blocks` holds `valid` at 48 bytes, and `proof_valid_one_group` at 64 bytes,
      one whole group. Before the amendment, 64 bytes gave no result in 10 minutes.
    - The tail's step back over a cut character has no code now. In its place: the last block with
      no `incomplete_octets` failed both proofs of `valid` at 32 and 35 bytes, and the two new ones.

    **Amended on 2026-12-25: the module `codec` holds proofs too.** The owner asked whether stdx can be
    proved, and chose to start with `codec`, whose types read a peer's bytes for each decoder.
    - `src/codec/codec_proofs.zig` holds 22 proofs, and `codec.zig` names it as `pub const proofs`, as
      `utf8.zig` does. `build/proofs.zig` roots a module of its own at `codec.zig`.
    - Each proof starts from any state that the type can hold, makes one call, and leaves such a state.
      So the proofs cover each run of calls, of any length, over slices inside the bounds below.
    - `Reader` and `Writer`: each call reads or writes the next bytes, moves by their count, and changes
      no other byte. A refused call changes nothing. An integer reads back in both byte orders.
    - `BitReader`, `BitWriter` and `BackwardBitReader`: each bit is the one that a stream read bit by bit
      gives, no bit is lost, and none comes twice. `store` writes what `drain` writes.
    - `Window`: `back` and `copy_back` give the bytes that `push` and `append` wrote, across the end of the
      ring, and no byte from before `init` (invariant 10).
    - `Field` holds its bytes in order. `overlap` finds each shared byte. Invariant 7 implies invariant 8.
    - Each of 29 mutations of the module failed a proof. Two of them passed the first form of the
      proofs: one read began at the start of a call alone, and one refusal of `make_space` was taken
      when the bits fitted. The proofs now begin in the middle of a call, and ask for the refusal's cause.
    - On an x86-64 Linux machine with 4 CPUs, the 22 proofs took 84 s together. The longest one,
      `proof_read_bits`, took 30 s, and the largest peak was 293 MiB.
    - The proofs found no fault in `codec`.
    - CI. The owner ruled on 2026-12-25 that `tools/ci.sh` runs the step on every push, on both runners.
      sapo's build fetches CBMC for each one, so no runner installs it.

    **What it leaves out.**
    - Longer slices. A proof of the byte reader and writer takes up to 40 bytes, one of the bit reader
      12, and one of the backward reader 24. The ring has 16 bytes. The code is one text for each
      capacity, and a ring of 32 KiB gave no result inside 4096 MiB.
    - `prefix_code` and `match_finder`, which only the encoders use, and `IoReader` and `IoWriter`.
    - The decoders themselves. Their tables and loops are too large for this method.

    **Amended on 2026-12-25: `uuid`, `zlib` and `gzip` hold proofs too.** The owner chose them as the
    step after `codec`.
    - `src/uuid/uuid_proofs.zig` holds 5 proofs, for each UUID, time and random byte. `write_text` puts
      each digit at its place. `parse` takes the texts of RFC 9562 §4 and no other, and names the cause of
      the first wrong place. `version_7` holds the time, the fraction and 62 of the random bits.
    - `src/compress/gzip/gzip_proofs.zig` holds 7 proofs, one for each part of a member, and
      `src/compress/zlib/zlib_proofs.zig` holds 3. Each makes one call for one part, from any place in
      it and in the call's input. A call that waits for input keeps the bytes of the part and each number
      that the next call reads. So the proofs hold for each split of a stream into calls. Each part is
      taken or refused as RFC 1952 and RFC 1950 say, the bytes after it stay, and the checksums cover
      each byte once.
    - The proofs name the RFCs' numbers again, and do not read `constants.zig`. So a wrong constant
      there fails a proof.
    - The state holds the decoder of `deflate`, whose window and tables CBMC copies at each write. A
      proof of one header gave no result in 100 s. So `build/proofs.zig` gives the two modules
      `src/compress/deflate/deflate_stand_in.zig` in place of `deflate`, and stubs take the place of
      the checksums. A call of the whole `decode` was too slow with the stand-in too. So the proofs call
      the private function of each part, with `sapo.private`.
    - `Field.fill` copies a piece of free length. Under `.copy_len_max` sapo copies it byte by byte. The
      proof of gzip's fixed header went from 58 s and 903 MiB to 15 s and 193 MiB.
    - A review of the first form found faults that no proof caught: a call that lost the bytes of a part
      before the next call, an input read from its start again, a wrong output for the DEFLATE decoder,
      and a wrong constant. The proofs now check each one. Each of 78 mutations failed a proof: 20 of
      `uuid`, 39 of `gzip` and 19 of `zlib`. Z3 gave no result for a unit wrong by one nanosecond, so
      `proof_unit` holds the unit apart.
    - On an x86-64 Linux machine with 4 CPUs, the 45 proofs of the step took about 255 s. Of the 15 new ones,
      the longest, `proof_parse`, took 34 s and held 467 MiB. `build/proofs.zig` gives each proof
      1024 MiB, so that four run at once.
    - `proof_version_7` needs Z3: CaDiCaL, Kissat and MiniSat gave no result in 80 s. A host with a cbmc
      of its own needs z3 on the path too.
    - The proofs found no fault.

    **What it leaves out.**
    - That a later UUID is greater, as `version_7` promises for 245 ns. It follows from the proof of the
      fraction by arithmetic: 245 ns are more than one part of 244.14 ns. CBMC gave no result in 100 s.
    - The checksums and the DEFLATE decoder, which the stand-in and the stubs replace, and the loop
      over the parts, `run`.
    - The encoders.

    **Amended on 2026-12-26: the readers of numbers and strings of `json` hold proofs too.** The owner
    chose them because they read text from outside.
    - `number_proofs.zig` holds 6 proofs. RFC 8259 §6 is there a second time, one rule after another. The
      machine of `number.zig` takes the same texts, up to 10 bytes. The count of digits a word at a
      time is right for each text that it can read. The decoder reads a number in pieces, from any
      place in it and into any room.
    - `string_proofs.zig` holds 3 proofs of the decoder's checked path, with its vectors off. One proof
      takes a byte, from any place in a character or an escape. The decoder then stands one byte
      further, or it wrote the character that the escape names, or it names the rule that the byte
      breaks. So it holds for each string and for each split of it into calls. Another proof shows
      that a full output loses nothing.
    - `escape_proofs.zig` holds 4 proofs of claim J12, which reads one `\u` escape or two in one word. It
      takes them exactly when each names a character, and writes nothing past the room.
    - `scan_proofs.zig` holds 7 proofs of the scans: the runs of plain bytes at 16 and 32 lanes, the
      runs of whole UTF-8 characters, whitespace, and the copy of a token by moves that overlap.
    - `string_rules.zig` holds RFC 8259 §7 and RFC 3629 §4 a second time. It holds no state and reads no
      constant of the module.
    - Each of 55 mutations of these files failed a proof.
    - On an x86-64 Linux machine with 4 CPUs, the 70 proofs of the step took 539 s, with no result in
      the cache. Of the 20 new ones, the longest, `proof_plain_len_wide_vector`, took 37 s and held
      789 MiB.
    - The proofs found no fault.

    **What it leaves out.**
    - The loops that join these steps: the walk over a string's blocks, claim J14's blocks of
      escapes, and the token loops. A proof of one call on 7 free bytes needed more than 1024 MiB.
    - The variant objects of AVX2, and the paths of aarch64: sapo reads the C for x86-64.
    - The encoder, and the order of the tokens in a text.

    **Amended on 2026-12-27: the pin moves to sapo 0.2.2.** The owner asked for it.
    - With sapo 0.2.1 on Linux, CBMC can drop a write through a pointer that the code makes from an integer,
      and then report a false property as PROVED. The Linux bundles of 0.2.2 correct this. The bundle for
      macOS and a cbmc from the path do not. Each proof ran again on Linux and passes.
    - A host with a cbmc of its own and no z3 takes Z3 from sapo's bundle.
    - `sapo.private` sets its own branch quota. So the proofs of `json` set none.

98. **Two options of the `json` encoder: an indented text, and no member for a null optional.**
    Ruled by the owner on 2026-12-20. The owner asked for an option that writes an indented
    text, and then for one that leaves out a member that is null. The owner chose three points
    through the question prompt. It amends entry 27, whose encoder wrote no insignificant
    whitespace, and entry 61, whose `init` took a framing alone.

    **Why.**
    - A program stores a JSON text that a person reads, or that a later run compares byte for
      byte. Such a text wants one member on each line.
    - A dependent writes such texts with `std.json.fmt(value, .{ .whitespace = .indent_2 })` and
      keeps their bytes. It can write them with stdx only if stdx writes the same bytes.
    - The token encoder writes each value separator itself (entry 27). So no caller can put a
      line feed between a separator and the next token. The encoder must write it.

    **What it is.**
    - `json.Whitespace` has two tags. `.minified` writes no whitespace. `.indent_2` writes the
      bytes that Zig 0.16.0's `std.json` writes for `.whitespace = .indent_2`:
      - a line feed after the beginning of an object or an array that holds something;
      - each member and each element on a line of its own, after two spaces for each object or
        array open there;
      - one space after each name separator;
      - the end of an object or an array on a line of its own, at the level of its beginning;
      - `{}` and `[]` for an object and an array with nothing in them;
      - no line feed after the text. A sequence's text keeps the line feed of RFC 7464 §2.2.
    - RFC 8259 §2 allows this whitespace around each structural character, so each indented text
      is a JSON text. RFC 7464 §2.2 takes any JSON text.
    - `Encoder.init(framing, escapes, whitespace, features)` takes the option.
    - `json.NullMembers` has two tags. `.written` writes `null` for a member whose field is an
      optional with no value. `.omitted` writes no such member, as `std.json` does with
      `emit_null_optional_fields = false`.
    - `.omitted` leaves out a member alone. These stay `null`: an element of an array, the
      value at the top of a text, and the optional inside a member's optional. An object whose
      members are all left out is `{}`.
    - `decode_value` reads a member that is not there as null (entry 61). So a text written with
      `.omitted` decodes to the value it came from.
    - `json.ValueEncoderOptions` holds `framing`, `whitespace` and `null_members`, and gives no
      field a default (pepegrillo's `api.md` §3.6). `ValueEncoder(T).init(options, features)`
      and `encode_value(T, value, output, options, features)` take it.
    - With `.minified` and `.written`, each encoder writes the bytes it wrote before this entry.

    **How the encoder writes it.**
    - A token that starts a line holds its line feed in `pending` and counts its spaces in
      `indent_len`. A part of the token, `indent`, writes them before the token's opening.
    - The layout reads the encoder's position before the grammar moves past the token. It keeps
      no state but the count.
    - A line holds up to `indent_len_max` spaces, 2,048 at `depth_max`, more than `pending`
      holds. The encoder copies them from `indent_piece_len` constant spaces, 64 a copy. A call
      that runs out of room stops, and the next call goes on from the count (invariant 5).
    - The fast paths of claims J9, J11 and J15 write no whitespace. One byte, `plain`, is true
      when the escapes are `.required` and the whitespace is `.minified`. Each of the three
      gates reads it where it read `escapes` before, so a text with no whitespace pays the
      same compare.
    - An indented text takes the checked path for each token. No run measured its speed.
    - The value layer moves its cursor past each member in a row whose optional is null, after
      the token before it. The token encoder never sees the member, so it writes no separator
      for it.

    **What the owner chose, 2026-12-20, through the question prompt.**
    - An options struct for the value layer.
    - Two spaces a level, and no other width.
    - No whitespace option in `TextWriter`.

    **The check against `std.json`.**
    - `zig build test-differential-json` compares the two encoders byte for byte, and `zig build
      test` runs it. It needs no `-Doracles`: `std.json` is part of Zig's standard library.
    - The check is `tools/differential/json_value.zig`. `std.json` writes to a `std.Io.Writer`,
      and no test under `src/` may make one (entry 56).
    - For each of the four pairs of options, it compares:
      - a value of every shape;
      - values at the top of a text;
      - 400 values that a seed draws;
      - a value of 40 arrays inside each other;
      - a text of more than 8 pieces of 4 KiB.
    - stdx writes each text whole, in pieces of 4 KiB, and under four seeded splits.
    - The tests under `src/` hold each text as a literal. The seeded and the fuzzed round trips
      compare each indented text with `indent_by_rule`, an indenter that reads bytes and shares
      no code with the encoder.

    **Where the two differ, as before this entry.**
    - `[N]u8` and `[:0]const u8`: stdx writes an array of numbers, and `std.json` a string.
    - A tuple: stdx writes an object with the names `"0"`, `"1"` and so on, and `std.json` an
      array.
    - A string that is not UTF-8: stdx returns `error.InvalidUtf8`, and `std.json` writes an
      array of numbers.
    - A type with a `jsonStringify` function: `std.json` calls it, and stdx does not.
    - A float, a union and `void`: stdx refuses the type when it compiles (entry 61).

    The alternatives refused:
    - The whitespace written by the value layer. The token encoder writes the separator with
      the next token, so the layer has no place to put a line feed after it.
    - A function that indents a finished text. It reads each byte a second time, and a text
      that arrives in pieces needs a state of its own for it.
    - Two more arguments of `init` for the value layer. A call would read `init(.text,
      .indent_2, .omitted, features)`, and a later option would change each caller again.
    - Defaults in `ValueEncoderOptions`. A caller that names no field could not tell which
      bytes its text holds. A new default would change stored texts with no compile error.
    - A count of spaces, or a tab, chosen by the caller. Each needs tests of its own against
      `std.json`, and no caller asked for one.
    - Whitespace in `TextWriter`. Its fast step writes whole tokens with no whitespace (entry
      69), and its callers write response bodies and log records.
    - A bool for each option. pepegrillo's `api.md` §4.6 asks for an enum where a call site
      would read `true`.
    - Every null left out, elements included. An array would then change its length, and
      `std.json` keeps them.

    **Amended on 2026-12-29: an option that escapes every character outside ASCII.** The owner asked
    for the gaps between the module and `std.json` to be closed in stdx. The choices below are the
    writer's, for the owner's review.
    - **Why.** Some readers of JSON do not take all of UTF-8. A policy document of AWS IAM takes no
      character past U+00FF. RFC 8259 §7 lets a text write any character as an escape, so a text in
      ASCII alone can still hold every string.
    - `Escapes.non_ascii` escapes what `.controls_and_separators` escapes, and every other character
      outside ASCII. DEL and each character outside ASCII go out as `\u` and four lowercase digits,
      and a character past U+FFFF as a surrogate pair. These are the bytes that Zig 0.16.0's
      `std.json` writes for `.escape_unicode = true`, which escapes DEL too.
    - `ValueEncoderOptions` gains `escapes`, with no default, as its other fields. Each caller adds
      `.escapes = .required` to keep its bytes. This is a MINOR change before 1.0 (entry 65).
    - The option takes the checked path of entry 94's escapes. No run measured its speed.
    - Both options that escape DEL now scan a run 256 bytes at a time, and so does the JSON of
      `log`. The scan does not stop at a DEL. Before this change it read the whole rest of the run
      again after each DEL, so a string of many DELs took quadratic time.
    - `TextWriter` keeps `.required`, as no caller asked for the option there.

    The alternatives refused:
    - A default of `.required`. It would save each caller an edit, but the rule above holds: the
      call site shows each choice that sets the bytes of a text.
    - An option that escapes only past U+00FF, as IAM needs. It serves one service, and the text
      that `.non_ascii` writes is valid there too.

99. **A module `uuid`: a UUID of version 7, and the text of any UUID.** Ruled by the owner on
    2026-12-23, who asked for version 7 in place of version 4 for each globally unique
    identifier, and for the code to be in stdx. The choices below are the writer's, for the
    owner's review.

    **Why.** Zig 0.16's `std` has no UUID. A UUID of version 7 begins with the time, so new rows
    of a database lie beside each other in an index. Those of version 4 lie at random places.

    **What it is.**
    - `src/uuid/` is a module that imports nothing. `stdx.uuid.Uuid` holds the 16 bytes, most
      significant first, so `std.mem.order` over the bytes sorts UUIDs by their time.
    - `Uuid.version_7` takes the Unix time in nanoseconds and 8 random bytes. stdx has no clock
      and no random source (non-negotiable 4), so the caller reads both.
    - `rand_a` holds the fraction of the millisecond in 4096 parts, as RFC 9562 §6.2 method 3
      allows. The UUIDs of one thread then sort by their time with no state, where the clock
      moves 245 ns between them.
    - `Uuid.parse` takes digits of either case, and `write_text` writes lowercase. Each cause of
      a refusal has its own error.
    - The text has a fixed length of 36 bytes, so `parse` does not use the checked reader of
      `codec`. Its loop reads each byte of the slice once and takes no index from the input.

    The alternatives refused:
    - A generator with a counter, RFC 9562 §6.2 methods 1 and 2. It orders the UUIDs of one
      millisecond exactly, but it needs state, which each thread must own.
    - The 12 bits of `rand_a` as random bits. The UUIDs of one millisecond then have no order.
    - A generator of version 4 beside it. The owner ruled version 7 for new identifiers. `parse`
      reads the versions that other programs make.
    - A number of 128 bits in place of the struct `Uuid`. Its byte order would be the caller's to
      know at each write.
    - The module under `stdx.encoding`. A UUID is an identifier, and its text is one part of it.

    **Amended on 2026-12-28,** on the owner's word that these additions belong in stdx. `Uuid.from_int`
    and `Uuid.to_int` give the UUID of a `u128` and back, for a program whose own formats hold the number.
    The struct stays the type that the module gives. `Uuid.parse_lowercase` refuses an uppercase digit, for
    a program that compares texts. `parse` still takes both cases.

100. **A module `trace`: OpenTelemetry spans that cost the thread that makes them a copy.** The owner
    asked on 2026-12-23 for an efficient library in stdx that each of their libraries and programs
    can use to record OpenTelemetry traces. The choices below are the writer's, for the owner's
    review.

    **Why.** A span shows where the time of a request goes, in one program or across several. A
    server ends many spans for each request, on the thread that answers it. So the cost that counts
    is that of the start and the end on that thread. The encoding, the memory and the network can
    belong to another thread, at a time that the program chooses.

    **What it is.**
    - A `Tracer` for each thread that makes spans. It gives the IDs, samples new traces, and holds a
      ring in the caller's storage, with one producer and one consumer.
    - `Span(config)` is a type for each operation, with its scope, name and kind at comptime. `start`
      takes a tracer, the context of a parent or null, and a time. `end` takes a time, a status and
      the attributes, and copies them into the ring as raw values.
    - The program keeps the span where it keeps the state of the operation. A span is plain data, so
      a request that waits can hold it, and spans can overlap in any order.
    - A `Batch` takes the spans of any number of tracers, and encodes them as the body of one OTLP
      request in protobuf. The program sends it with its own HTTP client. When a request fails, the
      same bytes can go again.
    - `Context` holds the IDs and the flags. It reads and writes the header `traceparent` of W3C
      Trace Context.
    - The caller gives each time and 24 random bytes for each tracer (non-negotiable 4). The tracer
      adds `unix_offset` to each time, so a program can use a monotonic clock.

    **The IDs.** Each ID is a counter that starts at random bytes, passed through the finalizer of
    SplitMix64. The finalizer is a bijection, so one tracer repeats no span ID. The IDs are unique
    and spread evenly, and they are no secret: a reader of some IDs can compute the next ones.

    **Sampling.** The low 56 bits of the trace ID decide, against a threshold, as OpenTelemetry's
    "TraceState: Probability Sampling" says. A child follows its parent. The threshold does not go
    into `tracestate`, so a collector does not learn the rate from the span.

    **Whole traces that failed.** The owner asked on 2026-12-23 to store the entire trace when any of
    its spans failed, because storage costs money. OpenTelemetry's collector does it with its
    processor `tail_sampling`, and the README of `trace` shows how. stdx does not do it. A program
    sees its own spans alone, and a span can fail in another program after this one decided. An
    option that kept only the spans that failed was written and removed: such a trace lacks its
    other spans.

    **What an attribute can be.** A bool, an integer, a float, a string, an enum, an error, or an
    optional of one of these. Each other type is a compile error. The compiler encodes an attribute
    whose value it knows, and the span copies nothing for it. An integer above the greatest i64 goes
    out as a string of digits, because OTLP has no unsigned integer.

    **What happens at a limit.** A full ring drops the new span, and the program does not wait. A
    string past `value_len_max` is cut. A byte outside UTF-8 becomes `?`, because protobuf requires
    UTF-8 of a `string` and a collector may refuse the whole request. `dropped_spans` counts the
    spans that were lost.

    The alternatives refused:
    - The encoding of a span at its end, on the hot path. With 4 attributes, the drain takes
      3.9 times the time of the copy on the Neoverse N2, and 3.1 times on the Xeon 6975P-C, whose
      drain spread by 42% (design §8 step 65).
    - Attributes added in the middle of a span. The span would need room for a number of attributes
      that no one knows at its start. The program holds the values, and gives them at the end.
    - Span events. OpenTelemetry moves them to log records that carry the trace ID, which `log` can
      write.
    - Links and a stored `tracestate`. No user asked for links. The caller can copy the header
      `tracestate` from the request that it answers.
    - One ring for `log` and `trace`. `log`'s ring stores pointers to its formats, and its
      instruction counts are pinned. A shared ring would change both for no gain of speed.
    - Random bytes for each span. The caller would read a random source on the hot path.
    - A clock in the module, or a function that reads one. It would break non-negotiable 4.
    - A null tracer, or a comptime switch that turns the module off. A tracer with empty storage
      does the first, and its spans still carry a context to other programs. The second would make
      each library that takes a tracer generic.
    - OTLP in JSON. It is longer, slower to write, and each collector takes protobuf.
    - U+FFFD in place of a stray byte. It takes 3 bytes, so the drain could not write it in place.

    **Amended on 2026-12-23: a chart.** The owner asked whether its speed has charts. Each release
    draws `trace` on each runner with `tools/charts_trace.py`: a dot for each kind of span, and gray
    dots for a capture of `log`, the clock's two reads and the encoding on another thread.
    - A release runs 5 jobs on each runner. The chart draws the CPU model that the most jobs drew,
      with a tick for each job. Ten jobs drew five models, and a child span took 6.1 to 11.7 ns.
    - The clock is timed through libc and without it. Without libc on arm64, Zig 0.16's std makes a
      system call for each read, because the vDSO has no `DT_HASH`. That is no cost of a span.
    - The chart marks no change since the previous release. Decision 20 compares two runs by a ratio
      to other work of the same job, and these jobs run no other library.
    - The alternative refused: the clock's reads as that other work. They time the kernel and the
      machine, which change with no change of stdx.
    - The alternative refused: one job, with the spread of its cells as the noise. Of three jobs on
      an EPYC 9V74, one ran 30% slower, with no cell's spread above 4%.

101. **`platform.Clock`: the kernel's clock, with no system call.** The owner said yes to it on
    2026-12-23, after the review of the benchmark of `trace` found the cost. Each span needs two
    reads of the clock, and the programs of the owner run on arm64 with no libc.

    **The fault it works around.** Linux maps the vDSO, a small library, into each process, and its
    `clock_gettime` reads the clock from the CPU's counter. Zig 0.16's std looks a function up in the
    vDSO by the table `DT_HASH` alone. The makefile of Linux 7.0 asks for that table on x86-64 and
    not on arm64. There the vDSO has `DT_GNU_HASH`, so std finds nothing, and makes a system call
    for each read.

    **What it is.** `Clock.find()` finds the function once, by either table. `Clock.read(source)`
    gives the nanoseconds of `.monotonic` or `.realtime` as a u64, or null where there is no
    function. The program holds the value, so stdx keeps no state. The lookup checks each read of
    the image against its length, and an image that is not as expected gives no function.

    **No module of stdx reads it.** Non-negotiable 4 stands: a codec reads no clock, and the program
    passes the time in. The lint rule `cpu-probe` refuses `platform.Clock` outside `src/platform/`.

    The alternatives refused:
    - The function's address alone. Each program would then write the call, the structure of its
      result and the clocks' numbers again.
    - A system call inside `read` where there is no function. `platform` makes none (invariant 2),
      and std already has that path.
    - The CPU's counter, read with `mrs` or `rdtsc`. The program would need the kernel's factors to
      turn it into a time, and the kernel changes them while the program runs.
    - The check of the symbol's version, which std makes. The vDSO has one version of each function.
    - A wait for a release of Zig with the lookup. A program that needs it can drop `Clock` then.

102. **A module `template`: pages of HTML that the compiler turns into code.** The owner asked for it on
    2026-12-23, first as "if there is not templating system, let's add one to stdx", then with "hyper
    efficient, please". The choices below are the writer's, for the owner's review.

    **Why.** Zig 0.16's `std` has no templates. A program that writes a page then holds its HTML in
    string literals, where no editor helps and a missed escape is a hole.

    **What it is.**
    - `src/template/` is a module that imports nothing. `Page(source, files)` is a type, and its
      `write` takes a `std.Io.Writer` and a pointer to a struct.
    - The syntax is a part of Mustache. The parser runs at comptime. It puts each file in its place
      and joins the texts beside each other. Each name becomes the address of a field.
    - Every value is escaped. A type that must write HTML has the method `write_html`, so the choice
      is in Zig, where a review sees it, and not in a page.
    - The compiler follows the HTML of a page. It refuses a value where a reference does not hold it,
      such as a script, or an attribute with no quotes. It reads the page with the states of WHATWG
      HTML §13.2.5, so its end of a comment, a script and a tag is a browser's.
    - A value that starts an address, as in `href="{{link}}"`, has its scheme checked when the page is
      written. One that is not `https`, `http`, `mailto` or `tel` goes out as `about:invalid`. A type
      with `write_html` writes any other scheme.
    - The escape finds the five characters with three compares, because `&` and `'` differ in one bit,
      and so do `<` and `>`. It copies a block of 16 bytes in the pass that looks for them. A text of 4
      to 15 bytes takes two moves that overlap. A longer one takes four blocks for each branch.

    **What it does not use.** The output goes to `std.Io.Writer` and not to `codec.Writer`. A page has no
    state to resume: a buffer that fills goes out through the writer's `drain`, so memory stays
    bounded for a page of any length. No path depends on `CpuFeatures`: 16 bytes is a register of both
    baselines.

    The alternatives refused:
    - Templates that the program reads when it runs. They need a parser, a heap and a lookup for each
      name, and a mistake shows only when someone opens the page.
    - A syntax of stdx's own, or that of Go's `html/template`. Mustache has no expressions, so the logic
      stays in Zig, and editors know it.
    - `{{{name}}}`, Mustache's value with no escape. One brace more would be a hole.
    - An escape for each context, as Go's `html/template` has. It needs a parser of JavaScript and of
      CSS. A page can pass such a value in an attribute, `data-name="{{name}}"`.
    - A README that tells the caller to check each link. The first version did that, and the owner's
      review of 2026-12-23 found that one forgotten check is a script in the page.

    **How its speed is held (2026-12-23).** The owner asked for "perf charts comparing it against the
    most populate templating libraries in Zig, Rust and Go", and to "catch perf regressions".
    - `zig build bench-template -Doracles` writes three pages with each library from the same data. It
      times none until its page is the one that stdx writes, but for the spelling of a reference.
    - Rust: askama, MiniJinja and Handlebars, the three with the most downloads on crates.io. Go:
      html/template, which is in Go's library, templ and quicktemplate. Zig: zmpl, zt and ztl.
    - ztl and zmpl are at their last commits that Zig 0.16 builds. mustache-zig, with more stars than
      zt, does not build with it, and neither do superhtml, zts and zig-pek.
    - `tools/charts_template.py` draws each library's time over stdx's, and each release marks a page
      where stdx's speed over askama's moved 5% or more.
    - `zig build instructions` holds each page to 2% of its count on every push.

103. **A module `bytes`: two checks of bytes in memory.** Ruled by the owner on 2026-12-23, who asked
     for these two in stdx as a package `bytes`. The choices below are the writer's, for the owner's
     review.

     **What it is.** `stdx.bytes.zeroed` tells whether each byte of a slice is zero.
     `stdx.bytes.no_padding` tells whether each byte of a type in memory belongs to a field. A program
     that writes a struct as its bytes needs both: a byte of padding has no defined value, and a
     reserved byte that is not zero comes from a later version. Each is one call of Zig's `std`, and
     its name states the property that the program relies on.

     The module imports nothing, and has no limit, so it has no `constants.zig`.

     The alternatives refused:
     - The calls of `std` in each program. `hasUniqueRepresentation` names no padding, and a reader of
       it must know that it covers padding.
     - Both in `codec`. A codec writes each field on its own, and never a struct as its bytes.

104. **`json.find_member`: the value of one member, by its name.** The owner ruled on 2026-12-23 that this
     lookup belongs in the `json` module. The choices below are the writer's, for the owner's review.

     **Why.** A program often wants one or two values of a text that another service wrote, such as the
     `alg` of a token's header. `decode_value` needs a Zig type with a field for each member, since it
     refuses a member that the type does not have. Without this, each program writes the loop over
     `TextReader`, and a short loop also takes a member of an object inside the object.

     **What it is.** `find_member` gives a `Member`: a string, a number's text, or `.other`. It counts the
     object's own members alone, and of a repeated name the first (RFC 8259 §4 leaves that open).
     `find_first_element` gives the first element of a member that is an array. Both are built on
     `TextReader`, and take its storage and its errors. They end at the value that they find.

     The alternatives refused:
     - A check of the text to its end. It costs the length of the text at each lookup.
     - A path of names, such as `keys.0.kid`. It needs a syntax with escapes of its own.
     - A lookup of several names in one call. No program needs its speed yet.

105. **A module `toml`: a reader of configuration files.** The owner asked for it on 2026-12-24: "write a
     full toml parser, make sure it follows stdx standard, it needs to be the fastest parser available".
     The choices below are the writer's, for the owner's review.

     **Why.** The servers that use stdx read their settings from files that people write. JSON has no
     comments. Zig's `std` reads no TOML.

     **What it is.** `stdx.encoding.toml.Parser` takes all of TOML 1.1.0, its dates and times included.
     `docs/specs/toml/` holds that version. `parse` takes a whole document and gives a tree that the
     caller searches by name.
     - The caller gives all the memory, and `Storage(len)` holds each document of up to `len` bytes.
     - A node of 32 bytes stands for each value. The members of a table make a list, in the order of the
       document. A string with no escape stays in the document.
     - A table of up to 8 members has no other structure. The members of each larger table go into one
       hash table, which all of them share. So most documents fill no hash table.
     - The hash mixes in a seed that the caller passes, so an author who does not know it cannot choose
       names that collide. The seed changes no result.
     - Arrays and inline tables have no limit of depth. The parser is one loop, and each node names its
       parent, which leads back out.
     - A refusal has one error for each cause, and the line and the column of the breach.
     - A short path reads the numbers, dates and strings that most documents hold, 16 bytes at a time. Any
       other text takes a long path, and only the long path refuses. The tests hold both to one result.

     **Why it does not stream.** Non-negotiable 3 asks each codec to take its input in pieces. A reader of
     TOML cannot give a value before the end of the document: any later line may add to a table, or break
     the document by a second definition. So a program needs the whole tree before it can use one setting.
     The files are small, too. A parser that resumes would copy each string that a piece ends inside.
     `json.find_member` and `template` take whole texts too.

     **What the caller must know.** A document has less than 2 GiB, since a node names a place in 31 bits. An
     integer that an `i64` does not hold is an error, as TOML asks. A fraction of a second keeps 9 digits.
     Decision 21 has the caller pass the CPU's features, which here only the check of UTF-8 reads.
     The parser reads the document as a slice, in place of `codec`'s reader, whose work is to resume.
     Zig's checks of each index stay on.

     **How its speed is held.** `zig build bench-toml -Doracles` times nine documents beside the fastest
     parsers that the writer found in C, C++, Rust, Go and Zig. They are packages pinned by hash, which only
     `-Doracles` fetches. teptris is its source archive on PyPI, which `tools/corpus/fetch.sh` fetches. `zig build toml-suite -Doracles` runs toml-test, the official suite.

     The alternatives refused:
     - A binding to a parser in C. Every module here is Zig with no libc.
     - Values straight into a Zig struct, with no tree. It needs a type for each file, and a program that
       reports an unknown setting must see it. A caller can write that over the tree.
     - A tree with a hash table for each table. Most tables have few members, and it would take the time of
       a fill for each.
     - A limit of depth. A loop needs none.
     - A writer of TOML. No program needs it yet.

106. **A module `rate_limit`: how often each network may ask a server.** The owner asked on 2026-12-25 for a
     limit that servers share, and said yes to a move of one server's limiter into stdx. The choices
     below are the writer's, for the owner's review.

     **What it is.** A server does some work for strangers: it makes a record, or it checks a code that
     a person types. `stdx.rate_limit.PerNetwork` tells whether the network of a client may ask for more. Each
     network has a stock of permits that fills up at an even rate, and a request takes some of them.

     **What a network is.** One computer has a whole IPv6 network of 64 bits, so the limit counts that
     and not each address. A customer can have a site of 48 bits, which holds 65,536 networks (RFC 6177
     §2). So each site has a stock too, 8 times as large. An IPv4 address is a network of its own.

     **How it works.** The table keeps one time for each network: when its stock is full again. No work
     happens between two requests. The table has a fixed size, and 8 networks share a set. When a set has
     no place, it forgets the network with the fullest stock. So many networks cannot make the limiter
     refuse a new one, but they can make it forget one that asked little. A network and its site can share
     a set. Then neither takes the place of the other, or both would start again at each request.

     **What the caller must know.** The caller passes the time and a random seed (non-negotiable 4). The
     loopback network has a limit too, and the caller decides whether to ask for it. A limiter belongs to
     one thread, so a server with 8 threads lets a network have up to 8 stocks. The counts are gone after a
     restart.

     **What it does not do.** A connection costs a server work before the first request, for the keys of
     TLS. A firewall can drop it before that, and this module cannot. `connections.nft` holds rules for the
     firewall of Linux, and `tools/connections_check.sh` checks them with real connections. They also limit
     what an IPv6 site holds. Without that, four of its networks could hold 256 connections, which is all
     that a small server has.

     The alternatives refused:
     - A count for each window of time. A client can use two windows' counts around the change of the
       window.
     - A stock with its size and the time of its last use, the token bucket. It gives the same answers
       from two numbers in place of one.
     - A sketch of counts, such as count-min. It takes less memory, but it can refuse a network for what
       others asked.
     - A lock around one table for all threads. The threads would wait for each other on each request.
     - A wait time in place of false, for the field `Retry-After` of HTTP. No program sends it yet.
     - A key of any type in place of a network. No program needs it yet, and the site needs an address.

107. **JSON Lines: one text on each line.** The owner said yes on 2026-12-28 to a framing for it beside RFC
     7464's. The choices below are the writer's, for the owner's review.

     **What it is.** Many programs keep a log or a table as a file with one JSON value on each line. No RFC
     defines the format: https://jsonlines.org describes it. RFC 7464 solves the same problem with a record
     separator, which few tools read.

     **What the encoder writes.** `Framing.lines` writes the text and a line feed. A string holds no line
     feed of its own, because RFC 8259 §7 has the encoder escape it. An indented text has more than one
     line, so `Encoder.init` asserts that the whitespace is `.minified`.

     **What the decoder reads.** The first line feed ends the text, and the decoder takes it. The other
     whitespace around a value is JSON's own, so a line may end in a carriage return and a line feed.
     - A line feed before the value is whole is an error. It is `error.IncompleteText` between two tokens,
       in a string's content and in a literal name. A line feed that cuts a number, an escape or a UTF-8
       character gives the error of that part, such as `error.InvalidNumber`.
     - A blank line is `error.IncompleteText`, because each line holds a value.
     - A line with no line feed is `error.Truncated`, even where its value is whole. The bytes may be the
       first part of a file, and `12` may be the start of `123`. jsonlines.org only recommends the last
       line feed. A caller that knows it has the whole file reads such a last line as a `.text`.

     **`decode_line`.** It reads one line into a Zig value and says how many bytes the line took. The caller
     keeps its place in the file, and may stop at any line.

     **Why the decoder's token loop does not change.** The loop that takes many tokens a call reads a line
     feed as whitespace. With a branch on the framing inside it, the decoder ran up to 5% more
     instructions for the other two framings (design §8 step 78). So its callers give it only the input
     before the line feed, and the checked path takes the line feed.

     The alternatives refused:
     - No framing, with a caller that cuts its input at each line feed. Each caller then writes the search
       and the rules for a cut line.
     - A last line that needs no line feed. A cut number would read as a whole one.
     - Blank lines that the decoder skips. A caller could not tell a lost value from an empty line.
     - An iterator over the lines. A loop over `decode_line` is as short.

108. **`json.parse_document`: a whole text that a program searches by name.** The owner said yes on
     2026-12-28 to such a reader in this module. The choices below are the writer's, for the owner's review.

     **Why.** A program that reads the answer of another service looks at many values of it, at several
     depths, and at each item of a list. `find_member` gives one value of the outer object for each pass
     over the text. `decode_value` refuses a member that the Zig type does not have, so a service that adds
     a member breaks the program.

     **What it is.** `parse_document` reads the text once and gives a `Document`, as `toml.Parser` does
     (decision 105).
     - The caller gives the memory, and `DocumentStorage(len)` holds each text of up to `len` bytes. The
       parser never uses more memory than the caller gives, whatever the text holds.
     - The values lie in one list, in the order of the text. A node says where its value ends. So a step to
       the next member is one read, and no node names its parent.
     - `Object.get` gives the first member with a name, as `find_member` does (RFC 8259 §4 leaves that open).
     - `Object.find` takes a list of names. Decision 104 refused a path in one string, such as `keys.0.kid`,
       because it needs a syntax with escapes. A list of names needs none.
     - A number stays text, because RFC 8259 §6 sets no limit to its size.

     **Why it does not stream.** Non-negotiable 3 asks for input in pieces. A search needs the values to stay
     in memory, and so a parser that resumes would have to copy each string that a piece ends inside.
     `find_member`, `template` and `toml` take whole texts too.

     The alternatives refused:
     - A hash table for the members of a large object, as `toml` has. No program needs its speed yet, and it
       would take memory in each document.
     - `std.json.Value`. It needs an allocator, which non-negotiable 2 refuses.
     - An option of `decode_value` that passes over unknown members. It still needs a Zig type for each
       answer, and a list with a length that the type states.

109. **A module `xml`: a pull parser of XML 1.0 and 1.1.** The owner asked for it on 2026-12-28: "just
     implement the spec", "make it super fast", "vectorized if we can", with the standards of `json`. The owner
     also asked for XML 1.1. The other choices below are the writer's, for the owner's review.

     **Why.** Many web services still answer in XML, and Zig's `std` reads none.

     **What it is.** `stdx.encoding.xml.Parser` is a non-validating processor (XML §5.1) with Namespaces in XML.
     `docs/specs/xml/` holds the four specifications.
     - It gives a document as events, one for each call of `next`. A program that wants a tree can build one.
     - It takes a document in pieces of any size, or whole. The events are the same, except where a text is cut.
     - The caller gives all the memory. `Limits` says how long a tag may be, how deep the elements may be,
       and so on. A document that passes a limit gives an error that names it.
     - The document type gives the entities, the defaults of the attributes and their types. The parser
       reads the part of it inside the document alone.
     - A document of XML 1.1 names that version in its XML declaration. Its characters and its line ends differ,
       so the parser rewrites its bytes before it reads them. XML 1.0 needs no such change.

     **How it stays safe.** An untrusted document can name files and addresses, and can expand to
     gigabytes.
     - The parser never opens an external entity. In text, it gives an event with the entity's name and
       identifiers. In the value of an attribute, it refuses one, as XML §3.1 asks.
     - The entities and the defaults of a document may add 8 MiB to it, or what the caller chooses.
     - An option refuses each document type, for a format that has none.
     - The parser is a loop, and each element takes a place in the caller's memory.

     **How a token works.** A tag, a comment or a declaration is a token. The parser reads a token whole or
     not at all: when the text ends inside it, the parser waits for more and starts the token again. A
     state for each byte of the grammar would be a second reader beside the one for whole documents, and was not
     measured. A scan that goes on where it stopped says whether the token may be whole. So a long token in many
     pieces does not take the square of its length.

     **How its speed is held.** The parser looks for the end of a name, a value or a text 16 bytes at a time.
     `zig build bench-xml -Doracles` times seven documents beside parsers in C, C++ and Rust, and `zig build
     xml-suite -Doracles` runs the W3C's conformance suite. The parsers and the suite are packages pinned by
     hash, which only `-Doracles` fetches. The index in the W3C's own archive of the suite has errors. The npm
     package `xml-conformance-suite` holds the suite with a corrected index, so the build pins that.

     **What the caller must know.** The text of an element can come as several events. The parser reads UTF-8,
     and UTF-16 with a byte order mark. It refuses other encodings, as XML §4.3.3 allows.
     It refuses a namespace that names an entity it does not know, because a wrong namespace would give no
     error. The parser reads its text as a slice, in place of `codec`'s reader, since a token starts again.
     Zig's checks of each index stay on.

     The alternatives refused:
     - A binding to expat or to libxml2. Every module here is Zig with no libc.
     - A tree. It takes memory for the whole document, and a program that reads one list needs none.
     - The tree of pugixml's kind, which writes into the document and leaves out checks for its speed. It takes
       documents that are no XML.
     - A first pass that lists each `<`, as simdxml has. It needs the whole document and memory for the list.
     - Validation against the document type. No program needs it yet.
     - Tables for the encodings of single bytes, such as ISO-8859-1. No program needs one yet.

110. **`xml.ValueDecoder`: an element into a Zig struct.** The owner asked on 2026-12-29 to go on with the parser. This
     is the next part. The choices below are the writer's, for the owner's review.

     **Why.** A program that calls a web service wants the values of an answer. With events alone, it writes a loop with
     a state for each element, and joins each text by hand.

     **What it is.** `ValueDecoder(T)` follows the events of a `Parser` and fills a `T`, as `json.ValueDecoder` does
     (decision 61). It takes a whole document, or one element of a document that the program reads itself. It takes a
     document in pieces, and stops where the parser needs the next one.
     - XML has no types, so the Zig type says how to read each text. The forms are those of XML Schema.
     - XML has two usual forms of a list: elements that repeat, and an element around the items. `FieldOptions.item_name` says which.
     - `Fields(T)` has a `FieldOptions` for each field of `T`, so a wrong name in `xml_fields` does not compile.
     - A child element has the namespace of its parent unless its field names one. A document can then change its
       namespace with its version, as the answers of some services do.

     **What differs from `json`.** The decoder passes over an element or an attribute that the type does not name, where
     `json` refuses a member. Formats of XML grow by such additions. A list has no length in its type, because the
     caller gives the memory. A list that is missing gets its default value, or is empty, because a list that repeats an
     element cannot say that it is empty. An entity that the parser did not read gives an error, since the value could
     lack an item with no other sign of it.

     **What a type may be.** A field is a `[]const u8`, a `bool`, an integer, an enum, a struct, an optional of one of
     these, or a list `[]const T`. A type with one of these does not compile, and the error names the field:
     - a float, a union, an array, a tuple or a packed struct
     - an optional list, a list of optionals, a list of lists, or a list that is not `[]const`
     - a comptime field, a field with a smaller alignment than its type, or more than 128 fields
     - an attribute or a text that is a list or a struct
     - a text beside a child element, two fields for the text, or a name or a namespace for the text
     - an `item_name` for a field that is no list
     - two fields that one element or attribute could fill

     **How it uses memory.** The caller gives one slice. Its front keeps the strings and the finished lists. Its back is
     a stack. It holds the value itself, the open elements, and the items of each list that is not finished. The value has no pointer into
     the parser's memory, so each string is a copy. The decoder does not recurse, and a document cannot make it use more
     than the slice.

     **Why there is one decoder for all types.** A type becomes a table when the program compiles, and one function reads
     the tables of all types. A client of a large service has hundreds of types, and code for each would be large. The
     tables also let a type hold a list of itself. The cost is a comparison of names while the program runs. The search
     starts near the field that it found last, since most documents keep one order.

     Decision 111 refuses more types for the decoder too, such as an integer of more than 128 bits.

     The alternatives refused:
     - A tree with a search by name, as `json.parse_document` is. It takes memory for the parts that no one reads, and
       each program converts each text itself.
     - An error for each element that the type does not name, as an option. No program needs it yet.
     - Floats. `json` takes none either (decision 61). A field of text gives the program the digits.
     - `xsi:nil`, a list of values in one text, and a struct whose text stands beside child elements. No program needs
       them yet.
111. **`xml.Encoder`: a document from its tokens, and from a Zig struct.** This is the last part of what the owner asked
     for on 2026-12-29. The choices below are the writer's, for the owner's review.

     **Why.** Some web services take XML in a request. A program that joins strings must escape each text by hand. A
     text that is not escaped lets a user add elements to the document.

     **What it is.** There are three ways to write, and they share one writer of tokens:
     - `Encoder` takes one `Token` after another. It writes as much as the output holds, and can stop after each byte.
     - `DocumentWriter` is an `Encoder` with one buffer for the whole document, and a method for each token.
     - `ValueEncoder(T)` writes a `T` by the tables of decision 110, so `ValueDecoder(T)` reads it back. The
       document leaves out a null, an empty text of the kind `.text`, and an empty list without `item_name`. The field then
       gets its default value. So a null or an empty value does not come back when the field has another default.

     It writes XML 1.0, or XML 1.1 when the program asks, because the owner asked for XML 1.1. A document of
     XML 1.1 can also hold the control characters that XML 1.0 refuses, except U+0000. Few programs read such a document.

     **What it promises.** The parser reads each document back as the tokens that the program gave (invariant 27). So
     the encoder writes a reference for each character that a parser would change, such as a carriage return. It
     refuses a token that no document can hold, and checks the bytes of a token before it writes one of them. It checks
     the prefixes of a tag at the token after the tag, since a declaration can follow its use. The fuzz property gives
     random tokens to the encoder, and its output to the parser.

     **Two kinds of mistakes.** Bytes can come from a user, so wrong bytes give an error. The order of the tokens is
     the program's own, so a text outside the root element is an assertion (decision 17). An error is final: the
     document already lacks a part, and each later call gives the same error.

     **How it uses memory.** `Encoder` keeps the names of the open elements and the declarations of their namespaces in
     memory that the caller gives, `EncoderStorage`. It keeps the names of the attributes of the open tag at the other end
     of that memory, so the next tag has their space. `ValueEncoder` needs no names, since they are in the type. It
     keeps 64 open structs and lists in itself, and does not recurse.

     **What a type may not be.** Decision 110 refused only what the decoder cannot fill. The encoder also needs each
     name to be valid. So neither the decoder nor the encoder compiles for a type with one of these:
     - a name that is not a valid local name, such as one with a colon. So a program that decodes a document with prefixes
       needs a parser that applies namespaces
     - the namespace of `xmlns`, or that of `xml` for an element
     - an attribute with the name `xmlns` and no namespace, since the encoder writes the declarations itself
     - a namespace or the name of an enum's tag with a character that XML 1.0 does not allow
     - an enum's tag with white space at an end, which the decoder ignores
     - an integer of more than 128 bits

     The encoder alone refuses an optional as the root.

     **How it is fast.**
     - It checks a name, a text or a value of up to 16 ASCII bytes as one block. It writes such a text or value with one
       store when it needs no reference. A longer text goes in blocks of 16 bytes.
     - When the output has space for the most bytes that a token can take, the encoder writes each part at once. If not,
       it keeps the parts and writes what fits.
     - `zig build bench-xml -Doracles` times it beside the writers of quick-xml and libxml2.

     The alternatives refused:
     - An encoder that trusts the program, as many XML writers do. A wrong name then gives a document that no parser reads.
     - Prefixes that the encoder chooses for elements. A default namespace on the element says the same, and is
       shorter. An attribute has no default namespace, so it gets a prefix. The attributes of one element that share a
       namespace share the prefix and its declaration, since a parser limits the declarations in scope.
     - `<![CDATA[`, spaces that indent, and declarations in the document type. No program needs them yet.
     - One type that both reads and writes. A program that only reads would pay for the memory of the writer.
