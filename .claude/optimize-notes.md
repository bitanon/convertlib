# Optimize: notes for convertlib

Read with the shared `optimize` skill, whose sections these notes refer to
(<https://github.com/bitanon/agent-skills/blob/main/skills/optimize/SKILL.md>,
or `../agent-skills/skills/optimize/SKILL.md`). These notes win where the
two disagree.

- **Measure** with the `benchmark` skill. One suite row, quickly:
  `dart run benchmark/benchmark.dart --quick --filter='Base-64 /'`; one file
  compiled: `dart run microbench benchmark/<file>.dart`.
- **Small inputs are the real use** for Base-58 (25-64-byte keys): a change
  that wins at 1 KB and loses at 32 bytes is a regression.
- **Where the arithmetic tricks live:** the radix codecs
  (`lib/src/core/radix_convert*.dart`, Base-58) use the carry-chain
  estimate, the wavefront and the bits-per-step limit (section 9);
  Base-85/Ascii85 use the digit-chain split and the no-sizing-pass rule.
- **Platform selection:** `radix.dart` imports
  `x.dart if (dart.library.io) 'x_io.dart'`; the portable file dispatches on
  `identical(0, 0.0)` to the 64-bit functions for wasm. The UTF-8 ASCII scan
  (`utf8_ascii.dart`) uses its 64-bit path on wasm only from 256 bytes.
- **Proof:** regressions go in `test/compare/<codec>_test.dart`. For the radix
  codecs, a throwaway test compares every radix 2..255 at lengths 0..70
  (random, all 0xFF, leading zeros) against `BigInt` on `-p vm,node` and
  `-P wasm`; for a scan, every length, start offset (views at 0-15) and
  bad-byte position against a byte-at-a-time reference.
