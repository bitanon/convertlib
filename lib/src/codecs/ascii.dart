// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/bit.dart';
import '../core/chunked.dart';
import '../core/codec.dart';
import 'single_byte.dart';

/// Encodes characters into US-ASCII bytes: each character code in
/// `0..127` is one byte. Based on [RFC-20][rfc].
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc20
///
/// {@category Text encodings}
final class ASCIIEncoder extends BitEncoder {
  /// Creates a new [ASCIIEncoder] instance.
  const ASCIIEncoder();

  @override
  int get source => 7;

  @override
  int get target => 8;

  /// Starts a chunked conversion that writes the bytes of each chunk of
  /// character codes to [sink]. The output is the same as [convert] of the
  /// whole input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink);

  /// Encodes the character codes of [input] into bytes.
  ///
  /// Throws:
  /// - [FormatException] if the [input] has a value outside `0..127`.
  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> input) => encodeCodes(input, 0x7F);

  /// Encodes the characters of [input] into bytes.
  ///
  /// Throws:
  /// - [FormatException] if the [input] has a character above `U+007F`.
  @pragma('vm:prefer-inline')
  Uint8List encode(String input) => encodeString(input, 0x7F);
}

/// Decodes US-ASCII bytes into characters: each byte in `0..127` is the code
/// of one character. Based on [RFC-20][rfc].
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc20
///
/// {@category Text encodings}
final class ASCIIDecoder extends BitDecoder {
  /// Whether an input value outside `0..127` decodes to `U+FFFD` instead of
  /// throwing a [FormatException].
  final bool allowMalformed;

  /// Creates a new [ASCIIDecoder] instance.
  ///
  /// Parameters:
  /// - [allowMalformed] decodes an input value outside `0..127` to `U+FFFD`
  ///   instead of throwing.
  const ASCIIDecoder({this.allowMalformed = false});

  @override
  int get source => 8;

  @override
  int get target => 7;

  /// Starts a chunked conversion that writes the character codes of each
  /// chunk of bytes to [sink]. The output is the same as [convert] of the
  /// whole input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink);

  /// Decodes the bytes of [encoded] into character codes.
  ///
  /// Throws:
  /// - [FormatException] if the [encoded] has a value outside `0..127`,
  ///   unless [allowMalformed] is true.
  @override
  @pragma('vm:prefer-inline')
  List<int> convert(List<int> encoded) {
    final codes = decodeCodes(encoded, 0x7F, allowMalformed);
    return identical(codes, encoded) ? encoded.sublist(0) : codes;
  }

  /// Decodes the bytes of [encoded] into a [String].
  ///
  /// Throws:
  /// - [FormatException] if the [encoded] has a value outside `0..127`,
  ///   unless [allowMalformed] is true.
  @pragma('vm:prefer-inline')
  String decode(List<int> encoded) =>
      decodeString(encoded, 0x7F, allowMalformed);
}

/// Encodes characters into US-ASCII bytes and decodes them back: each
/// character in `U+0000..U+007F` is one byte.
///
/// Based on [RFC-20][rfc]. See [standard] and [lenient] for the codec
/// instances.
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc20
///
/// {@category Text encodings}
final class ASCIICodec extends IterableCodec {
  @override
  final ASCIIEncoder encoder;

  @override
  final ASCIIDecoder decoder;

  const ASCIICodec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode characters in `U+0000..U+007F` to one byte
  /// each, and decode bytes back. Both directions throw a
  /// [FormatException] on a value outside `0..127`.
  static const ASCIICodec standard = ASCIICodec._(
    encoder: ASCIIEncoder(),
    decoder: ASCIIDecoder(),
  );

  /// Codec instance like [standard], but its decoder writes `U+FFFD` for an
  /// input value outside `0..127` instead of throwing. See
  /// [ASCIIDecoder.allowMalformed].
  static const ASCIICodec lenient = ASCIICodec._(
    encoder: ASCIIEncoder(),
    decoder: ASCIIDecoder(allowMalformed: true),
  );
}
