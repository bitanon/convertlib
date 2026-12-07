# Preflight: notes for convertlib

Read with the shared `preflight` skill
(<https://github.com/bitanon/agent-skills/blob/main/skills/preflight/SKILL.md>,
or `../agent-skills/skills/preflight/SKILL.md`). These notes win where the
two disagree.

## Commands

| Gate | Command | When |
|---|---|---|
| integration | `cd test_integration && dart pub get && dart run main.dart`, then `dart run tool/check_integration_api.dart` | always |
| fuzz | multi-seed differential sweep (below) | a codec or table changed; releases |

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

- **format:** if an alphabet table got reflowed, its first row lost the
  trailing `//`.
- **integration:** the run ends with "All checks passed." or throws, listing
  the failed checks; each one is a finding. The API check lists any public
  element `test_integration/` never uses; see the `integration` skill.
- **vm-only:** tag a test `@Tags(['vm-only'])` only if it is genuinely
  VM-only.
