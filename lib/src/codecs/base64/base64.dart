// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../../core/alphabet.dart';
import '../../core/chunked.dart';
import '../../core/codec.dart';
import '../../core/wipe.dart';

part 'base64_alphabets.dart';
part 'base64_decoder.dart';
part 'base64_encoder.dart';
part 'base64_mime_decoder.dart';
part 'base64_wrapped_encoder.dart';

/// Encodes and decodes 8-bit byte sequences as Base-64 text.
///
/// Several alphabets are available as `static const` instances: [standard] and
/// [standardNoPadding] (RFC 4648), [urlSafe] and [urlSafeNoPadding],
/// [bcrypt], [imap] (RFC 3501), and the line-wrapped [mime] (RFC 2045) and
/// [pem] (RFC 7468). [Base64Codec.wrapped] makes other line-wrapped codecs.
///
/// {@category Byte encodings}
final class Base64Codec extends IterableCodec {
  @override
  final Base64Encoder encoder;

  @override
  final Base64Decoder decoder;

  const Base64Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Creates a codec that encodes padded Base-64 with the alphabet described
  /// in [RFC-4648][rfc4648] in lines of [lineLength] characters, separated by
  /// [lineSeparator], and decodes it ignoring every character outside the
  /// alphabet, as [mime] does:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// No separator is written after the last line. A chunked encoder emits
  /// complete three-byte groups without waiting for the line to fill.
  ///
  /// Parameters:
  /// - [lineLength] is the number of characters in a line, a positive
  ///   multiple of 4.
  /// - [lineSeparator] is written between two lines. It may only have ASCII
  ///   characters outside the alphabet, other than `=`.
  ///
  /// Throws:
  /// - [ArgumentError] if [lineLength] is not a positive multiple of 4, or
  ///   [lineSeparator] has a character it may not have.
  ///
  /// [rfc4648]: https://www.ietf.org/rfc/rfc4648.html
  factory Base64Codec.wrapped(
    int lineLength, {
    String lineSeparator = '\r\n',
  }) {
    const table = _base64DecodingMime;
    if (lineLength < 4 || lineLength & 3 != 0) {
      throw ArgumentError.value(
          lineLength, 'lineLength', 'must be a positive multiple of 4');
    }
    final separator = lineSeparator.codeUnits;
    for (final x in separator) {
      if (x > 0x7F || x == _padding || (x < table.length && table[x] >= 0)) {
        throw ArgumentError(
          'must have only ASCII characters outside the alphabet and "="',
          'lineSeparator',
        );
      }
    }
    return Base64Codec._(
      encoder: _WrappedEncoder(lineLength, List<int>.unmodifiable(separator)),
      decoder: const _MimeDecoder(),
    );
  }

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html):
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is padded with `=`
  static const Base64Codec standard = Base64Codec._(
    encoder: Base64Encoder(
      padding: _padding,
      alphabet: _base64EncodingRfc4648,
    ),
    decoder: Base64Decoder(
      padding: _padding,
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html):
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is not padded.
  static const Base64Codec standardNoPadding = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingRfc4648,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html) considering the
  /// URL and filename safety:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_
  /// ```
  ///
  /// It is padded with `=`
  static const Base64Codec urlSafe = Base64Codec._(
    encoder: Base64Encoder(
      padding: _padding,
      alphabet: _base64EncodingRfc4648UrlSafe,
    ),
    decoder: Base64Decoder(
      padding: _padding,
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html) considering the
  /// URL and filename safety:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_
  /// ```
  ///
  /// It is not padded.
  static const Base64Codec urlSafeNoPadding = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingRfc4648UrlSafe,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [Bcrypt](https://en.wikipedia.org/wiki/Bcrypt#base64_encoding_alphabet):
  /// ```
  /// ./ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789
  /// ```
  ///
  /// It is not padded.
  static const Base64Codec bcrypt = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingBcrypt,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingBcrypt,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the modified Base-64 alphabet of IMAP
  /// mailbox names, described in [RFC-3501][rfc], with `,` in place of `/`:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+,
  /// ```
  ///
  /// This codec encodes only the Base-64 part. To encode a whole mailbox
  /// name, use `ImapUtf7Codec` (`toImapUtf7`), which also writes the text as
  /// UTF-16 code units in big-endian order, and the `&` and `-` that mark
  /// where each encoded run starts and ends.
  ///
  /// It is not padded.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
  static const Base64Codec imap = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingImap,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingImap,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence for MIME, as described in [RFC-2045][rfc],
  /// using the alphabet described in [RFC-4648][rfc4648]:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is padded with `=`, and written in lines of 76 characters separated
  /// by CRLF (`\r\n`), with no CRLF after the last line, as Java's
  /// `Base64.getMimeEncoder()` writes it.
  ///
  /// Decoding ignores every character outside the alphabet, such as line
  /// breaks and spaces, as RFC 2045 requires. This includes `-` and `_`,
  /// which [standard] decodes as the URL-safe alphabet.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.8
  /// [rfc4648]: https://www.ietf.org/rfc/rfc4648.html
  static const Base64Codec mime = Base64Codec._(
    encoder: _WrappedEncoder(76, [0x0d, 0x0a]),
    decoder: _MimeDecoder(),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence for the body of a PEM block, as described in
  /// [RFC-7468][rfc], using the alphabet described in [RFC-4648][rfc4648]:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is padded with `=`, and written in lines of 64 characters separated
  /// by LF (`\n`), with no LF after the last line.
  ///
  /// Decoding ignores every character outside the alphabet, as [mime] does.
  /// This codec does not write or read the `-----BEGIN` and `-----END` lines,
  /// so remove them before decoding: their letters are in the alphabet.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc7468#section-2
  /// [rfc4648]: https://www.ietf.org/rfc/rfc4648.html
  static const Base64Codec pem = Base64Codec._(
    encoder: _WrappedEncoder(64, [0x0a]),
    decoder: _MimeDecoder(),
  );
}
