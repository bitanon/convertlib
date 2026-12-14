// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/base45.dart';

/// Converts 8-bit integer sequence to Base-45 character sequence.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - [codec] is the [Base45Codec] to use. Default: [Base45Codec.standard].
///
/// Each group of 2 bytes is written as 3 characters, and a final single byte
/// as 2 characters.
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
String toBase45(
  List<int> input, {
  Base45Codec codec = Base45Codec.standard,
}) =>
    String.fromCharCodes(codec.encoder.convert(input));

/// Converts 8-bit integer sequence to Base-45 and returns the ASCII bytes.
///
/// This is the same as [toBase45] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - [codec] is the [Base45Codec] to use. Default: [Base45Codec.standard].
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
Uint8List toBase45Bytes(
  List<int> input, {
  Base45Codec codec = Base45Codec.standard,
}) =>
    codec.encoder.convert(input);

/// Converts Base-45 character sequence to 8-bit integer sequence.
///
/// Parameters:
/// - [input] should be a valid Base-45 encoded string.
/// - [codec] is the [Base45Codec] to use. Default: [Base45Codec.standard].
///
/// Throws:
/// - [FormatException] if the [input] contains a character outside the
///   alphabet (lowercase letters included), a group of 3 characters above
///   65535, a final group of 2 characters above 255, or a final group of 1
///   character.
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
Uint8List fromBase45(
  String input, {
  Base45Codec codec = Base45Codec.standard,
}) =>
    codec.decoder.decode(input);

/// Converts a Base-45 string to an 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBase45]. See [fromBase45] for
/// the meaning of [codec].
///
/// {@category Byte encodings}
Uint8List? tryFromBase45(
  String input, {
  Base45Codec codec = Base45Codec.standard,
}) {
  try {
    return fromBase45(input, codec: codec);
  } on FormatException {
    return null;
  }
}
