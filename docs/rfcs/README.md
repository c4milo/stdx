# RFCs

These are the plain-text RFCs stdx is written from, unmodified. CLAUDE.md non-negotiable 5 says to
read the RFCs themselves rather than a summary or another implementation's source; these copies
are what that sentence points at, so every reader works from the same bytes.

`SHA256SUMS` records each file's checksum. Check that nothing was edited with:

```bash
cd docs/rfcs && shasum -a 256 -c SHA256SUMS
```

## Where each copy came from

- RFC 1950, 1951 and 1952 were copied on 2026-09-25 from colibri's `docs/rfcs/compression/`,
  which took them from `https://www.rfc-editor.org/rfc/rfcNNNN.txt` the same day. Their SHA-256
  sums equal the sums in colibri's `docs/rfcs/SHA256SUMS`.
- RFC 7932, 9841, 8878 and 9659 were downloaded on 2026-09-25 from
  `https://www.rfc-editor.org/rfc/rfcNNNN.txt`.
- RFC 8259, 7464 and 3629 were downloaded on 2026-09-28 from
  `https://www.rfc-editor.org/rfc/rfcNNNN.txt`, for the `json` module (decision 27).
- RFC 4648 was downloaded on 2026-11-09 from `https://www.rfc-editor.org/rfc/rfc4648.txt`, for
  the `base64` module (decision 68).
- RFC 9485 was downloaded on 2026-11-21 from `https://www.rfc-editor.org/rfc/rfc9485.txt`, for
  the `regex` module (decision 86).
- RFC 9260 and 7143 were downloaded on 2026-12-16 from `https://www.rfc-editor.org/rfc/rfcNNNN.txt`,
  for CRC-32C in the `hash` module (decision 96).
- RFC 9562 was downloaded on 2026-12-23 from `https://www.rfc-editor.org/rfc/rfc9562.txt`, for
  the `uuid` module (decision 99).
- RFC 4291 was copied on 2026-12-25 from cocuyo's `docs/rfcs/`, for the `rate_limit` module (decision 106).
  Its SHA-256 sum equals the one in cocuyo's `docs/rfcs/SHA256SUMS`.

## Later revisions

On 2026-09-25, `https://www.rfc-editor.org/rfc/rfcNNNN.json` named no RFC that obsoletes any of the
seven, and on 2026-09-28 none that obsoletes or updates RFC 8259, 7464 or 3629. Two are updated by
another RFC in this directory, and a check that exists because of the update cites the update:

- RFC 7932 is updated by RFC 9841.
- RFC 8878 is updated by RFC 9659. RFC 8878 obsoletes RFC 8478, which stdx never reads or cites.

On 2026-11-09, `https://www.rfc-editor.org/rfc/rfc4648.json` named no RFC that obsoletes or
updates RFC 4648. RFC 4648 obsoletes RFC 3548, which stdx never reads or cites.

On 2026-11-21, `https://www.rfc-editor.org/rfc/rfc9485.json` named no RFC that obsoletes or
updates RFC 9485, and RFC 9485 obsoletes none.

On 2026-12-16, `https://www.rfc-editor.org/rfc/rfcNNNN.json` named no RFC that obsoletes or
updates RFC 9260 or 7143. RFC 9260 obsoletes RFC 4960, and RFC 7143 obsoletes RFC 3720. stdx
never reads or cites either.

On 2026-12-23, `https://www.rfc-editor.org/rfc/rfc9562.json` named no RFC that obsoletes or
updates RFC 9562. RFC 9562 obsoletes RFC 4122, which stdx never reads or cites.

RFC 8259 obsoletes RFC 7159, which RFC 7464 cites for its JSON-text. stdx reads that JSON-text as
RFC 8259 defines it.

Check again before relying on a section, and record a new revision here.

## Errata

An erratum is not part of the RFC, so it is not copied here. The ones that change what a decoder
or encoder does are listed below, as the RFC Editor's errata pages showed them on 2026-09-25. A
check that follows an erratum cites the RFC section and names the erratum in the same comment.
Read the erratum at its URL before implementing the section it corrects.

| RFC | Erratum | Status | Section | What it corrects |
|---|---|---|---|---|
| 8878 | [6441](https://www.rfc-editor.org/errata/eid6441) | Verified | Appendix A | Duplicate all-zero rows in the decoding tables of the default distributions |
| 8878 | [6442](https://www.rfc-editor.org/errata/eid6442) | Verified | 3.1.1.5 | One `offset_value` in Table 18 |
| 8878 | [7297](https://www.rfc-editor.org/errata/eid7297) | Verified | 3.1.1.3.1.1 | The value ranges of Regenerated_Size and Compressed_Size in four-stream mode |
| 8878 | [8085](https://www.rfc-editor.org/errata/eid8085) | Reported | 3.1.1.5 | Table 18 again, overlapping 6442 |
| 8878 | [8195](https://www.rfc-editor.org/errata/eid8195) | Reported | 4.2.2 | The example symbol codes and bitstream |
| 7932 | [6977](https://www.rfc-editor.org/errata/eid6977) | Reported | 9.3 | Block switch bookkeeping when the distance code is implicitly 0 |
| 1951 | [7764](https://www.rfc-editor.org/errata/eid7764) | Reported | 3.2.5 | The bit order of extra bits |
| 1951 | [8429](https://www.rfc-editor.org/errata/eid8429) | Reported | 3.2.7 | Wording of the single distance code of length zero |

A reported erratum has not been verified by the RFC's stream. Where one disagrees with the RFC
text, stdx follows the text and records the case in the differential checks' verdicts (decision
15), so the oracles decide nothing on their own.

RFC 8259's two verified technical errata change nothing the `json` module does, as the RFC Editor's
pages showed them on 2026-09-28: [7600](https://www.rfc-editor.org/errata/eid7600) corrects §6's
prose on leading zeros to what its grammar already says, and
[7603](https://www.rfc-editor.org/errata/eid7603) calls a string's contents code points rather than
characters, since the grammar lets an escape name a lone surrogate (§8.2), which the decoder
refuses (decision 27). RFC 7464's are editorial, and RFC 3629 has none.

RFC 4648's errata change nothing the `base64` module does, as the RFC Editor's page showed them on
2026-11-09. Four are verified and editorial. [4889](https://www.rfc-editor.org/errata/eid4889) is
reported against §6, base 32, which stdx does not implement.
[8669](https://www.rfc-editor.org/errata/eid8669) is reported against §4. It states the bit order
§4 already implies: the most significant bit of the first octet first.

RFC 9485's errata change nothing the `regex` module does, as the RFC Editor's page showed them on
2026-11-21. [7990](https://www.rfc-editor.org/errata/eid7990) and
[8505](https://www.rfc-editor.org/errata/eid8505) are reported against §5.1's table of substitutes
for multi-character escapes. §5 is not normative, and the module's `\s`, `\d` and `\w` are RE2's
ASCII classes (decision 86), which that table does not define.

RFC 9260's errata change nothing the `hash` module does, as the RFC Editor's page showed them on
2026-12-16. None of its nine errata is against §6.8 or Appendix A, and none names the CRC32c
checksum. RFC 7143 has no errata.

RFC 9562's two errata change nothing the `uuid` module does, as a stored copy of the RFC Editor's
page showed them on 2026-12-23. [7929](https://www.rfc-editor.org/errata/eid7929) is verified
against §B.2, an example of version 8, which stdx does not make.
[7931](https://www.rfc-editor.org/errata/eid7931) is reported and editorial.

## Compression

| RFC | Title | What stdx uses it for |
|---|---|---|
| [1951](rfc1951.txt) | DEFLATE Compressed Data Format Specification version 1.3 | `deflate`, and the stream inside both containers |
| [1950](rfc1950.txt) | ZLIB Compressed Data Format Specification version 3.3 | `zlib`, and the Adler-32 check in `checksum`. HTTP's `deflate` coding is this format |
| [1952](rfc1952.txt) | GZIP file format specification version 4.3 | `gzip`, and the CRC-32 check in `checksum` |
| [8878](rfc8878.txt) | Zstandard Compression and the 'application/zstd' Media Type | `zstd`. Its Content_Checksum is XXH64, which the RFC defines by reference only (decision 18) |
| [9659](rfc9659.txt) | Window Sizing for Zstandard Content Encoding | The `zstd` HTTP coding's window of 8 MB (decision 12) |
| [7932](rfc7932.txt) | Brotli Compressed Data Format | `brotli`, its static dictionary (Appendix A) and its CRC-32 check values (Appendix C) |
| [9841](rfc9841.txt) | Shared Brotli Compressed Data Format | Read to refuse its large-window signature by name; out of version one otherwise (decision 13) |

## JSON

| RFC | Title | What stdx uses it for |
|---|---|---|
| [8259](rfc8259.txt) | The JavaScript Object Notation (JSON) Data Interchange Format | `json`: the grammar the decoder follows and the encoder writes (§2 to §7), UTF-8 (§8.1), and the limits a parser may set (§9) |
| [7464](rfc7464.txt) | JavaScript Object Notation (JSON) Text Sequences | `json`'s sequence framing: RS before each text and LF after it (§2.2), and how a parser finds each text (§2.1, §2.4) |
| [3629](rfc3629.txt) | UTF-8, a transformation format of ISO 10646 | The UTF-8 every name and string must be (§4), and the surrogates it cannot hold (§3) |

RFC 9110 §8.4 defines the HTTP content codings these formats serve. stdx makes no check that RFC
9110 demands, so it is not copied here; colibri keeps a copy.

## Base encodings

| RFC | Title | What stdx uses it for |
|---|---|---|
| [4648](rfc4648.txt) | The Base16, Base32, and Base64 Data Encodings | `base64`: base 64 (§4), its URL and filename safe alphabet (§5), padding (§3.2), the octets a decoder refuses (§3.3) and the canonical text (§3.5) |

## Checksums

| RFC | Title | What stdx uses it for |
|---|---|---|
| [9260](rfc9260.txt) | Stream Control Transmission Protocol | CRC-32C in `hash`: the CRC32c checksum (§6.8), and the sample code and table of Appendix A, which the oracle compiles |
| [7143](rfc7143.txt) | Internet Small Computer System Interface (iSCSI) Protocol (Consolidated) | CRC-32C in `hash`: the generator polynomial and the remainder (§13.1), and the digests of Appendix A.4 |

## Regular expressions

| RFC | Title | What stdx uses it for |
|---|---|---|
| [9485](rfc9485.txt) | I-Regexp: An Interoperable Regular Expression Format | `regex`: the grammar every pattern is held to (§3), with the forms decision 86 adds, and the limits an implementation may set on range quantifiers (§8). RFC 3629 above is the UTF-8 of a pattern and of a text |

## XML

The W3C's specifications of XML are in [`docs/specs/xml/`](../specs/README.md). `rfc2781.txt` was copied on
2026-12-29 from version 20230121-1 of Debian's package `doc-rfc-informational`. The copies of RFC 3629, RFC 1951
and RFC 1952 in Debian's packages have the SHA-256 sums that `SHA256SUMS` records.

| RFC | Title | What stdx uses it for |
|---|---|---|
| [2781](rfc2781.txt) | UTF-16, an encoding of ISO 10646 | `xml`: the byte order mark (§3.2) and the pairs of surrogates (§2.1, §2.2) of a document in UTF-16 |

## Identifiers

| RFC | Title | What stdx uses it for |
|---|---|---|
| [9562](rfc9562.txt) | Universally Unique IDentifiers (UUIDs) | `uuid`: the text and the byte order (§4), the variant (§4.1), version 7 (§5.7) with its fraction of a millisecond (§6.2, method 3), the nil UUID (§5.9) and the example of §A.6 |
