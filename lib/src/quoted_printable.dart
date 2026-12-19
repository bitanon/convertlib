// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codecs/quoted_printable.dart';

@pragma('vm:prefer-inline')
QuotedPrintableCodec _codecFromParameters({
  bool binary = false,
  bool header = false,
}) =>
    header
        ? QuotedPrintableCodec.header
        : (binary
            ? QuotedPrintableCodec.binary
            : QuotedPrintableCodec.standard);

/// Converts 8-bit integer sequence to a quoted-printable string
/// ([RFC 2045][rfc2045]).
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers. Pass `utf8.encode(text)` to
///   encode a string.
/// - If [binary] is true, a CRLF in the [input] is escaped as `=0D=0A`
///   instead of being written as a line break
///   ([QuotedPrintableCodec.binary]).
/// - If [header] is true, the "Q" encoding of header words is written
///   ([RFC 2047][rfc2047], [QuotedPrintableCodec.header]): a space as `_`,
///   and with no line breaks. It overrides [binary].
/// - [codec] overrides [binary] and [header] when given. Default:
///   [QuotedPrintableCodec.standard], which writes each CRLF as a line break
///   and lines of at most 76 characters.
///
/// [rfc2045]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.7
/// [rfc2047]: https://datatracker.ietf.org/doc/html/rfc2047#section-4.2
///
/// {@category Byte encodings}
String toQuotedPrintable(
  List<int> input, {
  bool binary = false,
  bool header = false,
  QuotedPrintableCodec? codec,
}) =>
    String.fromCharCodes(toQuotedPrintableBytes(input,
        binary: binary, header: header, codec: codec));

/// Converts 8-bit integer sequence to a quoted-printable string and returns
/// its ASCII bytes.
///
/// This is the same as [toQuotedPrintable] but returns the encoded
/// characters as a [Uint8List] of ASCII codes, skipping the intermediate
/// [String].
///
/// Parameters:
/// - [input] is a sequence of 8-bit integers.
/// - If [binary] is true, a CRLF in the [input] is escaped as `=0D=0A`
///   ([QuotedPrintableCodec.binary]).
/// - If [header] is true, the "Q" encoding of header words is written
///   ([QuotedPrintableCodec.header]). It overrides [binary].
/// - [codec] overrides [binary] and [header] when given. Default:
///   [QuotedPrintableCodec.standard].
///
/// {@category Byte encodings}
Uint8List toQuotedPrintableBytes(
  List<int> input, {
  bool binary = false,
  bool header = false,
  QuotedPrintableCodec? codec,
}) {
  codec ??= _codecFromParameters(binary: binary, header: header);
  return codec.encoder.convert(input);
}

/// Converts a quoted-printable string ([RFC 2045][rfc2045]) to 8-bit integer
/// sequence.
///
/// Decoding is lenient: the hexadecimal digits may be in either case, and a
/// `=` that starts neither an escape nor a soft line break is kept as it is,
/// as is any other character.
///
/// Parameters:
/// - [input] is the quoted-printable string. Soft line breaks are dropped,
///   as are the spaces and tabs that end a line. Pass the result to
///   `utf8.decode` to decode a string.
/// - If [header] is true, the "Q" encoding of header words is read
///   ([RFC 2047][rfc2047], [QuotedPrintableCodec.header]): an `_` is a space,
///   and there are no soft line breaks.
/// - [codec] overrides [header] when given.
///
/// Throws:
/// - [FormatException] if the [input] has a character above U+00FF or
///   exceeds the whitespace limit of [QuotedPrintableCodec.withWhitespaceLimit].
///
/// [rfc2045]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.7
/// [rfc2047]: https://datatracker.ietf.org/doc/html/rfc2047#section-4.2
///
/// {@category Byte encodings}
Uint8List fromQuotedPrintable(
  String input, {
  bool header = false,
  QuotedPrintableCodec? codec,
}) {
  codec ??= _codecFromParameters(header: header);
  return codec.decoder.decode(input);
}

/// Converts a quoted-printable string to 8-bit integer sequence, returning
/// `null` instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromQuotedPrintable]. See
/// [fromQuotedPrintable] for the meaning of [header] and [codec].
///
/// {@category Byte encodings}
Uint8List? tryFromQuotedPrintable(
  String input, {
  bool header = false,
  QuotedPrintableCodec? codec,
}) {
  try {
    return fromQuotedPrintable(input, header: header, codec: codec);
  } on FormatException {
    return null;
  }
}
