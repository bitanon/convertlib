// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'byte.dart';
import 'radix_convert.dart' if (dart.library.io) 'radix_convert_io.dart';

// Radix conversion treats the whole input as one big number and converts it
// by repeated multiplication and division, so it is not bit-aligned like
// Base-32 or Base-64, and takes time quadratic in the input length. The
// arithmetic lives in `radix_convert.dart`, which is exact on the web, and in
// `radix_convert_io.dart`, which uses 64-bit integers on the VM and wasm.

/// A [ByteEncoder] that writes the input bytes as one big-endian number in
/// the radix of its [alphabet], like Base-58.
///
/// Each leading zero byte is written as the first character of the
/// [alphabet], which keeps the leading zeros that a number would drop. There
/// is no padding. The output length is not fixed, and encoding takes time
/// quadratic in the input length.
///
/// {@category Building blocks}
class RadixEncoder extends ByteEncoder {
  /// The character code of each digit value; its length is the radix, from 2
  /// to 256.
  final List<int> alphabet;

  /// Creates a new [RadixEncoder] instance.
  ///
  /// Parameters:
  /// - [bits] is the nominal bit-length of an output character, the radix's
  ///   bit-length rounded up. It is not used by the conversion.
  /// - The [alphabet] maps each digit value to its character code.
  const RadixEncoder({
    required super.bits,
    required this.alphabet,
  });

  /// Throws:
  /// - [ArgumentError] if the [alphabet] has fewer than 2 or more than 256
  ///   characters.
  @override
  Uint8List convert(List<int> input) {
    if (alphabet.length < 2 || alphabet.length > 256) {
      throw ArgumentError.value(
          alphabet.length, 'alphabet', 'should have 2 to 256 characters');
    }
    return radixEncode(input, alphabet);
  }
}

/// A [ByteDecoder] that reads the input characters as one big-endian number
/// in a [radix], like Base-58, and returns its bytes.
///
/// Each leading character of value zero decodes to a zero byte. Decoding
/// takes time quadratic in the input length.
///
/// {@category Building blocks}
class RadixDecoder extends ByteDecoder {
  /// The digit value of each character code, or -1 if the character is not
  /// in the alphabet. Character codes past its end are not in the alphabet.
  final List<int> alphabet;

  /// The number of digit values, from 2 to 256.
  final int radix;

  /// Creates a new [RadixDecoder] instance.
  ///
  /// Parameters:
  /// - [bits] is the nominal bit-length of an input character, the radix's
  ///   bit-length rounded up. It is not used by the conversion.
  /// - The [alphabet] maps each character code to its digit value, or -1.
  /// - The [radix] is the number of digit values.
  const RadixDecoder({
    required super.bits,
    required this.alphabet,
    required this.radix,
  });

  /// Throws:
  /// - [ArgumentError] if the [radix] is below 2 or above 256.
  /// - [FormatException] if the [encoded] input contains a character outside
  ///   the alphabet, or one whose value is not below the [radix].
  @override
  Uint8List convert(List<int> encoded) => radixDecode(encoded, alphabet, radix);

  /// Throws:
  /// - [ArgumentError] if the [radix] is below 2 or above 256.
  /// - [FormatException] if the [input] contains a character outside the
  ///   alphabet, or one whose value is not below the [radix].
  @override
  Uint8List decode(String input) => radixDecodeText(input, alphabet, radix);
}
