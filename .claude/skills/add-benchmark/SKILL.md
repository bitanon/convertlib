---
name: add-benchmark
description: Add a convertlib benchmark: benchmark/<codec>.dart and its rows in benchmark/benchmark.dart. Use for a new codec, a competing package, or "add benchmarks". For before/after numbers use benchmark.
---

# Add a benchmark: one file, one registration

A benchmark is done when it runs on its own **and** appears in the suite that
generates BENCHMARK.md. Copy the shape of `benchmark/base32.dart` (several
libraries) or `benchmark/bigint.dart` (a non-alphabet conversion).

## 1. `benchmark/<codec>.dart`

**A comparison is not mandatory.** Compare against another package when one
exists (`base_codecs`, `base_x`, `dart:convert`, ...), or against `BigInt` for
number conversions. When nothing comparable exists, a convertlib-only
benchmark is fine: its groups have only the convertlib row. Never add a dependency just to
have a peer; any new dev dependency needs the owner's approval first
(AGENTS.md).

- Header: the `// Copyright (c) <year>, Sudipto Chandra` lines.
- Imports: `package:convertlib/convertlib.dart`, each compared package with a
  short prefix (`as bc`), and `package:microbench/microbench.dart` (the
  harness: `SyncBenchmark`, `runMain`; see
  [microbench](https://bitanon.dev/microbench/)).
- One `SyncBenchmark` subclass per (library, direction), named
  `Convertlib<Codec>Encode`, `<Library><Codec>Encode`, and the same with
  `Decode`. The name passed to `super` is the library as it appears in the
  table: `'convertlib'`, `'base_codecs'`, `'dart:convert'`.
- Import `_common.dart` too: it has the sizes, the input and the table.
- The input is built in the constructor with `randomBytes(size)`: seeded
  pseudo-random bytes, the same for every library and every run, so table
  lookups and data-dependent branches behave as on real input. Decode
  benchmarks encode it in `setup()`, with convertlib, so every library
  decodes the same string, and `run()` returns the result so it is not
  optimized away.
- `main` measures one table with `measureSizes`, a group per operation and
  convertlib first in each, the baseline of the ratios:
  ```dart
  void main(List<String> args) => runMain(args, () async {
        await measureSizes('Base-64', {
          'encode': (size) => [
                ConvertlibBase64Encode(size),
                ConvertBase64Encode(size),
              ],
          'decode': (size) => [
                ConvertlibBase64Decode(size),
                ConvertBase64Decode(size),
              ],
        }, groupHeader: 'Operation');
      });
  ```
  Every group lists the same rows for every size; for a row that cannot run
  at one size, return `const SkippedBenchmark('<name>', '<reason>')` there.

**Superlinear codecs** (Base-58, BigInt) cannot run at 1 MB: one conversion
takes minutes. Cap the payload in the constructors, pass the capped size to
`super` so throughput stays honest, and add an `out.writeln("> ...")` note in
`writeHeaders()` in `benchmark.dart` (see `base58MaxSize`). The suite skips a
benchmark whose size differs from its column's, so those cells stay empty.
The file's own `main` passes smaller sizes instead (`sizes: base58Sizes`).

## 2. Register it in `benchmark/benchmark.dart`

- `import '<codec>.dart' as <codec>;` in alphabetical order.
- Add one `Codec('<Codec name>', <encode>, <decode>)` entry to `codecs`, in the
  same position as the README codec table. `<encode>` and `<decode>` are each
  `(size) => [...]`, one benchmark per library, **convertlib listed first**;
  it is the baseline for every ratio. Encoding and Decoding come from the same
  entry, so they can never drift apart.
- Add a `Group(...)` to `bigints` or `crypts` only when the columns are not
  payload sizes. `measureSizes` skips a benchmark whose capped size differs
  from its column's.
- A new package needs a `- **Name** : https://pub.dev/packages/...` line in
  `writeHeaders()` and an entry under `dev_dependencies` only (never
  `dependencies`).

## 3. Check

```sh
dart analyze --fatal-infos            # benchmark/ is analyzed too
dart run benchmark/<codec>.dart       # the new file on its own
dart run benchmark/benchmark.dart --quick --filter='<Codec name> /'
                                      # its rows in the suite's tables
```

Read the output: every library should produce a speed, and the ratios should
be plausible. Benchmark on the VM only (AOT and JIT); skip node.

**Never commit a regenerated BENCHMARK.md** from anything but one of the
owner's reference machines (the ones `sh scripts/benchmark.sh` and
`scripts\benchmark.bat` name in their footer). Leave BENCHMARK.md for the owner.
