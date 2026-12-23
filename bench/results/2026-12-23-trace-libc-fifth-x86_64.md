# bench-trace

| Field | Value |
|---|---|
| Commit | 5afee024 |
| Version | v0.13.0+14 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51395928405 |
| Date | 2026-12-23 |

## One span on the thread that makes it, ns

The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| no call | 0.2 ± 3.8% |
| a tracer with no storage | 2.3 ± 8.0% |
| a span of a trace that is not sampled | 2.3 ± 7.5% |
| a child span, no attributes | 6.1 ± 7.3% |
| a span that starts a trace, no attributes | 8.1 ± 8.7% |
| a child span, 4 attributes and a constant one | 10.1 ± 9.5% |
| a capture of `stdx.log`, 4 fields | 4.0 ± 6.8% |
| two reads of the clock alone | 47.8 ± 4.3% |
| a child span, 4 attributes, and its two reads of the clock | 54.7 ± 5.2% |

## One span on the thread that encodes it, ns

One `Batch` takes 4096 spans.

| Spans | ns | Bytes in the ring | Bytes in the request |
| --- | --- | --- | --- |
| a child span, no attributes | 12.8 ± 2.0% | 72 | 76 |
| a child span, 4 attributes and a constant one | 39.1 ± 10.2% | 104 | 174 |

## One span in a program that links libc, ns

libc reads the clock with no system call. The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| two reads of the clock alone | 48.1 ± 5.5% |
| a child span, 4 attributes, and its two reads of the clock | 52.7 ± 6.1% |
