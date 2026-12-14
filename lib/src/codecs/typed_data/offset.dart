// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// 16- and 32-bit words read and written at any offset of a byte list.
// Exact on every platform; the 64-bit ones are in number.dart.

import 'dart:typed_data';

/// Returns the 16-bit word at [offset] of [bytes], least significant byte
/// first unless [msbFirst] is true. Each element is read as its low byte.
///
/// Throws a [RangeError] if the word does not lie inside [bytes].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
int readUint16(List<int> bytes, int offset, {bool msbFirst = false}) {
  if (offset < 0 || offset > bytes.length - 2) {
    throw RangeError.range(offset, 0, bytes.length - 2, 'offset');
  }
  // In range: the check leaves [offset] to [offset] + 1 inside [bytes].
  int b0 = bytes[offset];
  int b1 = bytes[offset + 1];
  if (bytes is! Uint8List) {
    b0 &= 0xFF;
    b1 &= 0xFF;
  }
  if (msbFirst) {
    return (b0 << 8) | b1;
  } else {
    return (b1 << 8) | b0;
  }
}

/// Returns the 32-bit word at [offset] of [bytes], least significant byte
/// first unless [msbFirst] is true. Each element is read as its low byte.
///
/// Throws a [RangeError] if the word does not lie inside [bytes]. To read
/// many words of one [Uint8List] in a loop, a single `ByteData` view is
/// faster; this needs no view, and reads any `List<int>`.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
int readUint32(List<int> bytes, int offset, {bool msbFirst = false}) {
  if (offset < 0 || offset > bytes.length - 4) {
    throw RangeError.range(offset, 0, bytes.length - 4, 'offset');
  }
  // In range: the check leaves [offset] to [offset] + 3 inside [bytes].
  int b0 = bytes[offset];
  int b1 = bytes[offset + 1];
  int b2 = bytes[offset + 2];
  int b3 = bytes[offset + 3];
  if (bytes is! Uint8List) {
    b0 &= 0xFF;
    b1 &= 0xFF;
    b2 &= 0xFF;
    b3 &= 0xFF;
  }
  if (msbFirst) {
    return (b0 << 24) | (b1 << 16) | (b2 << 8) | b3;
  } else {
    return (b3 << 24) | (b2 << 16) | (b1 << 8) | b0;
  }
}

/// Writes the low 16 bits of [value] at [offset] of [bytes], least
/// significant byte first unless [msbFirst] is true.
///
/// Throws a [RangeError], writing nothing, if the word does not lie inside
/// [bytes].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
void writeUint16(
  List<int> bytes,
  int offset,
  int value, {
  bool msbFirst = false,
}) {
  if (offset < 0 || offset > bytes.length - 2) {
    throw RangeError.range(offset, 0, bytes.length - 2, 'offset');
  }
  // In range: the check leaves [offset] to [offset] + 1 inside [bytes].
  if (msbFirst) {
    bytes[offset] = (value >>> 8) & 0xFF;
    bytes[offset + 1] = value & 0xFF;
  } else {
    bytes[offset] = value & 0xFF;
    bytes[offset + 1] = (value >>> 8) & 0xFF;
  }
}

/// Writes the low 32 bits of [value] at [offset] of [bytes], least
/// significant byte first unless [msbFirst] is true.
///
/// Throws a [RangeError], writing nothing, if the word does not lie inside
/// [bytes].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
void writeUint32(
  List<int> bytes,
  int offset,
  int value, {
  bool msbFirst = false,
}) {
  if (offset < 0 || offset > bytes.length - 4) {
    throw RangeError.range(offset, 0, bytes.length - 4, 'offset');
  }
  // In range: the check leaves [offset] to [offset] + 3 inside [bytes].
  if (msbFirst) {
    bytes[offset] = (value >>> 24) & 0xFF;
    bytes[offset + 1] = (value >>> 16) & 0xFF;
    bytes[offset + 2] = (value >>> 8) & 0xFF;
    bytes[offset + 3] = value & 0xFF;
  } else {
    bytes[offset] = value & 0xFF;
    bytes[offset + 1] = (value >>> 8) & 0xFF;
    bytes[offset + 2] = (value >>> 16) & 0xFF;
    bytes[offset + 3] = (value >>> 24) & 0xFF;
  }
}
