// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

// The 64-bit version of radix conversion, selected by a conditional import on
// `dart.library.io` for the VM, and called by `radix_convert.dart` on wasm.
// Integers wrap modulo 2^64 here, and `>>>` shifts them as unsigned, so all
// 64 bits do work, not 53 as on the web.
//
// The encoder keeps the number in limbs of k digits, below L = radix^k, and
// folds in s input bits at a time: each limb l becomes l * 2^s + carry, split
// into a new limb and the carry for the limb above. Dividing by L would cost
// a hardware division, so instead the quotient is estimated as
//
//   q = (l * M) >>> (64 - s), with M = floor((2^64 - 1) / L).
//
// The product stays below 2^64 because l < L. With L * 2^s <= 2^63, the
// estimate falls short of l * 2^s / L by less than 1/2, so it is the true
// quotient, or one less when the true remainder r is below L/2. The value
// l * 2^s - q * L + carry, computed modulo 2^64, is exact: r + carry, or
// r + L + carry. With 2^s <= L/2 (see radixEncode), either is below 2 * L,
// and one subtraction makes it the new limb. The estimate does not depend on
// the carry, so the CPU works on several limbs at once, and only the cheap
// fix waits on the carry from the limb below.
//
// The decoder keeps the number in limbs of 4 bytes and folds in k characters
// at a time, with radix^k <= 2^32: limb * radix^k + carry stays below 2^64,
// and splits into a new limb and a carry with a shift and a truncating store.
//
// Both make two or three steps in each pass over the limbs. A limb goes
// through all of them while it is in a register, so there are fewer loads,
// stores and bounds checks, and the steps' carry chains overlap.

/// The encoder's limb size L = radix^k is the largest power below this.
const int _encodeLimit = 1 << 37;

/// The decoder's radix^k is the largest power at most this.
const int _decodeLimit = 1 << 32;

// The encoder's parameters for Base-58, passed as constants: once inlined,
// dividing a digit by 58 compiles to a multiplication, which makes short
// inputs, the common case, faster.
const int _encode58 = 38068692544; // 58^6
const int _reciprocal58 = 484564686; // floor((2^64 - 1) / 58^6)

// Returns floor((2^64 - 1) / lp), for lp > 1.
int _reciprocal(int lp) {
  const int h = -1 >>> 1; // 2^63 - 1
  final int q = h ~/ lp, r = h - q * lp;
  return (q << 1) + ((r << 1) + 1 >= lp ? 1 : 0);
}

// Returns floor(log2(x)) for x >= 1.
int _log2Floor(int x) {
  int b = 0;
  while (x > 1) {
    x >>>= 1;
    b++;
  }
  return b;
}

/// Writes the bytes of [input] as one big-endian number with the digits of
/// [table], whose length is the radix. Each leading zero byte is written as
/// `table[0]`.
Uint8List radixEncode(List<int> input, List<int> table) {
  final int radix = table.length;
  if (radix == 58) {
    assert(_reciprocal58 == _reciprocal(_encode58));
    return _encode(input, table, 58, 6, _encode58, _reciprocal58, 27);
  }
  // The radix, at most 256 (RadixEncoder checks it), keeps lp * radix
  // below 2^45, so it cannot wrap.
  int k = 1, lp = radix;
  while (lp * radix < _encodeLimit) {
    lp *= radix;
    k++;
  }
  // s <= 63 - bits(L) keeps the estimate's error below 1/2, and
  // s <= bits(L) - 8 keeps the carry, at most 2^s, below L/2.
  final int b = lp.bitLength;
  final int s = 63 - b < b - 8 ? 63 - b : b - 8;
  return _encode(input, table, radix, k, lp, _reciprocal(lp), s);
}

// In range: the bit steps take exactly the 8 * (n - z) bits after the zero
// bytes, so reads stop at [n]. [limbs] holds the whole number, which no
// partial one exceeds: its at most 8 * (n - z) / log2(radix) + 1 digits fill
// at most 8 * (n - z) / (k * floor(log2(radix))) + 2 limbs of [k] digits.
// [out] holds exactly the [z] zero digits and the digits of the limbs, and
// each digit, a remainder of [radix], indexes [table], which has [radix]
// entries.
@pragma('vm:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
Uint8List _encode(
    List<int> input, List<int> table, int radix, int k, int lp, int m, int s) {
  int i, j, l, q, t, x, c, p, sa, sb, ea, eb, ca, cb, top;
  int n = input.length, z = 0, nl = 0, buf = 0, bits = 0;

  // Leading zero bytes.
  while (z < n && (input[z] & 0xFF) == 0) {
    z++;
  }

  // n bytes need at most n * 8 / log2(radix) + 1 digits, so at most
  // n * 8 / (k * floor(log2(radix))) + 2 limbs of k digits.
  int rest = (n - z) << 3;
  final limbs = Uint64List(rest ~/ (k * _log2Floor(radix)) + 2);

  // The input is read as steps of s bits, the first one taking the bits
  // left over, two steps a pass. For an odd number of steps, the first pass
  // starts with an empty step: with no limbs yet, it costs nothing.
  j = (rest + s - 1) ~/ s;
  sb = rest - (j - 1) * s;
  sa = j.isOdd ? 0 : sb;
  if (j.isEven) sb = s;
  for (i = z; rest > 0; sa = sb = s) {
    while (bits < sa) {
      buf = (buf << 8) | (input[i++] & 0xFF);
      bits += 8;
    }
    bits -= sa;
    ca = buf >>> bits;
    buf &= (1 << bits) - 1;
    while (bits < sb) {
      buf = (buf << 8) | (input[i++] & 0xFF);
      bits += 8;
    }
    bits -= sb;
    cb = buf >>> bits;
    buf &= (1 << bits) - 1;
    rest -= sa + sb;

    ea = 64 - sa;
    eb = 64 - sb;
    for (j = 0; j < nl; j++) {
      l = limbs[j];
      q = (l * m) >>> ea;
      t = (l << sa) - q * lp + ca;
      if (t >= lp) {
        t -= lp;
        q++;
      }
      ca = q;
      q = (t * m) >>> eb;
      t = (t << sb) - q * lp + cb;
      if (t >= lp) {
        t -= lp;
        q++;
      }
      limbs[j] = t;
      cb = q;
    }
    // The first step's carry is a new limb that the second step still has
    // to shift. Each carry is at most 2^s, below L.
    if (ca > 0) {
      q = (ca * m) >>> eb;
      t = (ca << sb) - q * lp + cb;
      if (t >= lp) {
        t -= lp;
        q++;
      }
      limbs[nl++] = t;
      cb = q;
    }
    if (cb > 0) {
      limbs[nl++] = cb;
    }
  }

  // Every limb but the top one is exactly k digits.
  top = 0;
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x ~/= radix) {
      top++;
    }
    top += (nl - 1) * k;
  }
  final out = Uint8List(z + top);
  for (i = 0; i < z; i++) {
    out[i] = table[0];
  }
  p = out.length;
  for (j = 0; j < nl - 1; j++) {
    x = limbs[j];
    for (i = 0; i < k; i++) {
      c = x ~/ radix;
      out[--p] = table[x - c * radix];
      x = c;
    }
  }
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x = c) {
      c = x ~/ radix;
      out[--p] = table[x - c * radix];
    }
  }
  return out;
}

/// Reads [encoded] as one big-endian number in [radix], with [table] mapping
/// each character code to its digit value or -1, and returns its bytes. Each
/// leading character of value zero decodes to a zero byte.
///
/// Throws:
/// - [ArgumentError] if the [radix] is below 2 or above 256.
/// - [FormatException] if a character is outside the alphabet, or its value
///   in [table] is not a digit below [radix].
// In range: a character indexes [table] only below its length, and its
// value is a digit below [radix], so the number stays below
// radix^(n - z): at most (n - z) * ceil(log2(radix)) bits, which [limbs]
// holds with a limb to spare. [out] holds exactly the [z] zero bytes and
// the bytes of the limbs.
@pragma('vm:unsafe:no-bounds-checks')
Uint8List radixDecode(List<int> encoded, List<int> table, int radix) {
  // Checked here, not in RadixDecoder.convert: there, it made 32-byte
  // inputs about 7% slower on the VM.
  if (radix < 2 || radix > 256) {
    throw ArgumentError.value(radix, 'radix', 'should be between 2 to 256');
  }
  final int tlen = table.length, r = radix;
  int i, j, d, x, ma, mb, mc, ca, cb, cc, top, p;
  int n = encoded.length, z = 0, nl = 0, k = 1;

  // k digits a group, with radix^k at most 2^32. The radix, at most 256,
  // keeps x * r below 2^40, so it cannot wrap.
  for (x = r * r; x <= _decodeLimit; x *= r) {
    k++;
  }

  // Leading zero digits. An invalid character ends the run here and is
  // reported below.
  while (z < n) {
    x = encoded[z];
    if (x < 0 || x >= tlen || table[x] != 0) break;
    z++;
  }

  // n digits need at most n * log2(radix) / 8 + 1 bytes, so at most
  // n * ceil(log2(radix)) / 32 + 2 limbs of 4 bytes.
  final limbs = Uint32List(((n - z) * (_log2Floor(r - 1) + 1)) ~/ 32 + 2);
  for (i = z; i < n;) {
    // Three groups of up to k digits; past the end, a group is empty and
    // its step multiplies by 1.
    ca = 0;
    ma = 1;
    for (j = i + k < n ? i + k : n; i < j; i++) {
      x = encoded[i];
      d = x < 0 || x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      ca = ca * r + d;
      ma *= r;
    }
    cb = 0;
    mb = 1;
    for (j = i + k < n ? i + k : n; i < j; i++) {
      x = encoded[i];
      d = x < 0 || x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      cb = cb * r + d;
      mb *= r;
    }
    cc = 0;
    mc = 1;
    for (j = i + k < n ? i + k : n; i < j; i++) {
      x = encoded[i];
      d = x < 0 || x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      cc = cc * r + d;
      mc *= r;
    }

    // The store keeps the low 32 bits.
    for (j = 0; j < nl; j++) {
      x = limbs[j] * ma + ca;
      ca = x >>> 32;
      x = (x & 0xFFFFFFFF) * mb + cb;
      cb = x >>> 32;
      x = (x & 0xFFFFFFFF) * mc + cc;
      limbs[j] = x;
      cc = x >>> 32;
    }
    // Each step's carry, below 2^32, is a new limb that the later steps
    // still have to multiply.
    if (ca > 0) {
      x = ca * mb + cb;
      cb = x >>> 32;
      x = (x & 0xFFFFFFFF) * mc + cc;
      limbs[nl++] = x;
      cc = x >>> 32;
    }
    if (cb > 0) {
      x = cb * mc + cc;
      limbs[nl++] = x;
      cc = x >>> 32;
    }
    if (cc > 0) {
      limbs[nl++] = cc;
    }
  }

  // Every limb but the top one is exactly 4 bytes.
  top = 0;
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      top++;
    }
    top += (nl - 1) << 2;
  }
  final out = Uint8List(z + top);
  p = out.length;
  for (j = 0; j < nl - 1; j++) {
    x = limbs[j];
    out[--p] = x;
    out[--p] = x >>> 8;
    out[--p] = x >>> 16;
    out[--p] = x >>> 24;
  }
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      out[--p] = x;
    }
  }
  return out;
}

/// The same as [radixDecode], reading the code units of the text [encoded].
///
/// Throws:
/// - [ArgumentError] if the [radix] is below 2 or above 256.
/// - [FormatException] if a character is outside the alphabet, or its value
///   in [table] is not a digit below [radix].
// In range: as in [radixDecode]; a code unit is never negative.
@pragma('vm:unsafe:no-bounds-checks')
Uint8List radixDecodeText(String encoded, List<int> table, int radix) {
  if (radix < 2 || radix > 256) {
    throw ArgumentError.value(radix, 'radix', 'should be between 2 to 256');
  }
  final int tlen = table.length, r = radix;
  int i, j, d, x, ma, mb, mc, ca, cb, cc, top, p;
  int n = encoded.length, z = 0, nl = 0, k = 1;

  // k digits a group, with radix^k at most 2^32. The radix, at most 256,
  // keeps x * r below 2^40, so it cannot wrap.
  for (x = r * r; x <= _decodeLimit; x *= r) {
    k++;
  }

  // Leading zero digits. An invalid character ends the run here and is
  // reported below.
  while (z < n) {
    x = encoded.codeUnitAt(z);
    if (x >= tlen || table[x] != 0) break;
    z++;
  }

  // n digits need at most n * log2(radix) / 8 + 1 bytes, so at most
  // n * ceil(log2(radix)) / 32 + 2 limbs of 4 bytes.
  final limbs = Uint32List(((n - z) * (_log2Floor(r - 1) + 1)) ~/ 32 + 2);
  for (i = z; i < n;) {
    // Three groups of up to k digits; past the end, a group is empty and
    // its step multiplies by 1.
    ca = 0;
    ma = 1;
    for (j = i + k < n ? i + k : n; i < j; i++) {
      x = encoded.codeUnitAt(i);
      d = x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      ca = ca * r + d;
      ma *= r;
    }
    cb = 0;
    mb = 1;
    for (j = i + k < n ? i + k : n; i < j; i++) {
      x = encoded.codeUnitAt(i);
      d = x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      cb = cb * r + d;
      mb *= r;
    }
    cc = 0;
    mc = 1;
    for (j = i + k < n ? i + k : n; i < j; i++) {
      x = encoded.codeUnitAt(i);
      d = x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      cc = cc * r + d;
      mc *= r;
    }

    // The store keeps the low 32 bits.
    for (j = 0; j < nl; j++) {
      x = limbs[j] * ma + ca;
      ca = x >>> 32;
      x = (x & 0xFFFFFFFF) * mb + cb;
      cb = x >>> 32;
      x = (x & 0xFFFFFFFF) * mc + cc;
      limbs[j] = x;
      cc = x >>> 32;
    }
    // Each step's carry, below 2^32, is a new limb that the later steps
    // still have to multiply.
    if (ca > 0) {
      x = ca * mb + cb;
      cb = x >>> 32;
      x = (x & 0xFFFFFFFF) * mc + cc;
      limbs[nl++] = x;
      cc = x >>> 32;
    }
    if (cb > 0) {
      x = cb * mc + cc;
      limbs[nl++] = x;
      cc = x >>> 32;
    }
    if (cc > 0) {
      limbs[nl++] = cc;
    }
  }

  // Every limb but the top one is exactly 4 bytes.
  top = 0;
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      top++;
    }
    top += (nl - 1) << 2;
  }
  final out = Uint8List(z + top);
  p = out.length;
  for (j = 0; j < nl - 1; j++) {
    x = limbs[j];
    out[--p] = x;
    out[--p] = x >>> 8;
    out[--p] = x >>> 16;
    out[--p] = x >>> 24;
  }
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      out[--p] = x;
    }
  }
  return out;
}
