# Preflight: notes for convertlib

Read with the shared `preflight` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/preflight/SKILL.md>,
or `../agent-skills/plugins/dart/skills/preflight/SKILL.md`). These notes win
where the two disagree.

## Commands

| Gate | Command | When |
|---|---|---|
| integration | `cd test_integration && dart pub get && dart run main.dart`, then `dart run tool/check_integration_api.dart` | always |
| wasm | `dart test -P wasm -j 2`: it may run beside the vm and node runs, never beside another dart command | always |
| fuzz | multi-seed differential sweep (below) | a codec or table changed; releases |
| API docs | `dart doc --output build/doc` must report 0 warnings and the seven category pages under `build/doc/topics/` | a doc comment, `{@category}`, a guide named in `dartdoc_options.yaml`, or that file changed |

## Fuzz gate

`test/compare/` checks every codec that has an outside reference against
it; the codec files assert every documented alphabet string. CI runs it with
one seed. The sweep reruns it with more seeds and rounds by rewriting the two
constants of `test/compare/fuzz.dart`, then restores the file:

```sh
cp test/compare/fuzz.dart build/fuzz.dart.orig
for s in 2 3 5 7 11; do
  sed -e "s/^const int seed = 1;/const int seed = $s;/"       -e "s/^const int rounds = 500;/const int rounds = 3000;/"       build/fuzz.dart.orig > test/compare/fuzz.dart
  grep -h '^const int' test/compare/fuzz.dart   # must show the new values
  dart test test/compare || break
done
cp build/fuzz.dart.orig test/compare/fuzz.dart
```

If the `grep` shows the old values, the `sed` patterns no longer match the
file: fix them before trusting a green run. Always restore `fuzz.dart`, even
after a failure, and check `git diff test/compare/fuzz.dart` is empty.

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
