// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/base64/base64.dart';

Base64Codec _codecFromParameters({
  bool url = false,
  bool padding = false,
}) =>
    url
        ? (padding ? Base64Codec.urlSafe : Base64Codec.urlSafeNoPadding)
        : (padding ? Base64Codec.standard : Base64Codec.standardNoPadding);

/// Converts 8-bit integer sequence to 6-bit Base-64 character sequence.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers
/// - If [url] is true, URL and Filename-safe alphabet is used.
/// - If [padding] is true, the output will have padding characters.
/// - [codec] is the [Base64Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// {@category Byte encodings}
String toBase64(
  List<int> input, {
  Base64Codec? codec,
  bool url = false,
  bool padding = true,
}) {
  codec ??= _codecFromParameters(
    url: url,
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

/// Converts 8-bit integer sequence to Base-64 and returns the ASCII bytes.
///
/// This is the same as [toBase64] but returns the encoded characters as a
/// [Uint8List] of ASCII codes, skipping the intermediate [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers
/// - If [url] is true, URL and Filename-safe alphabet is used.
/// - If [padding] is true, the output will have padding characters.
/// - [codec] is the [Base64Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// {@category Byte encodings}
Uint8List toBase64Bytes(
  List<int> input, {
  Base64Codec? codec,
  bool url = false,
  bool padding = true,
}) {
  codec ??= _codecFromParameters(
    url: url,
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

/// Converts 6-bit Base-64 character sequence to 8-bit integer sequence.
///
/// Parameters:
/// - [input] should be a valid base-64 encoded string.
/// - If [padding] is true, the [input] may contain padding characters, which
///   are ignored during decoding.
/// - [codec] is the [Base64Codec] to use. It is derived from the other
///   parameters if not provided.
///
/// Throws:
/// - [FormatException] if the [input] contains a character outside the
///   alphabet (including a padding character anywhere but the end), or if the
///   bits left over after the last complete byte are not all zero.
///
/// This implementation can handle both the original and URL/filename-safe
/// alphabets. Decoding is lenient, unlike `dart:convert`:
/// - Any number of trailing padding characters is accepted and stripped, so
///   `Zg`, `Zg=`, `Zg==`, and `Zg===` all decode to `[0x66]`.
/// - Leftover zero bits that do not fill a byte are discarded without checking
///   the length, so `A` decodes to `[]` and `AAAAA` decodes to `[0, 0, 0]`.
///
/// {@category Byte encodings}
Uint8List fromBase64(
  String input, {
  Base64Codec? codec,
  bool padding = true,
}) {
  codec ??= _codecFromParameters(padding: padding);
  return codec.decoder.decode(input);
}

/// Converts a Base-64 string to an 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBase64]. See [fromBase64] for
/// the meaning of [codec] and [padding].
///
/// {@category Byte encodings}
Uint8List? tryFromBase64(
  String input, {
  Base64Codec? codec,
  bool padding = true,
}) {
  try {
    return fromBase64(input, codec: codec, padding: padding);
  } on FormatException {
    return null;
  }
}
