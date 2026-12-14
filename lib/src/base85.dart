// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/base85/base85.dart';

/// Converts 8-bit integer sequence to Base-85 character sequence.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - [codec] is the [Base85Codec] to use. Default: [Base85Codec.standard],
///   Ascii85.
///
/// Throws:
/// - [FormatException] if the [codec] limits the input length, and the
///   [input] does not fit: [Base85Codec.z85] takes a multiple of 4 bytes, and
///   [Base85Codec.ipv6] exactly 16.
///
/// Each group of 4 bytes is written as 5 characters, and a final group of 1
/// to 3 bytes as 2 to 4 characters.
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
String toBase85(
  List<int> input, {
  Base85Codec codec = Base85Codec.standard,
}) =>
    String.fromCharCodes(codec.encoder.convert(input));

/// Converts 8-bit integer sequence to Base-85 and returns the ASCII bytes.
///
/// This is the same as [toBase85] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - [codec] is the [Base85Codec] to use. Default: [Base85Codec.standard],
///   Ascii85.
///
/// Throws:
/// - [FormatException] if the [codec] limits the input length, and the
///   [input] does not fit.
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
Uint8List toBase85Bytes(
  List<int> input, {
  Base85Codec codec = Base85Codec.standard,
}) =>
    codec.encoder.convert(input);

/// Converts Base-85 character sequence to 8-bit integer sequence.
///
/// Parameters:
/// - [input] should be a valid Base-85 encoded string.
/// - [codec] is the [Base85Codec] to use. Default: [Base85Codec.standard],
///   Ascii85, which also accepts a `<~ ~>` frame and whitespace.
///
/// Throws:
/// - [FormatException] if the [input] contains a character outside the
///   alphabet, a group that does not fit in 4 bytes, or a length the [codec]
///   does not accept (a final group of 1 character, for example).
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
Uint8List fromBase85(
  String input, {
  Base85Codec codec = Base85Codec.standard,
}) =>
    codec.decoder.decode(input);

/// Converts a Base-85 string to an 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBase85]. See [fromBase85] for
/// the meaning of [codec].
///
/// {@category Byte encodings}
Uint8List? tryFromBase85(
  String input, {
  Base85Codec codec = Base85Codec.standard,
}) {
  try {
    return fromBase85(input, codec: codec);
  } on FormatException {
    return null;
  }
}
