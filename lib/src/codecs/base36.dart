// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import '../core/codec.dart';
import '../core/radix.dart';

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Base-36 Alphabets
// ========================================================

const _base36EncodingLower = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
  0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e,
  0x6f, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76,
  0x77, 0x78, 0x79, 0x7a,
];

const _base36EncodingUpper = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
  0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e,
  0x4f, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56,
  0x57, 0x58, 0x59, 0x5a,
];

const _base36Decoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, __, __, __, __, __, __, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
  21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, __, __, __, __,
  __, __, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26,
  27, 28, 29, 30, 31, 32, 33, 34, 35, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Base-36 Codec
// ========================================================

/// Encodes an 8-bit integer sequence as Base-36 characters, the digits `0-9`
/// and the letters `a-z`, and decodes them back.
///
/// Base-36 treats the whole input as one big number written in [radix 36][wiki],
/// the same digits as `BigInt.toRadixString(36)`, so encoding and decoding
/// take time quadratic in the input length; it suits short values like
/// identifiers and tokens. Limit the length of untrusted input: a megabyte
/// can take minutes. There is no padding: each leading zero byte is
/// written as `0`, so the bytes roundtrip exactly. Decoding accepts both
/// cases.
///
/// See [standard] and [upper] for the codec instances.
///
/// [wiki]: https://en.wikipedia.org/wiki/Base36
///
/// {@category Byte encodings}
final class Base36Codec extends IterableCodec {
  @override
  final RadixEncoder encoder;

  @override
  final RadixDecoder decoder;

  const Base36Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to Base-36
  /// character sequence using the lowercase alphabet:
  /// ```
  /// 0123456789abcdefghijklmnopqrstuvwxyz
  /// ```
  ///
  /// Decoding also accepts uppercase letters.
  static const Base36Codec standard = Base36Codec._(
    encoder: RadixEncoder(bits: 6, alphabet: _base36EncodingLower),
    decoder: RadixDecoder(bits: 6, alphabet: _base36Decoding, radix: 36),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Base-36
  /// character sequence using the uppercase alphabet:
  /// ```
  /// 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ
  /// ```
  ///
  /// Decoding also accepts lowercase letters.
  static const Base36Codec upper = Base36Codec._(
    encoder: RadixEncoder(bits: 6, alphabet: _base36EncodingUpper),
    decoder: RadixDecoder(bits: 6, alphabet: _base36Decoding, radix: 36),
  );
}
