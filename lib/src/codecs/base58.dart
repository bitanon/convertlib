// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import '../core/codec.dart';
import '../core/radix.dart';

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Base-58 Alphabets
// ========================================================

const _base58EncodingBitcoin = <int>[
  0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, //
  0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47,
  0x48, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x50, 0x51,
  0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
  0x5a, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67,
  0x68, 0x69, 0x6a, 0x6b, 0x6d, 0x6e, 0x6f, 0x70,
  0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78,
  0x79, 0x7a,
];
const _base58DecodingBitcoin = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07,
  08, __, __, __, __, __, __, __, 09, 10, 11, 12, 13, 14, 15, 16, __, 17, 18,
  19, 20, 21, __, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, __, __, __, __,
  __, __, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, __, 44, 45, 46, 47, 48,
  49, 50, 51, 52, 53, 54, 55, 56, 57, __, __, __, __, __, __, __, __, __, __,
];

const _base58EncodingFlickr = <int>[
  0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, //
  0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67,
  0x68, 0x69, 0x6a, 0x6b, 0x6d, 0x6e, 0x6f, 0x70,
  0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78,
  0x79, 0x7a, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
  0x47, 0x48, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x50,
  0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
  0x59, 0x5a,
];
const _base58DecodingFlickr = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07,
  08, __, __, __, __, __, __, __, 34, 35, 36, 37, 38, 39, 40, 41, __, 42, 43,
  44, 45, 46, __, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, __, __, __, __,
  __, __, 09, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, __, 20, 21, 22, 23, 24,
  25, 26, 27, 28, 29, 30, 31, 32, 33, __, __, __, __, __, __, __, __, __, __,
];

const _base58EncodingRipple = <int>[
  0x72, 0x70, 0x73, 0x68, 0x6e, 0x61, 0x66, 0x33, //
  0x39, 0x77, 0x42, 0x55, 0x44, 0x4e, 0x45, 0x47,
  0x48, 0x4a, 0x4b, 0x4c, 0x4d, 0x34, 0x50, 0x51,
  0x52, 0x53, 0x54, 0x37, 0x56, 0x57, 0x58, 0x59,
  0x5a, 0x32, 0x62, 0x63, 0x64, 0x65, 0x43, 0x67,
  0x36, 0x35, 0x6a, 0x6b, 0x6d, 0x38, 0x6f, 0x46,
  0x71, 0x69, 0x31, 0x74, 0x75, 0x76, 0x41, 0x78,
  0x79, 0x7a,
];
const _base58DecodingRipple = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, 50, 33, 07, 21, 41, 40, 27, 45,
  08, __, __, __, __, __, __, __, 54, 10, 38, 12, 14, 47, 15, 16, __, 17, 18,
  19, 20, 13, __, 22, 23, 24, 25, 26, 11, 28, 29, 30, 31, 32, __, __, __, __,
  __, __, 05, 34, 35, 36, 37, 06, 39, 03, 49, 42, 43, __, 44, 04, 46, 01, 48,
  00, 02, 51, 52, 53, 09, 55, 56, 57, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Base-58 Codec
// ========================================================

/// Encodes an 8-bit integer sequence as Base-58 characters, and decodes them
/// back, following [draft-msporny-base58][spec].
///
/// Base-58 treats the whole input as one big number, so encoding and decoding
/// take time quadratic in the input length; it suits short values like keys,
/// hashes, and identifiers. Limit the length of untrusted input: a megabyte
/// can take minutes. There is no padding: each leading zero byte is
/// written as the first character of the alphabet.
///
/// See [standard], [flickr], and [ripple] for the codec instances.
///
/// [spec]: https://datatracker.ietf.org/doc/html/draft-msporny-base58-03
///
/// {@category Byte encodings}
final class Base58Codec extends IterableCodec {
  @override
  final RadixEncoder encoder;

  @override
  final RadixDecoder decoder;

  const Base58Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to Base-58
  /// character sequence using the Bitcoin alphabet, described in
  /// [draft-msporny-base58][spec]:
  /// ```
  /// 123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz
  /// ```
  ///
  /// It is used by Bitcoin addresses, IPFS identifiers, and Solana keys.
  ///
  /// [spec]: https://datatracker.ietf.org/doc/html/draft-msporny-base58-03
  static const Base58Codec standard = Base58Codec._(
    encoder: RadixEncoder(bits: 6, alphabet: _base58EncodingBitcoin),
    decoder: RadixDecoder(bits: 6, alphabet: _base58DecodingBitcoin, radix: 58),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Base-58
  /// character sequence using the Flickr alphabet, which swaps the case
  /// ranges of [standard]:
  /// ```
  /// 123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ
  /// ```
  ///
  /// It is used by Flickr's short photo URLs ([Wikipedia][wiki]).
  ///
  /// [wiki]: https://en.wikipedia.org/wiki/Binary-to-text_encoding#Base58
  static const Base58Codec flickr = Base58Codec._(
    encoder: RadixEncoder(bits: 6, alphabet: _base58EncodingFlickr),
    decoder: RadixDecoder(bits: 6, alphabet: _base58DecodingFlickr, radix: 58),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Base-58
  /// character sequence using the Ripple alphabet:
  /// ```
  /// rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz
  /// ```
  ///
  /// It is used by XRP Ledger addresses ([XRPL documentation][xrpl]).
  ///
  /// [xrpl]: https://xrpl.org/docs/references/protocol/data-types/base58-encodings
  static const Base58Codec ripple = Base58Codec._(
    encoder: RadixEncoder(bits: 6, alphabet: _base58EncodingRipple),
    decoder: RadixDecoder(bits: 6, alphabet: _base58DecodingRipple, radix: 58),
  );
}
