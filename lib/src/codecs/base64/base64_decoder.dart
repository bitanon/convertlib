// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

part of 'base64.dart';

/// A specialized [AlphabetDecoder] for Base-64.
///
/// Strips trailing padding once, then decodes complete 4-character groups into
/// 3 bytes with straight-line code, leaving only the final partial group to the
/// bit-accumulator. This keeps the hot path free of the generic decoder's
/// per-character inner loop and padding bookkeeping.
///
/// Every intermediate value stays within 8 bits, so it is safe on the
/// JavaScript platform.
///
/// {@category Byte encodings}
final class Base64Decoder extends AlphabetDecoder {
  /// Creates a new [Base64Decoder] instance.
  ///
  /// Parameters:
  /// - The [alphabet] maps each input character to its 6-bit word.
  /// - If [padding] is not null, trailing occurrences of it are stripped before
  ///   decoding.
  const Base64Decoder({
    required super.alphabet,
    super.padding,
  }) : super(bits: 6);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> encoded) {
    // In range: reads stay below [len], at most the length of [encoded], and
    // [out] has floor(6 * len / 8) bytes: exactly what the groups of 4
    // characters (3 bytes each) and a tail of 2 or 3 (1 or 2 bytes) write.
    int i, p = 0, n, l;
    int c0, c1, c2, c3;
    int len = encoded.length;

    // Strip trailing padding. A padding character anywhere else is invalid.
    if (padding != null) {
      while (len > 0 && encoded[len - 1] == padding) {
        len--;
      }
    }

    n = ((len << 2) + (len << 1)) >>> 3; // (6 * len) ~/ 8
    final out = Uint8List(n);

    // Fast path: complete 4-character groups into 3 bytes.
    for (i = l = 0; i + 4 <= len; i += 4, l += 3) {
      c0 = _validate(alphabet, encoded, i);
      c1 = _validate(alphabet, encoded, i + 1);
      c2 = _validate(alphabet, encoded, i + 2);
      c3 = _validate(alphabet, encoded, i + 3);
      out[l] = (c0 << 2) | (c1 >>> 4);
      out[l + 1] = ((c1 & 0xF) << 4) | (c2 >>> 2);
      out[l + 2] = ((c2 & 0x3) << 6) | c3;
    }

    // Tail: the last 0 to 3 characters. Each adds 6 bits to the [p] bits not
    // yet written.
    if (i < len) {
      p = _validate(alphabet, encoded, i++);
    }
    if (i < len) {
      c1 = _validate(alphabet, encoded, i++);
      out[l] = (p << 2) | (c1 >>> 4);
      p = c1 & 0xF;
    }
    if (i < len) {
      c2 = _validate(alphabet, encoded, i++);
      out[l + 1] = (p << 4) | (c2 >>> 2);
      p = c2 & 0x3;
    }

    // A non-zero partial word means the input was not a valid length.
    if (p > 0) {
      throw FormatException('Invalid length or non-zero trailing bits');
    }

    return out;
  }

  /// Decodes the Base-64 text [input] to bytes.
  ///
  /// This is the same as [convert], but reads the code units of the [String]
  /// directly instead of a list of character codes.
  ///
  /// Throws:
  /// - [FormatException] if [input] has a character outside the alphabet,
  ///   or is not a valid length.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List decode(String input) {
    // In range: as in [convert], with [input] in place of [encoded].
    int i, p = 0, n, l;
    int c0, c1, c2, c3;
    int len = input.length;

    // Strip trailing padding. A padding character anywhere else is invalid.
    if (padding != null) {
      while (len > 0 && input.codeUnitAt(len - 1) == padding) {
        len--;
      }
    }

    n = ((len << 2) + (len << 1)) >>> 3; // (6 * len) ~/ 8
    final out = Uint8List(n);

    // Fast path: complete 4-character groups into 3 bytes.
    for (i = l = 0; i + 4 <= len; i += 4, l += 3) {
      c0 = _validateUnit(alphabet, input, i);
      c1 = _validateUnit(alphabet, input, i + 1);
      c2 = _validateUnit(alphabet, input, i + 2);
      c3 = _validateUnit(alphabet, input, i + 3);
      out[l] = (c0 << 2) | (c1 >>> 4);
      out[l + 1] = ((c1 & 0xF) << 4) | (c2 >>> 2);
      out[l + 2] = ((c2 & 0x3) << 6) | c3;
    }

    // Tail: the last 0 to 3 characters. Each adds 6 bits to the [p] bits not
    // yet written.
    if (i < len) {
      p = _validateUnit(alphabet, input, i++);
    }
    if (i < len) {
      c1 = _validateUnit(alphabet, input, i++);
      out[l] = (p << 2) | (c1 >>> 4);
      p = c1 & 0xF;
    }
    if (i < len) {
      c2 = _validateUnit(alphabet, input, i++);
      out[l + 1] = (p << 4) | (c2 >>> 2);
      p = c2 & 0x3;
    }

    // A non-zero partial word means the input was not a valid length.
    if (p > 0) {
      throw FormatException('Invalid length or non-zero trailing bits');
    }

    return out;
  }

  // [_validate] for the code unit of [input] at [i], which is never negative.
  // In range: every caller passes an [i] below the length of [input], and
  // [x] indexes [table] only after the check against its length.
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  static int _validateUnit(List<int> table, String input, int i) {
    final x = input.codeUnitAt(i);
    if (x >= table.length) {
      _invalid(x, i);
    }
    int y = table[x];
    if (y == __) {
      _invalid(x, i);
    }
    return y;
  }

  // In range: every caller passes an [i] below the length of [input], and
  // [x] indexes [table] only after the check against its length.
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  static int _validate(List<int> table, List<int> input, int i) {
    final x = input[i];
    if (x < 0 || x >= table.length) {
      _invalid(x, i);
    }
    int y = table[x];
    if (y == __) {
      _invalid(x, i);
    }
    return y;
  }

  // Throws for the invalid character [x] at [i]. Out of line, so that the
  // copies of [_validate] inlined in the decoding loop do not each build the
  // message.
  @pragma('vm:never-inline')
  static Never _invalid(int x, int i) =>
      throw FormatException('Invalid character at $i');
}
