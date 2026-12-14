// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/utf8/utf8.dart';

UTF8Codec _codecFromParameters({bool allowMalformed = false}) =>
    allowMalformed ? UTF8Codec.lenient : UTF8Codec.standard;

/// Converts UTF-8 character code points to 8-bit UTF-8 octet sequence.
///
/// Parameters:
/// - [input] is a sequence of UTF-8 character code points.
/// - [codec] is the [UTF8Codec] to use.
///
/// Throws:
/// - [FormatException] if the [input] contains unpaired surrogates.
///
/// Unlike the encoder from `dart:convert`, which replaces unpaired surrogates
/// with the replacement character `U+FFFD`, this implementation rejects them.
///
/// {@category Text encodings}
@pragma('vm:prefer-inline')
@pragma('dart2js:tryInline')
Uint8List toUtf8(
  String input, {
  UTF8Codec codec = UTF8Codec.standard,
}) =>
    codec.encoder.encode(input);

/// Converts 8-bit UTF-8 octet sequence to UTF-8 character code points.
///
/// Parameters:
/// - [input] should be a valid UTF-8 octet sequence.
/// - If [allowMalformed] is true, the [UTF8Codec.lenient] codec is used:
///   elements outside `0..255` are clipped to their low 8 bits, and each
///   ill-formed sequence is replaced by `U+FFFD` instead of throwing.
/// - [codec] is the [UTF8Codec] to use. It overrides [allowMalformed].
///
/// Throws:
/// - [FormatException] if the [input] is not a valid UTF-8 octet sequence,
///   unless [allowMalformed] is true.
///
/// {@category Text encodings}
@pragma('vm:prefer-inline')
@pragma('dart2js:tryInline')
String fromUtf8(
  List<int> input, {
  bool allowMalformed = false,
  UTF8Codec? codec,
}) {
  codec ??= _codecFromParameters(allowMalformed: allowMalformed);
  return codec.decoder.decode(input);
}

/// Converts a UTF-8 octet sequence to code points, returning `null` instead of
/// throwing when the [input] is not a valid UTF-8 octet sequence.
///
/// This is the non-throwing counterpart of [fromUtf8]. See [fromUtf8] for the
/// meaning of [allowMalformed] and [codec].
///
/// {@category Text encodings}
String? tryFromUtf8(
  List<int> input, {
  bool allowMalformed = false,
  UTF8Codec? codec,
}) {
  try {
    return fromUtf8(input, allowMalformed: allowMalformed, codec: codec);
  } on FormatException {
    return null;
  }
}
