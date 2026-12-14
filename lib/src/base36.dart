// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/base36.dart';

Base36Codec _codecFromParameters({bool upper = false}) =>
    upper ? Base36Codec.upper : Base36Codec.standard;

/// Converts 8-bit integer sequence to Base-36 character sequence.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [upper] is true, the [Base36Codec.upper] alphabet is used.
/// - [codec] is the [Base36Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// Each leading zero byte is encoded as `0`, so `[0, 0, 255]` encodes to
/// `0073`. The encoding takes time quadratic in the [input] length.
///
/// {@category Byte encodings}
String toBase36(
  List<int> input, {
  Base36Codec? codec,
  bool upper = false,
}) {
  codec ??= _codecFromParameters(upper: upper);
  return String.fromCharCodes(codec.encoder.convert(input));
}

/// Converts 8-bit integer sequence to Base-36 and returns the ASCII bytes.
///
/// This is the same as [toBase36] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [upper] is true, the [Base36Codec.upper] alphabet is used.
/// - [codec] is the [Base36Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// {@category Byte encodings}
Uint8List toBase36Bytes(
  List<int> input, {
  Base36Codec? codec,
  bool upper = false,
}) {
  codec ??= _codecFromParameters(upper: upper);
  return codec.encoder.convert(input);
}

/// Converts Base-36 character sequence to 8-bit integer sequence.
///
/// Parameters:
/// - [input] should be a valid Base-36 encoded string.
/// - [codec] is the [Base36Codec] to use. Default: [Base36Codec.standard].
///
/// Throws:
/// - [FormatException] if the [input] contains a character outside the
///   alphabet.
///
/// Each leading `0` decodes to a zero byte, so `0073` decodes to
/// `[0, 0, 255]`. Decoding accepts both cases, and there is no padding. The
/// decoding takes time quadratic in the [input] length. Limit the length of
/// untrusted input: a megabyte can take minutes.
///
/// {@category Byte encodings}
Uint8List fromBase36(
  String input, {
  Base36Codec codec = Base36Codec.standard,
}) =>
    codec.decoder.decode(input);

/// Converts a Base-36 string to an 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBase36]. See [fromBase36] for
/// the meaning of [codec].
///
/// {@category Byte encodings}
Uint8List? tryFromBase36(
  String input, {
  Base36Codec codec = Base36Codec.standard,
}) {
  try {
    return fromBase36(input, codec: codec);
  } on FormatException {
    return null;
  }
}
