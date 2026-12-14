// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/bit.dart';
import '../core/chunked.dart';
import '../core/codec.dart';
import 'single_byte.dart';

/// Encodes characters into ISO-8859-1 (Latin-1) bytes: each character code
/// in `0..255` is one byte. Based on [ISO/IEC 8859-1][iso].
///
/// [iso]: https://en.wikipedia.org/wiki/ISO/IEC_8859-1
///
/// {@category Text encodings}
final class ISO8859Encoder extends BitEncoder {
  /// Creates a new [ISO8859Encoder] instance.
  const ISO8859Encoder();

  @override
  int get source => 8;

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
  /// - [FormatException] if the [input] has a value outside `0..255`.
  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> input) => encodeCodes(input, 0xFF);

  /// Encodes the characters of [input] into bytes.
  ///
  /// Throws:
  /// - [FormatException] if the [input] has a character above `U+00FF`.
  @pragma('vm:prefer-inline')
  Uint8List encode(String input) => encodeString(input, 0xFF);
}

/// Decodes ISO-8859-1 (Latin-1) bytes into characters: each byte is the
/// code of one character. Based on [ISO/IEC 8859-1][iso].
///
/// [iso]: https://en.wikipedia.org/wiki/ISO/IEC_8859-1
///
/// {@category Text encodings}
final class ISO8859Decoder extends BitDecoder {
  /// Whether an input value outside `0..255` decodes to `U+FFFD` instead of
  /// throwing a [FormatException].
  final bool allowMalformed;

  /// Creates a new [ISO8859Decoder] instance.
  ///
  /// Parameters:
  /// - [allowMalformed] decodes an input value outside `0..255` to `U+FFFD`
  ///   instead of throwing.
  const ISO8859Decoder({this.allowMalformed = false});

  @override
  int get source => 8;

  @override
  int get target => 8;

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
  /// - [FormatException] if the [encoded] has a value outside `0..255`,
  ///   unless [allowMalformed] is true.
  @override
  @pragma('vm:prefer-inline')
  List<int> convert(List<int> encoded) {
    final codes = decodeCodes(encoded, 0xFF, allowMalformed);
    return identical(codes, encoded) ? encoded.sublist(0) : codes;
  }

  /// Decodes the bytes of [encoded] into a [String].
  ///
  /// Throws:
  /// - [FormatException] if the [encoded] has a value outside `0..255`,
  ///   unless [allowMalformed] is true.
  @pragma('vm:prefer-inline')
  String decode(List<int> encoded) =>
      decodeString(encoded, 0xFF, allowMalformed);
}

/// Encodes characters into ISO-8859-1 (Latin-1) bytes and decodes them back:
/// each character in `U+0000..U+00FF` is one byte.
///
/// Based on [ISO/IEC 8859-1][iso]. See [standard] and [lenient] for the
/// codec instances.
///
/// [iso]: https://en.wikipedia.org/wiki/ISO/IEC_8859-1
///
/// {@category Text encodings}
final class ISO8859Codec extends IterableCodec {
  @override
  final ISO8859Encoder encoder;

  @override
  final ISO8859Decoder decoder;

  const ISO8859Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode characters in `U+0000..U+00FF` to one byte
  /// each, and decode bytes back. Both directions throw a
  /// [FormatException] on a value outside `0..255`.
  static const ISO8859Codec standard = ISO8859Codec._(
    encoder: ISO8859Encoder(),
    decoder: ISO8859Decoder(),
  );

  /// Codec instance like [standard], but its decoder writes `U+FFFD` for an
  /// input value outside `0..255` instead of throwing. See
  /// [ISO8859Decoder.allowMalformed].
  static const ISO8859Codec lenient = ISO8859Codec._(
    encoder: ISO8859Encoder(),
    decoder: ISO8859Decoder(allowMalformed: true),
  );
}
