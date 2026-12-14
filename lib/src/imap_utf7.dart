// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'codecs/imap_utf7.dart';

@pragma('vm:prefer-inline')
ImapUtf7Codec _codecFromParameters({bool lenient = false}) =>
    lenient ? ImapUtf7Codec.lenient : ImapUtf7Codec.standard;

/// Encodes a mailbox name as the modified UTF-7 of IMAP
/// ([RFC 3501][rfc3501]).
///
/// Parameters:
/// - [input] is the mailbox name to encode.
/// - [codec] is the [ImapUtf7Codec] to use. Both instances encode the same.
///   Default: [ImapUtf7Codec.standard].
///
/// Throws:
/// - [FormatException] if [input] has an unpaired surrogate.
///
/// [rfc3501]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
///
/// {@category Text encodings}
String toImapUtf7(
  String input, {
  ImapUtf7Codec? codec,
}) {
  codec ??= ImapUtf7Codec.standard;
  return codec.encoder.convert(input);
}

/// Decodes a mailbox name in the modified UTF-7 of IMAP ([RFC 3501][rfc3501])
/// back to Unicode.
///
/// Parameters:
/// - [input] is the encoded mailbox name.
/// - If [lenient] is true, any input that can be decoded is accepted
///   ([ImapUtf7Codec.lenient]). Otherwise only the form an encoder writes is
///   ([ImapUtf7Codec.standard]).
/// - [codec] overrides [lenient] when given.
///
/// Throws:
/// - [FormatException] if [input] cannot be decoded: an encoded run that is
///   not valid modified Base-64, has more characters than its code units
///   need, is not whole UTF-16 code units, or has an unpaired surrogate.
///   Unless [lenient], also if [input] is not in the form an encoder writes:
///   printable ASCII encoded in Base-64, a run without its closing `-`, two
///   runs in a row, an `&` that starts neither `&-` nor a run, or a character
///   outside printable ASCII.
///
/// [rfc3501]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
///
/// {@category Text encodings}
String fromImapUtf7(
  String input, {
  bool lenient = false,
  ImapUtf7Codec? codec,
}) {
  codec ??= _codecFromParameters(lenient: lenient);
  return codec.decoder.convert(input);
}

/// Decodes a mailbox name in the modified UTF-7 of IMAP, returning `null`
/// instead of throwing when the [input] is not valid.
///
/// This is the non-throwing counterpart of [fromImapUtf7]. See
/// [fromImapUtf7] for the meaning of [lenient] and [codec].
///
/// {@category Text encodings}
String? tryFromImapUtf7(
  String input, {
  bool lenient = false,
  ImapUtf7Codec? codec,
}) {
  try {
    return fromImapUtf7(input, lenient: lenient, codec: codec);
  } on FormatException {
    return null;
  }
}
