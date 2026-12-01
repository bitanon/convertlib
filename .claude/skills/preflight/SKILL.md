---
name: preflight
description: Run the exact checks convertlib CI runs, locally, before any commit or release. Use before committing, when asked "is this ready", "run the checks", "fuzz" or "cross-check the codecs", or as the first step of a release. Catches format drift, analyzer infos, vm/node/wasm failures, integration breakage, coverage gaps, and codec disagreements with dart:convert/base_codecs/base32.
---

# Preflight: mirror CI locally

Run from the repo root, in this order. **Don't stop at the first failure.**
Collect every result, fix, and re-run until all green. Each `scripts/*.sh` has
a `.bat` twin; on Windows use either the `.bat` or Git Bash.

| # | Gate | Command | When |
|---|---|---|---|
| 0 | deps | `dart pub get` | if `pubspec.yaml` changed or first run |
| 1 | format | `dart format --output=none --set-exit-if-changed .` | always |
| 2 | analyze | `dart analyze --fatal-infos` | always |
| 3 | test | `dart test` (vm **and** node, per `dart_test.yaml`) | always |
| 4 | wasm | `dart test -P wasm` | always if Chrome is installed; else say so |
| 5 | integration | `(cd test_integration && dart pub get && dart run main.dart)` | always |
| 6 | coverage | `scripts/coverage.sh` (first run: `scripts/globals.sh`), then `dart run tool/check_coverage.dart` | if `lib/` changed |
| 7 | fuzz | multi-seed differential sweep (below) | codec or table changed; releases |
| 8 | publish | `dart pub publish --dry-run` | release only |
| 9 | pana | `dart pub global activate pana && pana --exit-code-threshold 0` | release only |

## Fuzz gate

`test/differential_test.dart` checks every codec that has an outside reference
against it and asserts every documented alphabet string. CI runs it with one
seed. The sweep reruns it with more seeds and rounds:

```sh
for s in 2 3 5 7 11; do
  sed -e "s/^const int seed = 1;/const int seed = $s;/" \
      -e "s/^const int rounds = 500;/const int rounds = 3000;/" \
      test/differential_test.dart > test/tmp_fuzz_${s}_test.dart
done
grep -h '^const int' test/tmp_fuzz_*_test.dart   # must show the new values
dart test test/tmp_fuzz_*_test.dart
rm test/tmp_fuzz_*_test.dart
```

A mismatch is a **finding, not a fix**. Changing shipped output needs the
owner. Minimize the input and report the input bytes, our output, the
reference output and the seed, with a proposed regression test. A codec with no
reference package is covered only by spec vectors; say so.

## On failure

- **format:** run `dart format .` and check the diff. If an alphabet table got
  reflowed, its first row lost the trailing `//`.
- **test:** passes on vm but fails on node or wasm → suspect JS int semantics
  (53-bit ints, 32-bit shifts). Fix the code, or tag the test
  `@Tags(['vm-only'])` only if it is genuinely VM-only.
- **integration:** exit 0 isn't enough. It prints every codec's output, so read
  it. A wrong-looking line is a finding.
- **coverage:** `lib/` must stay at **100%** line coverage (an AGENTS.md hard
  gate that CI doesn't enforce). `tool/check_coverage.dart` exits 1 and lists
  every uncovered line; add tests until it exits 0.

## Report

End with one table: gate, PASS/FAIL/SKIPPED (with reason), and a one-line
detail on failures. If you fixed anything, say what and show the final green
run. Never report "tests pass" from a `-p vm`-only run.
