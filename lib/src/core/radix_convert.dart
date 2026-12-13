// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'radix_convert_io.dart' as wide;

// The portable version of radix conversion, selected where `dart.library.io`
// is missing: the web and wasm. Where integers are doubles (dart2js), it
// does the arithmetic below. Elsewhere (wasm), integers are 64 bits wide, and
// it calls the VM version in `radix_convert_io.dart`. The choice is a
// constant, so each compiler drops the other path.
//
// The number is kept in "limbs" small enough that every intermediate value
// stays below 2^53, the exact range of a double. With `radix^k` the largest
// power not above 2^29:
//
// - the encoder keeps limbs of k digits (below radix^k) and folds in up to 3
//   input bytes at a time: limb * 2^24 + carry < 2^53;
// - the decoder keeps limbs of 3 bytes (below 2^24) and folds in up to k
//   characters at a time: limb * radix^k + carry < 2^53.
//
// Bitwise operators are used only on values below 2^32, which is exact on the
// web too.

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

const int _limbBase = 0x1000000; // 2^24, a decoder limb's base
const int _limbMax = 1 << 29; // bound for radix^k

// radix^k for Base-58, given as a constant so dividing by it is faster.
const int _limb58 = 58 * 58 * 58 * 58;

// Multiplies the number in limbs[0..nl) of size [lp] by [c] and adds [carry],
// and returns the carry out of the top limb.
@pragma('vm:prefer-inline')
int _fold(Uint32List limbs, int nl, int c, int carry, int lp) {
  int j, x;
  for (j = 0; j < nl; j++) {
    x = limbs[j] * c + carry;
    carry = x ~/ lp;
    limbs[j] = x - carry * lp;
  }
  return carry;
}

// Returns the number of digits per limb: the largest k with radix^k at most
// [_limbMax].
int _digitsPerLimb(int radix) {
  int k = 1, p = radix;
  while (p * radix <= _limbMax) {
    p *= radix;
    k++;
  }
  return k;
}

/// Writes the bytes of [input] as one big-endian number with the digits of
/// [table], whose length is the radix. Each leading zero byte is written as
/// `table[0]`.
Uint8List radixEncode(List<int> input, List<int> table) =>
    _web ? _encode(input, table) : wide.radixEncode(input, table);

/// Reads [encoded] as one big-endian number in [radix], with [table] mapping
/// each character code to its digit value or -1, and returns its bytes. Each
/// leading character of value zero decodes to a zero byte.
///
/// Throws:
/// - [ArgumentError] if the [radix] is below 2 or above 256.
/// - [FormatException] if a character is outside the alphabet, or its value
///   in [table] is not a digit below [radix].
Uint8List radixDecode(List<int> encoded, List<int> table, int radix) => _web
    ? _decode(encoded, table, radix)
    : wide.radixDecode(encoded, table, radix);

/// The same as [radixDecode], reading the code units of the text [encoded].
///
/// Throws:
/// - [ArgumentError] if the [radix] is below 2 or above 256.
/// - [FormatException] if a character is outside the alphabet, or its value
///   in [table] is not a digit below [radix].
Uint8List radixDecodeText(String encoded, List<int> table, int radix) => _web
    ? _decodeText(encoded, table, radix)
    : wide.radixDecodeText(encoded, table, radix);

Uint8List _encode(List<int> input, List<int> table) {
  final int radix = table.length;
  final int k = _digitsPerLimb(radix);
  int i, j, c, x, carry, top, p, n = input.length, z = 0, nl = 0, lp = 1;
  for (i = 0; i < k; i++) {
    lp *= radix;
  }

  // Leading zero bytes.
  while (z < n && (input[z] & 0xFF) == 0) {
    z++;
  }

  // n bytes need at most n * 8 / log2(radix) + 1 digits, so at most
  // n * 8 / (k * floor(log2(radix))) + 2 limbs of k digits.
  var limbs = Uint32List((((n - z) << 3) ~/ (k * _log2Floor(radix))) + 2);
  for (i = z; i < n;) {
    c = n - i < 3 ? n - i : 3;
    carry = 0;
    for (j = 0; j < c; j++) {
      carry = (carry << 8) | (input[i++] & 0xFF);
    }
    c = 1 << (c << 3); // 256^c
    // Base-58 passes its limb size as a constant.
    carry = radix == 58
        ? _fold(limbs, nl, c, carry, _limb58)
        : _fold(limbs, nl, c, carry, lp);
    while (carry > 0) {
      x = carry ~/ lp;
      limbs[nl++] = carry - x * lp;
      carry = x;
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
  var out = Uint8List(z + top);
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

Uint8List _decode(List<int> encoded, List<int> table, int radix) {
  if (radix < 2 || radix > 256) {
    throw ArgumentError.value(radix, 'radix', 'should be between 2 to 256');
  }
  final int tlen = table.length, r = radix, k = _digitsPerLimb(r);
  int i, j, c, d, m, x, carry, top, p, n = encoded.length, z = 0, nl = 0;

  // Leading zero digits. An invalid character ends the run here and is
  // reported below.
  while (z < n) {
    x = encoded[z];
    if (x < 0 || x >= tlen || table[x] != 0) break;
    z++;
  }

  // n digits need at most n * log2(radix) / 8 + 1 bytes, so at most
  // n * ceil(log2(radix)) / 24 + 2 limbs of 3 bytes.
  var limbs = Uint32List(((n - z) * (_log2Floor(r - 1) + 1)) ~/ 24 + 2);
  for (i = z; i < n;) {
    c = n - i < k ? n - i : k;
    carry = 0;
    m = 1;
    for (j = 0; j < c; j++, i++) {
      x = encoded[i];
      d = x < 0 || x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      carry = carry * r + d;
      m *= r;
    }
    for (j = 0; j < nl; j++) {
      x = limbs[j] * m + carry;
      carry = x ~/ _limbBase;
      limbs[j] = x - carry * _limbBase;
    }
    while (carry > 0) {
      limbs[nl++] = carry & (_limbBase - 1);
      carry = carry ~/ _limbBase;
    }
  }

  // Every limb but the top one is exactly 3 bytes.
  top = 0;
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      top++;
    }
    top += (nl - 1) * 3;
  }
  var out = Uint8List(z + top);
  p = out.length;
  for (j = 0; j < nl - 1; j++) {
    x = limbs[j];
    out[--p] = x;
    out[--p] = x >>> 8;
    out[--p] = x >>> 16;
  }
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      out[--p] = x;
    }
  }
  return out;
}

Uint8List _decodeText(String encoded, List<int> table, int radix) {
  if (radix < 2 || radix > 256) {
    throw ArgumentError.value(radix, 'radix', 'should be between 2 to 256');
  }
  final int tlen = table.length, r = radix, k = _digitsPerLimb(r);
  int i, j, c, d, m, x, carry, top, p, n = encoded.length, z = 0, nl = 0;

  // Leading zero digits. An invalid character ends the run here and is
  // reported below.
  while (z < n) {
    x = encoded.codeUnitAt(z);
    if (x >= tlen || table[x] != 0) break;
    z++;
  }

  // n digits need at most n * log2(radix) / 8 + 1 bytes, so at most
  // n * ceil(log2(radix)) / 24 + 2 limbs of 3 bytes.
  var limbs = Uint32List(((n - z) * (_log2Floor(r - 1) + 1)) ~/ 24 + 2);
  for (i = z; i < n;) {
    c = n - i < k ? n - i : k;
    carry = 0;
    m = 1;
    for (j = 0; j < c; j++, i++) {
      x = encoded.codeUnitAt(i);
      d = x >= tlen ? -1 : table[x];
      if (d < 0 || d >= r) {
        throw FormatException('Invalid character $x at $i');
      }
      carry = carry * r + d;
      m *= r;
    }
    for (j = 0; j < nl; j++) {
      x = limbs[j] * m + carry;
      carry = x ~/ _limbBase;
      limbs[j] = x - carry * _limbBase;
    }
    while (carry > 0) {
      limbs[nl++] = carry & (_limbBase - 1);
      carry = carry ~/ _limbBase;
    }
  }

  // Every limb but the top one is exactly 3 bytes.
  top = 0;
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      top++;
    }
    top += (nl - 1) * 3;
  }
  var out = Uint8List(z + top);
  p = out.length;
  for (j = 0; j < nl - 1; j++) {
    x = limbs[j];
    out[--p] = x;
    out[--p] = x >>> 8;
    out[--p] = x >>> 16;
  }
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
      out[--p] = x;
    }
  }
  return out;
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
