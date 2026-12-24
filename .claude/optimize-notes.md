# Optimize: notes for convertlib

Read with the shared `optimize` skill, whose sections these notes refer to
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/optimize/SKILL.md>,
or `../agent-skills/plugins/dart/skills/optimize/SKILL.md`). These notes win
where the two disagree.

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
- **ISO-8859-1 and ASCII encoding** (`encodeString` in
  `lib/src/codecs/single_byte.dart`) copies 8 units a step. The loop of one
  unit ran 8-24% slower, or up to 45%, depending on where the compiler
  placed its code: its machine code was byte-identical in each build, and
  the `dart:convert` row moved with it. Builds made with
  `--extra-gen-snapshot-options=--align-all-loops` on both sides confirmed
  it; the 8-wide loop held its speed in every layout tried.
- **NFC** (`lib/src/codecs/nfc/nfc.dart`): the scan reads a unit once and
  calls `_codePoint` only for a surrogate, 25% faster on Cyrillic and
  Chinese than reading each unit twice. `vm:unsafe:no-bounds-checks` on it
  made those 11-18% slower. The tables are strings: as `const` lists they
  took 156 KiB more memory, and most text took 1-8% longer.
- **UTF-8 decoding** (`lib/src/codecs/utf8/utf8.dart`):
  - The fast loop has four lead classes. Bad leads fail their class's
    check: `x < 0xC2` in the 2-byte branch, and `x - 0xF0` makes
    0xF5..0xFF decode above U+10FFFF in the 4-byte one. A surrogate is
    `(y & 0xF800) == 0xD800`; the 4-byte range test is
    `(y - 0x10000) >>> 20 != 0`. `_fail` and `_skip` re-classify from
    scratch, so the loop only has to accept exactly the well-formed
    sequences.
  - `vm:unsafe:no-bounds-checks` is on `decode`, `convert`, `_decode` and
    `_tail`; the comment above `convert` holds the in-range proof
    (`p < end` for reads, `n <= p` for writes). Keep it true when
    changing a step.
  - 2- and 3-byte runs stay in inner loops: +10-17% on Cyrillic and CJK,
    -5-13% on the benchmark's fixed 1-2-3-4-byte cycle.
  - `decode` keeps Latin-1 output in a `Uint8List` (4x on Latin-1 text),
    and hands input under 128 bytes without a BOM to `dart:convert` before
    its ASCII scan (crossover with our loop: ~100 B for CJK, ~250 B for
    Cyrillic and mixed text, more for ASCII). Skipping the scan there made
    32 characters 1.05-1.1x faster. Re-measure the threshold if the loop
    gets faster.
  - The hand-off calls a `const` `cvt.Utf8Decoder`'s `convert`, not
    `cvt.utf8.decode`: `Utf8Codec.decode` is one more call the VM never
    inlines, so `fromUtf8` paid a call more than a `dart:convert` caller.
    ASCII at 32 B went from 23.3 to 20.8 ns (`dart:convert` 21.6); the
    other scripts at 32 B stayed ties. Tried and lost: a `prefer-inline`
    front over a `never-inline` rest (the try/catch kept the front out of
    line, and Latin-1 lost 7-11%), and an ASCII scan with
    `String.fromCharCodes` before the hand-off (+29% on ASCII at 32 B,
    +10-17% on the other scripts).
  - `benchmark/utf8.dart` has decode groups per script (mixed, ASCII,
    Latin-1, Cyrillic, CJK); time all of them, since changes trade one
    script for another.
  - **Proof:** a scratch step function of the old and new loop body over
    every lead with every continuation byte (2^28 4-byte steps), compiled
    to native and to JS for node; then `decode` and `convert` against
    `dart:convert` over lengths 0..700 per script, corrupted bytes and
    each input type, strict and lenient.
