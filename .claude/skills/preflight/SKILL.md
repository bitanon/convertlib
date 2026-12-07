---
name: preflight
description: Run every convertlib CI gate locally (format, analyze, vm/node/wasm, integration, coverage, multi-seed fuzz) and report one table. Use before committing, "is this ready?", "run the checks", "fuzz", or a release.
---

# Preflight: mirror CI locally

Run from the repo root. **Run every gate that applies, even after a failure**,
so the report shows everything at once; then fix and re-run until green. Each
`scripts/*.sh` has a `.bat` twin; on Windows use the `.bat` or Git Bash.

| # | Gate | Command | When |
|---|---|---|---|
| 0 | deps | `dart pub get` | `pubspec.yaml` changed, or first run |
| 1 | format | `dart format --output=none --set-exit-if-changed .` | always |
| 2 | analyze | `dart analyze --fatal-infos` | always |
| 3 | vm | `dart test -p vm` | always |
| 4 | node | `dart test -p node` | always (CI runs it on every push) |
| 5 | wasm | `dart test -P wasm` | always if Chrome is installed; else SKIPPED with reason |
| 6 | integration | `cd test_integration && dart pub get && dart run main.dart`, then `dart run tool/check_integration_api.dart` | always |
| 7 | coverage | `sh scripts/coverage.sh`, then `dart run tool/check_coverage.dart` | `lib/` changed |
| 8 | fuzz | multi-seed differential sweep (below) | a codec or table changed; releases |
| 9 | publish | `dart pub publish --dry-run` | releases |

- Run gate 5 as its **own command**, never chained after others: chained, it
  has hung.
- **pana is not a local gate.** CI's release matrix runs
  `pana --exit-code-threshold 0`; don't install or run it here.
- First coverage run on a machine: `sh scripts/globals.sh` once.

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

If the `grep` shows the old values, the `sed` patterns no longer match the
file: fix them before trusting a green run. Always delete the temp files, even
after a failure.

A mismatch is a **finding, not a fix**. Changing shipped output needs the
owner. Minimize the input and report the input bytes, our output, the
reference output and the seed, with a proposed regression test. A codec with no
reference package is covered only by spec vectors; say so.

## On failure

- **format:** run `dart format .` and check the diff. If an alphabet table got
  reflowed, its first row lost the trailing `//`.
- **vm passes, node or wasm fails:** suspect JS int semantics (53-bit ints,
  32-bit bitwise ops) or typed-data views on wasm; see the `optimize` skill,
  section 5. Fix the code, or tag the test `@Tags(['vm-only'])` only if it is
  genuinely VM-only.
- **integration:** the run ends with "All checks passed." or throws, listing
  the failed checks; each one is a finding. The API check lists any public
  element `test_integration/` never uses; see the `integration` skill.
- **coverage:** `lib/` must stay at **100%** line coverage (CI doesn't enforce
  it). `tool/check_coverage.dart` lists every uncovered line; add tests until
  it exits 0.
- **A tool is missing** (Node.js, Chrome, a global package): report the gate as
  SKIPPED with the reason and how to install it; never report it as passed.

## Report

One table: gate, PASS / FAIL / SKIPPED (with reason), and a one-line detail on
failures. If you fixed anything, say what and show the final green run. Never
report "tests pass" from a `-p vm`-only run. Preflight never commits, tags or
pushes.
