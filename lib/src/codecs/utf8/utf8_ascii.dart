// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'utf8_ascii_io.dart' as wide;

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

/// Returns the length of the leading run of ASCII bytes in the first [len]
/// bytes of [b].
///
/// This is the portable version, selected where `dart.library.io` is missing:
/// the web and wasm. With dart2js, where integers are doubles and
/// `Uint64List` is not available, it tests 4 bytes per step. On wasm, where
/// integers are 64 bits wide, input of 256 bytes or more goes to the 64-bit
/// version in `utf8_ascii_io.dart` instead: there it is up to 15% faster, but
/// on short input its setup costs more than it saves.
///
/// Keep the dispatch an expression: written as an early `if` in the 32-bit
/// loop's body, dart2wasm compiled short input a third slower.
int asciiPrefix(Uint8List b, int len) =>
    _web || len < 256 ? _asciiPrefix32(b, len) : wide.asciiPrefix(b, len);

// The first 8 bytes are checked one at a time, so text that is not ASCII
// returns before allocating anything. After that, once aligned, it tests 4
// bytes per step through a [Uint32List] view. Byte order does not matter.
int _asciiPrefix32(Uint8List b, int len) {
  int i = 0, k, w, off = b.offsetInBytes;
  while (i < len && (i < 8 || ((off + i) & 3) != 0)) {
    if (b[i] > 0x7F) return i;
    i++;
  }
  w = (len - i) >>> 2;
  if (w > 0) {
    var words = Uint32List.view(b.buffer, off + i, w);
    for (k = 0; k < w; k++) {
      if ((words[k] & 0x80808080) != 0) break;
    }
    i += k << 2;
  }
  while (i < len && b[i] <= 0x7F) {
    i++;
  }
  return i;
}
