#!/usr/bin/env bash
#
# ci.sh: every check that needs no fixed machine, with a report (decision 19).
#
# .github/workflows/main.yml runs this on each push to main and on each pull request, and a person
# runs the same thing. A new check joins this script, never the workflow file, so the two never drift.
#
# Usage: tools/ci.sh [report.md [part]]
#        tools/ci.sh --parts
#
# The checks are in parts, and the workflow runs each part in a job of its own, at the same time.
# Without a part, every part runs. `--parts` prints the parts as a JSON array, which the workflow's
# matrix reads. A new check goes in the part whose builds it shares, or else in the shortest one.
#
# Every check runs even after one fails, so the report shows all of them. Exit status 0 when every
# check passed, 1 when any failed, 2 when the arguments are wrong.

set -uo pipefail

readonly parts=(tests native proofs fuzz oracles)
if [[ "${1:-}" == "--parts" ]]; then
  printf '["%s"' "${parts[0]}"
  printf ',"%s"' "${parts[@]:1}"
  printf ']\n'
  exit 0
fi
readonly report="${1:-ci-report.md}"
if [[ $# -gt 2 || ( $# -eq 2 && ( "$2" == *" "* || " ${parts[*]} " != *" $2 "* ) ) ]]; then
  echo "usage: tools/ci.sh [report.md [part]] | tools/ci.sh --parts, with a part of: ${parts[*]}" >&2
  exit 2
fi

# `zig build` gives each test program a new seed, so it runs a program again when nothing changed. With
# one seed, Zig's cache answers for a program that passed before with the same bytes. The rule
# `determinism` of the lint refuses a test under src/ that reads the seed.
readonly test_seed=0x5eed

# The hosted runners of one architecture have different CPU models, and Zig builds for the model that it
# finds. So most of a cache from one model is of no use to another. With this variable, build.zig builds
# for one model (decision 19 as amended on 2026-12-29). A test that runs still takes
# stdx's paths for newer CPUs, where the runner has their instructions, because it detects the CPU then. The part "native" builds for the CPU of the runner.
case "$(uname -sm)" in
  "Linux x86_64") export STDX_CPU="${STDX_CPU:-x86_64_v3+aes+pclmul}" ;;
  "Linux aarch64") export STDX_CPU="${STDX_CPU:-neoverse_n1}" ;;
esac

cd "$(git rev-parse --show-toplevel)"

failures=0
rows=()

# Runs one check, prints its output, and records its verdict for the report.
run_check() {
  local name="$1"
  shift
  echo "== ${name}: $*"
  local started
  started="$(date +%s)"
  if "$@"; then
    rows+=("| ${name} | pass | $(( $(date +%s) - started )) s |")
  else
    rows+=("| ${name} | FAIL | $(( $(date +%s) - started )) s |")
    failures=$((failures + 1))
  fi
}

# Checks that docs/rfcs/ and docs/specs/ hold the RFCs and the specifications unmodified, and
# tools/unicode/ucd/ the Unicode data files the unicode tables come from, with sha256sum on Linux
# and shasum on macOS.
check_copies() {
  local directory
  for directory in docs/rfcs docs/specs tools/unicode/ucd; do
    if command -v sha256sum >/dev/null 2>&1; then
      (cd "$directory" && sha256sum --check --quiet SHA256SUMS) || return 1
    else
      (cd "$directory" && shasum -a 256 --check --quiet SHA256SUMS) || return 1
    fi
  done
}

# The checks of files and tools, the unit tests in each way that the build makes them, and the checks of
# code size, instructions and connection limits.
check_tests() {
  run_check "format" zig fmt --check build.zig bench build src tools
  run_check "rfcs, specs and data" check_copies
  run_check "corpus fetch pin" bash tools/corpus/fetch_check.sh
  run_check "package prune" bash tools/prune_packages_check.sh
  run_check "fuzz verdict" bash tools/fuzz_check.sh
  # Each release draws the charts into the branch `charts` (decision 85 as amended on 2026-11-26), so
  # these check the tools that draw them and the pages on main that show them.
  run_check "chart pages" python3 -I tools/chart_docs.py --check
  run_check "charts tests" python3 -I tools/charts_wide_test.py
  run_check "log chart tests" python3 -I tools/charts_log_test.py
  run_check "trace chart tests" python3 -I tools/charts_trace_test.py
  run_check "template chart tests" python3 -I tools/charts_template_test.py
  run_check "chart pages tests" python3 -I tools/chart_docs_test.py
  run_check "chart change tests" python3 -I tools/chart_change_test.py
  run_check "bench release tests" python3 -I tools/bench_release_test.py
  run_check "charts release tests" python3 -I tools/charts_release_test.py
  run_check "charts version tests" python3 -I tools/charts_version_test.py
  # The animated pictures of log's README (decision 88 as amended on 2026-12-07): each scene shows the
  # bytes that a test of src/log/examples/demo.zig requires.
  run_check "log picture" python3 -I tools/log_picture.py --check
  run_check "log picture tests" python3 -I tools/log_picture_test.py
  # The race of log's README (decision 91 as amended on 2026-12-07): each frame comes from the trace of
  # a hosted runner's report.
  run_check "log race" python3 -I tools/log_race.py --check
  run_check "log race tests" python3 -I tools/log_race_test.py
  run_check "test" zig build test --seed "$test_seed"
  # The unit tests built by Zig's own x86-64 backend, a caller's Debug default on x86-64 Linux: run
  # there, and only compiled on every other runner. The summary shows which, module by module.
  run_check "self-hosted backend" zig build test-self-hosted --seed "$test_seed" --summary all
  # The tests built by LLVM in Debug for an x86-64 CPU with AVX-512, which no runner is sure to have:
  # compiled on every runner, run on none.
  run_check "avx-512 build" zig build test-avx512
  # Decision 51: the safety check sites each SIMD kernel reaches equal the counts the table pins.
  run_check "checkfree" zig build checkfree-check
  # Decisions 91 and 102: each case of the hot paths of log and template at the instructions of one
  # call, under cachegrind, where valgrind is on the path of an aarch64 Linux host. The two baselines,
  # bench/instructions.zon and bench/instructions_template.zon, name that target,
  # and the workflow installs valgrind on the aarch64 Linux runner alone. When a count moves, the
  # script prints the counts as they stand, for a commit that says why they moved.
  if command -v valgrind >/dev/null 2>&1 && [[ "$(uname -sm)" == "Linux aarch64" ]]; then
    run_check "instructions" zig build instructions
    if [[ "${rows[${#rows[@]}-1]}" == *"FAIL"* ]]; then
      zig build instructions-rewrite && git diff -- bench/instructions.zon bench/instructions_template.zon
      git checkout -- bench/instructions.zon bench/instructions_template.zon
    fi
  else
    rows+=("| instructions | skipped: not valgrind on aarch64 Linux | 0 s |")
  fi
  # Decision 106: the firewall rules of src/rate_limit/connections.nft, with real connections between two
  # network namespaces, where Linux, nft and the rights of root are there.
  if command -v nft >/dev/null 2>&1 && sudo --non-interactive true 2>/dev/null; then
    run_check "connection limits" sudo tools/connections_check.sh
  else
    rows+=("| connection limits | skipped: no nft, or no root | 0 s |")
  fi
}

# The unit tests and the short fuzz pass again, built for the CPU of this host and not for the one that
# STDX_CPU names. The tests build in Debug, and the fuzz pass builds in ReleaseSafe.
check_native() {
  if [[ -z "${STDX_CPU:-}" ]]; then
    rows+=("| test, this CPU | skipped: the other parts build for this CPU | 0 s |")
    return
  fi
  run_check "test, this CPU" env -u STDX_CPU zig build test --seed "$test_seed"
  run_check "self-hosted backend, this CPU" env -u STDX_CPU zig build test-self-hosted --seed "$test_seed"
  run_check "fuzz, short, this CPU" env -u STDX_CPU tools/fuzz.sh 20K fuzz-report-native.md
}

# The proofs in Lean and under CBMC.
check_proofs() {
  # Decision 28: the Lean proofs of spec/lean/, and the check that the vectors the unit tests replay
  # are what the proved machines give, where lake is on the path. The workflow installs Lean on the
  # x86-64 Linux runner alone.
  if command -v lake >/dev/null 2>&1 || [[ -x "${HOME}/.elan/bin/lake" ]]; then
    run_check "lean proofs" zig build lean
    # Decision 86: the Lean model of the matcher against `Matcher.find`, on programs a new seed
    # draws. The check prints a seed that fails.
    run_check "matcher model" tools/matcher_model_check.sh
  else
    rows+=("| lean proofs | skipped: no lake | 0 s |")
    rows+=("| matcher model | skipped: no lake | 0 s |")
  fi
  # Decision 97: sapo's proofs that build/proofs.zig lists, under CBMC. sapo's build takes cbmc from the
  # path, or else from the bundle for the host that fetch_packages.sh fetched. A host with a cbmc of its
  # own and no z3 takes Z3 from that bundle.
  run_check "model checks" zig build verify
}

# The short pass of the fuzzer, and the build of every program.
check_fuzz() {
  # Every program the build installs, the benchmarks included. No other check compiles bench/zstd or
  # bench/checksum, which run only when a person asks for numbers.
  run_check "build" zig build -Doracles
  run_check "fuzz, short" tools/fuzz.sh 20K fuzz-report.md
}

# stdx against the oracles, over the corpora.
check_oracles() {
  run_check "oracle tests" zig build test-oracle --seed "$test_seed" -Doracles
  run_check "oracle self-test" zig build oracle-selftest -Doracles
  # This check requires stdx to detect each SIMD feature that Zig finds on the host, so Zig must look at
  # the host itself.
  run_check "differential checksum" env -u STDX_CPU zig build differential-checksum -Doracles
  run_check "differential deflate" zig build differential-deflate -Doracles
  run_check "differential encode" zig build differential-encode -Doracles
  run_check "differential zstd" zig build differential-zstd -Doracles
  run_check "differential zstd encode" zig build differential-zstd-encode -Doracles
  run_check "differential brotli encode" zig build differential-brotli-encode -Doracles
  run_check "differential brotli" zig build differential-brotli -Doracles
  run_check "toml suite" zig build toml-suite -Doracles
  run_check "xml suite" zig build xml-suite -Doracles
  # Decision 86: the regex module against Go's regexp and RE2's two test logs, where go is on the
  # path. go builds the oracle, by the release tools/oracle/go_regexp/go.mod names.
  if command -v go >/dev/null 2>&1; then
    run_check "differential regex" zig build differential-regex -Doracles
  else
    rows+=("| differential regex | skipped: no go | 0 s |")
  fi
}

# A part with no function would pass with none of its checks run.
for part in "${parts[@]}"; do
  if ! declare -F "check_${part}" > /dev/null; then
    echo "ci.sh: the part ${part} has no function check_${part}" >&2
    exit 2
  fi
done

# Every package, lazy ones included, is fetched before any check runs, with retries, so a host that
# drops one connection does not fail a check that has nothing to do with the network.
run_check "fetch" tools/fetch_packages.sh
if [[ $# -eq 2 ]]; then
  "check_$2"
else
  for part in "${parts[@]}"; do
    "check_${part}"
  done
fi

{
  echo "# CI report"
  echo
  echo "| Field | Value |"
  echo "|---|---|"
  echo "| Commit | $(git rev-parse HEAD) |"
  echo "| Host | $(uname -srm) |"
  echo "| Zig | $(zig version) |"
  echo "| Part | ${2:-every part} |"
  echo "| Runner | ${RUNNER_NAME:-by hand} ${ImageVersion:+(image ${ImageVersion})} |"
  echo
  echo "| Check | Verdict | Time |"
  echo "|---|---|---|"
  printf '%s\n' "${rows[@]}"
} > "$report"

cat "$report"
if [[ "$failures" -ne 0 ]]; then
  echo "ci.sh: ${failures} check(s) failed" >&2
  exit 1
fi
