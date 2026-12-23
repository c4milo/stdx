# stdx.platform

`stdx.platform` says what the CPU offers. A program reads it once when it starts
([decision 40](../../docs/decisions.md)).

## Use

```zig
const features = stdx.platform.CpuFeatures.detect();
```

Pass the value to each codec's `init`, to each searcher's options and to
[`stdx.crypto`](../crypto/README.md)'s `init`. It tells them which instructions the CPU has. stdx
keeps no copy of it, and no codec probes the CPU.

## What it holds

- `CpuFeatures.detect()`: the features that the fast paths of the codecs read
  ([decision 21](../../docs/decisions.md)), and the instructions that `stdx.crypto` runs: `aes`,
  `sha256`, `sha512`, `sha3`, `sve2`, `dit`, `vaes`, `avx512_ifma`, `bmi1` and `adx`, beside
  `pclmul`, `pmull`, `ssse3`, `sse4_1`, `sse4_2`, `avx2`, `avx512` and `bmi2`. Each of these fields is true
  where the CPU has the feature and false where it lacks it or nothing says. Detection makes no
  system call.
- `CpuFeatures.midr`: a `Midr`, the fields of MIDR_EL1 of the aarch64 core that detection ran
  on. A program tells one core from another by its implementer and part, as `stdx.crypto` tells an
  Arm Neoverse N2. It is null on x86-64, on macOS, and on Linux without HWCAP_CPUID. On a system
  with cores of more than one kind, it names the core where detection ran.
- `CpuFeatures.dit` on aarch64 Linux: AT_HWCAP's HWCAP_DIT, or a core that MIDR_EL1 names and
  stdx knows to implement FEAT_DIT. A hypervisor may hide the feature, as GitHub's arm64 runners
  hide it on their Neoverse N2 and Neoverse V3 cores, where PSTATE.DIT still works. The list
  holds those two cores, and a core joins it only with a probe of its own
  ([decision 40](../../docs/decisions.md) as amended a sixth and a seventh time).
- `data_independent_timing(features)`: whether the calling thread's timing is data-independent.
  On arm64 it is PSTATE.DIT, and false on a core whose features hold no FEAT_DIT. On x86-64 it is
  false, because only the operating system reads DOITM.
- `set_data_independent_timing(features, enabled)`: sets or clears the calling thread's PSTATE.DIT
  on arm64, and returns true. It returns false on x86-64, on another architecture, and on a core
  whose features hold no FEAT_DIT. A program calls it on each thread that runs code whose timing
  must not depend on a secret, such as `stdx.crypto`'s.
- `memset`: a vector `memset` that a program may export from its root on Linux under Zig 0.16,
  where `memset_applies` holds ([decision 41](../../docs/decisions.md)).
- `Clock`: the clock of Linux, read with no system call.

## Read the clock

Find the clock once, when the program starts, and copy the value to each thread:

```zig
const clock: stdx.platform.Clock = .find();
```

```zig
/// The nanoseconds of a clock that does not go back. The program calls `Clock.find` once, at start.
fn now(clock: stdx.platform.Clock, io: std.Io) u64 {
    return clock.read(.monotonic) orelse @intCast(std.Io.Clock.awake.now(io).nanoseconds);
}
```

- **Who needs it:** a program that links no libc and runs on arm64 Linux. The kernel maps a function
  that reads the clock into each process, in a library named the vDSO. The standard library of Zig
  0.16 does not find it in Linux 7.0 on arm64, and makes a system call for each read of the clock.
- **What it saves:** one read took 32 ns in place of 231 on a Neoverse N2 of GitHub's runners, and 27 ns
  in place of 158 on a Neoverse V3. On x86-64, std finds the function, and the two cost the same to
  within 7% ([design §8 step 66](../../docs/design.md)).
- **`read` gives null** where the kernel maps no such function, as on macOS. Read the clock through
  `std.Io` there. It gives null for a time before 1970 too.
- **Two clocks:** `.monotonic` does not go back, and `.realtime` is the time since 1970.
- **The kernel decides:** on a machine whose counter a program must not read, the kernel's own
  function makes the system call.

No other module of stdx reads a clock ([decision 101](../../docs/decisions.md)). Your program reads
it, and passes the time to the call that needs it.

## No system call

Neither detection nor `Clock.find` makes a system call. A program detects once, when it starts, and no codec path runs
the detection. It reads:

- x86-64: CPUID and XGETBV.
- aarch64 Linux: the auxiliary vector, through `getauxval`, which reads memory, and MIDR_EL1,
  through `mrs`, which the kernel traps and emulates where AT_HWCAP has HWCAP_CPUID.
- aarch64 macOS: the features every Apple M-series part has.
- Any other system: the build target's features.

Detection only reads. It changes no CPU state. `data_independent_timing` and
`set_data_independent_timing` make no system call either: each runs one instruction on arm64,
`mrs` or `msr` of the register DIT, and acts on the calling thread alone. Each takes the program's
`CpuFeatures`, because that instruction faults on a core without FEAT_DIT. Library code may read
the mode, as `stdx.crypto` does at each call. No library code sets it.
