# bench-trace

| Field | Value |
|---|---|
| Commit | 5afee024 |
| Version | v0.13.0+14 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51395923973 |
| Date | 2026-12-23 |

## One span on the thread that makes it, ns

The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| no call | 0.4 ± 21.1% |
| a tracer with no storage | 4.4 ± 1.1% |
| a span of a trace that is not sampled | 4.4 ± 0.8% |
| a child span, no attributes | 9.8 ± 0.2% |
| a span that starts a trace, no attributes | 10.4 ± 0.2% |
| a child span, 4 attributes and a constant one | 14.3 ± 1.3% |
| a capture of `stdx.log`, 4 fields | 6.9 ± 2.8% |
| two reads of the clock alone | 318.6 ± 0.1% |
| a child span, 4 attributes, and its two reads of the clock | 324.2 ± 0.3% |

## One span on the thread that encodes it, ns

One `Batch` takes 4096 spans.

| Spans | ns | Bytes in the ring | Bytes in the request |
| --- | --- | --- | --- |
| a child span, no attributes | 16.0 ± 0.2% | 72 | 76 |
| a child span, 4 attributes and a constant one | 50.1 ± 0.3% | 104 | 174 |

## One span in a program that links libc, ns

libc reads the clock with no system call. The start and the end of 4096 spans a run, with nothing between them. No span drops, and no thread drains the ring.

| Strategy | ns |
| --- | --- |
| two reads of the clock alone | 61.0 ± 0.1% |
| a child span, 4 attributes, and its two reads of the clock | 79.4 ± 0.1% |
