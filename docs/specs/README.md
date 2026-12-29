# Specifications

These are the specifications stdx is written from that are not RFCs. They are unmodified, except for the links
in two files of `xml/`. Decision 100 reads
W3C Trace Context and the protobuf definitions of OpenTelemetry for `trace`. Decision 105 reads the
specification of TOML for `toml`. Decision 109 reads the W3C's specifications of XML for `xml`. Decision 18 rules
that XXH64 is read from xxHash's own specification document, because RFC 8878 §3.1.1 cites xxHash
by a URL and gives no algorithm. The copy here is what that decision points at, so every reader
works from the same octets.

`SHA256SUMS` records each file's checksum. Check that nothing was edited with:

```bash
cd docs/specs && shasum -a 256 -c SHA256SUMS
```

## Where each copy came from

- `xxhash_spec.md`, version 0.2.0 (29/06/23), was downloaded on 2026-09-26 from
  `https://raw.githubusercontent.com/Cyan4973/xxHash/d66a9cb6f223b1f15cceebee39bc07ed0bd4ad3d/doc/xxhash_spec.md`,
  the last commit to change it. The file at release v0.8.4 of github.com/Cyan4973/xxHash has the
  same SHA-256. Its notice allows copying it unmodified.
- `w3c/trace_context_header.md` is `spec/20-http_request_header_format.md` of
  `https://github.com/w3c/trace-context` at commit `acab820be9db7b3433668baa5cdd43f57f4c4be0`, copied
  on 2026-12-23. It is the part of Trace Context that defines `traceparent`. The W3C Software and
  Document License (`https://www.w3.org/copyright/software-license/`) allows copying it.
- `opentelemetry/common.proto`, `resource.proto`, `trace.proto` and `trace_service.proto` come from
  `https://github.com/open-telemetry/opentelemetry-proto` at commit
  `0373fe874d44dc914aff4d7e9bc1e064d4a10a50`, copied on 2026-12-23.
- `opentelemetry/tracestate-probability-sampling.md` is the file of that name in
  `https://github.com/open-telemetry/opentelemetry-specification` at commit
  `0600e6cfbf0b01174c853d478395bc1a099547fa`, copied on 2026-12-23.
- `opentelemetry/LICENSE` is the license of both repositories, Apache 2.0.
- `toml/toml.txt`, `toml/toml.abnf` and `toml/LICENSE` come from `https://github.com/toml-lang/toml`
  at commit `bcbbd1c1f03473ffe97b8bf26a0fc945efe2b4a1`, copied on 2026-12-24. They are version 1.1.0.
  Its license, MIT, allows copying it.
- `xml/` holds four specifications of the W3C, copied on 2026-12-29: XML 1.0 (Fifth Edition, 26 November
  2008), XML 1.1 (Second Edition, 16 August 2006), Namespaces in XML 1.0 (Third Edition, 8 December 2009) and
  Namespaces in XML 1.1 (Second Edition, 16 August 2006).
  They come from version 20110107-1 of Debian's package `w3-recs`. The first two are the XML source that the
  W3C publishes beside each page. The other two are its pages, where Debian changed some links to name its own
  files. The W3C's document license (`https://www.w3.org/copyright/document-license/`) allows copying them.

## What stdx uses

| Specification | What stdx uses it for |
|---|---|
| [xxhash_spec.md](xxhash_spec.md) | XXH64, in `checksum`: its "XXH64 Algorithm Description", steps 1 to 7. The document gives no test values, so design §8 step 10 checks stdx's XXH64 against libzstd's Content_Checksum, XXH64's low 32 bits with seed 0 (RFC 8878 §3.1.1) |
| [trace_context_header.md](w3c/trace_context_header.md) | `traceparent`, in `trace`: §3.2 of W3C Trace Context |
| [trace_service.proto](opentelemetry/trace_service.proto), [trace.proto](opentelemetry/trace.proto), [resource.proto](opentelemetry/resource.proto), [common.proto](opentelemetry/common.proto) | The request that `trace` writes: its messages, their field numbers and the rules in their comments |
| [tracestate-probability-sampling.md](opentelemetry/tracestate-probability-sampling.md) | The sampling of `trace`: the randomness value and the rejection threshold |
| [REC-xml-20081126.xml](xml/REC-xml-20081126.xml), [REC-xml11-20060816.xml](xml/REC-xml11-20060816.xml), [REC-xml-names-20091208.html](xml/REC-xml-names-20091208.html), [REC-xml-names11-20060816.html](xml/REC-xml-names11-20060816.html) | Each rule of `xml`, which cites it by its section, as `XML §2.4`, `XML 1.1 §2.11`, `XML Names §3` or `XML Names 1.1 §6.1` |
| [toml.md](toml/toml.txt), [toml.abnf](toml/toml.abnf) | Each rule of `toml`, which cites it by the name of its section, as `TOML §Keys` |
