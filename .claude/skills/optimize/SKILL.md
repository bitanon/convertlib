---
name: optimize
description: Measured playbook for making a convertlib hot loop faster: VM/dart2js/wasm costs, tricks that paid off, traps, proof. Read before optimizing, "make it faster", or "push the algorithm further".
---

# Optimize: measured lessons, not folklore

Every claim below was measured with AOT on x64, Dart 3.14,
while optimizing UTF-8 and the radix codecs (`lib/src/core/radix_convert*.dart`,
Base-58). Re-measure before relying on a number, but start from these.

## 1. Workflow

1. **Find the bound first.** Convert throughput into ns or cycles per inner
   operation (count the operations: radix encoding of n bytes is about
   `steps * limbs / 2`). 5-8 cycles for a handful of instructions means
   something is stalling: a division, a dependency chain, or a call.
2. **Prototype in a standalone scratch harness**, outside the repo, that only
   imports `dart:typed_data`: the current code as `v0` plus variants, an
   equality check against an external reference (e.g. `BigInt`) over many
   radixes, sizes and data patterns, then timing. Compile with
   `dart compile exe` (AOT); JIT ranks differently.
3. **Confirm in the real build** with `benchmark/<codec>.dart` compiled to an
   exe, before vs after, alternating runs (benchmark skill). The harness is
   only for ranking ideas: whole-program AOT inlines differently (section 4).
4. **Port, then prove coverage and correctness** (section 6).

## 2. What things cost on the VM (AOT, x64)

| Operation | Cost |
|---|---|
| `x ~/ d`, `d` a variable | ~1.65 ns: a hardware `idiv`, even for small `d` |
| `x ~/ d`, `d` a compile-time constant | ~0.8 ns: the VM multiplies |
| `(x * m) >>> e`, a multiply-shift | ~0.5 ns |
| `(x / d).toInt()` or `.floor()` | slower than `~/` on the VM: avoid |
| a call that is not inlined | several ns: it can cost more than the work |

- **Constants specialize.** A `@pragma('vm:prefer-inline')` function called
  with constant arguments (`radix == 58 ? _encode(..., 58, 6, L58, M58, 27)
  : _encode(..., radix, k, lp, m, s)`) gets its divisions folded. It pays at
  small sizes (Base-58 encode +8% at 32 B), but can cost a few percent at
  large ones, and did nothing for the decoder: measure each side.
- **`prefer-inline` is a hint.** Small helpers called from a big function that
  is itself inlined twice were *not* inlined in the full benchmark build, while
  the standalone harness inlined them. Base-58 decode fell from 1.6 to
  1.1 Gbps at 32 B until the helpers were written out by hand. Inline the hot
  inner loops yourself.
- **Shift instead of dividing by a power of 2.** `x >>> k` is one
  instruction; `x ~/ (1 << k)` also corrects for the sign, since `~/` rounds
  toward zero. Base-85 decoding got 7-17% faster from `~/ 256` to `>>> 8`
  alone (Z85 1 MB: 3.08 to 3.59 Gbps). `x * 256` vs `x << 8` made no
  difference: the VM already shifts for that. Use `x & (2^k - 1)` for the
  remainder.
- **Build ASCII strings from a `Uint8List`.** `String.fromCharCodes(u8, 0, n)`
  is a copy; from a `Uint16List` it goes one code unit at a time however it is
  passed (exact length, view, `sublist`): 80K ASCII units took 2.2 µs vs
  360-430 µs (2.2 ns/unit even when not ASCII). Output that is always ASCII
  belongs in a `Uint8List`. One preallocated typed list plus one
  `fromCharCodes` also beat `StringBuffer.writeCharCode` per character:
  Punycode encoding went from 310 to 780 Mbps, decoding 275 to 590 Mbps.
- **Typed data stores truncate.** `uint32list[j] = x` keeps the low 32 bits,
  so it replaces `& 0xFFFFFFFF`, and a `for` loop copy beats `setRange` for
  short runs (calls are costly). **Except on dart2wasm through a view:**
  storing an out-of-range value into a `Uint8List` view over a `Uint32List`
  buffer did not truncate there, so cipherlib's GCM `counter[15]++` carried
  into the next byte and corrupted the keystream (cipherlib 4c199f3). Mask
  explicitly when storing through a view, and run `dart test -P wasm`.
- **`Uint32List` is not automatically faster.** Limbs in a `Uint64List` with
  L = 58^6 beat a `Uint32List` with L = 58^5 at every size: the operation count
  matters more than the element width. Compare whole algorithms, not lists.
- **All 64 bits are usable.** Integers wrap modulo 2^64 and `>>>` is an
  unsigned shift, so a product may run into the sign bit and still be shifted
  correctly, and `a - b * c` computed modulo 2^64 is exact whenever the true
  result is small. Write 2^63 - 1 as `-1 >>> 1`: dart2js rejects a 64-bit
  literal even in code it never runs.

## 3. Arithmetic patterns that paid off

**Break the carry chain.** A loop like `x = limb * c + carry; carry = x ~/ L`
is latency-bound: each division waits for the previous carry. Estimate the
quotient from the limb alone and fix it after adding the carry:

```dart
q = (l * m) >>> (64 - s);          // m = floor((2^64 - 1) / L)
t = (l << s) - q * lp + carry;     // exact modulo 2^64
if (t >= lp) { t -= lp; q++; }     // only this waits on the carry
```

**Prove the fix-up bound; don't loop.** With `s <= 63 - bitLength(L)` the
estimate falls short by under 1/2, so it is low only when the true remainder
is below L/2. With `2^s <= L/2` the value is then always below 2L, and one
`if` is exact. A `while` hides a missing proof.

**Several steps a pass (wavefront).** Apply two or three steps to each limb
while it is in a register: one load and one store instead of two or three,
fewer bounds checks, and independent carry chains that overlap. Measured:
encoder 2 steps +30%, decoder 3 steps +50-75% at 1 KB. Mind the top carries:
a carry out of step A is a new limb that steps B and C still process.

**Maximize bits per operation.** Work is proportional to
`1 / (bits per step * bits per limb)`, under the exactness limit
(`s + bitLength(L) <= 63` or 64). Steps need not be whole bytes: read the input
through a bit buffer. Then back off one bit from the limit (s = 28 at the
limit collapsed Base-58 1 KB encoding to 2/3 speed).

**Put degenerate steps where they cost nothing.** An odd number of steps
leaves one empty step; schedule it in the first pass, where there are no limbs
yet, instead of guarding a shift by 64 in the hot loop.

**Don't make a pass just to size the output.** Allocate for the common case
and fix up the rare one: Ascii85 encoding sizes as if no group were `z` and
trims with one `sublist` at the end; decoding sizes as if there were no
whitespace or `z`, and counts the rest exactly only when it meets the first
one. Dropping the counting passes made Ascii85 decoding 2.1x and encoding
1.3x faster.

**Shorten fixed-width digit chains.** Five radix-85 digits by repeated
`~/ 85` is a chain of four dependent divisions. Splitting the value in halves
(`~/ 7225`, then 3 + 2 digits) and replacing each division by an exact
multiply-shift made Base-85 encoding 15-40% faster. Find each constant by
search and verify it exhaustively over its input range (or by the bound
`v * (m * d - 2^s) < 2^s`), and keep 64-bit products off the web with
`_web ? v ~/ d : (v * m) >>> s`, which each compiler folds.

**Don't merge a sentinel into the fast path.** A combined range check
(`(x0 | ... | x4) & ~0x7F`) ranked +20% in the harness but lost 3% in the
real build, written as `if (ok) { d = table[x]... } else { d = -1; }` before
the shared validity test. Nesting the whole fast path inside `if (ok)` made
it +5%.

**Tried and lost** (don't re-try without a new reason): a reciprocal through
`double` on the VM; a branchless fix-up (the predictable branch wins);
constant-divisor digit extraction alone, for the radix limbs; `Uint32List`
limbs with more operations; a sum of products instead of Horner's rule for
5 digits.

**`BigInt` is slow where you don't expect it.** `toRadixString(16)` costs
about 45 ns per byte on the VM. `fromBigInt` now reads 48 bits a step
(`(x & mask).toInt()`, then `x >> 48`) after splitting the value in halves
(`toUnsigned`, `>>`) down to 96-byte leaves: 7x faster at 32 B, 6x at 1 KB,
11x at 1 MB, and 1.25-2x on node. Build the mask once per call:
`toUnsigned(48)` per step was 2x slower, and top-level finals are banned. A
192-byte leaf ties on the VM but loses 50% on node. Peeling alone, without
the split, is quadratic: it lost to `toRadixString` from 4 KB.

**`String.fromCharCodes` is only fast from a `Uint8List`.** A `Uint16List`
costs 2.5-4.4 ns per unit, and so does a plain `List<int>`. `Int16List`,
`Uint32List` and `Int32List` go through the generic `Iterable` path
(`Uint32List` code points: 15 ns each). dart:convert allocates its strings
privately, so decoding 32 mixed code points into a string cannot beat it:
building the 40 units alone takes 85% of dart:convert's whole decode. Don't
retry without a new string API.

**Short input pays for setup.** A `Uint64List.view` costs more than it saves
below 64 bytes: the ASCII scan ORs 4 bytes a step there instead (UTF-8
decoding of 32 ASCII bytes went from 7.7 to 9.1 Gbps). Unrolling the long
scan to 8 words gained 2-4% from 1 KB but lost 4% at 100-256 B, so it was
dropped.

## 4. Benchmarking traps

- **Test the input type the API passes.** `fromBase58(String)` hands the
  decoder `String.codeUnits` (a `CodeUnits` list, polymorphic `[]`), not a
  `Uint8List`. Benchmark both.
- **A single-codec benchmark exe is monomorphic; real programs are not.**
  When one list type reaches a loop, AOT devirtualizes `[]` and the loop
  looks fast. One extra call with another list type (a plain `List<int>`,
  `codeUnits`) makes every `input[i]` an interface call: Base-45 encoding
  fell from 4.0 to 2.2 Gbps at 1 MB. A second copy of the loop under
  `if (input is Uint8List)` won that back (3.8 Gbps), and made `Uint8List`
  decoding 2.7x faster in the harness. To see it, add a mixed-type call to
  the benchmark's `main()` before measuring.
- **Small sizes are the real use** for Base-58 (25-64 byte keys and
  addresses). A change that wins at 1 KB and loses at 32 B is a regression.
- **A harness shifts by about 10%** when you add variants (code layout, global
  type flow). Compare only within one exe, run twice, alternate the order.
- **Constant inputs hide data-dependent branches.** Check random data too.
- **Equality first, timing second.** A wrong constant can still produce correct
  output through a fix-up loop, only slower (a mistyped reciprocal ran 30x
  slower): if a variant is inexplicably slow, check its constants.

## 5. The web (dart2js) is a different machine

- Integers are doubles: exact below 2^53, bitwise operators truncate to
  32 bits. Use `x * 2^s`, not `x << s`, once a value can pass 2^32.
- **Below 2^32, shifts are safe on the web too**, so one code path serves
  every platform: `<<`, `|`, `&` and `>>>` give exact results there, as long
  as every intermediate stays under 2^32 (a Base-85 group, a byte pair).
- **dart2js bitwise results are unsigned.** `-1 | x` is 4294967295, not
  negative, so `(a | b) >= 0` as an "all valid" test for -1 sentinels passes
  bad input on node while the VM catches it. Test the bit instead:
  `((a | b) & 0x80000000) == 0`. Only node tests caught this.
- **dart2js bitwise operators see only the low 32 bits**, so a range check
  like `(x0 | x1) & ~0x7F` passes a `List<int>` element of 2^32 + 0x30 there.
  Guard the web with a check that folds away on the VM:
  `(!_web || x0 * x0 + x1 * x1 < bound)` (squares are exact and catch both
  signs). Test it with such elements passed to `decoder.convert` directly.
- `x ~/ d` on operands above 2^31 takes a slow path; `(x / d).floor()` is
  exact for integers `x < 2^53` (the rounding error is under half of `1/d`).
  Neither change, nor the wavefront, beat the existing radix code at all
  sizes on node: small inputs lost 10-25%. Leave web code alone unless node
  numbers win everywhere. Benchmark node only when changing web-only code
  (`dart compile js -O2 x.dart -o x.js && node x.js`).
- **wasm is a third machine**, measured with `dart test -P wasm` in Chrome
  (node 20 is too old for dart2wasm output). Its numbers swing with code
  shape: a scan copied into a harness ranked opposite to the same scan called
  from the library, and moving a dispatch from a `=>` expression into an
  early `if` made short input 36% slower. Only trust end-to-end A/B runs of
  the public API, alternating versions. The 64-bit ASCII scan won 8-15% from
  1 KB but lost 17% at 64 B, so wasm uses it only from 256 bytes
  (`utf8_ascii.dart`).
- **Selecting code per platform:** `identical(0, 0.0)` is true only on
  dart2js, a constant each compiler folds. dart2wasm has 64-bit integers but
  neither `dart.library.io` nor `dart.library.ffi`; only the deprecated
  `dart.library.js` tells it from dart2js, so don't key on it. The pattern in
  `radix.dart`: `import 'x.dart' if (dart.library.io) 'x_io.dart'`, and the
  portable `x.dart` dispatches on `identical(0, 0.0)` to the 64-bit functions
  for wasm. The VM never loads the portable file, so coverage stays at 100%.

## 6. Proving it

- **Differential fuzz beyond the suite:** a throwaway test comparing every
  radix 2..255 at lengths 0..70 (random, all 0xFF, leading zeros) against
  `BigInt`, run on `-p vm,node` and `-P wasm`, then deleted.
- **Rare branches need fixed inputs.** Coverage must not depend on random
  luck. Find a vector by brute-force search with an instrumented scratch copy
  (a counter in the branch), and add it as a named test with its expected
  value from `BigInt`. To check which fixed tests reach a line, temporarily
  append `throw StateError('PROBE');` to it, run the fixed tests, restore from
  a backup, and `diff` to confirm the restore.
- **Windows:** `dart` is a `.bat` shim, so `cmd` mangles `^`, `!` and `>` in
  `--name` regexes. Use plain alternations of substrings
  (`--name "all 0xFF|quotient estimate"`).
