// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

/// Returns the length of the leading run of ASCII bytes in the first [len]
/// bytes of [b].
///
/// This is the portable version, used on the web, where integers are at most
/// 53 bits wide and `Uint64List` is not available. The VM uses the 64-bit
/// version in `utf8_ascii_io.dart` instead.
///
/// The first 8 bytes are checked one at a time, so text that is not ASCII
/// returns before allocating anything. After that, once aligned, it tests 4
/// bytes per step through a [Uint32List] view. Byte order does not matter.
int asciiPrefix(Uint8List b, int len) {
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
