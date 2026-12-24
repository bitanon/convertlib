// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'codecs/pem.dart';

/// An instance of [PemCodec] for encoding and decoding one block of PEM
/// text, the textual encoding of [RFC-7468][rfc]
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc7468
///
/// {@category Byte encodings}
const pem = PemCodec();

/// Encodes [input] as one block of PEM text.
///
/// The Base-64 is written in lines of 64 characters, and every line of the
/// block ends with a line feed.
///
/// Parameters:
/// - [input] is the [PemData] to write: a label and its bytes.
///
/// Throws:
/// - [ArgumentError] if the label of [input] has a character it may not
///   have.
///
/// {@category Byte encodings}
String toPem(PemData input) {
  return pem.encoder.convert(input);
}

/// Decodes one block of PEM text into [PemData]: its label and a new list
/// of its bytes.
///
/// White space may come before the block, after it, and anywhere in its
/// Base-64. Nothing else may: not text around the block, a second block,
/// or header lines.
///
/// Parameters:
/// - [input] is the PEM text to parse.
///
/// Throws:
/// - [FormatException] if [input] is not exactly one well-formed block:
///   its `BEGIN` or `END` line is missing or names another label, or its
///   Base-64 has a character outside the alphabet, is not padded to a
///   multiple of four characters, or has bits left over. The message names
///   a position, never the text.
///
/// {@category Byte encodings}
PemData fromPem(String input) {
  return pem.decoder.convert(input);
}

/// Decodes one block of PEM text into [PemData], returning `null` instead
/// of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromPem].
///
/// {@category Byte encodings}
PemData? tryFromPem(String input) {
  try {
    return fromPem(input);
  } on FormatException {
    return null;
  }
}
