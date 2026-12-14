// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/ascii.dart';

@pragma('vm:prefer-inline')
ASCIICodec _codecFromParameters({bool allowMalformed = false}) =>
    allowMalformed ? ASCIICodec.lenient : ASCIICodec.standard;

/// Converts a [String] to US-ASCII bytes ([RFC 20][spec]): one byte per
/// character.
///
/// Parameters:
/// - [input] is the string to encode.
/// - [codec] is the codec to use. Both instances encode alike.
///
/// Throws:
/// - [FormatException] if the [input] has a character above `U+007F`.
///
/// [spec]: https://datatracker.ietf.org/doc/html/rfc20
///
/// {@category Text encodings}
@pragma('vm:prefer-inline')
Uint8List toAscii(
  String input, {
  ASCIICodec codec = ASCIICodec.standard,
}) =>
    codec.encoder.encode(input);

/// Converts US-ASCII bytes ([RFC 20][spec]) to a [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [allowMalformed] is true, an input value outside `0..127` decodes
///   to `U+FFFD` instead of throwing.
/// - [codec] overrides [allowMalformed] when given.
///
/// Throws:
/// - [FormatException] if the [input] has a value outside `0..127`, unless
///   [allowMalformed] is true.
///
/// [spec]: https://datatracker.ietf.org/doc/html/rfc20
///
/// {@category Text encodings}
@pragma('vm:prefer-inline')
String fromAscii(
  List<int> input, {
  bool allowMalformed = false,
  ASCIICodec? codec,
}) {
  codec ??= _codecFromParameters(allowMalformed: allowMalformed);
  return codec.decoder.decode(input);
}

/// Converts US-ASCII bytes to a [String], returning `null` instead of
/// throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromAscii]. See [fromAscii] for the
/// meaning of [allowMalformed] and [codec].
///
/// {@category Text encodings}
String? tryFromAscii(
  List<int> input, {
  bool allowMalformed = false,
  ASCIICodec? codec,
}) {
  try {
    return fromAscii(input, allowMalformed: allowMalformed, codec: codec);
  } on FormatException {
    return null;
  }
}
