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
| no call | 0.3 ± 0.7% |
| a tracer with no storage | 4.0 ± 1.3% |
| a span of a trace that is not sampled | 4.0 ± 0.7% |
| a child span, no attributes | 11.2 ± 1.0% |
| a span that starts a trace, no attributes | 12.1 ± 1.3% |
| a child span, 4 attributes and a constant one | 20.2 ± 1.4% |
| a capture of `stdx.log`, 4 fields | 9.2 ± 0.5% |
| two reads of the clock alone | 59.5 ± 1.0% |
| a child span, 4 attributes, and its two reads of the clock | 70.1 ± 0.8% |

## One span on the thread that encodes it, ns

One `Batch` takes 4096 spans.

| Spans | ns | Bytes in the ring | Bytes in the request |
| --- | --- | --- | --- |
| a child span, no attributes | 20.9 ± 1.4% | 72 | 76 |
| a child span, 4 attributes and a constant one | 59.3 ± 2.3% | 104 | 174 |

## One span in a program that links libc, ns

libc reads the clock with no system call. The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| two reads of the clock alone | 61.9 ± 0.6% |
| a child span, 4 attributes, and its two reads of the clock | 69.4 ± 0.6% |
