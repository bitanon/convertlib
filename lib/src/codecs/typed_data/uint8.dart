// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Byte lists from any list or iterable of integers.

import 'dart:typed_data';

/// Returns the low 8 bits of each element of [data] as a [Uint8List],
/// without a copy when the memory of [data] already holds those bytes.
///
/// - A [Uint8List] is returned as is.
/// - An [Int8List] or [Uint8ClampedList] is returned as a view of its bytes.
/// - Any other input is copied, as by [toUint8List]: a plain list or an
///   iterable has no bytes to view, and a wider typed list such as
///   [Uint16List] holds more than one byte per element.
///
/// Use it for bytes that are only read during the call. A result that is
/// not a copy shares memory with [data], so changing one changes the other,
/// and it may cover only part of its buffer: read it through its own
/// `offsetInBytes` and `lengthInBytes`, never the whole `buffer`. For bytes
/// that are kept or changed, use [toUint8List].
///
/// If [clip] is false, an element outside `0..255` throws a
/// [FormatException] instead of being clipped to its low 8 bits. An
/// [Int8List] is then copied, not viewed, so that its negative elements are
/// caught.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint8List asUint8List(Iterable<int> data, {bool clip = true}) {
  if (data is Uint8List) {
    return data;
  }
  if (data is TypedData) {
    final td = data as TypedData;
    if (td.elementSizeInBytes == 1 && (clip || data is Uint8ClampedList)) {
      return _byteView(td);
    }
  }
  if (clip) {
    return toUint8List(data);
  }
  if (data is! List<int>) {
    data = List<int>.of(data);
  }
  final n = data.length;
  final out = Uint8List(n);
  for (int i = 0; i < n; ++i) {
    final x = data[i];
    if (x < 0 || x > 0xFF) {
      throw FormatException('Invalid byte at $i');
    }
    out[i] = x;
  }
  return out;
}

// A view of the bytes of [td]. Out of line: inlined into a caller that
// writes to the view, the view's allocation crashed the AOT compiler
// (Dart 3.14, in allocation sinking).
@pragma('vm:never-inline')
Uint8List _byteView(TypedData td) =>
    Uint8List.view(td.buffer, td.offsetInBytes, td.lengthInBytes);

/// Returns a new [Uint8List] holding the low 8 bits of each element of
/// [data], like `Uint8List.fromList`, and accepting any [Iterable].
///
/// The result always has its own buffer, starting at offset 0, so changing
/// it never changes [data], and a word view of its whole `buffer` reads
/// exactly its bytes. A wider typed list such as [Uint16List] gives one
/// byte per element; to get the bytes of words, use `fromUint16Words` or
/// `fromUint32Words`. For bytes that are only read during the call, and
/// need no copy when [data] is a [Uint8List], use [asUint8List].
///
/// About 1.7-1.8x faster than `Uint8List.fromList` for a plain `List<int>`,
/// and at least as fast for a typed list.
///
/// {@category Bytes and words}
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
Uint8List toUint8List(Iterable<int> data) {
  if (data is TypedData) {
    final td = data as TypedData;
    if (td.elementSizeInBytes == 1) {
      final n = data.length;
      return Uint8List(n)..setRange(0, n, data);
    }
  }
  if (data is! List<int>) {
    data = List<int>.of(data);
  }
  final n = data.length;
  final out = Uint8List(n);
  for (int i = 0; i < n; ++i) {
    out[i] = data[i];
  }
  return out;
}
