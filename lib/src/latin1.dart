// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/latin1.dart';

@pragma('vm:prefer-inline')
ISO8859Codec _codecFromParameters({bool allowMalformed = false}) =>
    allowMalformed ? ISO8859Codec.lenient : ISO8859Codec.standard;

/// Converts a [String] to ISO-8859-1 (Latin-1) bytes ([ISO/IEC 8859-1][spec]): one byte per
/// character.
///
/// Parameters:
/// - [input] is the string to encode.
/// - [codec] is the codec to use. Both instances encode alike.
///
/// Throws:
/// - [FormatException] if the [input] has a character above `U+00FF`.
///
/// [spec]: https://en.wikipedia.org/wiki/ISO/IEC_8859-1
///
/// {@category Text encodings}
@pragma('vm:prefer-inline')
Uint8List toLatin1(
  String input, {
  ISO8859Codec codec = ISO8859Codec.standard,
}) =>
    codec.encoder.encode(input);

/// Converts ISO-8859-1 (Latin-1) bytes ([ISO/IEC 8859-1][spec]) to a [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [allowMalformed] is true, an input value outside `0..255` decodes
///   to `U+FFFD` instead of throwing.
/// - [codec] overrides [allowMalformed] when given.
///
/// Throws:
/// - [FormatException] if the [input] has a value outside `0..255`, unless
///   [allowMalformed] is true.
///
/// [spec]: https://en.wikipedia.org/wiki/ISO/IEC_8859-1
///
/// {@category Text encodings}
@pragma('vm:prefer-inline')
String fromLatin1(
  List<int> input, {
  bool allowMalformed = false,
  ISO8859Codec? codec,
}) {
  codec ??= _codecFromParameters(allowMalformed: allowMalformed);
  return codec.decoder.decode(input);
}

/// Converts ISO-8859-1 (Latin-1) bytes to a [String], returning `null` instead of
/// throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromLatin1]. See [fromLatin1] for the
/// meaning of [allowMalformed] and [codec].
///
/// {@category Text encodings}
String? tryFromLatin1(
  List<int> input, {
  bool allowMalformed = false,
  ISO8859Codec? codec,
}) {
  try {
    return fromLatin1(input, allowMalformed: allowMalformed, codec: codec);
  } on FormatException {
    return null;
  }
}
