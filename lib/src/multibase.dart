// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/multibase.dart';

/// Encodes 8-bit integer sequence as [multibase][spec] text in the encoding
/// [base]: its prefix character, then the encoded bytes.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - [base] is the encoding, like [Multibase.base58Btc] (prefix `z`) or
///   [Multibase.base64] (prefix `m`).
///
/// Throws:
/// - [FormatException] if the [base] cannot encode the [input], as when
///   [input] has a value outside `0..255` for a radix encoding.
///
/// [spec]: https://github.com/multiformats/multibase
String toMultibase(List<int> input, Multibase base) => base.encode(input);

/// Decodes [multibase][spec] text to 8-bit integer sequence, in the encoding
/// that its first character names.
///
/// Parameters:
/// - [input] is the multibase text. Use [Multibase.of] to find its encoding.
///
/// Throws:
/// - [FormatException] if [input] is empty, starts with a character that is
///   not the prefix of a [Multibase] encoding, or the rest of it is not valid
///   in that encoding.
///
/// [spec]: https://github.com/multiformats/multibase
Uint8List fromMultibase(String input) {
  final base = Multibase.of(input);
  if (base == null) {
    throw FormatException(
        input.isEmpty ? 'Empty multibase text' : 'Unknown multibase prefix',
        input,
        0);
  }
  return base.decode(input);
}

/// Decodes [multibase][spec] text to 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromMultibase].
///
/// [spec]: https://github.com/multiformats/multibase
Uint8List? tryFromMultibase(String input) {
  try {
    return fromMultibase(input);
  } on FormatException {
    return null;
  }
}
