// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

/// Returns the length of the leading run of ASCII bytes in the first [len]
/// bytes of [b].
///
/// This is the 64-bit version, selected by a conditional import on
/// `dart.library.io` for the VM, and called by `utf8_ascii.dart` on wasm. It
/// tests 8 bytes per step through a [Uint64List] view, and ORs 8 words
/// together so that a long ASCII run costs one branch per 64 bytes. dart2js
/// uses the 32-bit version in `utf8_ascii.dart` instead.
///
/// Only the bytes before the first aligned word are checked one at a time:
/// checking the first 8 that way, to return before allocating the view on
/// text that is not ASCII, cost 6-10 ns from 64 bytes to 1 KB. Byte order
/// does not matter. Input shorter than 64 bytes skips the view, which costs
/// more than it saves there, and ORs 4 bytes a step instead: 25% faster at
/// 16 and 32 bytes.
@pragma('vm:unsafe:no-bounds-checks')
int asciiPrefix(Uint8List b, int len) {
  // In range: every caller passes the length of [b] as [len]. Bytes are read
  // below [len], 4 at a time only below a multiple of 4; the word view
  // starts at an aligned byte after at most 7 and covers whole words, read
  // below its length.
  int i = 0, k, w, m, off = b.offsetInBytes;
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
  // At most 7 bytes: len >= 64 leaves at least 7 whole words after them.
  while (((off + i) & 7) != 0) {
    if (b[i] > 0x7F) return i;
    i++;
  }
  var words = Uint64List.view(b.buffer, off + i, (len - i) >>> 3);
  // Bounding the loops by the view's own length was faster than by the
  // length it was created with.
  w = words.length;
  // 0x8080808080808080, built by shifting: the literal does not fit in a
  // signed 64-bit int.
  m = (0x80808080 << 32) | 0x80808080;
  for (k = 0; k + 8 <= w; k += 8) {
    if (((words[k] |
                words[k + 1] |
                words[k + 2] |
                words[k + 3] |
                words[k + 4] |
                words[k + 5] |
                words[k + 6] |
                words[k + 7]) &
            m) !=
        0) {
      break;
    }
  }
  // Finish the remaining words, or find the word the block above broke on.
  for (; k < w; k++) {
    if ((words[k] & m) != 0) break;
  }
  i += k << 3;
  while (i < len && b[i] <= 0x7F) {
    i++;
  }
  return i;
}
