# Benchmark: notes for convertlib

Read with the shared `benchmark` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/benchmark/SKILL.md>,
or `../agent-skills/plugins/dart/skills/benchmark/SKILL.md`). These notes win
where the two disagree.

## Adding a benchmark

- **Models:** `benchmark/base32.dart` (several libraries) or
  `benchmark/bigint.dart` (a non-alphabet conversion).
- **Peers:** `base_codecs`, `base_x`, `dart:convert`, or `BigInt` for number
  conversions.
- **Classes:** one `SyncBenchmark` per (library, direction):
  `Convertlib<Codec>Encode`, `<Library><Codec>Encode`, and the same with
  `Decode`. `super` names: `'convertlib'`, `'base_codecs'`,
  `'dart:convert'`.
- **Input:** `randomBytes(size)` from `_common.dart`: seeded pseudo-random
  bytes, the same for every library and every run, so table lookups and
  data-dependent branches behave as on real input. Decode benchmarks encode
  it in `setup()` with convertlib, so every library decodes the same
  string.
- **`main`:** one suite per operation, `suiteHeader: 'Operation'`:
  ```dart
  await measureSizes('Base-64', {
    'encode': (size) => [ConvertlibBase64Encode(size), ConvertBase64Encode(size)],
    'decode': (size) => [ConvertlibBase64Decode(size), ConvertBase64Decode(size)],
  }, suiteHeader: 'Operation');
  ```

### Superlinear codecs

Base-58 and BigInt cannot run at 1 MB: one conversion takes minutes. Cap
the payload in the constructors, pass the capped size to `super` so
throughput stays honest, and add an `out.writeln("> ...")` note in
`writeHeaders()` in `benchmark.dart` (see `base58MaxSize`). The suite skips
a benchmark whose size differs from its column's, so those cells stay
empty. The file's own `main` passes smaller sizes instead
(`sizes: base58Sizes`).

### Registration

- Imports in alphabetical order.
- Add a `'<Codec name>': (size) => [...]` group to both `encoders` and
  `decoders`, in the same position as the README codec table, with the same
  libraries in the same order.
- `bigints` and `crypts` hold the groups whose columns are not the standard
  payload sizes. Typed-data groups live in `benchmark/typed_data.dart`'s
  `groups`, one per input kind (`Input`), which the suite reuses.

## Measuring a change

- **Files:** one `benchmark/<codec>.dart` per codec (`ls benchmark/`). Suite
  filter example: `--filter='Encoding / Base-64 /'`.
- **Shared code:** a change to the alphabet machinery or a shared encode or
  decode loop affects every codec of that shape; benchmark Base-64, Base-32
  and one superlinear codec (Base-58 or BigInt) at least.
- **Web-only code:** the web path of `radix_convert.dart`. Benchmark node
  only for a change there; otherwise `dart test -p node` is enough.
- **Proof:** `dart test test/<codec>_test.dart test/compare/<codec>_test.dart`.
- **Report:** if the change is part of a release, the AGENTS.md
  "Performance change" rule applies too.

## Regenerating BENCHMARK.md

`sh scripts/benchmark.sh` (`scripts\benchmark.bat` on Windows) writes it
from `benchmark/benchmark.dart` and saves the run to `build/benchmark.jsonl`;
then `dart run tool/sync_benchmark_readme.dart` re-embeds it in README
between `<!-- file: BENCHMARK.md -->` and `<!-- end BENCHMARK.md -->`.
Other embeds (`<!-- file: example/... -->`) are separate.

Use a fresh saved run after upgrading from microbench 0.9. The payload labels
now use IEC units (`1 MiB message`, `1 KiB message`), and comparisons match
columns by label.
