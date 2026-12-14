// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec, Converter;
import 'dart:typed_data';

import 'bit.dart';

/// Base class for encoding from and to 8-bit integer sequence
///
/// Most [encoder]s and [decoder]s also support chunked conversion, so they
/// can convert a stream with `bind`, and their output is the same as that of
/// converting the whole input at once. Those that read the whole input as one
/// number (Base-36, Base-58, Base-62, and the IPv6 form of Base-85) throw an
/// [UnsupportedError] from `startChunkedConversion`.
///
/// {@category Building blocks}
abstract class IterableCodec extends Codec<Iterable<int>, Iterable<int>> {
  /// Creates a new [IterableCodec] instance.
  const IterableCodec();

  @override
  BitEncoder get encoder;

  @override
  BitDecoder get decoder;

  /// Encodes [input] with the [encoder].
  ///
  /// The converters read a [List], so any other [Iterable], such as a [Set]
  /// or a `where` result, is copied into one first.
  @override
  Iterable<int> encode(Iterable<int> input) =>
      encoder.convert(input is List<int> ? input : List<int>.of(input));

  /// Decodes [encoded] with the [decoder].
  ///
  /// The converters read a [List], so any other [Iterable] is copied into
  /// one first.
  @override
  Iterable<int> decode(Iterable<int> encoded) =>
      decoder.convert(encoded is List<int> ? encoded : List<int>.of(encoded));

  /// Encodes an [input] buffer using this codec
  @pragma('vm:prefer-inline')
  Iterable<int> encodeBuffer(covariant ByteBuffer input) =>
      encode(input.asUint8List());

  /// Decodes an [encoded] buffer using this codec
  @pragma('vm:prefer-inline')
  Iterable<int> decodeBuffer(covariant ByteBuffer encoded) =>
      decode(encoded.asUint8List());
}

/// Base class for bit-wise encoder and decoder implementation
///
/// {@category Building blocks}
abstract class BitConverter extends Converter<Iterable<int>, Iterable<int>> {
  /// Creates a new [BitConverter] instance.
  const BitConverter();

  /// The bit-length of the input array elements.
  /// The value should be between 2 to 64.
  int get source;

  /// The bit-length of the output array elements.
  /// The value should be between 2 to 64.
  int get target;

  /// Converts [input] array of numbers with bit-length of [source] to an array
  /// of numbers with bit-length of [target]. The [input] array will be treated
  /// as a sequence of bits to convert.
  @override
  Iterable<int> convert(covariant Iterable<int> input);
}
