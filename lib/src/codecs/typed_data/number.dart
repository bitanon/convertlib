// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// The 64-bit integer conversions for the web (and any platform without
// dart:io): number_io.dart has the same functions for the VM. On dart2js an
// `int` is a double, exact up to 2^53, with bitwise operators that see only
// 32 bits. So a number is split into two 32-bit halves by arithmetic, and
// each half is handled with bitwise operators. Every function here also
// runs on the VM, where the tests compare it with number_io.dart.

import 'dart:typed_data';

/// 2^32.
const int _p32 = 4294967296;

/// The low 32 bits of [value], as a number in 0 .. 2^32 - 1.
int low32(int value) => value % _p32;

/// Bits 32 to 63 of [value], as a number in 0 .. 2^32 - 1. A negative
/// [value] gives the bits of its two's complement.
int high32(int value) => ((value - low32(value)) ~/ _p32) % _p32;

/// The number whose bits 32 to 63 are [hi] and bits 0 to 31 are [lo], both
/// in 0 .. 2^32 - 1.
int join64(int hi, int lo) => hi * _p32 + lo;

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
@pragma('dart2js:prefer-inline')
Uint8List fromNumber(
  int value,
  int length, {
  bool msbFirst = false,
  bool truncate = false,
}) {
  if (length < 1 || length > 8) {
    throw ArgumentError.value(length, 'length', 'must be 1 to 8');
  }
  final lo = low32(value);
  final rawHi = (value - lo) ~/ _p32;
  if (!truncate) {
    final fits = length == 8
        ? rawHi >= -0x80000000 && rawHi < _p32
        : length > 4
            ? rawHi >= 0 && rawHi < (1 << ((length - 4) << 3))
            : rawHi == 0 && (length == 4 || lo < (1 << (length << 3)));
    if (!fits) {
      throw ArgumentError('does not fit in $length bytes', 'value');
    }
  }
  final hi = rawHi % _p32;
  final out = Uint8List(length);
  for (int i = 0; i < length; ++i) {
    final byte =
        i < 4 ? (lo >>> (i << 3)) & 0xFF : (hi >>> ((i - 4) << 3)) & 0xFF;
    out[msbFirst ? length - 1 - i : i] = byte;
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
@pragma('dart2js:prefer-inline')
int toNumber(List<int> bytes, {bool msbFirst = false}) {
  final n = bytes.length;
  if (n < 1 || n > 8) {
    throw ArgumentError.value(n, 'length', 'must be 1 to 8');
  }
  int lo = 0, hi = 0;
  for (int i = 0; i < n; ++i) {
    final byte = bytes[msbFirst ? n - 1 - i : i] & 0xFF;
    if (i < 4) {
      lo |= byte << (i << 3);
    } else {
      hi |= byte << ((i - 4) << 3);
    }
  }
  return join64(hi, lo);
}

/// Returns the 64-bit word at [offset] of [bytes], least significant byte
/// first unless [msbFirst] is true. Each element is read as its low byte.
///
/// On the VM, a word with the top bit set is a negative `int` (the same 64
/// bits). On the web, the result is the unsigned value, exact only up to
/// 2^53. Throws a [RangeError] if the word does not lie inside [bytes].
///
/// {@category Bytes and words}
@pragma('dart2js:prefer-inline')
int readUint64(List<int> bytes, int offset, {bool msbFirst = false}) {
  if (offset < 0 || offset > bytes.length - 8) {
    throw RangeError.range(offset, 0, bytes.length - 8, 'offset');
  }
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
  return join64(hi, lo);
}

/// Writes the 64 bits of [value] at [offset] of [bytes], least significant
/// byte first unless [msbFirst] is true. A negative [value] is written as
/// its two's complement.
///
/// On the web, [value] is exact only up to 2^53. Throws a [RangeError],
/// writing nothing, if the word does not lie inside [bytes].
///
/// {@category Bytes and words}
@pragma('dart2js:prefer-inline')
void writeUint64(
  List<int> bytes,
  int offset,
  int value, {
  bool msbFirst = false,
}) {
  if (offset < 0 || offset > bytes.length - 8) {
    throw RangeError.range(offset, 0, bytes.length - 8, 'offset');
  }
  final hi = high32(value);
  final lo = low32(value);
  if (msbFirst) {
    bytes[offset] = (hi >>> 24) & 0xFF;
    bytes[offset + 1] = (hi >>> 16) & 0xFF;
    bytes[offset + 2] = (hi >>> 8) & 0xFF;
    bytes[offset + 3] = hi & 0xFF;
    bytes[offset + 4] = (lo >>> 24) & 0xFF;
    bytes[offset + 5] = (lo >>> 16) & 0xFF;
    bytes[offset + 6] = (lo >>> 8) & 0xFF;
    bytes[offset + 7] = lo & 0xFF;
  } else {
    bytes[offset] = lo & 0xFF;
    bytes[offset + 1] = (lo >>> 8) & 0xFF;
    bytes[offset + 2] = (lo >>> 16) & 0xFF;
    bytes[offset + 3] = (lo >>> 24) & 0xFF;
    bytes[offset + 4] = hi & 0xFF;
    bytes[offset + 5] = (hi >>> 8) & 0xFF;
    bytes[offset + 6] = (hi >>> 16) & 0xFF;
    bytes[offset + 7] = (hi >>> 24) & 0xFF;
  }
}
