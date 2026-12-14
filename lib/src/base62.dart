// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/base62.dart';

Base62Codec _codecFromParameters({bool lowerFirst = false}) =>
    lowerFirst ? Base62Codec.lowerFirst : Base62Codec.standard;

/// Converts 8-bit integer sequence to Base-62 character sequence.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [lowerFirst] is true, the [Base62Codec.lowerFirst] alphabet is used.
/// - [codec] is the [Base62Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// Each leading zero byte is encoded as `0`, so `[0, 0, 255]` encodes to
/// `0047` with the [Base62Codec.standard] alphabet. The encoding takes time
/// quadratic in the [input] length.
///
/// {@category Byte encodings}
String toBase62(
  List<int> input, {
  Base62Codec? codec,
  bool lowerFirst = false,
}) {
  codec ??= _codecFromParameters(lowerFirst: lowerFirst);
  return String.fromCharCodes(codec.encoder.convert(input));
}

/// Converts 8-bit integer sequence to Base-62 and returns the ASCII bytes.
///
/// This is the same as [toBase62] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [lowerFirst] is true, the [Base62Codec.lowerFirst] alphabet is used.
/// - [codec] is the [Base62Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// {@category Byte encodings}
Uint8List toBase62Bytes(
  List<int> input, {
  Base62Codec? codec,
  bool lowerFirst = false,
}) {
  codec ??= _codecFromParameters(lowerFirst: lowerFirst);
  return codec.encoder.convert(input);
}

/// Converts Base-62 character sequence to 8-bit integer sequence.
///
/// Parameters:
/// - [input] should be a valid Base-62 encoded string.
/// - If [lowerFirst] is true, the [Base62Codec.lowerFirst] alphabet is used.
/// - [codec] is the [Base62Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// Throws:
/// - [FormatException] if the [input] contains a character outside the
///   alphabet.
///
/// Each leading `0` decodes to a zero byte, so `0047` decodes to
/// `[0, 0, 255]` with the [Base62Codec.standard] alphabet. Decoding is
/// case-sensitive, and there is no padding. The decoding takes time quadratic
/// in the [input] length. Limit the length of untrusted input: a megabyte
/// can take minutes.
///
/// {@category Byte encodings}
Uint8List fromBase62(
  String input, {
  Base62Codec? codec,
  bool lowerFirst = false,
}) {
  codec ??= _codecFromParameters(lowerFirst: lowerFirst);
  return codec.decoder.decode(input);
}

/// Converts a Base-62 string to an 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBase62]. See [fromBase62] for
/// the meaning of [lowerFirst] and [codec].
///
/// {@category Byte encodings}
Uint8List? tryFromBase62(
  String input, {
  Base62Codec? codec,
  bool lowerFirst = false,
}) {
  try {
    return fromBase62(input, codec: codec, lowerFirst: lowerFirst);
  } on FormatException {
    return null;
  }
}
