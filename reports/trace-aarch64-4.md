# bench-trace

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |

## One span on the thread that makes it, ns

The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| no call | 0.3 ± 0.1% |
| a tracer with no storage | 4.1 ± 2.3% |
| a span of a trace that is not sampled | 4.3 ± 0.5% |
| a child span, no attributes | 11.0 ± 0.1% |
| a span that starts a trace, no attributes | 12.0 ± 0.6% |
| a child span, 4 attributes and a constant one | 16.2 ± 0.3% |
| a capture of `stdx.log`, 4 fields | 7.0 ± 0.2% |
| two reads of the clock alone | 473.6 ± 0.2% |
| a child span, 4 attributes, and its two reads of the clock | 492.0 ± 0.1% |

## One span on the thread that encodes it, ns

One `Batch` takes 4096 spans.

| Spans | ns | Bytes in the ring | Bytes in the request |
| --- | --- | --- | --- |
| a child span, no attributes | 20.1 ± 0.6% | 72 | 76 |
| a child span, 4 attributes and a constant one | 66.8 ± 0.7% | 104 | 174 |

## One span in a program that links libc, ns

libc reads the clock with no system call. The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| two reads of the clock alone | 72.9 ± 0.2% |
| a child span, 4 attributes, and its two reads of the clock | 84.1 ± 0.1% |
