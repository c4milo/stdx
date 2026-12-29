//! stdx: Zig's standard library, extended. It groups its modules by what they do, as `std`
//! groups its own: `std.compress` and `stdx.compress`, `std.hash` and `stdx.hash`,
//! `std.unicode` and `stdx.unicode` (decision 6 as amended on 2026-11-22). `stdx.encoding` holds
//! JSON, base 64, TOML and XML, as Go's `encoding` does (decision 6 as amended on 2026-11-25). `stdx.crypto`
//! is chapulin's cryptography, for a dependent that passes `.crypto = true` (decision 87).
//!
//! ```zig
//! const stdx = @import("stdx");
//! var decoder: stdx.compress.gzip.Decoder = undefined;
//! const crc = stdx.hash.crc32(.table, 0, "octets");
//! ```
//!
//! Each name below is a module of its own, which the build gives this root, so a codec still
//! reaches no module that the graph of design §3 does not give it. Every module is also exported
//! under its own name, so a program may import one alone.

/// Compression, each with an encoder and a decoder: DEFLATE (RFC 1951) with its zlib (RFC 1950)
/// and gzip (RFC 1952) containers, Zstandard (RFC 8878) and brotli (RFC 7932).
pub const compress = struct {
    pub const deflate = @import("deflate");
    pub const zlib = @import("zlib");
    pub const gzip = @import("gzip");
    pub const zstd = @import("zstd");
    pub const brotli = @import("brotli");
};

/// Checksums: CRC-32 (RFC 1952 §8), Adler-32 (RFC 1950 §9) and XXH64 (RFC 8878 §3.1.1), each on
/// the fastest path the caller's CPU runs.
pub const hash = @import("hash");

/// Unicode: the general categories, scripts and simple case folding of Unicode 17.0.0, and UTF-8
/// (RFC 3629) as `stdx.unicode.utf8`, which `json` and `regex` read through.
pub const unicode = @import("unicode");

/// Encodings of data as text: JSON (RFC 8259) with JSON text sequences (RFC 7464), base 64 (RFC
/// 4648 §4 and §5), TOML and XML. Go groups its own the same way, in `encoding/` (decision 6 as
/// amended on 2026-11-25).
pub const encoding = struct {
    pub const json = @import("json");
    pub const base64 = @import("base64");
    pub const toml = @import("toml");
    pub const xml = @import("xml");
};

/// Regular expressions matched in time linear in the text: RFC 9485's grammar and RE2's forms
/// (decision 86).
pub const regex = @import("regex");

/// The records of a structured log: a level, a comptime message and fields, written in logfmt,
/// as `std` names `std.log` (decision 91).
pub const log = @import("log");

/// OpenTelemetry spans: a thread copies each finished span into a ring of its own, and a batch
/// encodes the spans as the body of an OTLP request (decision 100).
pub const trace = @import("trace");

/// UUIDs (RFC 9562): a new one of version 7, from the caller's clock and random bytes, and the text
/// of any (decision 99).
pub const uuid = @import("uuid");

/// Pages of HTML from template files, which the compiler turns into the copies, branches and loops
/// that write them (decision 102).
pub const template = @import("template");

/// Two checks for a struct that a program writes as its bytes in memory: no padding, and reserved bytes
/// that are zero (decision 103).
pub const bytes = @import("bytes");

/// How often each network may ask a server for something: a stock of permits for each, in a table of a
/// fixed size (decision 106).
pub const rate_limit = @import("rate_limit");

/// What the CPU a program runs on offers, read once when the program starts: `CpuFeatures`, which
/// a program passes to each codec's `init` and to `crypto.init`, and the read and the set of a
/// thread's data-independent timing. It also holds the `memset` a program exports (decisions 21,
/// 40 and 41). Outside `platform`, only a test of stdx calls `CpuFeatures.detect` (invariant 14).
pub const platform = @import("platform");

/// What every codec shares: the checked reader and writer, and a streaming call's statuses
/// (decision 11).
pub const codec = @import("codec");

/// What a test shares with stdx's own tests, as `std.testing` holds what Zig's tests share:
/// `fuzz_input`, which writes the corpus of a fuzz property in the form `std.testing.Smith` reads.
/// Only tests call it, and no library code of stdx does (decision 90 as amended on 2026-12-04).
pub const testing = struct {
    pub const fuzz_input = @import("fuzz_input");
};

/// Cryptography: chapulin's TLS 1.3 sessions over TCP and QUIC, JSON Web Signatures, DNSSEC and
/// SCRAM's hashes, through chapulin's Zig module (decision 87). A dependent passes `.crypto =
/// true` to stdx's dependency to have it, and a build without it fetches no chapulin.
pub const crypto = if (options.crypto) @import("crypto") else @compileError("stdx.crypto needs chapulin: pass .crypto = true to stdx's dependency (decision 87)");

comptime {
    // A build with `.crypto = true` links chapulin's objects into every program that imports
    // stdx, and their C calls `ch_assert_fail`. chapulin's module exports it from a comptime block
    // that runs only when something references the module, so this reference keeps the hook in a
    // program that names no `stdx.crypto` (decision 87 as amended).
    if (options.crypto) _ = crypto;
}

const std = @import("std");
const options = @import("stdx_options");

test "each category names its modules" {
    const categories = .{ compress, encoding, unicode, testing };
    inline for (categories) |category| {
        try std.testing.expect(@typeInfo(category).@"struct".decls.len > 0);
    }
    try std.testing.expect(@hasDecl(compress.gzip, "Decoder"));
    try std.testing.expect(@hasDecl(encoding.json, "TextReader"));
    try std.testing.expect(@hasDecl(encoding.base64, "Encoder"));
    try std.testing.expect(@hasDecl(encoding.toml, "Parser"));
    try std.testing.expect(@hasDecl(encoding.xml, "Parser"));
    try std.testing.expect(@hasDecl(hash, "crc32"));
    try std.testing.expect(@hasDecl(unicode.utf8, "Validator"));
    try std.testing.expect(@hasDecl(unicode, "property"));
    try std.testing.expect(@hasDecl(regex, "Searcher"));
    try std.testing.expect(@hasDecl(log, "Logger"));
    try std.testing.expect(@hasDecl(trace, "Tracer"));
    try std.testing.expect(@hasDecl(uuid, "Uuid"));
    try std.testing.expect(@hasDecl(template, "Page"));
    try std.testing.expect(@hasDecl(bytes, "zeroed"));
    try std.testing.expect(@hasDecl(rate_limit, "PerNetwork"));
    try std.testing.expect(@hasDecl(platform, "CpuFeatures"));
    try std.testing.expect(@hasDecl(testing.fuzz_input, "slices"));
    try std.testing.expect(!@hasDecl(codec, "Features"));
    if (options.crypto) try std.testing.expect(@hasDecl(crypto, "jws"));
}
