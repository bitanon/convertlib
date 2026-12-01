// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'byte.dart';

// Radix conversion treats the whole input as one big number and converts it
// by repeated multiplication and division, so it is not bit-aligned like
// Base-32 or Base-64, and takes time quadratic in the input length.
//
// The number is kept in "limbs" small enough that every intermediate value
// is an exact integer. That is below 2^53 on the web, where integers are
// doubles, and below 2^63 on the VM and wasm. With B bytes per step (3 on the
// web, 4 elsewhere) and `radix^k` the largest power not above 2^(53 - 24) or
// 2^(63 - 32):
//
// - the encoder keeps limbs of k digits (below radix^k) and folds in up to B
//   input bytes at a time: limb * 2^(8B) + carry is exact;
// - the decoder keeps limbs of B bytes (below 2^(8B)) and folds in up to k
//   characters at a time: limb * radix^k + carry is exact.
//
// Bigger limbs mean fewer of them: B = 4 and k = 5 for Base-58 need about 40%
// fewer multiply-divide steps than B = 3 and k = 4. Bitwise operators are used
// only on values below 2^32, which is exact on the web too.

// True only where integers are doubles: dart2js, the web.
const bool _web = identical(0, 0.0);

const int _stepBytes = _web ? 3 : 4; // B
const int _limbBase = 1 << (_stepBytes << 3); // 2^(8B), a decoder limb's base
const int _limbMax = _web ? 1 << 29 : 1 << 31; // bound for radix^k

// radix^k for Base-58, given as a constant so the VM divides by multiplying.
const int _limb58 = _web ? 58 * 58 * 58 * 58 : 58 * 58 * 58 * 58 * 58;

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

/// A [ByteEncoder] that writes the input bytes as one big-endian number in
/// the radix of its [alphabet], like Base-58.
///
/// Each leading zero byte is written as the first character of the
/// [alphabet], which keeps the leading zeros that a number would drop. There
/// is no padding. The output length is not fixed, and encoding takes time
/// quadratic in the input length.
class RadixEncoder extends ByteEncoder {
  /// The character code of each digit value; its length is the radix, from 2
  /// to 255.
  final List<int> alphabet;

  /// Creates a new [RadixEncoder] instance.
  ///
  /// Parameters:
  /// - [bits] is the nominal bit-length of an output character, the radix's
  ///   bit-length rounded up. It is not used by the conversion.
  /// - The [alphabet] maps each digit value to its character code.
  const RadixEncoder({
    required super.bits,
    required this.alphabet,
  });

  @override
  Uint8List convert(List<int> input) {
    final table = alphabet;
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
      c = n - i < _stepBytes ? n - i : _stepBytes;
      carry = 0;
      for (j = 0; j < c; j++) {
        carry = (carry << 8) | (input[i++] & 0xFF);
      }
      c = 1 << (c << 3); // 256^c
      // Base-58 passes its limb size as a constant, so that once inlined the
      // VM divides by a multiplication, several times faster than dividing
      // by a variable.
      carry = radix == 58
          ? _fold(limbs, nl, c, carry, _limb58)
          : _fold(limbs, nl, c, carry, lp);
      while (carry > 0) {
        x = carry ~/ lp;
        limbs[nl++] = carry - x * lp;
        carry = x;
      }
    }

    // Every limb but the top one is exactly k digits. The top one's digits
    // are counted by multiplying, which is cheaper than dividing.
    top = 0;
    if (nl > 0) {
      x = limbs[nl - 1];
      top = 1;
      for (p = radix; p <= x; p *= radix) {
        top++;
      }
      top += (nl - 1) * k;
    }
    var out = Uint8List(z + top);
    for (i = 0; i < z; i++) {
      out[i] = table[0];
    }
    // As in [_fold], Base-58 passes its radix as a constant.
    if (radix == 58) {
      _writeDigits(out, limbs, nl, k, table, 58);
    } else {
      _writeDigits(out, limbs, nl, k, table, radix);
    }
    return out;
  }
}

// Writes the digits of the number in limbs[0..nl), k per limb, backwards
// from the end of [out]: every limb but the top one fills all k digits.
@pragma('vm:prefer-inline')
void _writeDigits(
  Uint8List out,
  Uint32List limbs,
  int nl,
  int k,
  List<int> table,
  int radix,
) {
  int i, j, q, x, p = out.length;
  for (j = 0; j < nl - 1; j++) {
    x = limbs[j];
    for (i = 0; i < k; i++) {
      q = x ~/ radix;
      out[--p] = table[x - q * radix];
      x = q;
    }
  }
  if (nl > 0) {
    for (x = limbs[nl - 1]; x > 0; x = q) {
      q = x ~/ radix;
      out[--p] = table[x - q * radix];
    }
  }
}

/// A [ByteDecoder] that reads the input characters as one big-endian number
/// in a [radix], like Base-58, and returns its bytes.
///
/// Each leading character of value zero decodes to a zero byte. Decoding
/// takes time quadratic in the input length.
class RadixDecoder extends ByteDecoder {
  /// The digit value of each character code, or -1 if the character is not
  /// in the alphabet. Character codes past its end are not in the alphabet.
  final List<int> alphabet;

  /// The number of digit values, from 2 to 255.
  final int radix;

  /// Creates a new [RadixDecoder] instance.
  ///
  /// Parameters:
  /// - [bits] is the nominal bit-length of an input character, the radix's
  ///   bit-length rounded up. It is not used by the conversion.
  /// - The [alphabet] maps each character code to its digit value, or -1.
  /// - The [radix] is the number of digit values.
  const RadixDecoder({
    required super.bits,
    required this.alphabet,
    required this.radix,
  });

  /// Throws:
  /// - [FormatException] if the [encoded] input contains a character outside
  ///   the alphabet.
  @override
  Uint8List convert(List<int> encoded) {
    final table = alphabet;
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
    // n * ceil(log2(radix)) / (8B) + 2 limbs of B bytes.
    var limbs = Uint32List(
        ((n - z) * (_log2Floor(r - 1) + 1)) ~/ (_stepBytes << 3) + 2);
    for (i = z; i < n;) {
      c = n - i < k ? n - i : k;
      carry = 0;
      m = 1;
      for (j = 0; j < c; j++, i++) {
        x = encoded[i];
        d = x < 0 || x >= tlen ? -1 : table[x];
        if (d < 0) {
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

    // Every limb but the top one is exactly B bytes.
    top = 0;
    if (nl > 0) {
      for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
        top++;
      }
      top += (nl - 1) * _stepBytes;
    }
    var out = Uint8List(z + top);
    p = out.length;
    for (j = 0; j < nl - 1; j++) {
      x = limbs[j];
      for (i = 0; i < _stepBytes; i++) {
        out[--p] = x;
        x >>>= 8;
      }
    }
    if (nl > 0) {
      for (x = limbs[nl - 1]; x > 0; x >>>= 8) {
        out[--p] = x;
      }
    }
    return out;
  }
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
