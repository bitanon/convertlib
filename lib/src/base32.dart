// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/base32.dart';

Base32Codec _codecFromParameters({
  bool lower = false,
  bool padding = false,
}) =>
    lower
        ? (padding ? Base32Codec.lowercase : Base32Codec.lowercaseNoPadding)
        : (padding ? Base32Codec.standard : Base32Codec.standardNoPadding);

/// Converts 8-bit integer sequence to 5-bit Base-32 character sequence.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers
/// - If [lower] is true, the [Base32Codec.lowercase] alphabet is used.
/// - If [padding] is true, the output will have padding characters.
/// - [codec] is the [Base32Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// {@category Byte encodings}
String toBase32(
  List<int> input, {
  Base32Codec? codec,
  bool lower = false,
  bool padding = true,
}) {
  codec ??= _codecFromParameters(
    lower: lower,
    padding: padding,
  );
  final out = codec.encoder.convert(input);
  int end = out.length;
  if (!padding) {
    while (end > 0 && out[end - 1] == 0x3d) {
      end--;
    }
  }
  return String.fromCharCodes(out, 0, end);
}

/// Converts 8-bit integer sequence to Base-32 and returns the ASCII bytes.
///
/// This is the same as [toBase32] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers
/// - If [lower] is true, the [Base32Codec.lowercase] alphabet is used.
/// - If [padding] is true, the output will have padding characters.
/// - [codec] is the [Base32Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// {@category Byte encodings}
Uint8List toBase32Bytes(
  List<int> input, {
  Base32Codec? codec,
  bool lower = false,
  bool padding = true,
}) {
  codec ??= _codecFromParameters(
    lower: lower,
    padding: padding,
  );
  final out = codec.encoder.convert(input);
  if (padding) {
    return out;
  }
  int end = out.length;
  while (end > 0 && out[end - 1] == 0x3d) {
    end--;
  }
  if (end == out.length) {
    return out;
  } else {
    return out.sublist(0, end);
  }
}

/// Converts 5-bit Base-32 character sequence to 8-bit integer sequence.
///
/// Parameters:
/// - [input] should be a valid base-32 encoded string.
/// - If [padding] is true, the [input] may contain padding characters, which
///   are ignored during decoding.
/// - [codec] is the [Base32Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// Throws:
/// - [FormatException] if the [input] contains a character outside the
///   alphabet (including a padding character anywhere but the end), or if the
///   bits left over after the last complete byte are not all zero.
///
/// This implementation can handle both uppercase and lowercase alphabets.
/// Decoding is lenient, unlike [RFC-4648][rfc] which it otherwise follows:
/// - Any number of trailing padding characters is accepted and stripped, so
///   `MY`, `MY======`, and `MY=` all decode to `[0x66]`.
/// - Leftover zero bits that do not fill a byte are discarded without checking
///   the length, so `A` decodes to `[]` and `AAA` decodes to `[0]`.
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc4648
///
/// {@category Byte encodings}
Uint8List fromBase32(
  String input, {
  Base32Codec? codec,
  bool padding = true,
}) {
  codec ??= _codecFromParameters(padding: padding);
  return codec.decoder.decode(input);
}

/// Converts a Base-32 string to an 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBase32]. See [fromBase32] for
/// the meaning of [codec] and [padding].
///
/// {@category Byte encodings}
Uint8List? tryFromBase32(
  String input, {
  Base32Codec? codec,
  bool padding = true,
}) {
  try {
    return fromBase32(input, codec: codec, padding: padding);
  } on FormatException {
    return null;
  }
}
