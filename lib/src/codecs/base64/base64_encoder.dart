// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

part of 'base64.dart';

/// A specialized single-pass [AlphabetEncoder] for Base-64.
///
/// Processes the input 3 bytes at a time into 4 characters, writing directly
/// into a single correctly-sized (and, if applicable, padded) output buffer.
/// This avoids the multiple regroup/lookup/pad passes of the generic engine.
///
/// {@category Byte encodings}
final class Base64Encoder extends AlphabetEncoder {
  /// Creates a new [Base64Encoder] instance.
  ///
  /// Parameters:
  /// - The [alphabet] maps each 6-bit word to its output character.
  /// - If [padding] is not null, the output is padded with it to a multiple of
  ///   4 characters.
  const Base64Encoder({
    required super.alphabet,
    super.padding,
  }) : super(bits: 6);

  /// Throws:
  /// - [ArgumentError] if the [alphabet] has fewer than 64 characters.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    // In range: [input] is read below its length, [out] is sized for each
    // group of 3 bytes, the last partial group and the padding, and a 6-bit
    // word indexes the caller's [alphabet], checked to have 64 entries.
    final table = alphabet;
    if (table.length < 64) {
      throw ArgumentError.value(
          table.length, 'alphabet', 'should have at least 64 characters');
    }
    final pad = padding;
    int n = input.length;
    int full = n ~/ 3;
    int rem = n - full * 3;

    int outLen;
    if (pad != null) {
      outLen = (full + (rem == 0 ? 0 : 1)) << 2;
    } else {
      outLen = (full << 2) + (rem == 0 ? 0 : rem + 1);
    }
    var out = Uint8List(outLen);

    int i = 0, j = 0, b0, b1, b2;
    for (int g = 0; g < full; ++g) {
      b0 = input[i++] & 0xFF;
      b1 = input[i++] & 0xFF;
      b2 = input[i++] & 0xFF;
      out[j++] = table[b0 >>> 2];
      out[j++] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
      out[j++] = table[((b1 & 0xF) << 2) | (b2 >>> 6)];
      out[j++] = table[b2 & 0x3F];
    }

    if (rem == 1) {
      b0 = input[i] & 0xFF;
      out[j++] = table[b0 >>> 2];
      out[j++] = table[(b0 & 0x3) << 4];
      if (pad != null) {
        out[j++] = pad;
        out[j++] = pad;
      }
    } else if (rem == 2) {
      b0 = input[i] & 0xFF;
      b1 = input[i + 1] & 0xFF;
      out[j++] = table[b0 >>> 2];
      out[j++] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
      out[j++] = table[(b1 & 0xF) << 2];
      if (pad != null) {
        out[j++] = pad;
      }
    }

    return out;
  }
}
