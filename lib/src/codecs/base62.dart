// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import '../core/codec.dart';
import '../core/radix.dart';
import 'base36.dart';

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Base-62 Alphabets
// ========================================================

const _base62EncodingStandard = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
  0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e,
  0x4f, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56,
  0x57, 0x58, 0x59, 0x5a, 0x61, 0x62, 0x63, 0x64,
  0x65, 0x66, 0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c,
  0x6d, 0x6e, 0x6f, 0x70, 0x71, 0x72, 0x73, 0x74,
  0x75, 0x76, 0x77, 0x78, 0x79, 0x7a,
];

const _base62DecodingStandard = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, __, __, __, __, __, __, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
  21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, __, __, __, __,
  __, __, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52,
  53, 54, 55, 56, 57, 58, 59, 60, 61, __, __, __, __, __, __, __, __, __, __,
];

const _base62EncodingLowerFirst = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
  0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e,
  0x6f, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76,
  0x77, 0x78, 0x79, 0x7a, 0x41, 0x42, 0x43, 0x44,
  0x45, 0x46, 0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c,
  0x4d, 0x4e, 0x4f, 0x50, 0x51, 0x52, 0x53, 0x54,
  0x55, 0x56, 0x57, 0x58, 0x59, 0x5a,
];

const _base62DecodingLowerFirst = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, __, __, __, __, __, __, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46,
  47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, __, __, __, __,
  __, __, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26,
  27, 28, 29, 30, 31, 32, 33, 34, 35, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Base-62 Codec
// ========================================================

/// Encodes an 8-bit integer sequence as Base-62 characters, the digits `0-9`
/// and the letters `A-Z` and `a-z`, and decodes them back.
///
/// Base-62 treats the whole input as one big number written in
/// [radix 62][wiki], so encoding and decoding take time quadratic in the
/// input length; it suits short values like URL slugs, database IDs, and
/// tokens. Limit the length of untrusted input: a megabyte can take minutes.
/// There is no padding: each leading zero byte is written as `0`, so the
/// bytes roundtrip exactly. Decoding is case-sensitive.
///
/// No standard fixes the order of the letters, so there are two codec
/// instances: [standard] puts uppercase first and [lowerFirst] puts lowercase
/// first. Text from one does not decode correctly with the other.
///
/// [wiki]: https://en.wikipedia.org/wiki/Base62
///
/// {@category Byte encodings}
final class Base62Codec extends IterableCodec {
  @override
  final RadixEncoder encoder;

  @override
  final RadixDecoder decoder;

  const Base62Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to Base-62
  /// character sequence using the alphabet in ASCII order, with uppercase
  /// letters first:
  /// ```
  /// 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz
  /// ```
  ///
  /// GMP uses this order, and encoded values sort like the numbers they hold
  /// when they have the same length.
  static const Base62Codec standard = Base62Codec._(
    encoder: RadixEncoder(bits: 6, alphabet: _base62EncodingStandard),
    decoder:
        RadixDecoder(bits: 6, alphabet: _base62DecodingStandard, radix: 62),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Base-62
  /// character sequence using the alphabet with lowercase letters first:
  /// ```
  /// 0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ
  /// ```
  ///
  /// It extends the Base-36 digits of [Base36Codec.standard].
  static const Base62Codec lowerFirst = Base62Codec._(
    encoder: RadixEncoder(bits: 6, alphabet: _base62EncodingLowerFirst),
    decoder:
        RadixDecoder(bits: 6, alphabet: _base62DecodingLowerFirst, radix: 62),
  );
}
