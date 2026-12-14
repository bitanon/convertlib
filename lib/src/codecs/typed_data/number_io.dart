// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// The 64-bit integer conversions for the VM, where an `int` has 64 bits.
// number.dart has the same functions for the web.

import 'dart:typed_data';

/// Returns [value] as [length] bytes, least significant first unless
/// [msbFirst] is true.
///
/// [length] must be 1 to 8. Unless [truncate] is true, [value] must fit:
/// `0 <= value < 2^(8 * length)`, else an [ArgumentError] is thrown. With
/// 8 bytes every `int` fits, a negative one as its two's complement. With
/// [truncate], the low [length] bytes of [value] are kept.
///
/// On the web, an `int` is exact only up to 2^53, and so is the result.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
Uint8List fromNumber(
  int value,
  int length, {
  bool msbFirst = false,
  bool truncate = false,
}) {
  if (length < 1 || length > 8) {
    throw ArgumentError.value(length, 'length', 'must be 1 to 8');
  }
  if (!truncate && length < 8 && (value >>> (length << 3)) != 0) {
    throw ArgumentError('does not fit in $length bytes', 'value');
  }
  final out = Uint8List(length);
  if (msbFirst) {
    for (int i = length - 1; i >= 0; --i, value >>>= 8) {
      out[i] = value;
    }
  } else {
    for (int i = 0; i < length; ++i, value >>>= 8) {
      out[i] = value;
    }
  }
  return out;
}

/// Returns the number in [bytes], least significant first unless
/// [msbFirst] is true. Each element is read as its low byte.
///
/// [bytes] must hold 1 to 8 elements, else an [ArgumentError] is thrown.
/// On the VM, 8 bytes with the top bit set give a negative `int` (the same
/// 64 bits). On the web, the result is the unsigned value, exact only up to
/// 2^53.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
int toNumber(List<int> bytes, {bool msbFirst = false}) {
  final n = bytes.length;
  if (n < 1 || n > 8) {
    throw ArgumentError.value(n, 'length', 'must be 1 to 8');
  }
  int value = 0;
  if (bytes is Uint8List) {
    if (msbFirst) {
      for (int i = 0; i < n; ++i) {
        value = (value << 8) | bytes[i];
      }
    } else {
      for (int i = n - 1; i >= 0; --i) {
        value = (value << 8) | bytes[i];
      }
    }
  } else {
    if (msbFirst) {
      for (int i = 0; i < n; ++i) {
        value = (value << 8) | (bytes[i] & 0xFF);
      }
    } else {
      for (int i = n - 1; i >= 0; --i) {
        value = (value << 8) | (bytes[i] & 0xFF);
      }
    }
  }
  return value;
}

/// Returns the 64-bit word at [offset] of [bytes], least significant byte
/// first unless [msbFirst] is true. Each element is read as its low byte.
///
/// On the VM, a word with the top bit set is a negative `int` (the same 64
/// bits). On the web, the result is the unsigned value, exact only up to
/// 2^53. Throws a [RangeError] if the word does not lie inside [bytes].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
int readUint64(List<int> bytes, int offset, {bool msbFirst = false}) {
  if (offset < 0 || offset > bytes.length - 8) {
    throw RangeError.range(offset, 0, bytes.length - 8, 'offset');
  }
  // In range: the check leaves [offset] to [offset] + 7 inside [bytes].
  int b0 = bytes[offset];
  int b1 = bytes[offset + 1];
  int b2 = bytes[offset + 2];
  int b3 = bytes[offset + 3];
  int b4 = bytes[offset + 4];
  int b5 = bytes[offset + 5];
  int b6 = bytes[offset + 6];
  int b7 = bytes[offset + 7];
  if (bytes is! Uint8List) {
    b0 &= 0xFF;
    b1 &= 0xFF;
    b2 &= 0xFF;
    b3 &= 0xFF;
    b4 &= 0xFF;
    b5 &= 0xFF;
    b6 &= 0xFF;
    b7 &= 0xFF;
  }
  int hi, lo;
  if (msbFirst) {
    hi = (b0 << 24) | (b1 << 16) | (b2 << 8) | b3;
    lo = (b4 << 24) | (b5 << 16) | (b6 << 8) | b7;
  } else {
    hi = (b7 << 24) | (b6 << 16) | (b5 << 8) | b4;
    lo = (b3 << 24) | (b2 << 16) | (b1 << 8) | b0;
  }
  return (hi << 32) | lo;
}

/// Writes the 64 bits of [value] at [offset] of [bytes], least significant
/// byte first unless [msbFirst] is true. A negative [value] is written as
/// its two's complement.
///
/// On the web, [value] is exact only up to 2^53. Throws a [RangeError],
/// writing nothing, if the word does not lie inside [bytes].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
void writeUint64(
  List<int> bytes,
  int offset,
  int value, {
  bool msbFirst = false,
}) {
  if (offset < 0 || offset > bytes.length - 8) {
    throw RangeError.range(offset, 0, bytes.length - 8, 'offset');
  }
  // In range: the check leaves [offset] to [offset] + 7 inside [bytes].
  if (msbFirst) {
    bytes[offset] = (value >>> 56) & 0xFF;
    bytes[offset + 1] = (value >>> 48) & 0xFF;
    bytes[offset + 2] = (value >>> 40) & 0xFF;
    bytes[offset + 3] = (value >>> 32) & 0xFF;
    bytes[offset + 4] = (value >>> 24) & 0xFF;
    bytes[offset + 5] = (value >>> 16) & 0xFF;
    bytes[offset + 6] = (value >>> 8) & 0xFF;
    bytes[offset + 7] = value & 0xFF;
  } else {
    bytes[offset] = value & 0xFF;
    bytes[offset + 1] = (value >>> 8) & 0xFF;
    bytes[offset + 2] = (value >>> 16) & 0xFF;
    bytes[offset + 3] = (value >>> 24) & 0xFF;
    bytes[offset + 4] = (value >>> 32) & 0xFF;
    bytes[offset + 5] = (value >>> 40) & 0xFF;
    bytes[offset + 6] = (value >>> 48) & 0xFF;
    bytes[offset + 7] = (value >>> 56) & 0xFF;
  }
}
