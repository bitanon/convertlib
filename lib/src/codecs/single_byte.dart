// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// The shared core of the single-byte text codecs, ISO-8859-1 (max 0xFF) and
// ASCII (max 0x7F): each character is one byte holding its code.

import 'dart:typed_data';

/// Returns the code units of [input] as bytes.
///
/// Throws a [FormatException] if a code unit is above [max].
@pragma('vm:unsafe:no-bounds-checks')
Uint8List encodeString(String input, int max) {
  // In range: [out] has a byte per code unit, written at [i] below the
  // length: the 8-wide loop runs while 8 remain ([m] is [n] rounded down to
  // a multiple of 8), and the other loops read below [n] too.
  final int n = input.length, m = n & ~7;
  final out = Uint8List(n);
  // One check after the loops: the OR of all code units is above [max]
  // (2^k - 1) only if one of them is. 8 units a step: the loop of one unit
  // ran 8-24% slower, by how its code was placed in the program.
  int i = 0, all = 0, x, x1, x2, x3, x4, x5, x6, x7;
  for (; i < m; i += 8) {
    x = input.codeUnitAt(i);
    x1 = input.codeUnitAt(i + 1);
    x2 = input.codeUnitAt(i + 2);
    x3 = input.codeUnitAt(i + 3);
    x4 = input.codeUnitAt(i + 4);
    x5 = input.codeUnitAt(i + 5);
    x6 = input.codeUnitAt(i + 6);
    x7 = input.codeUnitAt(i + 7);
    all |= x | x1 | x2 | x3 | x4 | x5 | x6 | x7;
    out[i] = x;
    out[i + 1] = x1;
    out[i + 2] = x2;
    out[i + 3] = x3;
    out[i + 4] = x4;
    out[i + 5] = x5;
    out[i + 6] = x6;
    out[i + 7] = x7;
  }
  for (; i < n; i++) {
    x = input.codeUnitAt(i);
    all |= x;
    out[i] = x;
  }
  if (all > max) {
    for (i = 0; i < n; ++i) {
      x = input.codeUnitAt(i);
      if (x > max) {
        throw FormatException('Invalid character $x at $i');
      }
    }
  }
  return out;
}

/// Returns the codes in [input] as bytes.
///
/// Throws a [FormatException] if a code is negative or above [max].
@pragma('vm:unsafe:no-bounds-checks')
Uint8List encodeCodes(List<int> input, int max) {
  // In range: [i] is below [n], the length of both [input] and [out].
  final n = input.length;
  final out = Uint8List(n);
  for (int i = 0; i < n; ++i) {
    final x = input[i];
    if (x < 0 || x > max) {
      throw FormatException('Invalid character $x at $i');
    }
    out[i] = x;
  }
  return out;
}

/// Returns the character codes of the bytes in [input]: the bytes
/// themselves when all are valid.
///
/// A byte is valid if it is in `0..max`. An invalid one throws a
/// [FormatException], or is replaced with `U+FFFD` if [lenient] is true.
@pragma('vm:unsafe:no-bounds-checks')
List<int> decodeCodes(List<int> input, int max, bool lenient) {
  // In range: [i] is below [n], the length of both [input] and [out].
  final n = input.length;
  if (input is Uint8List) {
    if (max == 0xFF || _below(input, max)) {
      return input;
    }
    return _replace(input, max, lenient);
  }
  final out = Uint8List(n);
  for (int i = 0; i < n; ++i) {
    final x = input[i];
    if (x < 0 || x > max) {
      return _replace(input, max, lenient);
    }
    out[i] = x;
  }
  return out;
}

/// Returns the string of the bytes in [input]; see [decodeCodes].
@pragma('vm:prefer-inline')
String decodeString(List<int> input, int max, bool lenient) {
  final codes = decodeCodes(input, max, lenient);
  // From a Uint8List, String.fromCharCodes copies natively; from any other
  // list it scans each element first.
  return String.fromCharCodes(codes);
}

/// Whether every byte of [input] is at most [max], which is 2^k - 1.
// In range: the 0 to 3 bytes before the first aligned word are read only
// below [n], the word view covers whole words after them, and the rest is
// read below [n].
@pragma('vm:unsafe:no-bounds-checks')
bool _below(Uint8List input, int max) {
  final n = input.length;
  // Bytes up to a 4-byte boundary, then whole 32-bit words, then the rest.
  int i = (-input.offsetInBytes) & 3;
  int all = 0;
  if (i >= n) {
    for (int j = 0; j < n; ++j) {
      all |= input[j];
    }
    return all <= max;
  }
  for (int j = 0; j < i; ++j) {
    all |= input[j];
  }
  final words = Uint32List.view(
    input.buffer,
    input.offsetInBytes + i,
    (n - i) >>> 2,
  );
  int wide = 0;
  for (int j = 0; j < words.length; ++j) {
    wide |= words[j];
  }
  all |= wide | (wide >>> 8) | (wide >>> 16) | (wide >>> 24);
  for (i += words.length << 2; i < n; ++i) {
    all |= input[i];
  }
  return (all & 0xFF) <= max;
}

/// [decodeCodes] for an [input] with an invalid byte: throws at the first
/// one, or, if [lenient], returns the codes with each invalid byte replaced
/// with `U+FFFD`.
// In range: [i] is below [n], the length of both [input] and [out].
@pragma('vm:unsafe:no-bounds-checks')
List<int> _replace(List<int> input, int max, bool lenient) {
  final n = input.length;
  final out = Uint16List(n);
  for (int i = 0; i < n; ++i) {
    final x = input[i];
    if (x >= 0 && x <= max) {
      out[i] = x;
    } else if (lenient) {
      out[i] = 0xFFFD;
    } else {
      throw FormatException('Invalid byte $x at $i');
    }
  }
  return out;
}
