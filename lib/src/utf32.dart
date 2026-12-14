// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/utf32.dart';

/// Converts a [String] to UTF-32 octets ([Unicode, section 3.9][u39]).
///
/// Parameters:
/// - [input] is the string to encode.
/// - If [littleEndian] is true, each code unit is written with its low byte
///   first. Otherwise, its high byte is first.
/// - If [bom] is true, the output starts with a byte order mark.
/// - [codec] overrides [littleEndian] and [bom] when given.
///
/// Throws:
/// - [FormatException] if the [input] has a surrogate that is not part of a
///   pair.
///
/// [u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
///
/// {@category Text encodings}
Uint8List toUtf32(
  String input, {
  bool littleEndian = false,
  bool bom = false,
  UTF32Codec? codec,
}) {
  codec ??= UTF32Codec(littleEndian: littleEndian, bom: bom);
  return codec.encoder.encode(input);
}

/// Converts UTF-32 octets ([Unicode, section 3.9][u39]) to a [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [littleEndian] is true, each code unit is read with its low byte
///   first, unless a byte order mark says otherwise.
/// - If [bom] is true, a byte order mark at the start chooses the byte order
///   and is removed. Otherwise, it is decoded as U+FEFF.
/// - If [allowMalformed] is true, an input value outside `0..255` is clipped
///   to its low 8 bits, and each code unit that is a surrogate or above
///   U+10FFFF, and 1 to 3 bytes left at the end, decode to `U+FFFD` instead
///   of throwing.
/// - [codec] overrides [littleEndian], [bom] and [allowMalformed] when given.
///
/// Throws:
/// - [FormatException] if the [input] has a length that is not a multiple
///   of 4, a code unit that is a surrogate or above U+10FFFF, or a value
///   outside `0..255`, unless [allowMalformed] is true.
///
/// [u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
///
/// {@category Text encodings}
String fromUtf32(
  List<int> input, {
  bool littleEndian = false,
  bool bom = false,
  bool allowMalformed = false,
  UTF32Codec? codec,
}) {
  codec ??= UTF32Codec(
      littleEndian: littleEndian, bom: bom, allowMalformed: allowMalformed);
  return codec.decoder.decode(input);
}

/// Converts UTF-32 octets to a [String], returning `null` instead of throwing
/// when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromUtf32]. See [fromUtf32] for
/// the meaning of [littleEndian], [bom], [allowMalformed] and [codec].
///
/// {@category Text encodings}
String? tryFromUtf32(
  List<int> input, {
  bool littleEndian = false,
  bool bom = false,
  bool allowMalformed = false,
  UTF32Codec? codec,
}) {
  try {
    return fromUtf32(input,
        littleEndian: littleEndian,
        bom: bom,
        allowMalformed: allowMalformed,
        codec: codec);
  } on FormatException {
    return null;
  }
}
