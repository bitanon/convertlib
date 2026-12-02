// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

/// Returns the length of the leading run of ASCII bytes in the first [len]
/// bytes of [b].
///
/// This is the 64-bit version, selected by a conditional import on
/// `dart.library.io` for the VM, and called by `utf8_ascii.dart` on wasm. It
/// tests 8 bytes per step through a [Uint64List] view, and ORs 4 words
/// together so that a long ASCII run costs one branch per 32 bytes. dart2js
/// uses the 32-bit version in `utf8_ascii.dart` instead.
///
/// The first 8 bytes are checked one at a time, so text that is not ASCII
/// returns before allocating anything. Byte order does not matter. Input
/// shorter than 64 bytes skips the view, which costs more than it saves
/// there, and ORs 4 bytes a step instead: 25% faster at 16 and 32 bytes.
int asciiPrefix(Uint8List b, int len) {
  int i = 0, k, w, w4, m, off = b.offsetInBytes;
  if (len < 64) {
    w = len & ~3;
    while (i < w && ((b[i] | b[i + 1] | b[i + 2] | b[i + 3]) & 0x80) == 0) {
      i += 4;
    }
    while (i < len && b[i] <= 0x7F) {
      i++;
    }
    return i;
  }
  while (i < len && (i < 8 || ((off + i) & 7) != 0)) {
    if (b[i] > 0x7F) return i;
    i++;
  }
  w = (len - i) >>> 3;
  if (w > 0) {
    var words = Uint64List.view(b.buffer, off + i, w);
    // 0x8080808080808080, built by shifting: the literal does not fit in a
    // signed 64-bit int.
    m = (0x80808080 << 32) | 0x80808080;
    w4 = w & ~3;
    for (k = 0; k < w4; k += 4) {
      if (((words[k] | words[k + 1] | words[k + 2] | words[k + 3]) & m) != 0) {
        break;
      }
    }
    // Finish the remaining words, or find the word the block above broke on.
    for (; k < w; k++) {
      if ((words[k] & m) != 0) break;
    }
    i += k << 3;
  }
  while (i < len && b[i] <= 0x7F) {
    i++;
  }
  return i;
}
