// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'base85_groups_io.dart' as wide;

// The portable version of the Base-85 group loops, selected where
// `dart.library.io` is missing: the web and wasm. Where integers are doubles
// (dart2js), it does the arithmetic below. Elsewhere (wasm), integers are 64
// bits wide, and it calls the VM version in `base85_groups_io.dart`. The
// choice is a constant, so each compiler drops the other path.
//
// A group is a 32-bit number. On the web `<<`, `|` and `>>>` give unsigned
// 32-bit results, which a group never exceeds, so shifts and `|` still build
// and split it exactly. Typed-list stores keep the low 8 bits.

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

const int _z = 0x7a; // 'z', an all-zero group in Ascii85

/// Writes each group of 4 bytes in `input[0..end)` as 5 characters of
/// [table] into [out], from index 0, and returns the number written. If
/// [zeroGroup] is true, an all-zero group is written as `z` instead.
int encodeGroups(
  List<int> input,
  int end,
  Uint8List out,
  List<int> table,
  bool zeroGroup,
) =>
    _web
        ? _encodeGroups32(input, end, out, table, zeroGroup)
        : wide.encodeGroups(input, end, out, table, zeroGroup);

/// Decodes whole groups of 5 characters from `encoded[i..e)` with the digit
/// [table] (128 entries, -1 for an invalid character), writing 4 bytes each
/// into [out] from index [p], and returns the index after the last one.
///
/// It stops at the first group that is short or has a character outside
/// the table, and leaves that group to the caller.
///
/// Throws:
/// - [FormatException] if a group is above 2^32 - 1.
int decodeGroups(
  List<int> encoded,
  int i,
  int e,
  Uint8List out,
  int p,
  List<int> table,
) =>
    _web
        ? _decodeGroups32(encoded, i, e, out, p, table)
        : wide.decodeGroups(encoded, i, e, out, p, table);

/// The same as [decodeGroups], reading the code units of the text
/// [encoded].
int decodeTextGroups(
  String encoded,
  int i,
  int e,
  Uint8List out,
  int p,
  List<int> table,
) =>
    _web
        ? _decodeTextGroups32(encoded, i, e, out, p, table)
        : wide.decodeTextGroups(encoded, i, e, out, p, table);

int _encodeGroups32(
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
    // of four. The first two divide: their multiply-shifts would need 64-bit
    // products. `r ~/ 85` is exact as a multiply-shift for r < 7225 (checked
    // exhaustively), and its product stays below 2^27.
    q = v ~/ 7225;
    r = v - q * 7225;
    t = q ~/ 7225;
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

int _decodeGroups32(
  List<int> encoded,
  int i,
  int e,
  Uint8List out,
  int p,
  List<int> table,
) {
  int x, x1, x2, x3, x4, d, d1, d2, d3, d4, v;
  for (; i + 5 <= e; i += 5) {
    x = encoded[i];
    x1 = encoded[i + 1];
    x2 = encoded[i + 2];
    x3 = encoded[i + 3];
    x4 = encoded[i + 4];
    // All five codes are in the table (0 to 127) if no bit above the low 7
    // is set; a negative code sets one. `|` sees only the low 32 bits, so a
    // code beyond 2^32 is caught by the bound on the squares instead.
    if (((x | x1 | x2 | x3 | x4) & ~0x7F) != 0 ||
        x * x + x1 * x1 + x2 * x2 + x3 * x3 + x4 * x4 >= 81920) {
      break;
    }
    d = table[x];
    d1 = table[x1];
    d2 = table[x2];
    d3 = table[x3];
    d4 = table[x4];
    // A -1 sets the sign bit. Test the bit, not `< 0`: `|` is unsigned, so
    // the result is never negative.
    if (((d | d1 | d2 | d3 | d4) & 0x80000000) != 0) break;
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

int _decodeTextGroups32(
  String encoded,
  int i,
  int e,
  Uint8List out,
  int p,
  List<int> table,
) {
  int x, x1, x2, x3, x4, d, d1, d2, d3, d4, v;
  for (; i + 5 <= e; i += 5) {
    x = encoded.codeUnitAt(i);
    x1 = encoded.codeUnitAt(i + 1);
    x2 = encoded.codeUnitAt(i + 2);
    x3 = encoded.codeUnitAt(i + 3);
    x4 = encoded.codeUnitAt(i + 4);
    // A code unit is below 2^16, so `|` sees all of it.
    if ((x | x1 | x2 | x3 | x4) > 0x7F) break;
    d = table[x];
    d1 = table[x1];
    d2 = table[x2];
    d3 = table[x3];
    d4 = table[x4];
    // A -1 sets the sign bit. Test the bit, not `< 0`: `|` is unsigned, so
    // the result is never negative.
    if (((d | d1 | d2 | d3 | d4) & 0x80000000) != 0) break;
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
