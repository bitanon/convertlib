// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

// The 64-bit version of the Base-85 group loops, selected by a conditional
// import on `dart.library.io` for the VM, and called by `base85_groups.dart`
// on wasm. Integers are 64 bits wide here, so the encoder replaces the
// divisions by multiply-shifts whose products need more than 53 bits.
//
// A group is a 32-bit number. Shifts and `|` build and split it, faster than
// `*` and `~/`. Typed-list stores keep the low 8 bits.

const int _z = 0x7a; // 'z', an all-zero group in Ascii85

/// Writes each group of 4 bytes in `input[0..end)` as 5 characters of
/// [table] into [out], from index 0, and returns the number written. If
/// [zeroGroup] is true, an all-zero group is written as `z` instead.
// In range: the caller passes an [end] that is a multiple of 4 within
// [input], an [out] with 5 characters per group, and a [table] of 85; each
// index is a digit below 85, as the multiply-shift divisions are exact.
@pragma('vm:unsafe:no-bounds-checks')
int encodeGroups(
  List<int> input,
  int end,
  Uint8List out,
  List<int> table,
  bool zeroGroup,
) {
  int i, v, q, r, t, p = 0;
  for (i = 0; i < end; i += 4) {
    v = ((input[i] & 0xFF) << 24) |
        ((input[i + 1] & 0xFF) << 16) |
        ((input[i + 2] & 0xFF) << 8) |
        (input[i + 3] & 0xFF);
    if (zeroGroup && v == 0) {
      out[p++] = _z;
      continue;
    }
    // Two halves of 3 and 2 digits, so the divisions do not form one chain
    // of four. Each multiply-shift is exact over its range: `v ~/ 7225` for
    // v < 2^32 (the error, v * 1259 / 2^44, stays below 1/7225), and
    // `q ~/ 7225` for q < 85^3 and `r ~/ 85` for r < 7225 (checked
    // exhaustively).
    q = (v * 2434904643) >>> 44;
    r = v - q * 7225;
    t = (q * 148615) >>> 30;
    q -= t * 7225;
    out[p] = table[t];
    t = (q * 12337) >>> 20;
    out[p + 1] = table[t];
    out[p + 2] = table[q - t * 85];
    t = (r * 12337) >>> 20;
    out[p + 3] = table[t];
    out[p + 4] = table[r - t * 85];
    p += 5;
  }
  return p;
}

/// Decodes whole groups of 5 characters from `encoded[i..e)` with the digit
/// [table] (128 entries, -1 for an invalid character), writing 4 bytes each
/// into [out] from index [p], and returns the index after the last one.
///
/// It stops at the first group that is short or has a character outside
/// the table, and leaves that group to the caller.
///
/// Throws:
/// - [FormatException] if a group is above 2^32 - 1.
// In range: reads stay below [e], within [encoded]; a code indexes the
// [table] of the caller, which has at least 128 entries, only once it is
// below 128; and a group is written only while [out] has room for it. The
// caller sizes [out] so it always has, but counts after a `z` or a space by
// reading the input once more, so the loop does not rely on that.
@pragma('vm:unsafe:no-bounds-checks')
int decodeGroups(
  List<int> encoded,
  int i,
  int e,
  Uint8List out,
  int p,
  List<int> table,
) {
  int x, x1, x2, x3, x4, d, d1, d2, d3, d4, v;
  final int full = out.length - 4;
  for (; i + 5 <= e && p <= full; i += 5) {
    x = encoded[i];
    x1 = encoded[i + 1];
    x2 = encoded[i + 2];
    x3 = encoded[i + 3];
    x4 = encoded[i + 4];
    // All five codes are in the table (0 to 127) if no bit above the low 7
    // is set; a negative code sets one.
    if (((x | x1 | x2 | x3 | x4) & ~0x7F) != 0) break;
    d = table[x];
    d1 = table[x1];
    d2 = table[x2];
    d3 = table[x3];
    d4 = table[x4];
    if ((d | d1 | d2 | d3 | d4) < 0) break;
    v = (((d * 85 + d1) * 85 + d2) * 85 + d3) * 85 + d4;
    if (v > 0xFFFFFFFF) {
      throw FormatException('Invalid group at $i');
    }
    out[p] = v >>> 24;
    out[p + 1] = v >>> 16;
    out[p + 2] = v >>> 8;
    out[p + 3] = v;
    p += 4;
  }
  return i;
}

/// The same as [decodeGroups], reading the code units of the text
/// [encoded].
// In range: as in [decodeGroups]; a code unit is never negative.
@pragma('vm:unsafe:no-bounds-checks')
int decodeTextGroups(
  String encoded,
  int i,
  int e,
  Uint8List out,
  int p,
  List<int> table,
) {
  int x, x1, x2, x3, x4, d, d1, d2, d3, d4, v;
  final int full = out.length - 4;
  for (; i + 5 <= e && p <= full; i += 5) {
    x = encoded.codeUnitAt(i);
    x1 = encoded.codeUnitAt(i + 1);
    x2 = encoded.codeUnitAt(i + 2);
    x3 = encoded.codeUnitAt(i + 3);
    x4 = encoded.codeUnitAt(i + 4);
    if ((x | x1 | x2 | x3 | x4) > 0x7F) break;
    d = table[x];
    d1 = table[x1];
    d2 = table[x2];
    d3 = table[x3];
    d4 = table[x4];
    if ((d | d1 | d2 | d3 | d4) < 0) break;
    v = (((d * 85 + d1) * 85 + d2) * 85 + d3) * 85 + d4;
    if (v > 0xFFFFFFFF) {
      throw FormatException('Invalid group at $i');
    }
    out[p] = v >>> 24;
    out[p + 1] = v >>> 16;
    out[p + 2] = v >>> 8;
    out[p + 3] = v;
    p += 4;
  }
  return i;
}
