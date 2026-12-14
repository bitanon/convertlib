// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'codecs/punycode.dart';

@pragma('vm:prefer-inline')
PunycodeCodec _codecFromParameters({bool domain = false}) =>
    domain ? PunycodeCodec.domain : PunycodeCodec.standard;

/// Encodes a Unicode string as Punycode ([RFC 3492][rfc3492]).
///
/// Parameters:
/// - [input] is the string to encode.
/// - If [domain] is true, [input] is a domain name, and each label that is
///   not ASCII is encoded with the prefix `xn--` ([PunycodeCodec.domain]).
///   Otherwise the whole string is encoded, without a prefix
///   ([PunycodeCodec.standard]).
/// - [codec] overrides [domain] when given.
///
/// Throws:
/// - [FormatException] if [input] has an unpaired surrogate, or is so long
///   that a number of the encoding would exceed 32 bits. With [domain], also
///   if a label would be longer than 63 characters with the prefix `xn--`.
///
/// Without [domain], the time grows with the square of the length of
/// [input]: limit the length of untrusted input.
///
/// [rfc3492]: https://www.rfc-editor.org/rfc/rfc3492
///
/// {@category Text encodings}
String toPunycode(
  String input, {
  bool domain = false,
  PunycodeCodec? codec,
}) {
  codec ??= _codecFromParameters(domain: domain);
  return codec.encoder.convert(input);
}

/// Decodes a Punycode string ([RFC 3492][rfc3492]) back to Unicode.
///
/// Parameters:
/// - [input] is the Punycode string. Its digits may be in either case.
/// - If [domain] is true, [input] is a domain name, and each label with the
///   prefix `xn--` is decoded ([PunycodeCodec.domain]). Otherwise the whole
///   string is decoded ([PunycodeCodec.standard]).
/// - [codec] overrides [domain] when given.
///
/// Throws:
/// - [FormatException] if [input] is not valid Punycode: a character before
///   the last `-` is not ASCII, a character after it is not a digit, it ends
///   inside a number, a number exceeds 32 bits, or it decodes to a surrogate
///   or a value above U+10FFFF. With [domain], also if [input] is not ASCII,
///   or a label with the prefix `xn--` is longer than 63 characters, or
///   decodes to ASCII only or to text with a dot (U+3002, U+FF0E or U+FF61).
///
/// Without [domain], the time grows with the square of the length of
/// [input]: limit the length of untrusted input.
///
/// [rfc3492]: https://www.rfc-editor.org/rfc/rfc3492
///
/// {@category Text encodings}
String fromPunycode(
  String input, {
  bool domain = false,
  PunycodeCodec? codec,
}) {
  codec ??= _codecFromParameters(domain: domain);
  return codec.decoder.convert(input);
}

/// Decodes a Punycode string, returning `null` instead of throwing when the
/// [input] is not valid.
///
/// This is the non-throwing counterpart of [fromPunycode]. See
/// [fromPunycode] for the meaning of [domain] and [codec].
///
/// {@category Text encodings}
String? tryFromPunycode(
  String input, {
  bool domain = false,
  PunycodeCodec? codec,
}) {
  try {
    return fromPunycode(input, domain: domain, codec: codec);
  } on FormatException {
    return null;
  }
}
