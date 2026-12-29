# stdx rules

stdx extends Zig's standard library, written from the RFCs, and groups its modules as `std` groups
its own (decision 6 as amended): `stdx.compress`, `stdx.hash`, `stdx.unicode`, `stdx.encoding`,
`stdx.regex`, `stdx.log`, `stdx.trace`, `stdx.uuid`, `stdx.template`, `stdx.bytes`, `stdx.rate_limit`, `stdx.platform` and `stdx.crypto`. `stdx.encoding` holds `json`, `base64`, `toml` and `xml`. It began as compression codecs: DEFLATE with its
zlib and gzip containers, Zstandard and brotli, each with an encoder and a decoder. Beside them it
holds a JSON encoder and decoder (RFC 8259, RFC 7464), under the same rules (decision 27), with JSON
Lines (decision 107), and
`platform`, which a program calls once when it starts to learn what its CPU offers (decision 40). It
holds RFC 4648's base 64 too, in its own module (decision 68), and `regex`, regular expressions
matched in time linear in the text (decision 86). `log` writes the records of a structured log in
logfmt, and no value changes the shape of its record (decision 91). Its masks write a mark or a keyed hash in place of a field that holds personal data (decision 92). `trace` records OpenTelemetry spans and encodes them as OTLP requests (decision 100). `uuid` makes the UUIDs of version 7 of RFC 9562 (decision 99). `template` compiles pages of HTML from template files (decision 102). `bytes` holds two checks of bytes in memory (decision 103). `toml` reads whole TOML documents (decision 105). `xml` reads XML documents, whole or in pieces (decision 109), as events or into Zig structs (decision 110), and writes them (decision 111). `rate_limit` limits how often each network may ask a server (decision 106). `json` and `regex` read RFC 3629's UTF-8 through
one module, `utf8`, and `unicode` holds Unicode 17.0.0's general categories, scripts and case
folding, with `utf8` as `unicode.utf8` (decision 86 as amended). `stdx.crypto` is chapulin's
cryptography, which stdx writes none of: a dependent that passes `.crypto = true` gets chapulin's
Zig module through stdx, and stdx is the one place that asks chapulin for it (decision 87).
Home: github.com/c4milo/stdx. It
aims to match or beat zlib, zlib-ng, libdeflate, libzstd, Google's brotli and Wuffs on the
workloads it measures, with no heap and no I/O.

It is a standalone library. colibri is its first consumer: colibri's h11 decodes HTTP/1.1's `gzip`
and `deflate` transfer codings with it, and its qlog writes JSON text sequences with `json`. Other
projects want the encoders and decoders for the HTTP content codings `gzip`, `deflate`, `br` and
`zstd` (RFC 9110 §8.4). stdx must never depend on colibri, must never name a consumer in its
source, and must never take a decision that only makes sense inside one consumer. What a consumer
needs informs what stdx measures; it does not shape stdx's API, but where the owner rules it does,
as decision 27 rules for three parts of the `json` module's.

## Read before changing behaviour

- `REVIEW.md`, before you review a pull request or ask for a review: who reviews what, and what stops
  a merge.
- `docs/design.md`: the module graph, the streaming contract, and the numbered build plan. Each
  step names the check that proves it. Cite sections by number in commits and comments ("§8 step
  5").
- `docs/decisions.md`: numbered decisions, each with the alternatives it beat. An entry marked
  **owner** waits on a ruling and is not settled.
- `docs/invariants.md`: numbered invariants, each with the check that proves it.
- `docs/costs.md`: the measured costs every performance claim is priced against.
- pepegrillo's `docs/performance/`, the method every performance change follows: `zig build
  guide` installs it, at the commit `build.zig.zon` pins, to `zig-out/docs/performance/`, whose
  first page is `performance.md`; then `docs/performance.md`, stdx's appendix to it: its
  instruments, its admission rule, its baselines, its costs and the pitfalls it has paid for.

All four record decisions with the alternatives they beat. If you are about to do something a
document rejected, say so and stop. Do not reverse it in code.

## Non-negotiables

The architecture depends on every rule in this section.

1. **No I/O.** A codec reads bytes the caller already has and writes into storage the caller
   owns. It opens no file or socket, starts no thread, and makes no syscall. `tools/lint/io.zig`
   enforces it over `src/`. `platform` reads the CPU with instructions and the auxiliary vector,
   and makes no syscall either (decision 40 as amended on 2026-11-26). Its `Clock` calls the vDSO's
   clock for the program, and no other module may name it (decision 101). A codec imports `platform`
   for the type `CpuFeatures` alone. Outside `platform`, only a test under `src/` calls
   `CpuFeatures.detect`, and `tools/lint/cpu_probe.zig` enforces it (decisions 21 and 40 as
   amended). A codec may name `std.Io.Reader`, `std.Io.Writer` and `std.Io.Limit`, the
   interfaces its adapters implement (decision 56), and nothing else in `std.Io`. A module may
   name `std.log.Level`, which the adapter of `log` to `std.log` names, and nothing else in
   `std.log` (decision 91).
2. **No heap.** No `Allocator` anywhere in `src/`, tests included. The caller owns every state,
   window, table and hash chain, and places it where it chooses. Each size is a comptime constant
   the codec exports, per codec and per encoder level. `tools/lint/heap.zig` enforces it.
3. **Streaming, and able to resume.** Every call takes whatever input the caller has and writes
   what fits. It ends by saying whether it needs more input, needs more space, or is done, and the
   next call resumes where it stopped. Work per call is bounded by the bytes it consumed and
   wrote. A whole-buffer helper is built on the streaming call, never the reverse.
4. **Deterministic.** No clock, no PRNG, no pointer value and no uninitialised memory in any
   output. An encoder's output is a pure function of its input and its parameters, byte-identical
   across hosts, build modes, and the way the caller split the input and output across calls.
   `tools/lint/determinism.zig` enforces the first two.
5. **The RFCs, and never another implementation's code.** The copies to read are in
   `docs/rfcs/`, unmodified from rfc-editor.org, with `docs/rfcs/SHA256SUMS` to show they stay that
   way. Other implementations are test oracles and benchmark baselines only. They are compiled in
   `tools/` and `bench/` and never into the library. Their source may be read for its methods
   (decision 67), but no code, table or comment of theirs goes into stdx: a method is written again
   from the RFC, in stdx's own words. chapulin is not another implementation in this sense: it is
   the owner's own library, written to its own rules, and the module `crypto` links it
   (decision 87). Its C keeps chapulin's rules, and stdx's lint rules hold stdx's own source.
6. **Every RFC rule cited by section, in the code.** A check that exists because an RFC demands it
   carries the RFC and the section in a comment on the line that does the checking, so a reader
   can go from any refusal to the sentence that requires it. Cite the RFC that states the rule:
   the `zstd` window limit for HTTP is RFC 9659 §3, not RFC 8878. `tools/lint/rfc_citation.zig`
   enforces the presence of a citation.
7. **TigerStyle.** Every loop and queue bounded. Every limit named in the module's
   `constants.zig`, with a doc comment, and never written inline. Assertions stay on in
   production, about two per function, covering positive and negative space, for programmer error
   only (decision 17); the one loop that runs without them is decision 16's ruled exception.
   Hostile input returns an error value and fails closed; no input reaches an assertion.
8. **One module per codec, plus the checksums, JSON, `platform`, `regex`, `unicode`, `utf8`, `log`,
   `trace`, `uuid`, `template`, `bytes`, `toml`, `xml`, `rate_limit` and `crypto`.** The package exports one module, `stdx`, with `b.addModule`. It names each module under
   its category, as `stdx.compress.gzip`, and no other module imports it. One more module,
   `fuzz_input`, writes the seeds of the fuzz properties. Only tests call it, and `stdx` names it
   as `stdx.testing.fuzz_input` for the tests of a dependent (decision 90 as amended). A dependent imports `dependency.module("stdx")` alone, and the build
   refuses a second export (decision 6 as amended on 2026-11-25). Each module stays a module of its
   own inside the build. The library keeps no process-wide mutable state, so a dependent may run
   codecs on as many threads as it likes.
9. **Invariants are code.** Every numbered invariant in `docs/invariants.md` names the check that
   proves it: a comptime assert, a runtime assertion, a lint rule or a seeded check.

## Tests are proved by mutation

A test must fail when the code it covers is broken. When you add a check, break it on purpose and
confirm a test fails. Report the result as `CAUGHT` or `NOT CAUGHT` per mutation, in the commit
body or in the step's entry in design §8. A `NOT CAUGHT` means a test is missing; write it.

## Conventions

- Zig 0.16. One library, no binary; the tools and the benchmarks are the only executables.
- Names spell words out: `window_len`, not `wlen`. No vowel-dropping. Vocabulary the RFCs use
  stays as they spell it (`BTYPE`, `HLIT`, `FDICT`, `Window_Size`, `WBITS`), in doc comments and
  citations; Zig names are snake_case (`window_size`). One-letter names only for loop indices.
  `_len` always counts bytes, and a count of bits says `_bits`.
- Use the standard term. Before you name a thing, look up its term in the RFC, PostgreSQL, nginx or the
  operating system: `idle_timeout_ns`, and not `silence_ns`. Make up a word only when no term exists. The
  lint rule `standard-terms` refuses the words that it knows, and a review asks about each new name.
- Settled terms: **codec** for one format's encoder and decoder; **container** for zlib and gzip,
  which wrap a DEFLATE stream; **stream** for the bytes of one coded message; **window** for the
  history a back-reference can reach; **caller** for the code that owns the state and the
  buffers. Say **byte**, not octet, in prose.
- Functions stay at cognitive complexity 15 or less, scored by `tools/cognitive_complexity.zig`.
  `test` blocks are scored under the same limit. Split the function; never raise the threshold.
- A hand-written source file stays at or under 500 lines, its tests included, enforced by
  `tools/lint/file_length.zig`. Split the file rather than raise the limit, and name every piece
  after the file it came from: `zstd.zig` becomes `zstd_frame.zig`, `zstd_block.zig`, and so on,
  keeping the original name as the entry point.
- Four or more files sharing a prefix move into a subdirectory named for it, the pieces keeping
  their full names: `src/compress/zstd/block/block_header.zig`.
- All parsing goes through the checked reader and all output through the checked writer of the
  `codec` module. A hot loop may leave them only where decision 16 allows it, and only with the
  measurement that decision asks for. Never assume host endianness. DEFLATE and brotli pack bits
  least significant first (RFC 1951 §3.1.1, RFC 7932 §1.5.1); zlib stores every multi-byte number
  most significant byte first (RFC 1950 §2.1); gzip and Zstandard store them least significant
  first (RFC 1952 §2.1, RFC 8878 §3.1.1). Name the order at every read.
- Operational errors (input that ended before the stream did, an output with no space) are
  statuses in the streaming call and error values in the whole-buffer helpers. Refusals of input
  are error values, distinct per cause, so a caller can tell a corrupt stream from a feature stdx
  refuses. Assertions are for programmer error only, placed at contract points, never where input
  can reach them.
- Write all prose in active voice with plain words, following Google's Technical Writing One and
  Two: short sentences with one idea each, terms defined before use, lists for list-like content,
  strong verbs, no rhetorical flourishes or metaphors. Write it in ASD-STE100 Simplified Technical
  English too: descriptive sentences of 25 words or fewer and procedural ones of 20 or fewer, one
  topic in each sentence, simple tenses, one word for one meaning, no -ing form used as a noun or a
  modifier, and no noun cluster of more than three words.
- Name what literally happens. Before an abstract word, ask what literally happens and write that.
- One name per thing, and it is the name in the code. Never invent prose shorthand for something
  a field or constant already names.
- Every GitHub issue reference carries its full URL (`https://github.com/c4milo/stdx/issues/1`),
  never the bare hash-and-number form. Markdown may keep the short form as the link label; Zig and
  shell comments spell the URL out.
- Every Markdown file is GitHub-flavored Markdown and must render on GitHub as written: real list
  markers only (no bare `3b.` lines), pipes inside a table cell escaped as `\|`, fenced code blocks
  with a language, no definition lists, no LaTeX. `tools/lint/markdown.zig` checks what it can.

### Commits

- A commit message is a Conventional Commit: `type(scope)!: description`, with the scope and the
  `!` optional. The type is one of `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `build`,
  `ci`, `chore`. A scope holds lowercase letters and hyphens. Scopes track the module graph:
  `codec`, `checksum`, `deflate`, `zlib`, `gzip`, `zstd`, `brotli`, `json`, `platform`, `regex`,
  `unicode`, `log`, `trace`, `uuid`, `template`, `bytes`, `toml`, `xml`, `rate-limit`, `crypto`, and `bench` and `oracle` for the benchmarks and the differential checks. A scope
  outside that set is a warning.
- The description is imperative, starts with a lowercase letter, and ends without a period. The
  subject line stays at or under 72 columns.
- Exactly one blank line separates the body from the subject. A body line stays at or under 100
  columns, and the body stays at or under 3 paragraphs and 100 words. The diff shows the what, so
  the body says why. Reasoning that outlives the commit belongs in `docs/`.
- Stage by explicit path. Never `git add -A` and never `git add .`
- No `Co-Authored-By` trailer. A commit message and a pull request description name no AI tool:
  they carry no `Claude-Session` trailer and no "Generated with" line either. The owner ruled it
  on 2026-11-21, and the rule overrides a tool or a harness that asks for one.
- Sign every commit. If signing fails, stop and ask the owner; never commit unsigned.
- Mutation results belong in the body when a commit adds or changes a check.
- A comment, a review, a reply or an issue that a session posts on GitHub names no AI tool either.
  The one exception is a cloud session whose harness ends each comment with such a line: that
  session posts its comment with the line.

## Layout

- `build.zig` stays short: build options and the module graph. Helpers belong in `build/`.
- Each folder of a module is one Zig module, declared in `build/modules.zig` with its imports
  listed. A module's folder sits under its category's, as its name under the module `stdx` does:
  `src/compress/gzip/`, `src/encoding/json/`, `src/unicode/utf8/`. A module with no category
  sits at `src/<module>/`, as `src/regex/` (decision 6 as amended). A module that only tests
  import sits under `src/testing/`, as `src/testing/fuzz_input/` (decision 90 as amended). The
  root of the module `stdx` is the one file at the top of `src/`, `src/stdx.zig` (decision 6 as
  amended). A module can only `@import` what the build gives it, so the dependency direction is enforced by
  the build and not by review. The graph is design §3; `tools/lint/module_graph.zig` pins it and
  `zig build graph-check` proves the compiler holds it.
- A module's `examples/` folder, as `src/log/examples/`, holds the tests of its README's
  examples. It is no part of the module: no module imports it, and `tools/consumer/build.zig`
  builds it over the module `stdx` (decision 88 as amended).
- Each module owns its `constants.zig`. A comptime assert stays with the constant it pins.
- Tests belong in the file they test, or in `<file>_test.zig` beside it when the file would pass
  500 lines. Fixtures belong beside the module that reads them.
- `tools/` is developer tooling, run by `zig build` and never linked into the library. Its rule
  implementations come from pepegrillo, a lazy Zig package pinned by hash (decision 7). The
  differential checks and their oracles live here (decision 8).
- `tools/oracle/` holds the oracle bindings (`oracle.c`, `oracle.zig`), the RFCs' sample code
  (`rfc_samples.c`) and the oracles' self-test. `tools/differential/` holds the differential
  checks of stdx against them, and `tools/corpus/` the corpus fetcher, the corpus's names and the
  tool that cuts the HTTP payloads. `tools/unicode/` holds the generator of the `unicode` module's
  tables, and `tools/unicode/ucd/` its input: Unicode 17.0.0's data files, unmodified, with their
  SHA-256 sums and license.
- `bench/` holds the benchmarks, their scripts and their committed results. The baselines are
  compiled here and in `tools/`, and nowhere else. `bench/costs/` measures docs/costs.md.
  `bench/log/log_count.zig` and `bench/template/template_count.zig` are the programs that `zig build
  instructions` counts, and
  `bench/log/log.zig` is `bench-log`.
- `.github/workflows/` runs `tools/ci.sh` on each push to main and on each pull request (decision 19), the costs on request
  (decision 20), and every benchmark on each release tag (decision 85). A new check joins
  `tools/ci.sh`, never a workflow file.
- `README.md` is an index, and the `README.md` of each module's folder holds its details: its
  examples, its options, its limits and its chart (decision 88). A README shows only code that
  is an excerpt of `tools/consumer/` or of its module's `examples/`, and a size that it states was
  measured. A new module brings its README, and the README links it.
- `docs/` is the design set. `docs/rfcs/` holds the RFCs, and `docs/specs/` the other
  specifications stdx is written from, each a document a person reads.
- `spec/lean/` holds the Lean proofs of decisions 28 and 86, a Lake package pepegrillo's `lean`
  engine builds. Its `Vectors.lean` writes the vector files the unit tests of `src/unicode/utf8/`,
  `src/encoding/json/` and `src/regex/` replay.

## Performance

stdx runs inside other people's hot paths, so cost is part of the design and not a later pass.
The discipline is [Abseil's performance hints](https://abseil.io/fast/hints.html), applied to this
tree. Decision 14 holds the claims and design §8 the steps that measure them; pepegrillo's
`docs/performance/` holds the method every performance change follows, and `docs/performance.md`
stdx's appendix to it.

- **Measure; do not assume.** A performance claim carries a number, the command that produced it
  and the run it came from. Numbers come from GitHub's hosted Linux runners alone, x86-64 and
  aarch64, and a result is a ratio against a baseline inside one job (decision 20); macOS
  publishes no number (decision 10).
- **Know the order of magnitude before optimizing.** `docs/costs.md` holds the measured cost of an
  L1 hit, a cache miss, a branch mispredict, a copy of 64 bytes and of 32 KiB, and a 64-bit bit
  buffer refill. Say which of them a change moves, and by how much.
- **Report honestly.** The median of five runs with the spread, every candidate in the same
  harness in the same run with pinned versions, and the runs where stdx loses. Every candidate is
  built for the architecture's baseline CPU, the baselines as stdx (decision 75).
- **Cross the caller's boundary in bulk.** One call decodes as much as the caller's buffers hold.
  A per-byte entry point is a per-byte cost.
- **The hot path allocates nothing and initialises nothing it will not read.** Starting a stream
  costs a constant, not a clear of the window.
- **Lay out structs for the cache.** Keep the fields one loop touches together, use the smallest
  integer that holds the value, and index a fixed array rather than follow a pointer.
- **Fast path first, slow path in its own function.** The checked path is the reference, and a
  fast path must produce the same bytes as the checked path on every input (decision 16).
- **Precompute what cannot change.** Fixed Huffman tables, default distributions and the brotli
  dictionary are comptime data, generated from the RFC and checked against it.
- **A rewrite that only reads better is not a performance change.** Name the cost it removes.

## Ask before

- Changing a named limit.
- Adding a dependency. The library has one, chapulin, which the module `crypto` imports, pinned
  by hash as a lazy package and fetched only for a build that passes `.crypto = true`
  (decision 87). It imports no other package. The ruled exceptions, none of which the library
  imports:
  - pepegrillo, the tooling `tools/` builds on (decision 7), and the Lean release
    `spec/lean/lean-toolchain` pins, which the proofs of decision 28 build with and which they
    import no package into;
  - sapo, the model checker that proves the proofs of `build/proofs.zig` under CBMC
    (decision 97 as amended), a lazy package that only stdx's own build requests;
  - the oracles and baselines of `tools/` and `bench/` (decision 8): zlib and Wuffs, added at
    design §8 step 2, and libzstd, Google's brotli, zlib-ng and libdeflate, each added in the
    commit that first uses it; simdjson and yyjson, bench-json's baselines beside Zig's std.json
    (decision 27); simdutf, the baseline of the `json` module's UTF-8 check (decision 38); and
    Rust's `base64` crate 0.23.1 and Go's encoding/base64, bench-base64's baselines (decision 68),
    and serde_json 1.0.157 and Go's encoding/json/jsontext, bench-json's (decision 69), built by
    cargo and go; and Go's regexp, differential-regex's oracle (decision 86), built by go; and
    bench-regex's baselines (decision 86): Rust's `regex` crate 1.13.2 and Go's regexp, built by
    cargo and go, and two libraries in Zig, zig-regex and mvzr, as lazy packages; and
    bench-template's baselines (decision 102): the Rust crates askama 0.16.1, minijinja 3.1.0 and
    handlebars 6.4.4, Go's html/template, templ 0.3.1118 and quicktemplate 1.8.0, built by cargo and
    go, and three libraries in Zig, zt, zmpl and ztl, as lazy packages; and bench-toml's baselines
    (decision 105): tomlc17 and toml++ in C and C++ and z-toml in Zig, as lazy packages, teptris in C, whose
    archive on PyPI `tools/corpus/fetch.sh` fetches, the
    Rust crates toml-spanner 1.0.3, toml 1.2.3 and toml_edit 0.25.22, and Go's go-toml and
    BurntSushi's toml, built by cargo and go; and bench-xml's baselines (decision 109): pugixml in C++ and
    expat and libxml2 in C, as lazy packages, and the Rust crates quick-xml 0.43.0, roxmltree 0.21.3 and
    simdxml 0.2.1, built by cargo;
  - toml-test, the official suite of TOML that `toml-suite` runs (decision 105), and the sources of
    toml-spanner and go-toml, whose documents bench-toml reads, as lazy packages;
  - the W3C's XML conformance suite, which `xml-suite` runs (decision 109), as a lazy package from npm;
  - the corpora of decision 15: Silesia, Canterbury and its large corpus, three.js, Bootstrap and
    CLDR as lazy packages, and the WHATWG HTML Standard's page, which `tools/corpus/fetch.sh`
    fetches and checks against a pinned SHA-256 because Zig fetches archives only; RE2's two
    test logs, which the same script fetches from Go's repository at a pinned tag (decision 86);
    and the 40 files of rebar's benchmarks that bench-regex's two rebar sets read, which the same
    script fetches from rebar's repository at a pinned commit (decision 86 as amended).
  Every one is a lazy package pinned by hash, or a file pinned by SHA-256, and `build/oracle.zig`
  requests them only when a build passes `-Doracles`.
- Weakening an assertion or an invariant to make a test pass.
- Adding a module or an edge to the module graph.
- Leaving the checked reader or writer in a hot loop anywhere decision 16 does not name.
- Implementing anything decision 13 leaves out of version one.

## Commands

Change this section when a step adds or renames a command.

- Build: `zig build`. `-Drelease` builds ReleaseSafe; ReleaseFast and ReleaseSmall are not
  offered, because assertions stay on in production. `-Dcrypto`, on by default in this build and
  off for a dependent, fetches chapulin and gives `stdx.crypto`; `-Dcrypto_keylog` builds chapulin
  with `KEYLOG=on`, for tests that read a capture (`build/crypto.zig`, decision 87). The environment
  variable `STDX_CPU` names the CPU to build for, as `-Dcpu` does, and also covers the tools that run
  during the build. Only stdx's own build reads it.
- Lint: `zig build lint`: cognitive complexity over `build.zig`, `bench`, `build`, `src` and `tools`, then
  the `tools/lint` rules: heap, io, cpu-probe (outside `platform`, only a test under `src/` calls
  `CpuFeatures.detect` or sets a thread's timing), determinism, unbounded-loop, relative-import,
  global-state, denied-words (no consumer's name in any `.zig` file; chapulin, the library's
  dependency, is not one), module-graph, markdown,
  file-length, magic-numbers, rfc-citation, input-index (no slice or index bound read from the
  input outside the checked reader and writer, decision 16), fuzz-seeds (each entry of a fuzz
  property's corpus written with `fuzz_input`, decision 90) and standard-terms (no made-up
  everyday word in a name). Every rule `tools/lint/main.zig` registers runs, and a canary tree in
  `build/lint.zig` proves it.
- Test: `zig build test`: the lint, then every module's unit tests, the tools' own tests,
  `graph-check`, `platform-check`, `hook-check`, `readme-check`, `brotli-tables-check`,
  `brotli-table-budget-check`, `unicode-tables-check`, `log-refusals-check`, `log-ring-check`, `trace-refusals-check`, `xml-refusals-check`,
  `trace-ring-check` and `template-refusals-check`.
  `zig build test-<module>` runs one module's tests with nothing else in the graph, which is what
  a mutation is measured against. `test-log` runs `log`'s tests twice: in a graph with `crypto`,
  and in one without it, as a dependent without `.crypto = true` builds it (decision 92). Only
  the graph with `crypto` compiles the fuzz test: Zig's fuzzer locks a corpus by the name of its
  test, so `--fuzz` fails when two binaries of one step hold the same fuzz test.
  `zig build test-self-hosted` builds every module's tests with
  Zig's own x86-64 backend, a caller's Debug default on x86-64 Linux, and runs them there; any
  other host only compiles them. `zig build test-avx512` builds every module's tests with LLVM in
  Debug for an x86-64 CPU with AVX-512, and runs none: LLVM's Debug build there cannot pass a
  vector of bool across a call.
- brotli tables: `zig build brotli-tables` writes `src/compress/brotli/dictionary.bin` and
  `src/compress/brotli/rfc_tables.zig` from RFC 7932's Appendices A and B with
  `tools/brotli_tables.zig`; `zig build brotli-tables-check` fails when the committed files differ
  from what it writes. `zig build brotli-table-budget-check` fails when a lookup table budget
  `src/compress/brotli/constants.zig` pins differs from the worst table `tools/brotli_table_budget.zig`
  finds for its alphabet (decision 12).
- Unicode tables: `zig build unicode-tables` writes `src/unicode/unicode_tables.zig` from the data
  files of Unicode 17.0.0 in `tools/unicode/ucd/` with `tools/unicode/unicode_tables.zig`; `zig
  build unicode-tables-check` fails when the committed file differs from what it writes (decision 86
  as amended). The file-length and magic-numbers rules leave the file out by its basename, and
  the file-length rule leaves out `bench/regex/regex_rebar.zig` the same way.
- Model checks: `zig build verify` proves the files `<name>_proofs.zig` of `utf8`, `codec`, `uuid`,
  `rate_limit`, `zlib`, `gzip`, `json` and `xml` with sapo under CBMC (decision 97 as amended). `utf8.zig` and
  `codec.zig` name theirs as `pub const proofs`. The proofs of `zlib`, `gzip`, `json` and `xml` read private
  functions of their module, the first two with `src/compress/deflate/deflate_stand_in.zig` in place of
  `deflate`. `src/encoding/json/string_rules.zig` holds the RFC's rules for the proofs alone. The step
  makes modules of its own and gives them `sapo`; the library's modules receive no package.
  `build/proofs.zig` lists them. `-- <part>` proves the proofs whose names hold the part, and fails
  where no name in any module holds it. sapo's build takes `cbmc` from the path, or
  fetches a bundle of CBMC, Kissat and Z3 for an x86-64 or arm64 Linux host or an arm64 macOS host.
  With a `cbmc` on the path, it takes each of `kissat` and `z3` from the path too, or else from that
  bundle. `tools/ci.sh` runs the step on both runners. It is not part of `zig build test`.
- Lean proofs: `zig build lean` builds `spec/lean/` with lake through pepegrillo's `lean` engine,
  then checks `src/unicode/utf8/utf8_vectors.txt`, `src/encoding/json/number_vectors.txt`,
  `src/regex/utf8_split_vectors.txt` and `src/regex/matcher_vectors.txt` are what the proved
  definitions give; `zig build lean -- write` rewrites them. `zig build test` replays them against the Zig code, with no Lean
  needed. The step needs lake, from elan or a Lean release;
  `tools/install_lean.sh` installs the pinned release on x86-64 Linux, and `tools/ci.sh` runs the
  step where lake is on the path.
- Matcher model: `tools/matcher_model_check.sh [seed...]` holds `Matcher.find` and
  `Searcher.find` to the Lean model on programs a seed draws, in two parts. `lake exe vectors
  --random <seed> <count>` writes programs drawn as instructions, some texts for each, and the
  proved answer of each search. `matcher_replay dump <seed> <count> <file>` writes the programs
  that `compile` gives drawn patterns, and `lake exe vectors --answers <file>` answers each
  search and checks the hypotheses of the model's theorems for each program and text
  (`spec/lean/Stdx/Regex/Hypotheses.lean`). It also checks a rule of claim R4 or the rule of
  claim R14 for each literal that a searcher took by it (`spec/lean/Stdx/Regex/Rules.lean`,
  `RulesWide.lean`, `RulesSeparator.lean` and `RulesInner.lean`), and that every match starts
  with the literal that a searcher's forward DFA goes to (`RulesPrefix.lean`), and the rule of
  each window that a searcher took (`RulesWindow.lean` and `RulesWindowSet.lean`), and the least
  length that the compiler counted (`RulesLength.lean`). After each
  answer it writes the groups of the match, from the slots of the model's threads
  (`spec/lean/Stdx/Regex/Captures.lean`). `zig build matcher-replay`
  builds the program that replays both (`tools/matcher_replay.zig`, with its pieces in
  `tools/matcher_replay/`): for a compiled pattern it asks the matcher, a
  searcher with every claim, one with none, one with every claim that read a long text first,
  one with every claim and a small cache, and one whose DFAs gave up, which claim R15's
  automaton answers for a trie (`spec/lean/Stdx/Regex/AhoCorasick.lean` proves its search),
  for the match and for its groups. One case in
  eight takes a text of up to 1,024 bytes. With no seed, the seed is the time in seconds, and a
  seed that fails is printed.
  `PROGRAMS` and `PATTERNS` set what a seed draws, 4096 each by default. It needs lake, and
  `tools/ci.sh` runs it where lake is on the path. `zig build test` runs the replay program's
  own tests, and replays the committed file of one seed, `src/regex/matcher_vectors.txt`, as a
  unit test.
- Check sites: `zig build checkfree-check` builds the SIMD kernels' variant objects ReleaseSafe
  for Linux on x86-64 and aarch64, as assembly, and requires the safety check sites each kernel
  reaches to equal the counts `tools/checkfree_sites.zig` pins (decision 51); `-- --record` prints
  the table the build gives.
- Module graph: `zig build graph-check` compiles fixtures that import a wrapper, another codec,
  `json`, `base64`, `toml`, `xml`, `regex`, `utf8`, `log`, `trace`, `uuid`, `template`, `bytes`, `rate_limit`, `crypto`, chapulin, a package or the oracle bindings from inside `src/compress/deflate/`,
  and requires each compile to fail. It first compiles the controls, which import `codec`,
  `platform` and `fuzz_input`, the three modules `deflate` has, and requires each to compile. A module that
  `deflate` must not reach has a fixture in `tools/fixtures/`, and the check fails when one is
  missing.
- Log refusals: `zig build log-refusals-check` compiles each fixture of `tools/fixtures/log/`, which
  passes `log` a field name, a field value, a message, a mask or a style that decision 91, 92 or
  94 refuses. Each compile must fail with the whole text of its refusal, which
  `build/log_refusals.zig` names. The fixtures compile against a graph with no `crypto`, so
  `.keyed_hash` is a refusal there. The control, `allowed.zig`, passes a field of each type that
  the decisions allow, a `.redact` mask, and a style of each color, and must compile.
- Log ring: `zig build log-ring-check` runs `tools/log_ring_check.zig` over 64 rounds, each drawn
  from a seed: a producer thread captures records into a ring, a drain thread formats them, and
  in some rounds a third thread sets the `LevelCell`. The drain must give each record that the
  ring took, in order and with the bytes of a logger with a writer, and the exact count of the
  records that dropped. A record that drops while the ring had space fails the check. For a Linux
  target, the check builds with ThreadSanitizer. `-- <first seed> <rounds>` runs other rounds.
- Trace refusals: `zig build trace-refusals-check` compiles each fixture of `tools/fixtures/trace/`,
  which gives `trace` an attribute or a name that decision 100 refuses. Each compile must fail with
  the whole text of its refusal, which `build/trace_refusals.zig` names. The control, `allowed.zig`,
  passes an attribute of each type that the decision allows, and must compile.
- XML refusals: `zig build xml-refusals-check` compiles each fixture of `tools/fixtures/xml/`. Each one asks `xml`
  to read or to write a value of a type that decision 110 or 111 refuses. Each compile must fail with the
  whole text of its refusal, which `build/xml_refusals.zig` names. The control, `allowed.zig`, has a type with
  a field of each kind that the decisions allow, and must compile.
- Trace ring: `zig build trace-ring-check` runs `tools/trace_ring_check.zig` over 64 rounds, each
  drawn from a seed: a producer thread ends spans, and a consumer thread takes them into batches and
  reads each request. The consumer must read each span that the ring took, in order, and
  `Tracer.dropped_spans` must give the exact count of the others. A span that drops while the ring
  had space fails the check. For a Linux target, the check builds with ThreadSanitizer. `-- <first
  seed> <rounds>` runs other rounds.
- Template refusals: `zig build template-refusals-check` compiles each fixture of
  `tools/fixtures/template/`, which gives `template` a page or data that decision 102 refuses. Each
  compile must fail with the whole text of its refusal, which `build/template_refusals.zig` names. The
  control, `allowed.zig`, must compile. The tests of `page_parser.zig` and `page_context.zig` hold the
  message of each other refusal.
- Instructions: `zig build instructions` runs pepegrillo's `instructions` tool
  (`tools/instructions.zig`, decision 91). It counts the instructions of one call of each case of
  `bench/log/log_count.zig` under cachegrind. A case that moves more than 2% from
  `bench/instructions.zon` fails. The file names the target `aarch64-linux`, so the count needs
  valgrind on aarch64 Linux; elsewhere the tool exits 2. `zig build instructions-rewrite` writes
  the file anew. On a Mac, `zig build instructions -Dtarget=aarch64-linux-gnu` builds both
  programs into `.zig-cache/o/`. Then a container of Ubuntu 26.04 with valgrind runs
  `instructions <log_count>` from the root of the tree. `tools/ci.sh` runs the count where
  valgrind is on the path on aarch64 Linux, and the `ubuntu-26.04-arm` runner installs valgrind.
  `zig build test` builds both programs and runs the tool's tests, which read the file. The same
  steps count each page of bench-template (`tools/instructions_template.zig` over
  `bench/template/template_count.zig`), against `bench/instructions_template.zon` (decision 102).
- Platform: `zig build platform-check` requires `platform.CpuFeatures.detect()` to give the
  features the host reports: /proc/cpuinfo on Linux and `sysctl` on macOS. It requires
  `platform.Clock` to find the vDSO's function on Linux, and to agree with the kernel's clocks. It builds `platform`
  for the generic CPU of the host's architecture, and on Linux runs without libc and with it
  (decision 40). On x86-64 Linux it also runs a static musl program that exports
  `platform.memset` (`tools/memset_start_check.zig`, decision 41 as amended).
- Oracles: `zig build oracle-selftest -Doracles` requires zlib and Wuffs to decode every stream
  zlib encodes from the corpora, at every level and strategy in all three containers, to the same
  bytes. `zig build test-oracle -Doracles` runs the tests of the bindings and the self-test. The
  first build with `-Doracles` fetches about 265 MB of oracles and corpora, libzstd and Google's
  brotli among them; without the option, these steps fail and say so.
- Differential checks: `zig build differential-checksum -Doracles` requires every CRC-32 and
  Adler-32 path this CPU runs to equal the RFCs' sample code, zlib and Wuffs over every corpus
  file, at every length from 0 to 4096 at seeded offsets and starts, and whole under a seeded
  split. It then requires the low 32 bits of every XXH64 path this CPU runs to equal libzstd's
  Content_Checksum at every length from 0 to 4096 and over every file, and each path's state under
  a seeded split to give all 64 bits of one call. Last, it requires every CRC-32C path this CPU
  runs to equal RFC 9260 Appendix A's sample code from 0, and std's `std.hash.crc.Crc32Iscsi`
  from a seeded start, at every length from 0 to 4096 and over every file, and each path's
  `Crc32c` under a seeded split to equal the RFC's code. It builds stdx for the architecture's
  baseline CPU, so each SIMD path runs because detection found its instructions.
  `zig build differential-deflate -Doracles` requires stdx, zlib and Wuffs to decode the same
  bytes from the raw DEFLATE, zlib and gzip streams zlib encodes from every corpus file: every
  level and strategy, with seeded window bits, memory levels and flush points, stdx under a seeded
  split and through its whole-buffer `decode_all`. It then corrupts streams of each file's first 4 KiB, the containers' fields included,
  and requires stdx's verdict to equal both oracles' or to match an entry of
  `tools/oracle/verdicts.zig`.
  `zig build differential-encode -Doracles` encodes every corpus file whole as raw DEFLATE, and its
  first 256 KiB in all three containers, at levels 1, 6 and 9. Each output must fit
  `encoded_len_max`, decode to its input through stdx, zlib and Wuffs, and have the SHA-256
  recorded in `tools/differential/encode_hashes.zig` (invariant 5); seeded flush points and splits
  must give the same bytes, and so must the encoder with its runtime safety checks off (decision
  49). `-Dencode-optimize=Debug` builds stdx in another mode, to show the
  hashes hold there. Passing `-- --record` prints a new list, for a change meant to alter output.
  `zig build differential-zstd -Doracles` has libzstd encode the first 256 KiB of every corpus
  file at levels 1, 3, 9 and 19, each with the level's own window log and with 10, 17 and 23, the
  checksum and content-size flags seeded. stdx's HTTP decoder must decode each frame whole and
  under a seeded split, and libzstd must decode it too, all to the input. Longer files also run
  whole at level 3, and two frames with a skippable frame between them must decode to both inputs.
  It then corrupts frames of each file's first 4 KiB, the frame header's fields included, and
  requires stdx's verdict to equal that of libzstd's streaming decoder, limited to the same 2^23
  window, or to match an entry of `tools/oracle/verdicts.zig`.
  `zig build differential-zstd-encode -Doracles` encodes every corpus file whole at levels 1 and 3,
  and its first 256 KiB with and without a checksum. Each frame must fit `encoded_len_max`, decode
  to its input through stdx and libzstd, ask for no window over 8,000,000 bytes, and have the
  SHA-256 recorded in `tools/differential/zstd_encode_hashes.zig`; seeded flush points and splits
  must give the same bytes. `-Dencode-optimize=Debug` builds stdx in another mode, and `--
  --record` prints a new list.
  `zig build differential-brotli-encode -Doracles` encodes every corpus file whole at level 1, and
  its first 256 KiB. Each stream must fit `encoded_len_max`, decode to its input through stdx and
  Google's brotli, and have the SHA-256 recorded in `tools/differential/brotli_encode_hashes.zig`;
  seeded flush points and splits must give the same bytes, and so must a stream begun with
  `start`. `-Dencode-optimize=Debug` and `-- --record` work as for Zstandard.
  `zig build differential-brotli -Doracles` has Google's brotli encode the first 256 KiB of every
  corpus file at qualities 0, 1, 5 and 9 with WBITS 22, 10, 16 and 24, and at quality 11 with 22 and
  10, NPOSTFIX, NDIRECT and flush points seeded. stdx's HTTP decoder must decode each stream whole
  and under a seeded split, and Google's decoder must decode it too, all to the input; longer files
  also run whole at quality 5. It then corrupts streams of each file's first 4 KiB and requires
  stdx's verdict to equal that of Google's streaming decoder, or to match an entry of
  `tools/oracle/verdicts_brotli.zig`.
  `zig build differential-regex -Doracles` gives a million generated patterns and texts to stdx
  and to Go's regexp, which holds RE2's syntax and its leftmost-first matches, and then every
  pattern and text of RE2's own two test logs, `re2-search.txt` and `re2-exhaustive.txt.bz2`, to
  stdx. stdx must give the groups Go gives and the groups RE2 recorded, by a searcher with a
  cache and by the matcher alone, or the difference must match an entry of
  `tools/oracle/verdicts_regex.zig`. Each log must also give the count of equal answers that
  `tools/differential/regex.zig` pins. It needs go on the path, which builds the oracle of
  `tools/oracle/go_regexp/` by the Go release its go.mod names, and the network for the two
  logs, which `build/oracle_regex.zig` pins by SHA-256. `zig build test` runs the tests of the
  check's own parts, with no oracle; `zig build test-differential-regex` runs them alone.
  `zig build test-differential-json` holds the `json` module's value encoder to Zig's `std.json`,
  byte for byte, with no oracle (`tools/differential/json_value.zig`, decision 98). For each pair
  of `Whitespace` and `NullMembers` with `Escapes.required`, and for two of them with `.non_ascii`,
  it compares a value of every shape, values at the top of a text, and 400 values that a seed draws.
  It also compares a value of 40 arrays inside each other, and a text of more than 8 pieces of
  4 KiB. stdx writes each text whole, in pieces of 4 KiB, and under seeded splits of the output.
  `zig build test` runs it.
- Corpora: `zig build corpus -Doracles` cuts the HTTP payloads into 1 KiB, 16 KiB and 1 MiB,
  shuffles dickens's first MiB into `shuffled/dickens-1m`, and installs every corpus file under
  `zig-out/corpus/`.
- Fuzzing: `tools/fuzz.sh <runs> [report.md [module]]` runs Zig's fuzzer over every module that
  holds a `std.testing.fuzz` test, or over the one named, for `<runs>` runs each (`20K`, `2M`), and
  refuses to run when its list of modules misses one; `tools/fuzz.sh --list` prints that list as
  JSON. It builds ReleaseSafe: Zig 0.16.0's test runner does not compile in fuzz mode in Debug.
  Zig 0.16.0's `zig build --fuzz` exits 0 when a test fails while it is fuzzed, so a module fails
  when its log holds a line that begins `error: `, and the report writes the saved input in hex.
  With no module named, it fuzzes one module on each core at once, each with a cache directory of its
  own in `.zig-cache/fuzz/`.
  `tools/fuzz_check.sh`, which `tools/ci.sh` runs, checks that verdict with a stand-in `zig`.
  `tools/ci.sh` runs a short pass on every push, and the `fuzz` workflow a long one every night
  on Linux, one job per module on each runner, keeping each job's corpus
  in GitHub's cache (decisions 20 and 26).
  A person may run the workflow for one module, named in its `module` input.
- Costs: `zig build costs` prints docs/costs.md's rows for this host, built ReleaseFast.
  `bench/run.sh <report.md> costs` pins it to one core on Linux and records the run.
- Benchmark rows: each benchmark below takes every corpus file whole, but for the 1 KiB and 16 KiB
  HTTP bodies. A row codes those as the slices of their 1 MiB payload, 1024 of 1 KiB and 64 of
  16 KiB, one stream a slice, one after another, and is named `<file>x<count>` (decision 45,
  `bench/timing/inputs.zig`). Each table names, beneath its heading, the files of 256 KiB or less
  that a row still repeats: the branch predictor learns those, the shorter the file the more.
- DEFLATE benchmark: `zig build bench-deflate -Doracles` times the gzip decoders of zlib, zlib-ng,
  libdeflate, Wuffs and stdx, stdx's raw DEFLATE decoder with and without its fast path, each claim
  of decision 14 off against all on, and the gzip encoders of zlib, zlib-ng, libdeflate and stdx
  at levels 1, 6 and 9, stdx's also with its runtime safety checks off as a caller may choose
  (decision 49), over every row: every candidate interleaved in one run, the median of five runs with the spread. A second program then repeats the raw A/B with
  stdx built ReleaseFast, decision 17's measure of what the safety checks cost. On an x86-64 host
  with x86-64-v3's instructions, a third program then times the gzip decoders again with stdx built
  for x86-64-v3 (decision 34). `bench/run.sh <report.md> bench-deflate -Doracles`
  pins and records it. The `bench` workflow runs either benchmark on both hosted runners when a
  person asks (decision 20); its `base` input names a commit or branch it benchmarks first in the
  same job, so that an A/B pairs one CPU. A report that a design step publishes is committed under
  `bench/results/`, as the workflow wrote it, and a release's reports stay with the release.
- Zstandard benchmark: `zig build bench-zstd -Doracles` times libzstd's decoder, with a context
  kept across decodes, and stdx's HTTP decoder over every row, encoded by libzstd at level
  3; then stdx's fast paths against its checked path, and each claim of decision 14 off against
  all on: every candidate interleaved in one run, the median of five runs with the spread. A
  second program then repeats the comparison with libzstd with stdx built ReleaseFast, decision
  17's measure of what the safety checks cost. Last, it times libzstd's encoder and stdx's at
  levels 1 and 3 over every row, each keeping its state across frames as a server does, libzstd's
  context and stdx's state begun with `start` (decision 60), with each one's ratio
  (`bench/zstd/zstd_encode.zig`).
- brotli benchmark: `zig build bench-brotli -Doracles` times Google's brotli decoder and stdx's
  HTTP decoder over every row, encoded once by Google's brotli at its default quality 11
  and window 22, each row stating its streams' size as a percentage of its bytes; then stdx's fast path against its checked path, and each claim off against all
  on: every candidate interleaved in one run, the median of five runs with the spread. A second
  program then repeats the comparison with Google's brotli with stdx built ReleaseFast, decision
  17's measure of what the safety checks cost. Last, it times stdx's level 1 and Google's quality 1
  at WBITS 18 over every row, interleaved, stdx's state begun with `start` (decision 60), with each
  one's ratio; then Google's quality 1 at WBITS 22 and quality 5 alone
  (`bench/brotli/brotli_encode.zig`). The `bench` workflow offers it.
- Profile: `zig build bench-profile -Doracles` prints decision 14's S2 count, how stdx's decoder
  takes each symbol of every row, on any host. It then counts cycles, instructions and
  branch misses per decoded byte for each gzip decoder, for libzstd's and stdx's Zstandard
  decoders, and for Google's and stdx's brotli decoders over each file's first MiB, over every
  row, through Linux's perf_event_open, and says so where the host exposes no counters. It counts
  them per input byte for libdeflate's and stdx's gzip encoders at levels 1, 6 and 9 too
  (`bench/profile/profile_encode.zig`), and for libzstd's and stdx's Zstandard encoders at
  levels 1 and 3 (`bench/profile/profile_zstd_encode.zig`), and for Google's brotli encoder at
  quality 1 and stdx's at level 1, and at quality 5 and level 5
  (`bench/profile/profile_brotli_encode.zig`). Last, `bench_json --profile` counts
  them per token and per byte for the `json` module's decoder and encoder, with every claim on and every claim off, a token a call through
  `TextWriter`'s methods and `TextReader.next`, the reader's queued tokens a slice a call through
  `TextReader.next_items`, for the encoder
  with J11's loop unchecked, and for simdjson, yyjson and Zig's std.json, over one workload of each
  shape (`bench/json/json_profile.zig`). The `bench` workflow's `profile` option runs it on both
  hosted runners, after allowing a process to count its own events.
- JSON benchmark: `zig build bench-json -Doracles` times the `json` module's encoder and decoder,
  many tokens a call (decision 33), with every claim on, each of claims J1, J2, J3, J5, J7, J8, J9,
  J10, J11, J12, J13 and J14 off in turn, and every one off, one token a call with every claim
  on, a token a call through `TextWriter`'s methods and `TextReader.next` (decision 69), a member's
  name and its value in one `member_*` call (decision 78), the reader's queued tokens a slice a
  call through `TextReader.next_items` (decision 79), and the
  encoder with J11's loop's runtime safety checks off as a caller may choose (decision 35), over
  CLDR's JSON texts, a log of qlog-shaped records, a dependent's three message shapes (decisions 81 and 82),
  the corpus's text files as strings, a non-ASCII
  text, decoded also with its characters as `\u` escapes, and hex strings, a small HTTP body's
  slices each a text of its own, beside simdjson, yyjson, Zig's std.json, serde_json and Go's
  jsontext: every candidate interleaved in one
  run, the median of five runs with the spread, and the losses listed (decision 27). It then times
  the module's `is_utf8` alone over each string workload's bytes at the width the host's features
  pick, and on a host with AVX-512 with AVX2 alone, beside simdutf's `validate_utf8`, once every copy
  of the check and simdutf have judged seeded buffers alike (decisions 38 and 39). Last, it times the
  three message shapes through `TextWriter`'s methods beside serde_json writing the same messages from
  Rust types, as serde's derive does (decision 81). A macOS host builds it without simdjson and simdutf, as Zig 0.16.0 builds no
  libc++ there, and a host without cargo or go builds it without serde_json or Go's jsontext. `bench/run.sh <report.md> bench-json -Doracles`
  pins and records it, and the `bench` workflow offers it.
- regex benchmark: `zig build bench-regex -Doracles` times the `regex` module, by a searcher with
  its cache, by one with claims R1 to R5 off and by the matcher alone, beside Rust's `regex` crate, Go's
  regexp, zig-regex and mvzr, every candidate interleaved in one run, each round from one place
  later than the round before (`timing.time_rotated`). Its four tables are every
  match of a pattern in a haystack of 1 MiB, a pattern that validates 65,536 short texts, the
  same with capture groups, and a pattern compiled and made ready. Each candidate's answer is held to Go's regexp's
  before it is timed: a candidate that refuses a pattern or answers otherwise is named so and not
  timed, and stdx must give Go's answer. Last, it times two sets of rebar's benchmarks: each one
  whose engines name Go's regexp or RE2 and whose model it runs, under rebar's own models, patterns
  and haystacks, each answer held to the count rebar gives its engine, RE2's for stdx.
  `bench/regex/rebar_cases.py` writes both into
  `bench/regex/regex_rebar.zig`. The curated set's rows are tuned: design §8 part 22n tuned stdx
  on them. The others are rebar's other definitions but its tests: no change is judged on them,
  and their chart is `regex-rebar-others` (decision 86). `-- --held-out` times both sets alone.
  It needs cargo and go on the path. The `bench` workflow offers it.
- Checksum benchmark: `zig build bench-checksum -Doracles` times every CRC-32 and Adler-32 path
  this CPU runs against zlib, Wuffs, libdeflate and zlib-ng, every CRC-32C path against std's
  `std.hash.crc.Crc32Iscsi`, and every XXH64 path beside the fastest CRC-32 path, from 64 bytes
  to 1 MiB, with the timing of `bench/timing/timing.zig`. `bench/run.sh <report.md> bench-checksum -Doracles` pins
  and records it, and the `bench` workflow offers it.
- base64 benchmark: `zig build bench-base64 -Doracles` times base 64 encoding and decoding by
  stdx, with its fast paths and without, Rust's `base64` crate 0.23.1, Go's encoding/base64 and
  Zig's std.base64, from 60 bytes to 1 MiB, every candidate interleaved in one run. It needs
  cargo and go on the path: a host without both builds every other program, and this step fails
  and says so. The `bench` workflow offers it.
- Log benchmark: `zig build bench-log -Doracles` times what a record of `log` costs the thread
  that logs it (`bench/log/log.zig`, decision 91). Decision 91's loop decodes the 16 KiB HTTP
  bodies with gzip and logs a record after each body. The strategies are no call, the level off, a
  capture with a drain thread that pauses 1 ms or 100 µs, and a logger with a writer: into a
  buffer, with a `write` to /dev/null of each record, and into a buffer of 4 KiB with a `write`
  when the buffer is full. Then `std.fmt.bufPrint` and `std.log`'s default `logFn`. It then times
  one record of each strategy alone. It times a capture while a drain thread on another core empties
  the ring, with the drain thread's CPU time for each record (`bench/log/log_drained.zig`). Then
  it times claims L1 to L4 each off against all on, in logfmt and JSON. Claim L4 also runs with
  the corpus's text files as values. Last, it traces a capture, a writer into a buffer, a writer
  that flushes each record, one that flushes when full and `std.log` under a steady load, a burst
  and the steady load again, for the demo (`bench/log/log_trace.zig`). `bench/run.sh` pins it to two cores, and on Linux the drain thread
  takes the second. The `bench` workflow offers it.
- Trace benchmark: `zig build bench-trace -Doracles` times what a span of `trace` costs the thread
  that makes it (`bench/trace/trace.zig`, decision 100): with no storage, of a trace that is not
  sampled, with no attribute and with 4, beside a capture of `log` with the same values and beside
  the two reads of the clock that a program makes for a span. It then times the drain, with the
  bytes of a span in the ring and in the request. It reads no corpus. The `bench` workflow offers it.
- Template benchmark: `zig build bench-template -Doracles` times what `template` takes to write three
  pages (`bench/template/template.zig`, decision 102): a table of 1000 rows, a text of 64 KiB, and a
  page of 1 KB as a shop shows it. Beside it stand askama, MiniJinja and Handlebars in Rust, Go's
  html/template, templ and quicktemplate, zt, zmpl and ztl in Zig, `std.Io.Writer.print` with a scalar
  escape, and one copy of the finished page. Each library must write the page that stdx writes before
  it is timed. It needs cargo and go on the path, and reads no corpus. After a change to
  `bench/template/go/pages.templ` or `pages_quick.qtpl`, run `templ generate` 0.3.1118 and `qtc
  -skipLineComments -file pages_quick.qtpl` 1.8.0 there, and commit what they write. The `bench`
  workflow offers it.
- TOML suite: `zig build toml-suite -Doracles` gives the 720 documents of toml-test to `toml`
  (`tools/differential/toml_suite.zig`, decision 105). Each valid one must give the values that the
  suite names, and each invalid one must be refused. It pins both counts.
- TOML benchmark: `zig build bench-toml -Doracles` times the parse of nine documents
  (`bench/toml/toml.zig`, decision 105) beside nine parsers in C, C++, Rust, Go and Zig. Each parser
  must take a document before it is timed. It needs cargo and go on the path. The `bench` workflow
  offers it.
- XML suite: `zig build xml-suite -Doracles` runs the W3C's conformance suite over `xml`
  (`tools/differential/xml_suite.zig`, decision 109). Each document must be taken or refused as the suite says,
  and give the suite's output where it names one. It pins the count of each kind of answer.
- XML benchmark: `zig build bench-xml -Doracles` times the parse of seven documents (`bench/xml/xml.zig`,
  decision 109) beside six parsers in C, C++ and Rust. It then times the encoder beside the writers of quick-xml and
  libxml2 (`bench/xml/xml_writer.zig`, decision 111). It needs cargo on the path. The `bench` workflow offers it.
- CI: `tools/ci.sh [report.md [part]]` runs every check above that needs no fixed machine, builds
  every program with `zig build -Doracles`, and writes the report. With a part, it runs that part's
  checks alone, and `tools/ci.sh --parts` lists the parts. `.github/workflows/main.yml` runs each part
  in a job of its own on each push to main and on each pull request, on Linux on x86-64 and aarch64
  (decisions 19 and 26). The part `native` runs the unit tests and
  the short fuzz pass, built for the runner's own CPU, and a pull request does not run it. The other parts
  build for the CPU that `STDX_CPU` names, which `tools/ci.sh` sets on Linux. There are two exceptions: a
  program that states a CPU of its own, and `differential-checksum`, which needs the CPU that Zig finds. A
  pull request starts from the newest Zig cache of main. Decision 19 as amended says what it skips. The lint refuses `std.testing.random_seed` in `src/`, because `tools/ci.sh` fixes that seed. No job runs on
  macOS, so a person runs `tools/ci.sh` on a Mac before each release. `tools/install_zig.sh` installs Zig 0.16.0 there, checked against a pinned SHA-256, and
  `tools/install_lean.sh` Lean 4.34.0 on the x86-64 Linux runner, where the Lean proofs run.
- Charts: each release draws them (decision 85 as amended on 2026-11-26). On each release tag,
  and when a person names a tag in its `release` input, the `bench` workflow runs every job that
  `bench/charts.txt` names: each benchmark on both runners, regex 18 times
  (`tools/bench_release.py`). `tools/charts_release.py` then draws each chart with
  `tools/charts.py`, `tools/charts_wide.py`, `tools/charts_log.py`, `tools/charts_trace.py` and
  `tools/charts_template.py`,
  compares it with the
  previous release's archive of reports, which `tools/charts_release.sh previous` takes from that
  release, and marks each row 5% or more faster or slower where both ran on one CPU model
  (`tools/chart_change.py`), as connect-zig does. The log chart compares two releases with one Zig
  version too. The trace chart compares none, since no other library runs in its jobs
  (decision 100). `tools/charts_release.sh publish` attaches the charts, a page of verdicts and
  the reports to the release, writes them to the branch `charts`, and adds the counts to the
  release's notes. The release opens with the notes of `docs/releases/<tag>.md`. With `release`,
  the `reports` input names an earlier run for that tag: no job measures, and `charts` draws that
  run's reports again, as when its charts job failed. Where the previous release holds no archive,
  a job's `base-report.md` that names that release's commit stands in for it. Each page on main
  shows each chart from that branch and gives no count of it: `python3 tools/chart_docs.py` writes
  each image and `--check` fails where a page differs (decision 88). `python3 tools/charts.py
  <chart> <out.svg> <report>...` draws one chart from a run's reports. The first line under each
  chart's title names the version and the commit it measured, as `stdx v0.6.0, commit 0dd2e97`,
  from each report's row `Version`, which `bench/version.sh` writes, or else from the release
  drawn; a chart with no version exits (decision 85 as amended on 2026-12-04). `tools/ci.sh` runs
  `--check` and the tests of each of these tools.
- Animated pictures: the README of `log` shows eleven GIFs from the folder `media/` of the branch
  `charts`, each in the section that it shows, and main holds no GIF (decision 88 as amended on
  2026-12-07 and on 2026-12-08). The tests of `src/log/examples/demo.zig` require the bytes of each
  record of each picture, except the picture of `std.log`. `tools/consumer/std_log_picture.zig`
  requires those, since its root sets the `logFn`, and `zig build readme-check` runs it. `python3
  tools/log_picture.py` writes a HyperFrames project for each picture in `tools/log_picture/<name>/`
  from those bytes. `--check` fails where a file of a project differs, or where the README does not
  show a picture in its section. HyperFrames renders each GIF, and `tools/charts_release.sh media
  <file>...` adds the GIFs to `media/` with a push that is no force push. `publish` keeps `media/`
  of the branch's last commit. `tools/ci.sh` runs `--check` and the tests of the tool.
- The race of `log`: a twelfth GIF in "Capture and drain" replays the trace of
  `bench/results/2026-12-08-log-v0.9.0-x86_64.md`, the report of a hosted runner for v0.9.0
  (decision 91 as amended on 2026-12-07). `python3 tools/log_race.py` writes its project in
  `tools/log_race/`, and computes each frame from the trace. `--check` and the tests run in
  `tools/ci.sh`, and the GIF goes to `media/` as the other eleven do.
- README examples: `zig build readme-check` builds `tools/consumer/`, a project of its own that
  depends on this tree the way the README says, with a nested `zig build`, and runs its programs.
  Two of them are the tests of `src/log/examples/server.zig` and of
  `src/rate_limit/examples/server.zig`, which the project builds from this tree. Another, `std_log.zig`, sets `stdx.log.std_log_fn` as the `logFn` of its `std_options`,
  and requires the records of the messages of `std.log`, without a ring and with one. The step
  then requires every Zig block of README.md, and of each module's README, to be an excerpt of that
  project's `build.zig`, `main.zig`, `crypto.zig`, `std_log.zig` or `trace.zig`, or of a `server.zig`
  (`tools/readme_examples.zig`). Each ```text block must be whole lines of one string of those
  files, as Zig decodes it, with `ESC` for the byte 0x1B. The project's program over
  `stdx.crypto` depends on stdx with `.crypto = true`, and the nested build reads this tree's
  `zig-pkg` through `--system` for chapulin. It requires the README to link each module's README,
  and each module that the module `stdx` names to have one (decision 88). The nested build writes
  no `zig-pkg` into `tools/`.
- Connection limits: `sudo tools/connections_check.sh` loads `src/rate_limit/connections.nft` in a network
  namespace of Linux and opens real connections to it from another one (decision 106). The counts must be
  those that the file states, over IPv4, and over IPv6 where the kernel has it. `tools/ci.sh` runs it
  where nft and `sudo` are.
- Coverage: `zig build coverage` builds every module's tests in Debug with LLVM and runs them under
  kcov 43 through pepegrillo's coverage engine (`tools/coverage.zig`), then prints each module's
  share of lines run and the total. It needs Linux and kcov. The `coverage` job of
  `.github/workflows/main.yml` runs it, and on main writes the total to the `badges` branch,
  which the README's badge reads (decision 84).
- Guide: `zig build guide` installs pepegrillo's guides, at the commit `build.zig.zon` pins, to
  `zig-out/docs/`: `performance/`, the method every performance change follows, whose first page
  is `performance.md`, and `api.md`, the rules for a public API.
- Format: `zig fmt --check build.zig bench build src tools`, or `zig build fmt`.
- Before each push: `zig build pre-push` runs the format check and the lint. The hook runs it once the
  commit messages pass.
- Commit messages: `zig build hooks` once after cloning points `core.hooksPath` at `.githooks`;
  `zig build lint-commits` checks `origin/main..HEAD`; `zig build install-commit-lint` installs the
  linter the hook runs. `.githooks/pre-push` is a copy of pepegrillo's `hooks/pre-push`, and
  `zig build test` fails when the two differ.
- RFCs, specifications and data: `cd docs/rfcs && shasum -a 256 -c SHA256SUMS`, and the same in
  `docs/specs` and in `tools/unicode/ucd`.
- Linux: Zig 0.16 fails to fetch a zip package on a machine whose global cache has no `tmp`
  directory. `tools/install_zig.sh` creates it; on a fresh Linux machine without that script, run
  `mkdir -p ~/.cache/zig/tmp` before the first `-Doracles` build.
- Packages: `tools/fetch_packages.sh` fetches every package, lazy ones included, retrying with
  growing pauses; `tools/ci.sh` and `bench/run.sh` run it first, because the corpus hosts drop
  connections and answer 500 now and then. `tools/prune_packages.sh <build.zig.zon>...` deletes
  from `zig-pkg` every entry that is not a package those files name, directly or through a named
  package. The workflows run it before they keep a new entry of `zig-pkg`, which holds packages alone,
  since Zig's global cache stays outside `zig-pkg`; `tools/ci.sh` runs
  `tools/prune_packages_check.sh`, its check.
- Tooling: the first build on a machine fetches pepegrillo. A bump is `zig fetch
  --save=pepegrillo git+https://github.com/c4milo/pepegrillo#<commit>`; confirm `.lazy = true`
  survives it and copy the new hook. `zig build --fork=<pepegrillo checkout>` builds against a
  local pepegrillo instead of the pinned commit.

## Where the work stands

Progress is not tracked here. Open work, what comes next, and who does what are GitHub
issues at `https://github.com/c4milo/stdx/issues`. A check met is recorded once, in its step's
entry in design §8, with what was run, on what, and what it printed. Rulings are numbered in
docs/decisions.md. This file holds rules only.
