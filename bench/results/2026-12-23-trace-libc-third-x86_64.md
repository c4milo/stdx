# bench-trace

| Field | Value |
|---|---|
| Commit | 5afee024 |
| Version | v0.13.0+14 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51395920127 |
| Date | 2026-12-23 |

## One span on the thread that makes it, ns

The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| no call | 0.3 ± 1.2% |
| a tracer with no storage | 5.0 ± 0.3% |
| a span of a trace that is not sampled | 5.0 ± 0.3% |
| a child span, no attributes | 11.7 ± 0.3% |
| a span that starts a trace, no attributes | 15.3 ± 1.4% |
| a child span, 4 attributes and a constant one | 19.8 ± 0.4% |
| a capture of `stdx.log`, 4 fields | 8.2 ± 0.4% |
| two reads of the clock alone | 70.4 ± 0.1% |
| a child span, 4 attributes, and its two reads of the clock | 87.9 ± 0.2% |

## One span on the thread that encodes it, ns

One `Batch` takes 4096 spans.

| Spans | ns | Bytes in the ring | Bytes in the request |
| --- | --- | --- | --- |
| a child span, no attributes | 24.2 ± 1.8% | 72 | 76 |
| a child span, 4 attributes and a constant one | 78.1 ± 0.6% | 104 | 174 |

## One span in a program that links libc, ns

libc reads the clock with no system call. The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| two reads of the clock alone | 72.1 ± 1.1% |
| a child span, 4 attributes, and its two reads of the clock | 79.3 ± 0.9% |
