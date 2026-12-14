// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// 32- and 16-bit word lists from bytes, and back.

import 'dart:typed_data';

import 'uint8.dart';

/// Returns the whole 32-bit words of [data] like [toUint32List], but as a view
/// without a copy where one is possible.
///
/// A little-endian read of a [Uint8List], [Int8List] or [Uint8ClampedList]
/// whose offset is a multiple of 4 is a view: it shares memory with [data], so
/// changing one changes the other, and it may cover only part of its
/// buffer. Anything else is a new list, as from [toUint32List].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint32List asUint32List(
  Iterable<int> data, {
  bool msbFirst = false,
}) {
  if (!msbFirst && data is TypedData) {
    final td = data as TypedData;
    if (td.elementSizeInBytes == 1 && (td.offsetInBytes & 3) == 0) {
      return Uint32List.view(
        td.buffer,
        td.offsetInBytes,
        td.lengthInBytes >>> 2,
      );
    }
  }
  return toUint32List(data, msbFirst: msbFirst);
}

/// Returns a new [Uint32List] of the whole 32-bit words of [data], each
/// element read as its low byte; the last `length % 4` elements are left out.
///
/// Words are little-endian unless [msbFirst] is true. The result always has
/// its own buffer, so changing it never changes [data]. For a view of the
/// bytes of [data] where one is possible, use [asUint32List].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint32List toUint32List(
  Iterable<int> data, {
  bool msbFirst = false,
}) {
  var bytes = toUint8List(data);
  final m = bytes.length & ~3;
  if (m != bytes.length) {
    bytes = bytes.sublist(0, m);
  }
  final words = Uint32List.view(bytes.buffer, 0, bytes.length >>> 2);
  if (msbFirst) {
    for (int i = 0; i < words.length; ++i) {
      final w = words[i];
      words[i] = (w >>> 24) |
          ((w >>> 8) & 0xFF00) |
          ((w & 0xFF00) << 8) |
          ((w & 0xFF) << 24);
    }
  }
  return words;
}

/// Returns the bytes of [words], 4 per word.
///
/// Bytes are little-endian unless [msbFirst] is true. The little-endian
/// result is a view that shares memory with [words]; the big-endian one is
/// a new list.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint8List fromUint32Words(
  Uint32List words, {
  bool msbFirst = false,
}) {
  if (!msbFirst) {
    return Uint8List.view(
      words.buffer,
      words.offsetInBytes,
      words.lengthInBytes,
    );
  }
  final n = words.length;
  final out = Uint8List(n << 2);
  for (int i = 0, j = 0; i < n; ++i, j += 4) {
    final w = words[i];
    out[j] = w >>> 24;
    out[j + 1] = w >>> 16;
    out[j + 2] = w >>> 8;
    out[j + 3] = w;
  }
  return out;
}
