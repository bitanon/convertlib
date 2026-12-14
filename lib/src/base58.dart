// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/base58.dart';

/// Converts 8-bit integer sequence to Base-58 character sequence.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - [codec] is the [Base58Codec] to use. Default: [Base58Codec.standard],
///   the Bitcoin alphabet.
///
/// Each leading zero byte is encoded as the first character of the alphabet,
/// so `[0, 0, 1]` encodes to `112` with the Bitcoin alphabet. The encoding
/// takes time quadratic in the [input] length.
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
String toBase58(
  List<int> input, {
  Base58Codec codec = Base58Codec.standard,
}) =>
    String.fromCharCodes(codec.encoder.convert(input));

/// Converts 8-bit integer sequence to Base-58 and returns the ASCII bytes.
///
/// This is the same as [toBase58] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - [codec] is the [Base58Codec] to use. Default: [Base58Codec.standard],
///   the Bitcoin alphabet.
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
Uint8List toBase58Bytes(
  List<int> input, {
  Base58Codec codec = Base58Codec.standard,
}) =>
    codec.encoder.convert(input);

/// Converts Base-58 character sequence to 8-bit integer sequence.
///
/// Parameters:
/// - [input] should be a valid Base-58 encoded string.
/// - [codec] is the [Base58Codec] to use. Default: [Base58Codec.standard],
///   the Bitcoin alphabet.
///
/// Throws:
/// - [FormatException] if the [input] contains a character outside the
///   alphabet.
///
/// Each leading first character of the alphabet decodes to a zero byte, so
/// `112` decodes to `[0, 0, 1]` with the Bitcoin alphabet. Decoding is
/// case-sensitive, and there is no padding. The decoding takes time quadratic
/// in the [input] length. Limit the length of untrusted input: a megabyte
/// can take minutes.
///
/// {@category Byte encodings}
@pragma('vm:prefer-inline')
Uint8List fromBase58(
  String input, {
  Base58Codec codec = Base58Codec.standard,
}) =>
    codec.decoder.decode(input);

/// Converts a Base-58 string to an 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBase58]. See [fromBase58] for
/// the meaning of [codec].
///
/// {@category Byte encodings}
Uint8List? tryFromBase58(
  String input, {
  Base58Codec codec = Base58Codec.standard,
}) {
  try {
    return fromBase58(input, codec: codec);
  } on FormatException {
    return null;
  }
}
