# bench-trace

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |

## One span on the thread that makes it, ns

The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| no call | 0.3 ± 2.3% |
| a tracer with no storage | 3.9 ± 2.3% |
| a span of a trace that is not sampled | 3.9 ± 1.7% |
| a child span, no attributes | 10.6 ± 2.6% |
| a span that starts a trace, no attributes | 11.7 ± 1.6% |
| a child span, 4 attributes and a constant one | 19.3 ± 2.7% |
| a capture of `stdx.log`, 4 fields | 8.6 ± 1.9% |
| two reads of the clock alone | 57.4 ± 1.7% |
| a child span, 4 attributes, and its two reads of the clock | 67.6 ± 1.3% |

## One span on the thread that encodes it, ns

One `Batch` takes 4096 spans.

| Spans | ns | Bytes in the ring | Bytes in the request |
| --- | --- | --- | --- |
| a child span, no attributes | 19.9 ± 1.8% | 72 | 76 |
| a child span, 4 attributes and a constant one | 57.2 ± 5.9% | 104 | 174 |

## One span in a program that links libc, ns

libc reads the clock with no system call. The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| two reads of the clock alone | 60.0 ± 2.5% |
| a child span, 4 attributes, and its two reads of the clock | 67.8 ± 1.2% |
