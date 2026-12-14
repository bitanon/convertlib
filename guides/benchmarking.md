# Benchmarking

Speed is one of convertlib's promises, so a change made for speed comes
with numbers, and a change made for anything else must not lose any. This
guide covers the benchmark suite, how to measure a change, how to add a
benchmark, and how `BENCHMARK.md` is made.

## The suite

```text
benchmark/
  benchmark.dart   the full suite: every codec, encode and decode tables
  <codec>.dart     one codec's benchmarks, runnable on its own
  _common.dart     randomBytes, the payload sizes, measureTable, measureSizes
```

The benchmarks use [microbench](https://pub.dev/packages/microbench). Each
is a `SyncBenchmark` with one library and one direction, such as
`ConvertlibBase64Encode` and `ConvertBase64Encode`. Its input comes from
`randomBytes(size)`: pseudo-random bytes from a fixed seed, the same for
every library and every run, so table lookups and branches behave as they
do on real data. A decode benchmark encodes that input with convertlib in
its setup, so every library decodes the same text.

## Measure a change

Measure one codec, before and after, with the same command:

```sh
dart run microbench --quick benchmark/base64.dart
dart run benchmark/benchmark.dart --quick --filter='Base-64 /'
```

The first runs one codec's file compiled to a native executable. The
second runs the matching rows of the full suite. `--quick` is for a first
look; for numbers to report, use the default length or `--full`, on an
idle machine, one benchmark at a time.

A speed change also proves its output is unchanged:

```sh
dart test test/base64_test.dart test/compare/base64_test.dart
```

What to measure:

- **The VM first.** Speed on the VM, native and JIT, comes first. A web
  path, such as a `_32bit` twin, is measured on node only when it changes.
- **Every codec that shares the code.** A change to the alphabet machinery
  or a shared loop touches every codec of that shape: measure at least
  Base-64, Base-32, and one radix codec such as Base-58.
- **Rows you did not touch.** If an untouched row moves, the cause may be
  code placement rather than your change: confirm before you claim a gain.

## Add a benchmark

1. Copy the shape of `benchmark/base32.dart` (several libraries) or
   `benchmark/bigint.dart` (a conversion that is not an alphabet).
2. Write one `SyncBenchmark` class per library and direction:
   `Convertlib<Codec>Encode`, `<Library><Codec>Encode`, and the `Decode`
   twins. Name the row by the library: `'convertlib'`, `'base_codecs'`,
   `'dart:convert'`.
3. Give the file a `main` that measures its own suites with
   `measureSizes`, so it runs on its own.
4. Register it in `benchmark/benchmark.dart`: an import in alphabetical
   order, and a group in both `encoders` and `decoders`, in the order of
   the README codec table.

A codec whose time grows with the square of its input, such as Base-58,
cannot run at 1 MiB. Cap its size in the constructor and pass the capped
size to `super`, so its throughput stays honest; the suite leaves the
larger cells empty, and a note under the table says why.

## BENCHMARK.md

`BENCHMARK.md` and the tables in the README come from one reference
machine, and the last line of the file names it. Numbers from any other
machine never go into it, and runs are never mixed or picked: a file is
one run of the whole suite.

```sh
sh scripts/benchmark.sh      # or scripts\benchmark.bat on Windows
```

It runs the VM tests, compiles `benchmark/benchmark.dart`, runs it with
`--full`, writes `BENCHMARK.md`, saves the run to `build/benchmark.jsonl`,
and copies the tables into the README between
`<!-- file: BENCHMARK.md -->` and `<!-- end BENCHMARK.md -->`. Leave it to
the maintainer, who runs it on the reference machine.

[All guides](README.md) · Next: [Vocabulary](vocabulary.md)
