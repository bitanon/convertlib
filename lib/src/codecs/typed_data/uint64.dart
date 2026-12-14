// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// 64-bit word lists from bytes, and back: on the VM. dart2js has no
// Uint64List, so on the web uint64_js.dart, an empty stub, stands in.

import 'dart:typed_data';

import 'uint8.dart';

/// Returns the whole 64-bit words of [data] like [toUint64List], but as a view
/// without a copy where one is possible.
///
/// A little-endian read of a [Uint8List], [Int8List] or [Uint8ClampedList]
/// whose offset is a multiple of 8 is a view: it shares memory with [data],
/// so changing one changes the other, and it may cover only part of its
/// buffer. Anything else is a new list, as from [toUint64List].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
Uint64List asUint64List(
  Iterable<int> data, {
  bool msbFirst = false,
}) {
  if (!msbFirst && data is TypedData) {
    final td = data as TypedData;
    if (td.elementSizeInBytes == 1 && (td.offsetInBytes & 7) == 0) {
      return Uint64List.view(
        td.buffer,
        td.offsetInBytes,
        td.lengthInBytes >>> 3,
      );
    }
  }
  return toUint64List(data, msbFirst: msbFirst);
}

/// Returns a new [Uint64List] of the whole 64-bit words of [data], each
/// element read as its low byte; the last `length % 8` elements are left out.
///
/// Words are little-endian unless [msbFirst] is true. A word with its top bit
/// set reads as a negative `int` (the same 64 bits). The result always has its
/// own buffer, so changing it never changes [data]. For a view of the bytes of
/// [data] where one is possible, use [asUint64List].
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
Uint64List toUint64List(
  Iterable<int> data, {
  bool msbFirst = false,
}) {
  var bytes = toUint8List(data);
  final m = bytes.length & ~7;
  if (m != bytes.length) {
    bytes = bytes.sublist(0, m);
  }
  final words = Uint64List.view(bytes.buffer, 0, m >>> 3);
  if (msbFirst) {
    for (int i = 0; i < words.length; ++i) {
      final w = words[i];
      words[i] = ((w & 0xFF) << 56) |
          (((w >>> 8) & 0xFF) << 48) |
          (((w >>> 16) & 0xFF) << 40) |
          (((w >>> 24) & 0xFF) << 32) |
          (((w >>> 32) & 0xFF) << 24) |
          (((w >>> 40) & 0xFF) << 16) |
          (((w >>> 48) & 0xFF) << 8) |
          (w >>> 56);
    }
  }
  return words;
}

/// Returns the bytes of [words], 8 per word.
///
/// Bytes are little-endian unless [msbFirst] is true. The little-endian
/// result is a view that shares memory with [words]; the big-endian one is
/// a new list.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
Uint8List fromUint64Words(
  Uint64List words, {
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
  final out = Uint8List(n << 3);
  for (int i = 0, j = 0; i < n; ++i, j += 8) {
    final w = words[i];
    out[j] = w >>> 56;
    out[j + 1] = w >>> 48;
    out[j + 2] = w >>> 40;
    out[j + 3] = w >>> 32;
    out[j + 4] = w >>> 24;
    out[j + 5] = w >>> 16;
    out[j + 6] = w >>> 8;
    out[j + 7] = w;
  }
  return out;
}
