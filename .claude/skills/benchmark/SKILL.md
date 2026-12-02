---
name: benchmark
description: Measure a convertlib performance change before and after, and prove the output is byte-identical. Use for any speed-motivated change, when optimizing a hot loop, or "is this faster?".
---

# Benchmark: baseline vs change, same machine, same run

A perf change ships only with **both numbers** and **identical output**.

## 1. Pick the benchmark

Every `benchmark/<codec>.dart` (`ls benchmark/`) has its own `main()`. Use
the one for the code you touched; if none covers it, add one with the
`add-benchmark` skill first. `benchmark/benchmark.dart` is the full suite
that produces BENCHMARK.md. Don't run it for a single-codec change, and never
commit a regenerated BENCHMARK.md from a machine other than the owner's
reference machines (named in the footer the benchmark scripts write).

## 2. Baseline from a clean worktree

```sh
git worktree add ../convertlib-baseline HEAD
(cd ../convertlib-baseline && dart pub get && dart run benchmark/<codec>.dart) > "$TMP/before.txt"
dart run benchmark/<codec>.dart > "$TMP/after.txt"
git worktree remove ../convertlib-baseline
```

Use `$TMP`, or the session scratchpad, for output, not the repo. Run each side
at least twice and check the runs agree within a few percent. On a noisy
machine, alternate before/after runs. For hot-path claims, also compile
(`dart compile exe benchmark/<codec>.dart -o "$TMP/b.exe"`) on both sides. JIT
and AOT can disagree.

Numbers from a standalone scratch harness only rank ideas: the full AOT build
inlines differently, and once kept a hot helper out of line that the harness
inlined. The before/after table comes from `benchmark/<codec>.dart`. The
`optimize` skill lists more traps (input types, small sizes, constant data).

## 3. Prove output is unchanged

```sh
dart test test/<codec>_test.dart test/differential_test.dart
```

If the change touches a code path those tests don't exercise with
known-answer vectors, add a test whose expected values come from the
**baseline worktree's output or an external reference**, not the new code.

## 4. Check the hot loop against house style

No `sync*`, closures, lazy `Iterable` chains, or allocation inside the loop.
`int` locals are declared up front and the output `Uint8List` is preallocated
at its exact size. Check that it still passes on node (`dart test -p node`).
Web ints are doubles, and a fast VM trick can break there.

## Report

A table of benchmark rows × sizes with before, after and Δ%, plus the machine,
`dart --version`, and JIT/AOT. Then the test result proving identical output,
and a proposed commit message that includes the numbers. Regressions on any
size get called out, not averaged away.
