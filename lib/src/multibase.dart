// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/multibase.dart';

/// Encodes 8-bit integer sequence as [multibase][spec] text in the encoding
/// [base]: its prefix character, then the encoded bytes.
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers. Only the low 8 bits of each
///   element are used.
/// - [base] is the encoding, like [Multibase.base58Btc] (prefix `z`) or
///   [Multibase.base64] (prefix `m`).
///
/// [spec]: https://github.com/multiformats/multibase
///
/// {@category Addresses and identifiers}
String toMultibase(List<int> input, Multibase base) => base.encode(input);

/// Decodes [multibase][spec] text to 8-bit integer sequence, in the encoding
/// that its first character names.
///
/// Parameters:
/// - [input] is the multibase text. Use [Multibase.of] to find its encoding.
/// - [bases], if given, are the encodings to accept; any other throws before
///   it is decoded. The input picks its encoding, and the radix ones
///   ([Multibase.base10], [Multibase.base36], [Multibase.base36Upper],
///   [Multibase.base58Btc] and [Multibase.base58Flickr]) take time that
///   grows with the square of the length: for untrusted input, accept only
///   the encodings you expect.
///
/// Decoding is lenient, as [Multibase] describes, so several texts can
/// decode to the same bytes. To compare or look up multibase text, such as
/// a CID, compare the decoded bytes, or the text [toMultibase] writes for
/// them, not the text as given.
///
/// Throws:
/// - [FormatException] if [input] is empty, starts with a character that is
///   not the prefix of a [Multibase] encoding or of one in [bases], or the
///   rest of it is not valid in that encoding. The exception does not hold
///   the [input], which may be a secret.
///
/// [spec]: https://github.com/multiformats/multibase
///
/// {@category Addresses and identifiers}
Uint8List fromMultibase(String input, {Iterable<Multibase>? bases}) {
  final base = Multibase.of(input);
  if (base == null) {
    throw FormatException(
        input.isEmpty ? 'Empty multibase text' : 'Unknown multibase prefix');
  }
  if (bases != null && !bases.contains(base)) {
    throw FormatException('Multibase ${base.code} is not accepted');
  }
  return base.decode(input);
}

/// Decodes [multibase][spec] text to 8-bit integer sequence, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromMultibase]. See
/// [fromMultibase] for the meaning of [bases].
///
/// [spec]: https://github.com/multiformats/multibase
///
/// {@category Addresses and identifiers}
Uint8List? tryFromMultibase(String input, {Iterable<Multibase>? bases}) {
  try {
    return fromMultibase(input, bases: bases);
  } on FormatException {
    return null;
  }
}
