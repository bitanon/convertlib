---
name: optimize
description: Measured playbook for making a convertlib hot loop faster: VM/dart2js/wasm costs, tricks that paid off, traps, proof. Read before optimizing, "make it faster", or "push the algorithm further".
---

# Optimize: measured lessons, not folklore

Every number below was measured with AOT on x64, Dart 3.14, while optimizing
UTF-8, Base-85 and the radix codecs (`lib/src/core/radix_convert*.dart`,
Base-58). Re-measure before relying on one, but start from these.

## 1. Workflow

1. **Find the bound first.** Convert throughput into ns or cycles per inner
   operation (radix encoding of n bytes is about `steps * limbs / 2`
   operations). 5-8 cycles for a handful of instructions means something
   stalls: a division, a dependency chain, or a call. Also time the parts you
   can't change (an SDK call, the allocation): if they alone reach the
   rival's total, stop.
2. **Prototype in a standalone scratch harness** outside `lib/`: the current
   code as `v0` plus variants, an equality check against an external
   reference over many sizes and data patterns, then timing. Compile with
   `dart compile exe`; JIT ranks differently. Section 5 lists the harness
   traps.
3. **Confirm in the real build** with the `benchmark` skill: before vs after,
   alternating runs. Whole-program AOT inlines differently from a harness.
4. **Port, then prove coverage and correctness** (section 7).

## 2. What things cost on the VM

| Operation | Cost |
|---|---|
| `x ~/ d`, `d` a variable | ~1.65 ns: a hardware `idiv`, even for small `d` |
| `x ~/ d`, `d` a compile-time constant | ~0.8 ns: the VM multiplies |
| `(x * m) >>> e`, a multiply-shift | ~0.5 ns |
| `(x / d).toInt()` or `.floor()` | slower than `~/`: avoid |
| a call that is not inlined | several ns: it can cost more than the work |
| a `Uint8List` byte load with its bounds check | ~0.35 ns per byte, whatever the unroll |
| `Uint64List.view` (plus `b.buffer`) | ~10 ns of setup: pays only from 64 bytes |

- **Constants specialize.** A `@pragma('vm:prefer-inline')` function called
  with constant arguments (`radix == 58 ? _encode(..., 58, 6, L58, M58, 27)
  : _encode(..., radix, k, lp, m, s)`) gets its divisions folded: Base-58
  encode +8% at 32 B, but a few percent lost at large sizes and nothing for
  the decoder. Measure each side.
- **`prefer-inline` is a hint.** Helpers called from a big function that is
  itself inlined twice were *not* inlined in the full build, though the
  harness inlined them: Base-58 decode fell from 1.6 to 1.1 Gbps at 32 B
  until they were written out by hand. Inline hot inner loops yourself.
- **Shift, don't divide by a power of 2.** `x ~/ (1 << k)` also corrects for
  the sign; `x >>> k` is one instruction. `~/ 256` to `>>> 8` alone made
  Base-85 decoding 7-17% faster. `x * 256` already compiles to a shift. Use
  `x & (2^k - 1)` for the remainder.
- **Typed data stores truncate.** `uint32list[j] = x` keeps the low 32 bits,
  replacing `& 0xFFFFFFFF`, and a `for` loop copy beats `setRange` for short
  runs. **Except on dart2wasm through a view:** a `Uint8List` view over a
  `Uint32List` buffer did not truncate there, and cipherlib's GCM
  `counter[15]++` corrupted the keystream (cipherlib 4c199f3). Mask
  explicitly when storing through a view.
- **Wider elements are not automatically faster.** `Uint64List` limbs with
  L = 58^6 beat `Uint32List` limbs with L = 58^5 at every size: count
  operations, not element widths.
- **All 64 bits are usable.** Integers wrap modulo 2^64 and `>>>` is
  unsigned, so a product may reach the sign bit and still shift correctly,
  and `a - b * c` modulo 2^64 is exact when the true result is small. Write
  2^63 - 1 as `-1 >>> 1`: dart2js rejects a 64-bit literal even in dead code.

## 3. Arithmetic patterns that paid off

**Break the carry chain.** `x = limb * c + carry; carry = x ~/ L` is
latency-bound: each division waits for the previous carry. Estimate the
quotient from the limb alone and fix it up after adding the carry:

```dart
q = (l * m) >>> (64 - s);          // m = floor((2^64 - 1) / L)
t = (l << s) - q * lp + carry;     // exact modulo 2^64
if (t >= lp) { t -= lp; q++; }     // only this waits on the carry
```

**Prove the fix-up bound; don't loop.** With `s <= 63 - bitLength(L)` the
estimate falls short by under 1/2, so it is low only when the remainder is
below L/2; with `2^s <= L/2` the value then stays below 2L and one `if` is
exact. A `while` hides a missing proof.

**Several steps a pass (wavefront).** Apply two or three steps to each limb
while it is in a register: fewer loads, stores and bounds checks, and
overlapping carry chains. Encoder 2 steps +30%, decoder 3 steps +50-75% at
1 KB. A carry out of step A is a new limb that steps B and C still process.

**Maximize bits per operation,** under the exactness limit
(`s + bitLength(L) <= 63` or 64); steps need not be whole bytes (read through
a bit buffer). Then back off one bit: s = 28 at the limit cut Base-58 1 KB
encoding to 2/3 speed. Schedule an odd, empty step in the first pass, where
there are no limbs yet, instead of guarding a shift by 64 in the hot loop.

**Don't make a pass just to size the output.** Allocate for the common case
and fix up the rare one: Ascii85 sizes as if no group were `z` (encoding) or
there were no whitespace or `z` (decoding), trimming or recounting only when
it meets one. Dropping the counting passes made decoding 2.1x and encoding
1.3x faster.

**Shorten fixed-width digit chains.** Five radix-85 digits by repeated
`~/ 85` is four dependent divisions. Splitting the value (`~/ 7225`, then
3 + 2 digits) with exact multiply-shifts made Base-85 encoding 15-40%
faster. Find each constant by search, verify it exhaustively (or by
`v * (m * d - 2^s) < 2^s`), and keep 64-bit products off the web with
`_web ? v ~/ d : (v * m) >>> s`, which each compiler folds.

**Keep sentinels out of the fast path.** A combined range check
(`(x0 | ... | x4) & ~0x7F`) ranked +20% in the harness but lost 3% in the
real build when written as `if (ok) {...} else { d = -1; }` before the shared
validity test. Nesting the whole fast path inside `if (ok)` made it +5%.

**Tried and lost** (don't retry without a new reason): a reciprocal through
`double`; a branchless fix-up (the predictable branch wins); constant-divisor
digit extraction alone for the radix limbs; `Uint32List` limbs with more
operations; a sum of products instead of Horner's rule for 5 digits.

## 4. Strings, scans and BigInt

**`String.fromCharCodes` is fast only from a `Uint8List`:** that is a native
copy. From a `Uint16List` the SDK first scans every unit through a generic
`List<int>` loop (`_scanCodeUnits` in `string_patch.dart`), 2.2-4.4 ns per
unit, then copies. A plain `List<int>` costs the same; `Int16List`,
`Uint32List` and `Int32List` take the `Iterable` path (15 ns per code
point). So output that is always ASCII belongs in a `Uint8List`, and one
preallocated typed list plus one `fromCharCodes` beats
`StringBuffer.writeCharCode` per character (Punycode encoding 310 to
780 Mbps, decoding 275 to 590 Mbps; UTF-8 at 1 MB, 3.5 vs 7.2-7.9 ms).

**Word scans: skip the per-byte prologue.** The ASCII scan reads 8 bytes a
step through a `Uint64List` view from 64 bytes, and ORs 4 bytes a step below
that (32 ASCII bytes: 7.7 to 9.1 Gbps). Checking the first 8 bytes one at a
time, to spare non-ASCII text the view, cost 6-10 ns from 64 B to 1 KB.
Aligning only (0-7 bytes), then ORing 8 words per branch bounded by
`words.length`, made 1 KB ASCII decoding 13% faster; mixed text measured
unchanged. The unroll alone, with the prologue kept, gained only 2-4%.

**dart:convert's UTF-8 decoder can't be beaten everywhere** (December 2026).
Its VM scan is native and it allocates its strings privately; neither is
public. 32 ASCII bytes lose about 1.3x (the byte-load floor above) and
32 mixed code points about 1.5x (building the string alone is 85-89% of
dart:convert's total). At 1 KB and 1 MB of mixed text a standalone exe has
`fromUtf8` 4% faster, but the full suite shows 1.02-1.06x slower: that is
whole-program code shape, not the loop. Tried and lost on the decode loop: a
`switch (x >>> 4)` jump table (7% slower, 17% on random text); range tests
on the lead and second byte instead of the decoded value (a tie).

**`BigInt` is slow where you don't expect it.** `toRadixString(16)` costs
about 45 ns per byte. `fromBigInt` reads 48 bits a step
(`(x & mask).toInt()`, then `x >> 48`) after splitting the value in halves
(`toUnsigned`, `>>`) down to 96-byte leaves: 6-11x faster on the VM and
1.25-2x on node. Build the mask once per call (`toUnsigned(48)` per step was
2x slower; top-level finals are banned). A 192-byte leaf ties on the VM but
loses 50% on node. Peeling without the split is quadratic and lost to
`toRadixString` from 4 KB.

## 5. Benchmarking traps

- **Test the input type the API passes.** `fromBase58(String)` hands the
  decoder `String.codeUnits` (a `CodeUnits` list), not a `Uint8List`.
  Benchmark both.
- **A single-codec exe is monomorphic; real programs are not.** One extra
  call with another list type makes every `input[i]` an interface call:
  Base-45 encoding fell from 4.0 to 2.2 Gbps at 1 MB, and a second copy of
  the loop under `if (input is Uint8List)` won it back (3.8 Gbps). Add a
  mixed-type call to the benchmark's `main()` to see it. The reverse also
  holds: a harness that verifies with views or other list types makes its
  own timing polymorphic, so verify in a separate exe.
- **Measure the harness itself.** Time an empty closure (~3 ns) and consume
  results cheaply (`.length`): an `identityHashCode` sink made a 1 KB decode
  read 15x slower than the real benchmark.
- **A harness shifts by about 10%** when you add variants (code layout, type
  flow), and the suite's untouched rows moved 14% between builds. Compare
  within one exe, alternate before and after, run each at least twice.
- **Small sizes are the real use** for Base-58 (25-64 byte keys). A change
  that wins at 1 KB and loses at 32 B is a regression.
- **Constant inputs hide data-dependent branches.** Check random data too.
- **Equality first, timing second.** A wrong constant can still give correct
  output through a fix-up loop, only slower (a mistyped reciprocal ran 30x
  slower): if a variant is inexplicably slow, check its constants.

## 6. The web is a different machine

- **dart2js integers are doubles:** exact below 2^53, and bitwise operators
  see only the low 32 bits. Use `x * 2^s`, not `x << s`, once a value can
  pass 2^32. Below 2^32 every shift and mask is exact, so one code path can
  serve all platforms (a Base-85 group, a byte pair).
- **dart2js bitwise results are unsigned.** `-1 | x` is 4294967295, so
  `(a | b) >= 0` passes -1 sentinels on node while the VM catches them. Test
  the bit: `((a | b) & 0x80000000) == 0`. Only node tests caught this.
- **Range checks by OR miss high bits there:** `(x0 | x1) & ~0x7F` passes an
  element of 2^32 + 0x30. Guard with a check the VM folds away,
  `(!_web || x0 * x0 + x1 * x1 < bound)`, and test it through
  `decoder.convert` directly.
- **The VM decides shared code** (AGENTS.md): a VM win ships even if node
  slows down.
  2^31 takes a slow path and `(x / d).floor()` is exact below 2^53, but
  neither, nor the wavefront, beat the radix code on node: small input lost
  10-25%. Benchmark node only for web-only changes
  (`dart compile js -O2 x.dart -o x.js && node x.js`).
- **wasm is a third machine,** measured with `dart test -P wasm` in Chrome
  (node 20 is too old for dart2wasm output). It swings with code shape: a
  scan ranked opposite in a harness and in the library, and moving a
  dispatch from a `=>` expression into an early `if` made short input 36%
  slower. Trust only end-to-end A/B runs of the public API. The 64-bit ASCII
  scan won 8-15% from 1 KB but lost 17% at 64 B, so wasm uses it from 256
  bytes (`utf8_ascii.dart`).
- **Selecting code per platform:** `identical(0, 0.0)` is a folded constant,
  true only on dart2js. dart2wasm has 64-bit ints but neither
  `dart.library.io` nor `dart.library.ffi` (only the deprecated
  `dart.library.js` tells it apart: don't key on it). The pattern in
  `radix.dart`: `import 'x.dart' if (dart.library.io) 'x_io.dart'`, with the
  portable `x.dart` dispatching on `identical(0, 0.0)` to the 64-bit
  functions for wasm. The VM never loads the portable file, so coverage
  stays at 100%.

## 7. Proving it

- **Differential fuzz beyond the suite:** a throwaway test comparing every
  radix 2..255 at lengths 0..70 (random, all 0xFF, leading zeros) against
  `BigInt`, run on `-p vm,node` and `-P wasm`, then deleted. For a scan,
  check every length, start offset (views at 0-15) and bad-byte position
  against a byte-at-a-time reference.
- **Rare branches need fixed inputs;** coverage must not depend on random
  luck. Find a vector by brute force with an instrumented scratch copy (a
  counter in the branch) and add it as a named test with its expected value
  from an outside reference. To see which tests reach a line, temporarily
  append `throw StateError('PROBE');`, run them, restore from a backup, and
  `diff` to confirm the restore.
- **Windows:** `dart` is a `.bat` shim, so `cmd` mangles `^`, `!` and `>` in
  `--name` regexes. Use plain alternations of substrings
  (`--name "all 0xFF|quotient estimate"`).
