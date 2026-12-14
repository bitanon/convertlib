// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/utf16.dart';

/// Converts a [String] to UTF-16 octets ([RFC 2781][rfc]).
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
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc2781
///
/// {@category Text encodings}
Uint8List toUtf16(
  String input, {
  bool littleEndian = false,
  bool bom = false,
  UTF16Codec? codec,
}) {
  codec ??= UTF16Codec(littleEndian: littleEndian, bom: bom);
  return codec.encoder.encode(input);
}

/// Converts UTF-16 octets ([RFC 2781][rfc]) to a [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [littleEndian] is true, each code unit is read with its low byte
///   first, unless a byte order mark says otherwise.
/// - If [bom] is true, a byte order mark at the start chooses the byte order
///   and is removed. Otherwise, it is decoded as U+FEFF.
/// - If [allowMalformed] is true, an input value outside `0..255` is clipped
///   to its low 8 bits, and each surrogate that is not part of a pair, and an
///   odd last byte, decode to `U+FFFD` instead of throwing.
/// - [codec] overrides [littleEndian], [bom] and [allowMalformed] when given.
///
/// Throws:
/// - [FormatException] if the [input] has an odd length, a surrogate that is
///   not part of a pair, or a value outside `0..255`, unless
///   [allowMalformed] is true.
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc2781
///
/// {@category Text encodings}
String fromUtf16(
  List<int> input, {
  bool littleEndian = false,
  bool bom = false,
  bool allowMalformed = false,
  UTF16Codec? codec,
}) {
  codec ??= UTF16Codec(
      littleEndian: littleEndian, bom: bom, allowMalformed: allowMalformed);
  return codec.decoder.decode(input);
}

/// Converts UTF-16 octets to a [String], returning `null` instead of throwing
/// when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromUtf16]. See [fromUtf16] for
/// the meaning of [littleEndian], [bom], [allowMalformed] and [codec].
///
/// {@category Text encodings}
String? tryFromUtf16(
  List<int> input, {
  bool littleEndian = false,
  bool bom = false,
  bool allowMalformed = false,
  UTF16Codec? codec,
}) {
  try {
    return fromUtf16(input,
        littleEndian: littleEndian,
        bom: bom,
        allowMalformed: allowMalformed,
        codec: codec);
  } on FormatException {
    return null;
  }
}
