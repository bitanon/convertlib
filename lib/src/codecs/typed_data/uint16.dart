// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// 32- and 16-bit word lists from bytes, and back.

import 'dart:typed_data';

import 'uint8.dart';

/// Returns the whole 16-bit words of [data] like [toUint16List], but as a view
/// without a copy where one is possible.
///
/// A little-endian read of a [Uint8List], [Int8List] or [Uint8ClampedList]
/// whose offset is even is a view: it shares memory with [data], so
/// changing one changes the other, and it may cover only part of its
/// buffer. Anything else is a new list, as from [toUint16List].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint16List asUint16List(Iterable<int> data, {bool msbFirst = false}) {
  if (!msbFirst && data is TypedData) {
    final td = data as TypedData;
    if (td.elementSizeInBytes == 1 && (td.offsetInBytes & 1) == 0) {
      return Uint16List.view(
        td.buffer,
        td.offsetInBytes,
        td.lengthInBytes >>> 1,
      );
    }
  }
  return toUint16List(data, msbFirst: msbFirst);
}

/// Returns a new [Uint16List] of the whole 16-bit words of [data], each
/// element read as its low byte; a last odd element is left out.
///
/// Words are little-endian unless [msbFirst] is true. The result always has
/// its own buffer, so changing it never changes [data]. For a view of the
/// bytes of [data] where one is possible, use [asUint16List].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint16List toUint16List(
  Iterable<int> data, {
  bool msbFirst = false,
}) {
  var bytes = toUint8List(data);
  final m = bytes.length & ~1;
  if (m != bytes.length) {
    bytes = bytes.sublist(0, m);
  }
  final words = Uint16List.view(
    bytes.buffer,
    bytes.offsetInBytes,
    bytes.lengthInBytes >>> 1,
  );
  if (msbFirst) {
    for (int i = 0; i < words.length; ++i) {
      final w = words[i];
      words[i] = ((w & 0xFF) << 8) | (w >>> 8);
    }
  }
  return words;
}

/// Returns the bytes of [words], 2 per word.
///
/// Bytes are little-endian unless [msbFirst] is true. The little-endian
/// result is a view that shares memory with [words]; the big-endian one is
/// a new list.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint8List fromUint16Words(Uint16List words, {bool msbFirst = false}) {
  if (!msbFirst) {
    return Uint8List.view(
      words.buffer,
      words.offsetInBytes,
      words.lengthInBytes,
    );
  }
  final out = Uint8List(words.length << 1);
  for (int i = 0, j = 0; i < words.length; ++i, j += 2) {
    final w = words[i];
    out[j] = w >>> 8;
    out[j + 1] = w;
  }
  return out;
}
